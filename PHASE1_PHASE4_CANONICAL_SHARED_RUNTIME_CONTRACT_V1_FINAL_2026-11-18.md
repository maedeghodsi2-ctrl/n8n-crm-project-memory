# Phase 1 + Phase 4 — Canonical Shared Runtime Contract v1 (Final Architecture Baseline)

**Date:** 2026-11-18  
**Status:** ARCHITECTURE BASELINE V1 — USER-APPROVED 2026-11-18; PHYSICAL SCHEMAS / APIs / PERMISSIONS / RUNTIME IMPLEMENTATION REMAIN GATED  
**Purpose:** Define one reusable set of runtime contracts that Phase 1, Phase 4 and future phases consume through bounded adapters.  
**Primary implementation reference:** `PHASE1_PHASE4_MAIN_WORKFLOW_SHARED_CONTRACT_STATIC_RECONCILIATION_2026-11-17.md`  
**Architecture references:** Phase 1 runtime integration reconciliation (2026-11-10), Business Deployment Configuration contract (2026-11-11), PostgreSQL persistence boundary alignment (2026-11-08), Spec 118/119, Phase 4 decisions DEC-22…DEC-25, Control-Plane API/authorization draft (2026-11-17).

This document is the user-approved, cross-phase architecture baseline for all project agents and implementation streams. The shared architecture, ownership planes, reusable per-business workflow model, six-role Answer Core boundary, channel-neutral message/evidence/state/response contracts, and separation of authority are finalized at the logical level. Physical Pilot JSON schemas, Business Registry / Source Binding Registry migrations, PostgreSQL API signatures, exact metadata vocabulary, roles/grants, money-unit serialization/source verification, and operational release remain separately gated. Approval of this baseline is not approval to mutate live systems or to treat candidate field shapes as deployed schemas.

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


## 1.4 Shared capability model — industry-neutral, configuration-driven

The product is a reusable business automation platform, not an automotive-only CRM and not a fixed industry catalogue.

- A business describes what it does in its own words. DEC-22/DEC-23 keep the public Business_Category as neutral open text grounded in actual Q02/Q05 facts and operator approval; there is no industry enum, forced single category, stereotype-derived workflow branch or category-based permission.
- Product, Service, CRM, Technical Specs and future domain keys are **platform capability domains**, not industry labels. A business may enable any supported combination. Enabled/configured is distinct from available, connected, authorized and released.
- A new domain is added through a versioned domain contract, field mapping, relation validation, source binding, evidence adapter and acceptance fixtures. It must not require rewriting the shared Answer Core or creating a separate industry-specific rule engine.
- The orchestrator selects only the domains needed by the current request. Required and optional requests remain separate; relation filters do not invent additional independently requested records. The six-role Answer Core receives only the evidence and context relevant to that request.
- Unknown capabilities, unsupported domains or missing sources remain explicit unsupported / not-configured states. The system must not silently route a request into a different domain.

## 1.5 Per-business isolation and project scaling model

The approved deployment target is **one dedicated workflow bundle per Business_ID, materialized from shared versioned templates**, not one custom workflow architecture per customer and not one arbitrary multi-tenant workflow dynamically selecting a tenant from message input.

- Business-specific workflow bundles may share one n8n installation and its infrastructure execution workers, while maintaining separate workflow deployment bindings, source ownership, channel-account mappings and enforced tenant/resource authorization.
- The protected deployment binding and Control Plane resolve Business_ID. Workflow names/IDs and an inbound JSON field are not authorization.
- General throughput is scaled first through measured n8n worker capacity and bounded execution concurrency. Add role-specific replicas only for measured bottlenecks, provider quota, latency or isolation needs; do not duplicate the entire business bundle as the default scaling tactic.
- Each business gets its own approved source bindings and tenant-scoped catalog/Qdrant projection. Business_ID filtering is mandatory and derived from trusted server/database context, never from an LLM, customer message, source row or caller-supplied filter.
- Groq/model credentials remain statically attached to reviewed role/worker adapters or governed credential pools. Credentials must not be dynamically selected from Business Config, message data or model output.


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

**Bale-specific receive note:** the current immediate-ack webhook is not the final approved receive path. The Phase 1 runtime design selected one database-fenced getUpdates poller until provider authentication and webhook retry semantics are verified. Do not run polling and webhook simultaneously for one bot account. The native Bale webhook parser may remain an adapter candidate, but the provider receive mechanism is independently gated.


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

**Tenant and Qdrant boundary:** every catalog projection/search is scoped to the server-derived Business_ID, with a mandatory tenant predicate (including the approved root payload tenant key where Qdrant is used). A filter generated by an LLM or supplied by a caller is not the authority. The current Product/Service Gateway n8n requests do not carry an explicit Business_ID/resource-binding reference; Gateway-side authorization has not been verified. Do not fix this by blindly copying a body field into the Gateway request: the server-side resolver must derive/validate the tenant and exact binding from trusted accepted-inbound/deployment context.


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

**Purpose:** Keep the authoritative source denomination, amount scale and displayed price consistent, including historical denomination changes.

### Ownership is deliberately split

| Responsibility | Canonical owner | Rule |
|---|---|---|
| Value authority | Operator-verified internal inventory/stock price field; otherwise a formally designated price master reconciled to inventory | This is the authority for currency identity, stored denomination and amount scale. A business respondent, location, language, example or generic ISO code cannot override it. |
| Storage/custody projection | Pilot_Business_Config.Price_Currency_Unit | Keep the field in the Pilot Business Config plane; do not add a duplicate currency field to Business_Profile. The Config Engine/system writes a versioned projection after verification. |
| Source/resource permission | Resource / Source Binding Authorization Registry | Selecting a source in intake or naming it in JSON does not grant permission. Exact source binding and field access are separately approved. |
| Profile verification evidence | Controlled operator verification linked to the exact Source Binding and Config revision | The evidence object is a logical contract only; V1 reuses the governed source-binding and config-revision provenance mechanisms. Do not create a currency-only table/registry. |
| Customer display | Deterministic formatter + final Guard | The LLM receives a locked display value and evidence reference. It does not infer, convert, round, calculate or append a unit. |

### Source precedence

1. If the verified inventory contains the applicable item/variant/location, sale price, currency identity, denomination and amount-scale metadata, use those exact fields.
2. If inventory stores stock/quantity only, use a formally designated authoritative price master only after matching SKU/item, variant, applicable location/scope and effective period to the inventory record.
3. If there is no reliable match, missing permission, ambiguous source, stale record or disagreement between sources, block the affected price-dependent answer/action. Do not substitute a respondent claim, old hard-coded value, market convention, country/address, locale, symbol, cached assumption or model inference.
4. Conflicting active sources need an explicit approved source-priority and reconciliation rule. Without it, affected price use is blocked.

### Profile v1 and its verification evidence

V1 supports **one active money-unit profile per Business_ID + Config_Version**. It does not support a separate unit profile per product, branch or arbitrary price row. If one business has mixed currencies, denominations or incompatible amount scales within that scope, normalize/reconcile the source first or block price-dependent behavior until a separately approved later contract supports scoped profiles. Do not select a default and do not silently build a per-branch/per-product matrix.

Candidate logical profile (illustrative only; exact schema and serialization remain OPEN):

~~~json
{
  "schema": "money-unit/v1",
  "profile_version": 1,
  "currency_code": "IRR",
  "unit_definition_id": "IRAN_OLD_TOMAN_TO_OLD_RIAL_V1",
  "source_denomination": "TOMAN_PRE_REDENOMINATION",
  "base_unit": "IRR_PRE_REDENOMINATION",
  "factor_to_base": "10",
  "amount_precision": 0
}
~~~

Rules:
- currency_code identifies the currency; it does not identify the stored denomination.
- unit_definition_id, source_denomination and base_unit must be explicit versioned identifiers. Bare RIAL, TOMAN or IRR is not a valid denomination/base-unit identifier.
- factor_to_base is represented as an exact decimal string; monetary conversion uses decimal-safe/integer arithmetic, never binary floating point.
- amount_precision must match the exact source schema and source amount semantics.
- Preserve source amount and source denomination. Do not silently convert display denomination. Conversion is allowed only under an explicitly approved exact factor, direction, precision, effective period and rounding rule.
- Price amount/currency is distinct from stock quantity/unit-of-measure (UOM). A price record does not prove stock availability. Explicit zero is not missing; negative ordinary sale prices are blocked unless represented by a separately approved adjustment/credit record.
- Never reinterpret historical prices in place when a currency definition changes. A new unit definition/profile version requires an authoritative effective-date notice and source-system support. A bare "Rial" label during old/new denomination ambiguity blocks price use.

The separate logical operator verification evidence must bind at minimum:
- verification_id;
- exact Business_ID and Config_Version;
- approved source_binding_id;
- source_system_key, exact source_field_key and source_schema_version;
- matching profile_version, unit_definition_id, currency_code, source_denomination and amount_precision;
- effective_from / effective_to;
- verification_status=VERIFIED, current freshness;
- trusted verified_by, verified_at and evidence_ref.

The evidence object contains metadata/proof references only—not raw customer rows, inventory/pricing values, OAuth material, tokens or private URLs. These facts are not accepted from respondent text, source-row free text or LLM output.

### Price Fact and locked display

A usable price fact is bound to the exact server-derived Business_ID, item/SKU, variant, applicable location/scope, source record, unchanged source amount, effective period and unit-profile version. The deterministic adapter validates that binding and amount syntax/precision, applies only the approved formatting rule, and returns a locked display value plus evidence reference. The final Guard verifies the exact quoted amount and unit against that same record and profile version.

Fail closed for absent, scalar-only, malformed, unverified, stale, expired, mismatched, ambiguous, conflicting, unauthorized or out-of-scope evidence. The old A001 → تومان fallback and any legacy scalar unit by itself are invalid as proof. Do not pass the JSON profile/object into the current scalar-string Guard; that consumer requires a profile-aware adapter and formatter first.

### Metadata and migration boundary

- The last verified metadata snapshot showed Pilot_Business_Config.Price_Currency_Unit Required=TRUE / Nullable=FALSE, Source_Of_Truth=Business Profile, Update_Method=MANUAL, and sample IRR. DEC-24 supersedes those source/update semantics but not the required/non-nullable fact.
- The field remains a system/operator-derived projection from verified internal inventory/price authority. The exact allowed Data_Dictionary Source_Of_Truth / Update_Method tokens and row ID must be reread successfully before any metadata diff is applied. Recent read-only revalidation failed with Google Sheets DNS EAI_AGAIN; do not guess the tokens or apply the diff.
- The inspected legacy Business_Config_Master Crosswalk has no source field for Price_Currency_Unit. Do not invent a legacy mapping, use the respondent as fallback or add a duplicate Business_Profile field.
- The candidate money-unit/v1 profile must not be written into the live STRING field until schema approval and downstream adapter compatibility are complete.

### Other-agent reference-check closeout (2026-11-18)

The project records the following isolated synthetic reference checks:
- MU-01…MU-28: 28/28 expected decisions passed;
- CG-01…CG-12: 12/12 expected decisions passed;
- CE-01…CE-08: 8/8 expected decisions passed.

Combined: **48/48 isolated reference decisions accepted**. These tests did not read live inventory, validate a real Source Binding, call Google Sheets, execute n8n nodes, write PostgreSQL or exercise a provider. They are not end-to-end integration or release evidence.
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

**Burst and ordering rule:** if a customer sends a greeting and then a product question close together, preserve both provider events and their order. A bounded debounce/claim freezes a contiguous conversation sequence range. The Answer Core receives ordered customer_messages[] for that claimed batch and returns one response result for the batch. Messages arriving after the batch is claimed remain in a later batch; they are not appended to an immutable claimed batch. Different conversations can run concurrently, while customer-state state_version CAS prevents lost updates across conversations belonging to the same canonical customer.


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


---

## 11. Cross-phase rules that every project agent must share

This section is the common operating contract for all agents, workflows and future project phases. A phase-specific document may narrow a capability for that phase; it may not redefine tenant identity, authorization, provenance, event/state semantics, money-unit authority or the shared Answer Core boundary.

### 11.1 Authority and precedence

1. Latest explicit user/owner decision governs the project.
2. This final shared contract governs the common architecture and cross-phase invariants.
3. The Phase 4 decision register governs the approved DEC decisions, including DEC-22/23/24 and later accepted decisions.
4. A phase-specific accepted contract governs only its own interface/feature and must remain compatible with this shared baseline.
5. CURRENT_STATE.md and NEXT_ACTION.md record live project state and sequencing; they are not permission to bypass the above gates.
6. A document marked DRAFT, OPEN, CANDIDATE, BLOCKED or NOT RUN cannot be treated as approval or execution evidence.
7. If two sources conflict, do not silently blend them. Record the conflict, identify the exact authority gap and request an owner decision where it changes behavior.

### 11.2 Required agent behavior

Every agent working on this project must:
- Read the current canonical checkpoint and the relevant section of this contract before design or implementation.
- Use the canonical Business_ID / identity and resource-resolver boundaries; never invent a shortcut using a webhook body, Sheet row, LLM output or user text.
- Reuse existing logical contracts and the six-role Answer Core; do not create a phase-specific copy of shared rules.
- Mark every proposed field/API/schema as DECIDED, CANDIDATE or OPEN. Do not turn examples into live values.
- Keep secrets, credentials, resource locators, source principals and permissions out of prompts, business JSON and logs.
- Keep source reads and writes deny-by-default; a mapped field, enabled domain, profile value or operator questionnaire answer is not a permission grant.
- Separate documentation-only work from n8n node/workflow, Sheet, DB, Qdrant, credential, provider and runtime changes in every checkpoint.
- Use narrow live reads and targeted tests. Reuse accepted evidence; rerun only tests invalidated by a real contract/code change. Respect the finite acceptance register and stop boundary.
- Re-read live n8n state before any mutation and after any tool timeout. Do not assume an old workflow version is still current.
- Keep production send/receive inactive until all required owner, source, security, persistence, test and release gates pass.

### 11.3 Universal feature composition

A business feature is enabled only when all applicable conditions are separately true:
1. The behavior/config revision enables the capability.
2. The business profile contains the necessary verified business facts.
3. An approved Resource Binding exists for the relevant domain/source and operation.
4. Field-level access and external-processing rules permit the intended processing.
5. Required source/evidence is available and passes provenance/freshness validation.
6. The customer's identity/context is trusted where customer-specific state is required.
7. Independent contact/provider/transaction/release authorization permits the action.

No single setting or LLM result can satisfy these conditions on behalf of another authority plane. A missing prerequisite blocks only the dependent capability where safe; unrelated supported capabilities may continue.

### 11.4 Intake and owner confirmation

The current respondent-facing onboarding baseline is the simple Persian V3 questionnaire with ten questions. V3-35…V3-38 have been accepted as 4/4 synthetic bias-control reference cases; the V3 plan records 38/38 accepted reference cases overall. This is not a live-form or operational test.

- The respondent provides facts and preferences only; the operator verifies, maps, configures, binds resources, validates, tests and releases.
- Respondent confirmation confirms facts/preferences only. It cannot grant permissions, consent, source access, credentials, provider eligibility, workflow activation or release.
- The respondent does not choose Business_ID, roles, source locators, credentials, industry taxonomy, currency/denomination, provider/template/line or internal technical policy.
- V3 Q10 is only price-list readiness. Any old V1 currency question (Q11) is historical/superseded and must not be reused.
- Business_Category stays operator-approved open text from actual answers; no fixed taxonomy or default.

### 11.5 Existing project decisions that are not to be reopened casually

- Dedicated workflow bundle per Business_ID; shared templates and shared six-role Answer Core.
- Three separate lifecycle authorities: Business lifecycle, config revision lifecycle and workflow deployment lifecycle.
- Business/customer identity, channel account, source bindings and deployment are server/control-plane concerns.
- Data_Sources are logical aliases only; no resource IDs or permissions. Indexer configuration stays separate from domain behavior until explicitly mapped.
- Original Customer_State and CRM_Final sheets remain read-only legacy data; PostgreSQL is the target operational inbox/customer-state/event/Outbox authority after approved migration/API provisioning.
- Last_Response_At / recent assistant turns derive from provider-accepted Outbox evidence, not generated drafts.
- Product/service availability, stock, duration and price require exact record/field evidence; no cross-record borrowing.
- Price authority and denomination follow DEC-24/25 above.
- The six answer roles remain intact; channel/domain-specific differences belong in adapters, not duplicated reasoning engines.
- Bale receive-mode and Outbox release requirements remain independent of the general message contract.

---

## 12. Review of recent agent work and final status (2026-11-18)

The repository comparison from the previous shared-work checkpoint through the latest agent checkpoint showed 29 commits touching documentation artifacts only. The reviewed set covered CURRENT_STATE.md, NEXT_ACTION.md, the money-unit/price validation contract, V3 intake plan/governance, Crosswalk/field lineage/metadata correction, config ownership reconciliation, decision register and this canonical contract. The recent changes did not demonstrate any n8n workflow, live Sheet, DB, credential, permission, Qdrant, provider or Docker mutation.

### Work accepted into this baseline
- V3 open-vocabulary/bias control is closed at 38/38 synthetic reference cases; no fixed industry taxonomy is introduced.
- DEC-24 is clarified: verified internal inventory/price authority determines the unit; the Config field is only a controlled projection/custody location. There is no fabricated legacy Business_Config_Master mapping.
- DEC-25 / money-unit guard compatibility is explicit: profile, verification evidence, exact price fact and display string are four separate objects. The old scalar Guard cannot consume a JSON profile.
- Operator verification evidence binds Business_ID + Config_Version + source binding + exact source system/field/schema + unit-definition/profile version + effective period + verifier/time/evidence reference. It is reused through approved source-binding/config-revision provenance; no new currency-only registry is assumed.
- The latest isolated money-unit reference matrix is 48/48 accepted (MU 28 + CG 12 + CE 8). These are reference decisions, not live n8n/source/DB integration or release evidence.
- The metadata/Crosswalk corrections remain proposals only. Exact live Data_Dictionary vocabulary/row identity remains blocked by the most recent Google Sheets DNS failures. Keep all 148 Read/Write flags FALSE.

### Final architectural status
- **Finalized at logical architecture level:** per-business template bundle, common cross-phase contracts, separated authority planes, channel adapters, shared six-role Answer Core, evidence/provenance gates, canonical customer-state/event semantics and independent Outbox dispatch.
- **Still OPEN / implementation-gated:** physical Business Registry/API, Source Binding Registry/resolver APIs, legacy-to-Pilot field cutover, nested JSON Schemas, config revision lifecycle/history/CAS, exact canonical Customer_ID uniqueness, exact PostgreSQL functions/roles/grants/retention, money-unit JSON serialization and live source verification, exact Data_Dictionary allowed tokens/row IDs, and Bale/provider release details.
- **No implementation has been authorized by this baseline:** do not edit the main live workflow, apply metadata changes, read live customer/price rows, mutate the database, change permissions/credentials, or activate provider/send/receive paths from this document alone.

