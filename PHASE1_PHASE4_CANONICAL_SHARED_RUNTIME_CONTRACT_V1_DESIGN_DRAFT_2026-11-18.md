> **SUPERSEDED 2026-11-18:** This working draft has been finalized and replaced by [PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md](PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md). Use the final baseline for all agents and phases. This file is retained as design history only.

# Phase 1 + Phase 4 — Canonical Shared Runtime Contract v1 (Design Draft)

**Date:** 2026-11-18  
**Status:** SUPERSEDED HISTORICAL DRAFT — see final contract linked above  
**Purpose:** Define one reusable set of runtime contracts that Phase 1, Phase 4 and future phases consume through bounded adapters.  
**Primary implementation reference:** `PHASE1_PHASE4_MAIN_WORKFLOW_SHARED_CONTRACT_STATIC_RECONCILIATION_2026-11-17.md`  
**Architecture references:** Phase 1 runtime integration reconciliation (2026-11-10), Business Deployment Configuration contract (2026-11-11), PostgreSQL persistence boundary alignment (2026-11-08), Spec 118/119, Phase 4 decisions DEC-22…DEC-25, Control-Plane API/authorization draft (2026-11-17).

This document defines logical interfaces, ownership and invariants. It does not approve the underlying Pilot JSON schemas, Business Registry migration, Source Binding Registry schema, PostgreSQL API signatures, roles/grants, Money Unit serialization, or any live workflow changes.

---

## 1. Intent and architectural choice

### 1.1 Intent

A new business should receive a dedicated workflow bundle created from common templates. The business-specific bundle is isolated by trusted deployment and resource bindings, while the following remain common:

- Business identity, config and authorization contract boundaries;
- normalized inbound/outbound message contracts;
- customer-state and event semantics;
- retrieval evidence and provenance rules;
- six-role Answer Core and deterministic Guard;
- transactional persistence and Outbox semantics;
- contract versions, validation and acceptance tests.

The goal is to configure a new business through verified profile/config/resource/deployment records—not rebuild its reasoning logic, introduce industry-specific branches, or accept arbitrary IDs and credentials at runtime.

### 1.2 Selected approach

**Dedicated per-Business workflow bundle + shared channel-neutral Answer Core + server-owned Control Plane/Resource Registry + PostgreSQL transaction APIs.**

This is consistent with the existing owner-directed decisions:
- each Business_ID receives a dedicated bundle materialized from common templates;
- the Control Plane is the canonical source of Business_ID and lifecycle authority;
- source locators and permissions remain in a separate Resource/Authorization Registry;
- PostgreSQL is the operational inbox, customer-state/event and Outbox authority;
- channel receive/send adapters stay outside the answer/reasoning core;
- the six existing Answer Core roles are retained.

### 1.3 Alternatives not selected

| Alternative | Why it does not fit |
|---|---|
| One shared multi-tenant workflow dynamically selecting arbitrary tenants/resources | Conflicts with the dedicated per-business bundle decision and makes tenant/source boundaries depend on runtime input instead of the protected deployment binding |
| Separate custom contract/rules for each Phase or industry | Repeats policy, creates cross-phase drift and conflicts with DEC-22/DEC-23's open-vocabulary/no-fixed-industry-taxonomy rule |
| Keep the current Sheet + User_ID lookup + direct Bale sender and patch conditions around them | Does not provide the accepted identity tuple, atomic customer-state/event commit, trusted resource resolution or durable Outbox boundary |

No further architectural alternative is required unless a material constraint changes. The implementation should proceed by staged adapters, not a rewrite of the six-role Answer Core.

---

## 2. Contract governance model

### 2.1 Authority planes

The following planes are separate and must not be placed into one LLM-visible config object:

| Plane | Owner / authority | Examples | LLM-visible? |
|---|---|---|---:|
| Business Identity & Lifecycle | PostgreSQL Control Plane / canonical Business Registry | immutable Business_ID, Business_Status, lifecycle version | No |
| Business Profile | approved factual business record | public name, owner-provided description, verified facts | Only approved bounded projection |
| Behavior Configuration | approved versioned config revision | enabled domains, response-style preferences, validated domain behavior | Only approved relevant projection |
| Resource & Authorization Registry | trusted server-side resolver | source connection, exact workbook/tab, source principal, static credential binding, allowed fields/operations | No |
| Workflow Deployment Manifest | deployment/provisioning control plane | template release, dedicated workflow IDs/versions, environment and capacity | No |
| Customer State & Event History | PostgreSQL customer-state/event APIs | state projection, state_version, inbound-linked deltas, provenance | Only bounded authorized projection |
| Provider/Contact Permission | separate provider/contact permission authority | channel account eligibility, contact opt-in/out, provider state | No; only explicit decision outputs where needed |
| Money Unit Verification | approved inventory/price-master evidence + controlled profile owner | denomination identity/version, exact source fields, verification/effective period | No raw registry or credentials; only locked verified price display/evidence |

A value in one plane never grants a capability in another plane. In particular:
- an enabled domain is not source authorization;
- a Data_Sources alias is not a resource locator;
- a field mapping is not permission to read a field;
- a Business_Policies value is not consent or provider eligibility;
- a deployment reference is not an authorization token;
- a customer statement is not authoritative order/payment/purchase evidence;
- a model output is not a trusted tenant or actor identity.

### 2.2 Ownership states used in this design

- **DECIDED:** supported by an existing owner decision or an established Phase 1 architectural acceptance boundary.
- **CANDIDATE:** proposed contract structure or field name; requires review/approval before use.
- **OPEN:** source, exact semantics, mapping, permission or physical implementation is unresolved.
- **PROHIBITED:** explicitly outside the authority of that contract.

These labels apply to the draft below; a CANDIDATE shape is not an approved JSON Schema or runtime API.

### 2.3 Version and validation rules

Candidate rules for all shared envelope contracts:
1. Every persisted or exchanged canonical object carries an explicit `schema_version`.
2. The consumer accepts only versions it explicitly supports; unknown versions fail closed.
3. Null/unset, omitted, false, empty string, empty array and empty object are distinct. The validator does not coerce between them.
4. Unknown keys, invalid types, duplicate keys where disallowed and invalid enum values are rejected or quarantined, not silently forwarded.
5. Bounds for serialized size, nesting, array count and text length are defined in the final per-contract schema.
6. No SQL, JavaScript, formula, prompt, template expression, credential selector, HTTP endpoint, source locator or executable fragment is accepted in business configuration.
7. Contract version compatibility and adapter versions are recorded. A version upgrade is explicit and reversible; a consumer does not guess a newer version.

The shared JSON envelope/boundary draft in Phase 4 remains unapproved. These are candidate validation rules, not authorization to change Data_Dictionary or Crosswalk.

---

## 3. Logical contracts v1

## 3.1 Trusted Business Execution Context — server-only

**Purpose:** Carry the verified tenant/deployment/config scope between trusted runtime components. It is not an LLM prompt object.

Candidate logical fields:

| Field | Meaning | Authority | Status |
|---|---|---|---|
| `schema_version` | contract version | contract registry | CANDIDATE |
| `business_id` | canonical immutable tenant key | Business Registry / verified runtime binding | DECIDED logical owner; physical Registry OPEN |
| `business_status` + lifecycle version | current business lifecycle | Control Plane | CANDIDATE enum/API |
| `deployment_id` + deployment revision | dedicated workflow deployment | Deployment Manifest | CANDIDATE |
| `template_release` | approved common template release | Template Registry / Manifest | CANDIDATE |
| `config_revision_ref` + config version | exact approved behavior-config revision | Config Engine / revision registry | CANDIDATE |
| `channel_account_ref` | verified provider account binding | Resource/Authorization Registry | DECIDED owner; physical record/API OPEN |
| `accepted_inbound_ref` / `response_batch_ref` | durable accepted work and current claim scope | PostgreSQL inbox/coordinator | CANDIDATE API identifiers |
| `worker_ref` + lease generation | authenticated worker and current fencing generation | server/database lease | CANDIDATE |

**Trust rules:**
- Caller-supplied Business_ID is data, not proof of authority.
- Runtime Business_ID is derived from a verified channel-account binding and the protected dedicated deployment binding.
- Neither webhook body, customer text, Sheets row nor model output chooses Business_ID.
- A Business_ID conflict between the accepted inbox, channel-account registry and deployment manifest stops processing and enters review.
- Business lifecycle, config revision lifecycle and deployment lifecycle remain independent.
- This context is server-only. The Answer Core receives a separately constructed safe projection, not the control-plane object.

## 3.2 Canonical Inbound Message — channel-neutral accepted event

**Purpose:** Normalize Bale and future channel payloads into the same message semantics. Provider-specific parsing remains in the channel adapter.

Candidate fields:

```json
{
  "schema_version": "1.0",
  "inbound_message_id": "server-or-database-assigned-reference",
  "provider": "provider-key",
  "channel": "channel-key",
  "channel_account_ref": "verified-account-reference",
  "provider_event_id": "provider-event-id",
  "provider_message_id": "provider-message-id",
  "conversation_ref": "provider-conversation-reference",
  "platform_user_ref": "provider-user-reference",
  "message": {
    "type": "text",
    "text": "customer text",
    "attachments": []
  },
  "provider_timestamp": null,
  "received_at": "UTC instant",
  "idempotency_key": "provider-scoped-stable-key",
  "payload_hash": "trusted-adapter-derived-hash",
  "normalizer_version": "channel-adapter-version"
}
```

This is an illustrative shape only. The canonical identifiers and exact timestamp/hash serialization must match the approved inbox API and provider evidence.

**Trust and lifecycle rules:**
- The raw provider payload is parsed by the channel adapter; identifiers are preserved exactly (including provider numeric IDs without unsafe number coercion).
- `idempotency_key` and `payload_hash` are derived by the trusted adapter, not the LLM.
- The event is not considered an accepted customer message until the provider account and identity have been verified and the durable inbox accepts it.
- The trusted Business_ID and canonical Customer_ID are resolved server-side after validating the channel account and identity mapping; they are not copied from the provider body or prompt.
- Unknown or ambiguous identity, unsupported shape or untrusted account is durably marked for review/ignored under explicit policy and is not passed to Answer Core.
- Provider Update and message IDs are preserved as source evidence; a retry of the same scoped key and same hash is idempotent. The same key with a different trusted hash becomes a conflict/review, never an overwrite.

**Status:** normalized adapter behavior is partially present in the live Bale code; the canonical accepted envelope and durable inbox integration remain CANDIDATE / NOT IMPLEMENTED.

## 3.3 Business Profile + Behavior Configuration Snapshot

**Purpose:** Provide a bounded, validated, immutable snapshot for one execution and one approved config revision.

Candidate logical envelope:

```json
{
  "schema_version": "1.0",
  "business_profile": {
    "public_business_name": "...",
    "business_description": "...",
    "business_category": "operator-approved open text",
    "approved_facts": []
  },
  "behavior_config": {
    "config_version": 1,
    "response_style": {},
    "enabled_domains": [],
    "domain_configs": {},
    "field_mappings": {},
    "relation_rules": {}
  },
  "effective_from": null,
  "effective_until": null
}
```

This is a conceptual example only. Exact field names, requiredness, enum lists, nested JSON Schemas and revision status are not yet approved.

**Rules:**
- Business Profile stores verifiable business facts and approved open-text description. DEC-22/DEC-23 prohibit fixed industry taxonomy and stereotype-based inference. `Business_Category` remains required open text, prepared from actual Q02/Q05 evidence and operator-approved; it is not a workflow switch.
- Behavior Config stores versioned functional preferences and bounded domain behavior. It does not carry resource locators, credentials, source principals, external-AI permission or executable logic.
- `Data_Sources_JSON`, if retained, carries logical aliases only. No spreadsheet ID, tab ID, Drive URL, credential, principal, source permission, row filter or resource locator is permitted there.
- `indexer_configs` remains separate from `domain_configs` until its target ownership/schema is approved.
- `Enabled_Domains_JSON` indicates configured feature/domain selection only; it does not prove that a source is available or authorized.
- A snapshot is pinned to one immutable config revision for the lifetime of one response batch; do not mix multiple revisions mid-answer.
- Business lifecycle, config revision lifecycle and deployment lifecycle are checked independently.
- Legacy `Business_Config_Master` may be a temporary adapter input only until exact legacy-to-Pilot lineage, version, status, approval and cutover are accepted. It is not the registry authority.
- The current legacy `config_status=active` predicate is not a substitute for an approved Control Plane lifecycle check or an approved config-revision state machine.

**Status:** three-plane ownership is DECIDED. Detailed Pilot JSON structures, legacy mapping, approval/current-pointer/CAS semantics and several field owners remain OPEN. Do not write these objects into the live workbook.

## 3.4 Resource Resolution + Authorization Contract

**Purpose:** Resolve logical domain/source needs to one exact authorized source binding without exposing resources/credentials to the LLM.

Candidate request semantics:
- trusted accepted inbound/batch/worker/lease references;
- logical domain key;
- approved operation key (for example, search/read);
- normalized filters after validation against the domain's approved filter aliases;
- requested canonical/source field keys from the approved schema.

Candidate resolver behavior:
1. Derive Business_ID from the accepted inbox and trusted account/deployment binding inside the server/database boundary.
2. Resolve the exact active `business_source_binding` for Business_ID + domain + operation.
3. Verify the source connection, credential binding, resource state, source principal, allowed fields, allowed filters, schema version and business lifecycle.
4. Reject a request that selects its own workbook, tab, collection, credential, source principal, query endpoint, Business_ID or permission.
5. Return only the bounded source capability and projection required for this request. Keep secret and resource locator resolution inside the adapter/service boundary.
6. Emit a structured authorization and retrieval result; a missing or denied binding is not represented as an empty successful search.

Candidate result categories:
- `allowed` — an exact active binding and all required permissions were resolved;
- `denied` — the binding exists but the operation/field is not authorized;
- `not_configured` — no binding exists;
- `invalid_binding` — schema or binding state is inconsistent;
- `source_unavailable` — an authorized source could not be reached;
- `review_required` — identity, tenant or source authority is ambiguous.

These categories are CANDIDATE until the Resource Registry API and failure taxonomy are approved.

**Critical requirement:** Product/Service Gateway must resolve tenant/resource from trusted references. Current Gateway HTTP payloads include query/filters/user_id but no Business_ID/resource-binding reference. Server-side authorization is currently unverified; do not pass arbitrary binding references supplied by an LLM as a workaround.

## 3.5 Source Evidence Set — exact facts, provenance and retrieval coverage

**Purpose:** Give analysts and the writer evidence that is tied to a tenant, authorized source, exact record and exact field.

Candidate record evidence fields:

| Field | Meaning |
|---|---|
| `evidence_ref` | immutable reference to this evidence item |
| `business_id` | server-derived tenant scope, internal only |
| `domain` | approved domain key |
| `source_binding_ref` | trusted resolver binding |
| `source_snapshot_ref` / source revision | exact source snapshot/ingestion version |
| `record_ref` | source record primary key / stable identity |
| `fields[]` | exact source field keys, canonical keys and unchanged typed values |
| `observed_at` / `effective_at` | evidence timing where provided/required |
| `verification_status` | source/provenance validation result |
| `limitations[]` | truncation, freshness, missing fields and retrieval warnings |

Coverage for each requested domain must separately report:
- requested / not requested;
- required / optional;
- authorized / denied / not configured;
- retrieval status;
- total results, included results and omitted/truncated counts;
- source and retry/error details;
- whether requested coverage is complete.

**Evidence invariants:**
- A plausible-looking record ID is not proof that a record exists.
- A field citation must match exactly to the referenced record and its approved field key.
- The value is copied as source evidence; the LLM cannot convert or silently normalize business facts.
- An unrelated record cannot lend a field value to the selected record.
- Missing source, access denial, incomplete results and no matching record remain distinguishable.
- A mapping does not authorize a read; a domain being enabled does not authorize a read.
- Evidence is not trusted merely because it appears in a model output; Guard checks it against the retained authorized source evidence.

**Status:** evidence-based Answer Core behavior already exists in part; tenant-bound source resolver and full source provenance remain OPEN / NOT INTEGRATED.

## 3.6 Money Unit Profile + Verified Price Fact — DEC-24 / DEC-25

**Purpose:** Prevent wrong currency, denomination or amount scale being appended to source prices.

Keep four distinct objects:
1. **Money Unit Profile:** versioned definition of currency identity, source denomination, amount scale/precision and applicable effective period.
2. **Verification Evidence:** internal operator-controlled evidence binding the profile to the exact Business_ID, source system, source fields, scope, verification time and freshness.
3. **Price Fact:** a specific exact item/SKU/variant/location price, with unchanged source amount, source record and profile version.
4. **Display Value:** deterministic formatted amount built from the verified profile and exact price fact. The LLM does not infer, convert, round, calculate or append the unit.

Candidate validation:
- the profile schema/version is supported;
- verification is active, current and tied to the same Business_ID and exact source fields;
- source denomination matches the price fact and profile;
- exact item/variant/location and source record scope match;
- amount syntax and precision are valid;
- effective dates and freshness are valid;
- the display formatter uses the verified denomination and does not change the source amount except for a separately approved deterministic display-format rule;
- final Guard checks the exact amount/display against the exact price evidence and profile version.

**Fail closed:** absent, scalar-only, stale, ambiguous, conflicting, unauthorized or out-of-scope evidence blocks price quoting/transaction behavior. A customer/business-owner statement, locale, country, sample `IRR`, old `تومان` fallback or generic currency symbol is not verification.

DEC-24 is the controlling source-of-truth decision. DEC-25 establishes that the proposed `money-unit/v1` profile cannot be passed directly to the current scalar Guard. The legacy scalar consumer must be replaced by a profile-aware deterministic adapter before the profile is integrated. The exact serialization for required `Pilot_Business_Config.Price_Currency_Unit`, physical inventory/price master source and field lineage remain OPEN. Do not write a unit or read live price rows to infer one.

## 3.7 Customer Context Snapshot — versioned state + accepted conversation

**Purpose:** Provide one coherent customer state and relevant accepted history for a claimed response batch.

Candidate fields:
- trusted `business_id`, canonical `customer_id`, resolved identity reference;
- state projection `state_version` and state schema version;
- compact current state document;
- no more than five recent provider-accepted response batches (candidate runtime bound from the integration design);
- each recent turn contains ordered `customer_messages[]`, the exact Guard-approved assistant response, provider acceptance timestamp/message reference, and trusted conversation/channel provenance;
- current response batch's ordered customer messages, inbound references and received sequence numbers.

**Identity rules:**
- Resolve provider identity by the full approved mapping scope: Business_ID, channel, channel account, platform user and provider conversation/message identity. The precise canonical Customer_ID uniqueness/merge policy remains an owner gate.
- State projection must never be keyed by a bare Platform_User_ID or a Google Sheet first-match `User_ID`.
- Candidate customer-state projection key is Business_ID + canonical Customer_ID, only after the canonical identity uniqueness policy is approved.
- Conversation `row_version`, lease generation, inbound sequence/batch watermark and customer `state_version` are separate counters and must never be conflated.
- Recent turns include only complete accepted batches with verified identity and committed/no-change state events and a Provider-accepted Outbox outcome. Unsent/generated/queued/unknown responses are excluded.
- `Last_Response_At` is derived from the latest eligible `provider_accepted_at`; it is not set by the Answer Writer or a post-send Sheet mutation.

**Status:** logical persistence boundary decided. Exact canonical Customer_ID source/uniqueness, read API signature and operational physical schema remain OPEN/NOT IMPLEMENTED.

## 3.8 Answer Core Request — safe projection for the six existing roles

**Purpose:** Feed the reusable core the minimum relevant business, customer, request, retrieval and evidence context.

Candidate top-level groups:
- `schema_version`;
- `request`: current batch messages, concise user request, approved request assignments/tasks and relevant prior-turn references;
- `business`: bounded Business Profile display facts, response preferences and allowed domain projections only;
- `customer`: bounded state snapshot and relevant customer preferences/facts/cases/questions;
- `retrieval`: per-domain request/authorization/coverage/status/limitations;
- `knowledge` / `source_evidence`: exact authorized records and fields;
- `money_unit`: only an internal verified profile/evidence reference where needed; not credentials/registry internals;
- `provenance`: config, adapter and source snapshot references available for deterministic validation.

No LLM receives:
- n8n credential IDs/values, tokens, API secrets;
- workbook/tab IDs, raw source connection details or principal identity;
- Business Registry mutation capability, deployment IDs or role grants;
- arbitrary collection names, direct API URLs or SQL;
- a capability to choose tenant, resource, credential, provider, consent or release state.

**Role mapping (preserve current six roles):**

| Existing role | Canonical inputs | Output responsibility |
|---|---|---|
| Customer State & Style Analyst | request + bounded state snapshot + approved response preferences | customer state/style interpretation and relevant context; no authoritative state write |
| CRM Question Prioritizer | current message + customer snapshot + approved CRM field/need definitions | high-value questions, resolved/deferred items; no unsupported data mutation |
| Product Evidence Analyst | product-domain evidence + source coverage | record/field-scoped product evidence; no source selection or price conversion |
| Service Evidence Analyst | service-domain evidence + source coverage | record/field-scoped service evidence; no invented availability/duration |
| Response Strategy Agent | validated analyses + evidence/coverage + current request | covered/unresolved plan, clarification/handoff/offer controls |
| Response Writer Agent | final bounded strategy + exact cited evidence + response preferences | customer-facing draft + structured coverage/evidence references; no persistence/send |
| Response Guard (deterministic stage) | writer output + source evidence + config/provenance | pass/review/block, reconcile claims/coverage and preserve unsupported parts as unresolved |

The six agents remain the current logical core. The Guard is a deterministic boundary, not a seventh generative agent.

**Compatibility adapter:** current `answer-context/0.1.0`, `response-planning-context/0.2.0`, `response-writer-context/0.2.0` and `answer-system/0.1.0` can be wrapped temporarily by an explicit adapter. No implicit mixed-version field fallback should survive the final contract migration.

## 3.9 Guarded Response Result — channel-neutral outcome

Candidate logical fields:
- `schema_version`;
- `response_result_ref` and `response_batch_ref`;
- `answer_text`;
- `answer_status`: preserve existing meanings for complete / partial / clarification-required / unable-to-verify / casual, subject to final enum approval;
- `covered_requests[]` and `unresolved_requests[]`;
- `evidence_refs[]` tied to exact records/fields;
- `diagnostics[]` and structured limitations;
- `guard_status`: passed / review_required / blocked;
- `crm_delta_candidates[]`: separate proposal references only, not a committed state;
- `outbound_eligibility_decision`: internal policy result, never inferred from answer text.

Rules:
- Guard validates answer content against source evidence and status/coverage invariants.
- A blocked/review-required answer cannot create a normal outbound intent.
- A Guard-approved result does not itself mean sent, accepted, delivered or read.
- The guarded text is immutable once committed as the response result; revisions create a new explicitly linked result rather than silently changing history.

## 3.10 Customer State Delta — model proposal, deterministic validation

**Purpose:** Translate relevant customer statements/verified interactions into bounded state updates without letting the LLM own state mutation.

Candidate fields:
- `schema_version`;
- inbound message/event reference(s);
- expected customer `state_version`;
- extractor/parser version;
- proposed `delta` limited to allowlisted customer-state paths;
- per-field provenance (customer-reported / verified source / system-derived), evidence reference, certainty and timestamp;
- warnings/diagnostics;
- merge recommendation/status.

**Validation and merge rules:**
- The LLM proposes facts/deltas only. A strict deterministic validator checks field path, type, bounds, source class, provenance and cross-field rules.
- A customer statement cannot be reclassified as an authoritative transaction, payment, order or delivery record.
- A `source_verified` state requires a trusted allowlisted authoritative source and matching evidence.
- Empty/null optional extraction fields are no-change, not clear/delete.
- Corrections supersede an earlier fact only under explicit deterministic semantics; preserve provenance/history.
- Unknown fields/types and attempts to mutate identity, Business config, permissions, consent/opt-out, provider state, source registry or deployment are rejected.
- No direct Google Sheets write; legacy Customer_State and CRM_Final remain read-only until an approved migration/cutover.

**Status:** strict-envelope/deterministic-merge candidate evidence is substantial and recorded in Spec 118/119. Physical state/event commit and canonical identity integration remain blocked.

## 3.11 Atomic State + Event + Response + Outbox Commit

**Purpose:** One durable transaction boundary after Guard and strict extraction validation.

Candidate logical request includes:
- accepted inbound event references and their trusted payload hashes;
- validated deltas, one per accepted inbound message (including explicit no-change);
- expected customer state version(s);
- immutable Guarded Response Result;
- outbound intent data only if the guard and independent outbound policy both approve;
- one scoped idempotency key/content fingerprint.

**One API call = one database transaction.** One n8n Postgres node calls one approved database function/API operation. Never spread BEGIN/COMMIT over n8n nodes and never direct-DML current state from workflow nodes.

Required atomic behavior:
1. Same scoped idempotency key + same hash returns the original result; committed replay is `duplicate_noop`.
2. Same key + changed trusted hash returns `review_required`; preserve original event and state, no version increment.
3. New event stores delta/provenance/warnings before state projection decision.
4. A matching expected `state_version` applies the deterministic merge, increments the customer state version once, and stores the terminal event status.
5. A version conflict preserves the original delta/event, does not overwrite current state and supports replaying that same stored delta against a fresh state version.
6. Retry after successful commit is `duplicate_noop`, not another event or version increment.
7. The guarded response result and its one logical outbound intent (when eligible) are committed consistently with the state/event outcome.
8. The conversation batch completes only when each accepted inbound has a terminal state-event outcome and the response/outbound state satisfies the coordinator contract.

Candidate result categories:
- `committed`;
- `duplicate_noop`;
- `review_required`;
- `version_conflict_replay_pending`;
- `blocked`;
- `retryable_failure`.

Exact function name/signature, per-message event grouping, transaction lock order, retry disposition and least-privilege role remain OPEN until the approved physical API contract is complete. Existing migrations 001–004 remain frozen; additive migration ordering/manifest changes need the separate owner approvals and engineering release checklist.

## 3.12 Outbound Intent + Provider Outcome

**Purpose:** Deliver the immutable guarded response through a separately authorized, retry-safe provider adapter.

Candidate intent fields:
- `outbound_intent_ref`;
- `business_id` and verified channel-account reference (server-owned);
- response-result and response-batch references;
- stable logical idempotency key;
- channel-specific payload stored in the approved bounded form;
- status/claim/lease generation and timestamps.

Lifecycle:
1. Create one intent only after the batch's guarded result and state/event transaction are accepted.
2. Dispatcher may claim only a pending intent whose response batch is complete.
3. The provider adapter uses a statically bound credential/secret and verified account; no credential is dynamically selected from business JSON or model output.
4. Record provider outcome as accepted / rejected / unknown with raw provider evidence reference and timestamps where available.
5. A timeout/ambiguous outcome is `unknown`, not a safe resend signal. Reconcile the same intent before another provider attempt.
6. Provider accepted, delivered and read are separate facts. Delivery/read receipts are recorded independently.
7. Recent accepted conversation turns and `Last_Response_At` are derived only from accepted Outbox evidence.

**Status:** logical Outbox boundary established in Phase 1 architecture. The current live direct Bale sender path is not a substitute and must not be activated as the final architecture.

---

## 4. Current main workflow node mapping

The current live graph was read-only inspected at version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished, 79 nodes. This mapping distinguishes reuse from boundary replacement.

| Live node / group | Target contract role | Recommended disposition |
|---|---|---|
| `Bale Inbound Webhook` + `Normalize Bale Ingress` + `Hash Bale Payload` + `Finalize Bale Ingress` | channel adapter → Canonical Inbound Message | Preserve native Bale parser logic as an adapter candidate; route only after verified account/identity and durable inbox acceptance. Final receive mode remains the separately selected database-fenced poller until provider auth/retry semantics are owner-verified. |
| `Identify Business` | Trusted Business Execution Context | Replace the embedded A001 constant with a deployment reference resolved/verified by Control Plane; do not simply copy A001 into an HTTP body. |
| `Load Business Profile` + `Build Business Profile` | Profile/Behavior Config snapshot adapter | Keep legacy mapping isolated as a temporary adapter; pin one validated config revision. Remove unverified money-unit fallback only in a reviewed synthetic candidate after the profile contract is ready. |
| `Load Customer State` + `Build Customer Context` + `Merge Customer State` | Customer Context Snapshot | Replace User_ID-only first-match Sheet lookup with trusted identity/context read API; keep old tabs read-only. |
| Product/Service/CRM query builders and Lookup child workflows | Authorized Resource Resolver + Source Evidence | Keep semantic/query building generic. Move tenant/source authorization to resolver; validate returned evidence against binding and allowlisted fields. |
| `Knowledge Builder` + `Build Answer Context` | source/evidence normalization + Answer Core Request adapter | Keep compact context logic but emit one canonical versioned request through an explicit compatibility adapter. |
| Six existing answer-role agents | Answer Core Request / Guarded Response | Preserve the roles and prompts unless a specific contract regression proves a required change. |
| `Build Response Planning Context` + `Build Response Writer Context` | role-specific safe projections | Make each projection an allowlisted view of the canonical request/evidence; no direct raw config/resource registry object. |
| `Response Guard` | deterministic Guarded Response Result | Retain as a deterministic validation stage, but rework money validation around exact verified price evidence and locked display values; do not globally append an unverified scalar unit. |
| No current equivalent | Customer State Delta + strict validator | Add after Guard in an isolated candidate only after identity/persistence contracts are approved. The extractor output must not write directly to Sheets. |
| No current equivalent | Atomic State/Event/Response/Outbox Commit | Add one approved transactional API call in a staged candidate; no direct DML or transaction spread across nodes. |
| `Prepare Bale Outbound` + `Bale Outbound Eligible` + `Bale Send Message` + result/skipped nodes | Outbox dispatcher + channel sender | Do not treat this branch as final delivery. Replace its direct Guard connection with the durable intent/claim/outcome path after the Outbox APIs and channel authorization are approved. |

Do not modify the live main graph while the Control Plane, source resolver, config revision and transactional API contracts remain unapproved/unimplemented.

---

## 5. Canonical end-to-end topology

```text
CHANNEL ADAPTER
  native provider event
  → normalized envelope
  → verified account + trusted Business_ID/identity resolution
  → durable provider journal + accepted inbox

TRUSTED ORCHESTRATOR
  accepted inbound / claimed conversation batch
  → pinned Business Profile + Behavior Config snapshot
  → authorized Resource Resolver
  → customer state + recent accepted turns
  → one canonical Answer Core request

SHARED ANSWER CORE
  six existing roles + deterministic Response Guard
  → immutable Guarded Response Result
  → strict post-Guard extractor + delta validator

ATOMIC PERSISTENCE BOUNDARY
  one transaction:
    customer_state_events
    + customer_state projection
    + response_results
    + one eligible outbound intent

SEPARATE OUTBOX DISPATCHER
  claim completed intent
  → channel sender adapter + statically bound credential
  → provider outcome accepted / rejected / unknown
  → optional delivery/read receipts
```

The Answer Core does not select a tenant, resource, credential, provider or permission and does not send messages. The dispatcher does not analyze business intent or mutate customer facts. The state merge layer does not change business configuration or consent.

---

## 6. Canonical failure distinctions

The exact enum is OPEN, but the architecture must preserve these distinctions and never collapse them into an empty result or a success:

| Failure/state | Meaning | Required behavior |
|---|---|---|
| `not_requested` | no retrieval was requested for this domain | no retrieval failure |
| `not_configured` | no approved behavior/source setup exists | explain only if relevant; no fallback source |
| `authorization_denied` | configured source exists but read/field access is not permitted | do not retry by selecting another resource |
| `identity_unverified` | tenant/customer/account binding is unresolved | no customer-state lookup or LLM |
| `source_unavailable` | authorized source could not be reached | preserve retrieval error; do not claim no record exists |
| `missing_result` | successful authorized search returned no matching record | no unsupported existence/stock claims |
| `partial` | only part of requested evidence was retrieved/retained | answer verified parts; report unresolved parts |
| `stale_or_conflicting_evidence` | source facts do not agree or evidence is not current | do not choose a convenient source; review/fail closed |
| `review_required` | ambiguity, identity conflict, changed replay or integrity issue | hold normal send path |
| `provider_outcome_unknown` | sender did not provide a trustworthy terminal outcome | reconcile same intent before retry |

These are candidate normalized meanings; physical error codes and enums require the relevant API/schema approval.

---

## 7. Finite design and integration gates

### Gate A — shared contract review
- Approve the three-plane ownership boundary and the versioned contract set.
- Confirm the six-role Answer Core remains unchanged as a logical unit.
- Confirm that Phase-specific/channel-specific variation belongs only in adapters.
- Keep all unresolved nested Phase 4 JSON schemas OPEN.

### Gate B — trusted identity and deployment
- Select the canonical Business_ID issuer/registry and approve lifecycle semantics.
- Define the verified channel-account → Business_ID → deployment binding.
- Approve canonical Customer_ID source, uniqueness and cross-channel identity rules.
- Preserve current A001 only as a legacy identifier when imported/verified; it is not a generic template constant.

### Gate C — configuration and resource resolution
- Approve config revision/current pointer/status/effective time and audit/history semantics.
- Reconcile exact legacy Business_Config_Master → Pilot_Business_Config field lineage/cutover; do not infer mappings from names.
- Approve Source Binding/Resource Registry and exact resolver capabilities.
- Keep Data_Sources aliases separate from real source locators/permissions; keep `indexer_configs` separate.

### Gate D — price-unit verification
- Operator selects the authoritative inventory/price-master resource.
- Inspect the selected source schema/headers only first; do not read live rows to guess a unit.
- Confirm the source owns both price and denomination or approve a separately reconciled price master.
- Approve the profile serialization, verification-evidence link, effective-date/freshness rule and deterministic formatter.
- Keep price-dependent output blocked until the exact source and denomination are proven.

### Gate E — customer state and Outbox transaction
- Approve the canonical state identity scope and read-context API.
- Approve atomic event/state/version/replay and response/outbound-intent commit semantics.
- Approve least-privilege roles/functions and additive migration/rollback/retention alignment.
- Preserve no direct provider send from Answer Core.

### Gate F — isolated integration and finite acceptance
- Build boundary adapters only in isolated synthetic/no-I/O candidate workflows after Gates A–E.
- Reuse accepted tests; run only scenarios invalidated by changed contracts.
- Cover tenant spoof, cross-business same platform user, unknown/ambiguous identity, source-binding denial, gateway tenant mismatch, config version/status failure, unit provenance/denomination conflict, missing source evidence, duplicate inbound with same/different hash, concurrent state version conflict/replay, unsent response exclusion from recent turns, outbox unknown outcome and no duplicate logical send.
- Record actual execution evidence and cleanup/read-back. Do not add arbitrary test IDs or expand T-500.
- Keep live `bale_crm 2` inactive/unpublished and avoid real send/receive until a separate release authorization.

---

## 8. Explicitly open decisions / not assumed

1. Canonical Business Registry physical schema, ID issuer, owner decisions on Business_ID format and lifecycle state/transitions.
2. Business Registry + M005 retention policy bootstrap, policy durations/holds/dispositions and exact least-privilege role/function matrix.
3. Config revision lifecycle, approval/current-pointer/CAS semantics, timestamps/timezone basis and legacy-to-Pilot field cutover.
4. Nested JSON Schemas and version registry for Phase 4 fields; `indexer_configs` target ownership.
5. Exact source registry schema, resource resolver API, credential-binding model and server-side authorization proof for current Product/Service Gateways.
6. Canonical Customer_ID source, uniqueness/merge scope, and exact API read/commit signatures.
7. Money-unit profile serialization, physical inventory/price-master source, verification evidence and effective-date/freshness rules.
8. Final canonical error enums and exact adapter compatibility/version policy.
9. Bale final receive-mode release gate and final Outbox/provider endpoint/secret/unknown-outcome reconciliation.

No field, status, API signature, schema or enum in this section should be implemented by guesswork.

---

## 9. Non-goals and safety boundary

This design does not:
- edit or publish `bale_crm 2` or any other live workflow;
- execute the live main workflow, real Bale receive/send, Product/Service Gateway or caller workflows;
- read customer rows, inventory/price rows or business-owned private content;
- write Google Sheets, Data_Dictionary, Schema_Crosswalk, PostgreSQL, Qdrant, provider or Docker state;
- approve field permissions, external-AI permissions, provider consent, channel sending or release;
- implement the Control Plane, Source Registry, money-unit profile, transactional APIs or Outbox;
- replace the six-role Answer Core or add industry-specific branches;
- unfreeze T-500 or rerun accepted test suites.

All current deny-by-default source permissions remain in force. The main workflow was last verified inactive/unpublished in the prior live read; no n8n change or execution is made by this design artifact.

## 10. Review notes

The main architecture is based on decisions already present in the canonical project records: dedicated per-business workflow bundles, shared Answer Core, channel adapters, PostgreSQL state/event/outbox persistence, trusted tenant identity, no hard-coded industry taxonomy and inventory-sourced money-unit verification.

Implementation-affecting unknowns are explicitly marked OPEN. The next step after owner review is a focused implementation plan that covers only the approved contract slices, followed by isolated adapters and tests. It is not permission to implement all Phase 4 drafts at once.
