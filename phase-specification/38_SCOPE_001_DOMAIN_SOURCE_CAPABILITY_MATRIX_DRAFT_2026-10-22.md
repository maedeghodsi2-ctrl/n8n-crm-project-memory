# SCOPE-001 — Domain/Source Capability Matrix (Draft) — 2026-10-22

**Status:** DRAFT_CREATED; domain scope and source approval remain open.  
**Priority:** MUST for Phase 1 architecture; claims are bounded by available approved evidence.  
**Related tasks:** ANS-001/002/003/004/006, DATA-002/007/008/010, GEN-001/002/003, CFG-001, ID-001, RET-001, INDEX-001/002.  
**Safety:** read-only documentation. No workflow execution, Sheet changes, retrieval calls, Qdrant writes or sender activity.

## 1. Purpose

Make “generic for all businesses” mean that the core can route by declared business capabilities and adapters, not that it pretends to know every domain. For each request, answer what the selected business's approved sources support. When a source is unsupported, missing, stale, ambiguous or errored, surface that limitation or ask a clarifying question; do not fabricate a fact or silently broaden a query.

A domain is considered **enabled for answers** only when its contract, resolver/source, identity/scope filter, result schema, evidence extraction, empty/error behaviour and negative assertions are accepted. A name in a planner enum or a disabled node is not sufficient evidence of an operational domain.

## 2. What the read-only main workflow currently shows

The inspected draft `bale_crm 2` version `c1c3005f-04cf-4aa6-9300-ceb612318b74` is inactive. Its Knowledge Builder code declares domain buckets/ID fields for `product`, `service`, `crm`, `general` and `technical_specs`, but its node-source aggregation explicitly reads Product Lookup, Service Lookup and CRM Lookup child nodes. This is an implementation/configuration boundary to confirm, not proof of all five sources being operational.

Current source observations from project read-only docs:
- Product Lookup and Service Lookup call search Webhook gateways. Qdrant is a retrieval index; the authoritative product payload source remains unknown.
- The inactive Service Indexer draft is configured to read the reported `Bale_CRM_Test / Services` source and index to a `services` Qdrant collection, but no execution/freshness was proven; it must not be run during this phase.
- The active Product Indexer has a disabled Sheets `product` node and a known missing/invalid-mode fail-open risk. It is separately deferred; do not call the active endpoint or Qdrant PUT.
- The current main workflow hard-codes Business_ID `A001`; Business Config selection/read is not yet safely parameterized. `Load Business Profile` has no filter in the inspected draft and `Build Business Profile` consumes only the first row. `Load Customer State` filters on User_ID only with `returnFirstMatch=true`; `CRM Lookup` also filters CRM_Final on User_ID only, without a Business_ID filter. These make generic cross-tenant isolation unproven. See [42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md](42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md).
- `Business_Config_Master`, `Customer_State`, `CRM_Final`, `Services` and `product` are reported as original tabs, but physical schemas are not fully mapped. `Customer_State` header-name mapping is blocked by repeated names. The TEST_ sheets are synthetic fixtures and must not replace original schemas.

References: `11_LIVE_WORKFLOW_READONLY_AUDIT_2026-10-20.md`, `14_CRM_FINAL_TO_CANONICAL_FIELD_MAP_DRAFT.md`, `24_GEMINI_SHEETS_AUDIT_REPORT_2026-10-21.md`, `27_GEMINI_HEADER_RECONCILIATION_FINDINGS_2026-10-21.md`.

## 3. Proposed capability matrix

| Capability/domain | Phase 1 target | Current evidence | Source/adapter requirement | Safe empty/error/fallback | Status |
|---|---|---|---|---|---|
| Business configuration and policies | MUST | Main graph has business-config loader/builder nodes, but selection is hard-coded to A001 and first-item behaviour was observed. | CFG-001/GEN-002: exactly one approved configuration by Business_ID; declared currency/unit, tone, allowed domains, source settings and contact rules. | Missing/duplicate/invalid config blocks scoped retrieval and uses no other business's profile. | Contract draft needed; implementation gap confirmed. |
| Customer identity and state | MUST | Legacy CRM_Final / Customer_State reported; current state lookup uses User_ID only and first-match behaviour. | ID-001/GEN-003/DATA-010: scoped Customer_ID mapping; safe state contract; current inbound separate; no unscoped legacy context. | Missing customer state may enter an explicit new-customer flow; identity ambiguity rejects context; source error differs from no state. | Implementation gap / physical mapping open. |
| Product catalog/facts | MUST where approved records exist | Product Lookup search gateway is present; product source of authoritative payload/freshness not verified. | DATA-007 and ANS-002: approved source/schema, stable product ID, unit/currency, status/inventory freshness, relation and filter semantics. Qdrant is derived index only. | Valid no-match differs from retrieval error; unknown stock/price/fit stays unknown; no indexer execution. | Partial / source owner open. |
| Service catalog/availability/duration | MUST where approved records exist | Service Lookup gateway exists; Services original tab reported; inactive Service Indexer points to it in draft only. | DATA-007 and ANS-002: service identity, exact duration/unit, availability/status, prerequisites, current source/freshness. | Missing availability is not “unavailable”; missing duration is not zero; service status not borrowed from another row. | Partial / active source/freshness unproven. |
| CRM interaction/history questions | MUST where history source is approved | CRM Lookup child exists; CRM_Final flat turn/snapshot source reported; event/current-state physical model unresolved. | DATA-006/009/010: historical turn/event retrieval vs Customer_State projection; source refs and tenant/customer boundaries. | No rows differs from lookup failure; incomplete exchanges not fabricated; current inbound excluded from history. | Partial / mapping open. |
| General/technical/domain-specific knowledge | Configurable extension; not blanket Must until source path accepted | Knowledge Builder has bucket/ID definitions for `general` and `technical_specs`, but current node-source list does not include retrieval nodes for these buckets. | Each new domain must register a source adapter, schema, stable record ID, allowlist, evidence path, error/empty contract and tests. | If the domain lacks an approved source, mark unsupported/unresolved or ask for clarification; don't answer as if a lookup passed. | Not proven enabled; design extensible. |
| Post-purchase/follow-up messaging | Separate Phase 4 gate | Queue/safety scaffolding reported in separate inactive workflow; no sender in inspected node inventory. | PH4-001/002/003 + CHN-001: deterministic purchase inputs/template mapping, permission/opt-out, idempotency, scheduling, mock receipt. | No real send; unknown delivery is not confirmation and retry cannot duplicate. | Separate phase; not Phase 1 answer retrieval. |
| Phase 2 customer analysis | Separate post-commit capability | Inactive partial workflow; history persistence handoff disconnected in read-only audit. | PH2-001/002/003: versioned source events, explicit/inferred schema, after-commit trigger, idempotency/stale-event handling. | Analysis delay/failure must not change previous delivered reply or fabricate current state. | Gated on Phase 1 persistence. |

## 4. Request routing and answer completeness

For every inbound request:
1. Resolve an explicit Business_ID/channel identity binding. Never infer tenant from the customer's wording, product query or source-row order.
2. Select only domains enabled in that business's configuration and only adapters with accepted contracts.
3. Preserve explicit customer filters and domain/task_type/mission. Do not remove an explicitly requested domain silently.
4. Retrieve in a scoped manner; record source, query/filter and result state. Treat `found`, valid-empty, unsupported domain, no approved source and retrieval error as distinct states.
5. Normalize evidence per requested sub-question. A multi-part response can answer supported parts and separately identify unresolved/error parts; it must not invent missing facts to look complete.
6. Run Response Guard with positive/negative controls across combinations such as price+currency, stock, duration, service availability, multiple businesses and conflicting evidence.
7. If no reliable fact supports a requested part, say that it cannot be confirmed or ask the minimum useful clarification.

## 5. Business configuration requirements (cross-reference CFG-001)

At minimum, configuration is scoped by Business_ID and defines:
- enabled domains and source adapter for each;
- response language/locale and brand tone/style policy;
- price currency/unit per business and domain;
- business-specific rules, supported fields/relations and allowed filters;
- contact/channel limitations and hard suppression policy;
- configuration version/status and last update timestamp.

Do not use one global default currency/unit, one vertical, or one default profile for all businesses. Current pilot-only A001/toman code is not the generic contract and must not be generalized to all tenants.

## 6. Acceptance for closing SCOPE-001

- A versioned capability/source table exists for each built-in domain and each proposed extension.
- Every enabled row has an approved/known source or an explicit owner-approved synthetic/test-only source; source-of-truth and freshness status are marked.
- Every domain defines valid result, valid-empty, unsupported, error, malformed result and tenant/customer mismatch.
- Positive and negative tests prove exact identity/filter preservation, no cross-business leakage and no unsupported claims.
- The registry explicitly shows general/technical as not production-proven until their source adapters are verified.
- Domain list changes update ANS-001/002/003/004/006 and traceability without duplicating task IDs.
- Evidence is read back and classified as DESIGN_ONLY, EXECUTION_VERIFIED_SCOPED or LIVE_VERIFIED as appropriate.

## 7. Open owner decision (not a blocker to completing this draft)

The recommended safe baseline is product, service, business configuration/rules, and customer/CRM context **only where an approved scoped source exists**. General or technical knowledge can be enabled later via the contract above. Before a release claim, the owner should mark which of these capabilities are MUST for the first tested release versus supported extension. Until then the matrix remains a draft and does not authorize implementation or real I/O.
