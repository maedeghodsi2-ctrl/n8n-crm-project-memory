# Phase 1 Main Workflow ↔ Phase 4 Shared Contract — Static Reconciliation

**Date:** 2026-11-17  
**Status:** READ-ONLY STATIC RECONCILIATION — design findings, not implementation approval  
**Canonical workflow:** `bale_crm 2` (`5JoiNHqrA5YFLnYS`)  
**Live workflow version read:** `29891f5a-6702-43e5-a485-e6567da7a465`  
**Live updated_at:** `2026-11-08T22:21:06.086Z`  
**Live status at read:** `active=false`, `activeVersionId=null`, 79 nodes  
**Scope:** main workflow, Product Lookup and Service Lookup subworkflows, relevant config/context/state paths, and existing Phase 4 decisions/contracts.

This document records what the live workflow currently does and how that differs from the shared Phase 4 boundaries. It does not approve the draft JSON schemas, choose source resources, authorize data access, or permit a workflow/database/Sheet/credential/provider change.

## 1. Executive conclusion

Phase 1 and Phase 4 must not become separate rule systems. The target is one set of platform-owned contracts with phase-specific adapters:

- Phase 4 owns the shared identity, configuration, source authorization, deployment and lifecycle boundaries.
- Phase 1 implements the response runtime and customer-state behavior through those contracts.
- Channel adapters normalize channel events into a canonical message envelope; the Answer Core stays channel-neutral.
- Business-specific behavior is data/configuration, not industry-specific workflow branches.
- Resource locators, credentials and source permissions never come from business JSON or model output.
- Customer state and outbound acceptance must be persisted through the approved transactional boundary.

The current six-role Answer Core can remain the response engine. It does not need a redesign into one monolithic agent. The required changes are at its input/output boundaries, source evidence and persistence edges.

## 2. Verified live findings

### 2.1 Business identity and configuration

The main workflow currently uses:

- `Identify Business`: a deployment-scoped constant `A001` is set inside the workflow. It is not taken from the inbound customer message, which is a useful anti-spoofing property.
- `Load Business Profile`: reads the legacy `Business_Config_Master` tab from `Bale_CRM_Test`.
- `Build Business Profile`: filters the loaded rows to the trusted workflow constant and requires exactly one row whose legacy `config_status` equals `active`.
- The resulting runtime object contains legacy business/profile scalars, response flags, supported domains, `domain_configs`, `field_mappings`, `relation_rules`, `indexer_configs`, and `data_sources`.
- The workflow does not read `Pilot_Business_Config` as its current configuration source and does not resolve an approved configuration revision from a Control Plane API.
- The legacy adapter defaults `config_version` to `1` if absent. The meaning/crosswalk of all legacy fields into the Pilot configuration has not been fully verified.

**Phase 4 interpretation:** the constant prevents direct customer-supplied tenant selection, but it does not replace the canonical Business Registry, Business_ID issuer, lifecycle authority or a deployment-manifest check. The Business_ID constant may remain a deployment binding only after it is provisioned/verified by the approved control plane. The legacy `config_status=active` test is not a substitute for the unresolved Pilot configuration revision lifecycle/status contract.

The current source read also loads the legacy configuration tab before the Code node filters it to the business ID. The target resolver should return one tenant-bound, approved configuration revision, rather than making the workflow load a broad collection and decide which row is current.

### 2.2 DEC-24 price-unit conflict — confirmed code path

The live `Build Business Profile` code contains:

```js
const configuredUnit = String(row.price_currency_unit ?? "").trim();
const pilotUnit = trustedBusinessId === "A001" ? "تومان" : null;
...
price_currency_unit: configuredUnit || pilotUnit,
```

That means the live runtime can emit `تومان` even when the configuration row has no value. The value is not proven to come from the operator-verified inventory/price master.

The value is propagated through:
1. `Knowledge Builder` → `business.price_currency_unit`.
2. `Build Answer Context` → `business.price_currency_unit`.
3. `Build Response Planning Context` → `business.price_currency_unit`.
4. `Build Response Writer Context` → `price_currency_unit` and a policy that treats it as a configured unit.
5. `Response Guard` → applies that one global unit to numeric price values found in product/service evidence.

The Guard verifies that a numeric price appears in a retrieved row before normalizing its written form, but it does not prove that the row's denomination/scale matches the global business unit profile. A configured or fallback unit therefore cannot safely authorize a denomination suffix.

**Required alignment:** remove the unverified fallback and do not treat the legacy config scalar as a verified source profile. Price quotation must be fail-closed when the applicable inventory/price-master unit is missing, stale, ambiguous, not authorized, or inconsistent. DEC-24 requires at least currency identity, source denomination (for example Rial vs Toman), amount scale/precision, unit-profile version, source system/field, effective date and verification evidence. The final serialization and source binding remain open; this document does not invent or approve them.

No inventory or live price rows were read during this review. The exact authoritative source and its actual fields remain an operator-selected inspection item under the current NEXT_ACTION.

### 2.3 Source aliases versus resource authorization

The legacy configuration object includes `data_sources` and `indexer_configs`. Those values are currently loaded alongside business configuration. Under the shared Phase 4 boundary:

- `Data_Sources_JSON` / legacy `data_sources` may contain logical aliases only.
- Exact workbook/tab IDs, API/source locators, source principals, credentials, allowed fields, filters and read/write permissions belong to a separate Source Binding / Resource Authorization Registry and server-side resolver.
- `indexer_configs` must not be merged into `Domain_Configs_JSON` without its separate technical ownership decision.
- A field mapping does not authorize reading a field; relation rules do not authorize source access.

The current Product Lookup and Service Lookup subworkflows send a query, filters, user ID and lookup type to their respective internal search Gateway endpoints. The inspected HTTP Request nodes have no configured n8n credential, authentication mode or request headers, and the JSON payloads do not include Business_ID or a resource-binding reference.

This static inspection does **not** prove that no network-level or server-side control exists behind the Gateway. It does establish that the n8n request itself does not carry an explicit tenant/resource authorization reference that can be traced from the deployment identity. The Gateway's server-side tenant resolution and authorization therefore remain unverified.

**Required alignment:** keep the business-facing alias separate from the trusted source binding. Resolve the tenant and permitted source on the server side; do not let an LLM, request filter, or business JSON choose a workbook, tab, credential, collection or permission. The Gateway contract must receive or securely derive a trusted tenant/resource scope and return provenance sufficient for the Answer Core to validate evidence.

### 2.4 Customer identity and state read

The live `Load Customer State` node reads the legacy `Customer_State` tab and uses only `User_ID` as its lookup column, with `returnFirstMatch=true`. `Build Customer Context` later adds `business_id` to the context, but that does not change the Sheet query key.

Therefore, `Business_ID` is not part of the current state lookup identity. This is insufficient for the shared tenant boundary when platform user IDs can repeat across channels or businesses.

The current path has no post-Guard event/delta validator and no transactional state commit. `Response Guard` emits only a narrow `crm_updates` object (resolved questions, memory candidates and deferred-question candidates); that is not a complete validated customer-state delta with provenance and version checks. The current main workflow has no PostgreSQL node or approved database-function commit boundary.

**Required alignment:** use the approved trusted identity tuple, including Business_ID, channel, channel account, platform user and conversation scope (plus the inbound message/idempotency identity needed by the transaction). The durable model remains an append-only accepted event/delta journal plus a current state projection, committed atomically through one approved API/database-function call. Keep Sheet state as legacy/read-only until a controlled cutover is approved. Do not update `Last_Response_At` from a generated answer; derive it from provider acceptance in the Outbox.

### 2.5 Channel adapter and response/send boundary

The Bale normalization node already emits useful normalized fields such as channel, channel account, provider update/message IDs, conversation ID, platform user ID, text, timestamp and an idempotency key. However:

- The normalized event is not yet a versioned canonical message envelope with a separately verified Business_ID/resource scope.
- The tenant ID is added later from the workflow constant.
- The Answer Core, Guard and Bale-specific outbound preparation/sender remain connected in the same workflow.
- The Guard currently feeds `Prepare Bale Outbound` and the direct Bale send path, rather than a channel-neutral outbound-intent/Outbox boundary.

The workflow is inactive and unpublished; no send was executed in this review.

**Required alignment:** preserve the useful Bale normalization but make it an adapter for a versioned, channel-neutral canonical message envelope. The Answer Core must return a guarded response result, not invoke a provider. A separate durable Outbox intent and channel-specific dispatcher should handle sending and record provider acceptance. Do not count a generated or queued response as a provider-accepted response.

### 2.6 Business taxonomy and domain capability

The current code carries `business.type` and `business.category` from the legacy configuration row. The domain allowlist (`product`, `service`, `crm`, `technical_specs`) is a platform retrieval-domain list, not necessarily an industry taxonomy.

DEC-22/DEC-23 remain the governing rules:
- No fixed industry/business-category taxonomy or stereotype-based branches.
- Preserve the respondent's description; derive any internal open-vocabulary interpretation only from actual facts, with traceability and operator review.
- `Business_Profile.Business_Category` remains required open text; it is not an enum, workflow switch, or permission source.
- A model proposal is allowed only where exact field-level external-processing permission exists.

**Required alignment:** keep platform domain keys distinct from `Business_Category`. Do not add per-industry prompts, branches, pricing defaults, feature activation or source permissions.

## 3. Shared contract model — one platform contract set

The following are logical contract boundaries for reconciliation. Names and exact schemas are candidates for the contract set, not approved JSON Schemas.

| Shared contract | Authority and minimum responsibility | Phase-specific adapter |
|---|---|---|
| Business identity / lifecycle | Canonical Business_ID issued and verified by the Control Plane; lifecycle and account scope are server-derived | Deployment adapter binds a dedicated workflow bundle to its verified Business_ID |
| Business Profile | Verified business facts and owner-confirmed open-text description; no inferred category defaults | Intake/profile adapter maps approved facts into the canonical profile |
| Behavior Configuration | Versioned, validated business behavior/preferences with explicit owner approval and validity state | Legacy Business_Config_Master adapter remains temporary until exact source lineage/cutover is approved |
| Resource / Authorization Registry | Exact source locator, principal, credential binding, allowed operations/fields, filters and authorization state | Source adapters call a resolver; JSON aliases never select real resources |
| Deployment Manifest | Template release, per-business workflow bundle identity/version, environment and bounded capacity | n8n deployment/provisioning adapter |
| Canonical Message Envelope | Versioned channel-neutral inbound event, provider identifiers, account/conversation/user scope, message and idempotency identity | Bale/other channel adapters normalize their native payloads |
| Customer State + Event Delta | Tenant-scoped state key, expected state version, accepted inbound identity, delta, provenance and replay/idempotency semantics | Phase 1 extractor and persistence adapter |
| Source Evidence | Tenant/resource scope, record identity, exact cited field keys/values, provenance, retrieval status and relevant source/unit version | Product, service, CRM and future domain connectors |
| Answer/Guarded Response | Stable answer request, bounded context/evidence, status, covered/unresolved parts and guard result; channel-neutral | Existing six-role Answer Core and final Guard |
| Outbound Intent / Provider Acceptance | Exactly-once intent per accepted response, provider attempt/acceptance evidence and retry/outcome state | Channel-specific Outbox dispatcher and sender |

### 3.1 Separation invariant

The following are separate authorities and must not be folded into one JSON object:

1. Business Profile and Behavior Configuration.
2. Resource and Authorization Registry.
3. Workflow Deployment Manifest.
4. Customer State and event history.
5. Provider consent, channel eligibility and outbound authorization.

A configuration value never grants a resource read, a credential, an external-AI permission, a provider connection, consent or release permission.

### 3.2 Runtime topology

The aligned topology is:

```text
Channel Adapter
  → Trusted Business / Channel-Account Resolution
  → Accepted Inbound Inbox + Idempotency
  → Approved Business Profile + Behavior Config
  → Authorized Resource Resolver
  → Customer State + Recent Accepted Turns
  → Shared Answer Core (six roles + Guard)
  → Strict Post-Guard Extraction / Delta Validation
  → One Atomic State + Event + Response + Outbox Commit
  → Separate Outbox Dispatcher
  → Channel-Specific Provider Adapter
  → Provider Acceptance / Delivery Reconciliation
```

This keeps the answer engine reusable while allowing each business to retain a dedicated workflow bundle generated from common templates. It does not imply one shared multi-tenant n8n workflow.

## 4. Phase 4 decisions and draft status that must be respected

- **DEC-22 / DEC-23:** established open-vocabulary business description and open-text Business_Category rules; no fixed industry taxonomy.
- **DEC-24:** price currency/denomination must come from a verified internal inventory/price master. The exact serialization of `Pilot_Business_Config.Price_Currency_Unit` is still unresolved. Missing/conflicting denomination blocks price use.
- **Business configuration JSON boundary document:** design draft only. Candidate `schema_version`, null/omission semantics, per-field JSON boundaries and nested schemas are not approved for live writes.
- **Phase 1 ↔ Phase 4 config ownership reconciliation:** legacy-to-Pilot field lineage/cutover is incomplete; several configuration fields remain OPEN. A MAPPED crosswalk flag does not grant source permission.
- **Business Registry / Control Plane API:** draft only; canonical Business Registry table/API, Business_ID lifecycle, physical roles and grants remain unimplemented/unapproved.
- **Source Binding / Resource Registry:** independent from Data_Sources aliases and still requires its own approved source identity/authorization contract.
- **Timezone, Pilot status semantics, config revision/history and exact role grants:** remain open where identified in the current decision register.

Do not silently implement any draft nested JSON schema or map legacy status values into unresolved Pilot enums.

## 5. Integration order — fix boundaries before individual agent prompts

1. **Identity and deployment binding:** establish the approved Business_ID issuer/Control Plane authority and prove the dedicated workflow bundle's binding to it. Do not trust body fields or model output.
2. **Configuration adapter:** define the single canonical Business Profile + Behavior Config read contract, exact approved revision/version and validity semantics. Keep the legacy Sheet adapter isolated and read-only until the Phase 4 cutover/lineage decision is approved.
3. **Source resolver and evidence:** define the tenant-safe resource binding returned to each domain lookup, evidence provenance, field allowlist and failure taxonomy. Keep logical Data_Sources aliases out of resource selection.
4. **Money-unit evidence:** define the approved inventory/price master source and unit-profile serialization. Remove the A001 fallback and global unverified suffix path only as part of an approved code change; no live price reads are authorized by this review.
5. **Customer-state contract:** replace User_ID-only retrieval with trusted tenant/channel/conversation scope and implement the approved event+projection transaction boundary.
6. **Answer Core contract:** retain the six roles, but consume only canonical business/config/customer/retrieval/evidence inputs and emit a channel-neutral guarded response. Do not add industry-specific branches.
7. **Extraction and Outbox:** add post-Guard strict extraction/validation, one atomic state/event/outbound-intent commit, and separate channel dispatch with provider acceptance semantics.
8. **Bounded acceptance:** reuse previously accepted evidence; test only changed contracts and failure paths in isolated synthetic harnesses. Do not run the live main flow, sender or Sheets/Qdrant/customer-data path as an architectural test.

## 6. Release blockers / non-negotiable gates

Do not release price quotation until DEC-24 unit provenance and serialization are approved and verified.  
Do not support multiple businesses through the current User_ID-only customer-state key or an unverified source-Gateway tenant scope.  
Do not treat the hardcoded A001 deployment constant as a canonical registry/lifecycle implementation.  
Do not switch the legacy configuration source to Pilot_Business_Config until field lineage, schema/version/status semantics and revision approval are settled.  
Do not route the Guard directly into a production provider send; the approved Outbox/provider acceptance boundary must exist.  
Do not activate, publish, run live send/receive, read customer or live price rows, write Sheets/Qdrant/PostgreSQL, or change credentials/permissions as part of this reconciliation.

## 7. Verification and change record

Read-only inspections performed on 2026-11-17:
- Main workflow `bale_crm 2` full graph and selected node code/config.
- Product Lookup and Service Lookup subworkflow graphs and their Gateway request bodies/auth slots.
- Customer State Sheet lookup configuration and Customer Context normalization code.
- Current canonical `CURRENT_STATE.md`, `NEXT_ACTION.md`, `TEST_INDEX.md`, and relevant Phase 4 decision/config-boundary documents.

No workflow nodes/connections/code/credentials were changed. No workflow was executed. No Sheet rows/customer data/price rows were read or written. No PostgreSQL, Qdrant, provider, Docker or tunnel work was performed. No test ID or test result was added. Main workflow remained inactive and unpublished at the last live read.

**Classification:** documentation/design reconciliation only.  
**Next action:** approve/finalize the shared contract map and resolve the operator-selected DEC-24 price-master source/serialization before implementing any corresponding workflow adapter changes.


## 8. Addendum — DEC-25 money-unit profile compatibility audit

A subsequent canonical note, `PHASE1_PHASE4_PRICE_UNIT_PROFILE_TO_EXISTING_RESPONSE_GUARDS_COMPATIBILITY_AUDIT_DRAFT_2026-11-17.md`, further clarifies that the candidate `money-unit/v1` profile is not directly compatible with the current scalar-string guard.

Keep four concepts separate:
1. Stored versioned money-unit profile.
2. Internal verification evidence binding that profile to the exact Business_ID, source, fields, scope, effective period and freshness.
3. The exact source-backed price fact for an item/variant/location and profile version.
4. A deterministic display value produced by the platform; the LLM must not infer, convert, round or append a unit.

A strict adapter must validate all bindings, amount syntax/precision, freshness and effective dates, then return a constrained verified price result and preformatted display. The final Guard must match amount and unit to that exact price evidence/profile version. Missing, stale, ambiguous, conflicting, unverified or out-of-scope evidence blocks price output.

The profile example and `money-unit/v1` name remain design artifacts; do not pass a JSON object or serialized profile JSON into the existing scalar-based Guard. The DEC-25 audit records 10/10 synthetic reference checks for CG-01…CG-10 and combines them with 28 earlier synthetic money-unit rule checks. This is synthetic contract evidence only: it does not prove live source provenance, n8n integration, metadata compatibility, or an operational price quote.

The candidate design intentionally keeps one active money-unit profile per business/config revision for V1. Mixed/conflicting denominations block price-dependent behavior; multi-profile/multi-currency support is not to be invented during this integration.

This addendum does not change the live findings in Sections 2.2 and 5: the A001 fallback remains present in the inspected main workflow, the exact authoritative inventory/price source remains operator-selected and uninspected, and no live workflow edit/test/price-row read was performed.
