# Phase 4 Business Configuration — JSON Contract Boundaries

**Date:** 2026-11-17  
**Status:** DESIGN DRAFT — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Applies to:** Pilot_Business_Config JSON fields only.  
**Evidence:** Live Data_Dictionary records returned in execution 5104/5106; Phase 1 Business Deployment Configuration Contract; Source Binding Design; complete Pilot field lineage matrix.

This document defines the separation of responsibilities and safe schema boundaries for the seven JSON fields. It does not approve or activate their nested schemas, authorize reads/writes, or permit an LLM to mutate configuration.

## 1. Shared JSON envelope and validation rules

Candidate envelope for each field:

```json
{
  "schema_version": "1.0",
  "..."
}
```

Rules applying to every JSON field:
- `schema_version` is mandatory when a value is present and must match an explicitly supported schema version.
- Null/unset is different from false, empty list or empty object. Do not infer defaults or coerce missing values.
- Unknown keys, wrong types, duplicate keys where prohibited, unsupported schema versions and invalid enum values fail validation.
- No dynamic code, JavaScript, SQL, formulas, template expressions, prompts, credential selectors or executable fragments.
- Size/depth/list limits must be bounded in the final JSON Schema before operational use.
- JSON validation does not grant source Read/Write, external-AI, Qdrant, channel, consent, provider, template or sending permissions.
- All values are tenant/business configuration data. Resolve Business_ID from trusted control-plane context; never use a Business_ID embedded in JSON to select a tenant.

## 2. Per-field boundaries

### 2.1 Response_Style_JSON — conversational presentation preferences

**Current dictionary:** JSON, optional, OPEN.  
**Legacy source candidates:** `greeting_enabled`, `emoji_enabled`, `offer_help` (all Crosswalk OPEN / LOW confidence).

Candidate v1 logical shape:

```json
{
  "schema_version": "1.0",
  "greeting_enabled": true,
  "emoji_enabled": false,
  "offer_help": true
}
```

Rules:
- Each property is optional; omission means “not configured”, not false.
- Values must be Boolean when supplied. Do not treat strings such as `"true"`, `"yes"`, `"1"` as true.
- Preserve a distinction between an explicit false and an omitted key.
- These settings influence response style only; they do not set provider/channel permission, consent, message template, send policy or customer contact eligibility.
- Legacy scalar-to-JSON transformation needs an explicit null/empty/malformed value rule.

**Unresolved:** confirm whether these three flags are the complete v1 scope or whether a separately owned style contract is needed. Do not add unrestricted tone/prompt text to this object.

### 2.2 Enabled_Domains_JSON — business feature/domain selection

**Current dictionary:** JSON, optional, OPEN.  
**Legacy source candidate:** `supported_domains` (Crosswalk MAPPED / HIGH).

Candidate v1 logical shape:

```json
{
  "schema_version": "1.0",
  "enabled_domains": ["PRODUCT", "SERVICE"]
}
```

Rules:
- Values must resolve against a separately approved domain catalogue; no free-form or LLM-generated domain name may become executable.
- This is a business feature/configuration selection only. It does not prove the relevant source exists, is connected, or may be read.
- An enabled domain does not activate a workflow, create a source binding, grant a credential, provision a Qdrant collection or authorize data transfer.
- An absent domain is not implicitly enabled.

**Unresolved:** authoritative domain catalogue, naming/case format, empty vs null semantics, and whether disabled domains are omitted or explicitly represented.

### 2.3 Domain_Configs_JSON — validated domain-specific behavior/configuration

**Current dictionary:** JSON, optional, OPEN.  
**Legacy source candidate:** `domain_configs` (Crosswalk MAPPED / HIGH).  
**Separate legacy field:** `indexer_configs` maps here as OPEN / LOW and is explicitly not equivalent.

Candidate v1 logical shape:

```json
{
  "schema_version": "1.0",
  "domains": {
    "PRODUCT": {
      "config_schema_version": "1.0",
      "settings": {}
    }
  }
}
```

Rules:
- Each domain must have its own separately versioned schema and field allowlist.
- Do not merge `indexer_configs` into `domain_configs`. Indexing/ingestion settings require separate technical ownership and an approved target schema.
- No executable code, arbitrary node parameters, source locators, credential names/IDs, Qdrant collection names or access grants.
- A missing domain block means no configured domain-specific settings; it does not mean “load all defaults”.

**Unresolved:** exact domain schemas, schema registry/version compatibility, validation behavior and whether indexer config receives a separate target field or remains in a technical registry.

### 2.4 Data_Sources_JSON — logical aliases only

**Current dictionary:** JSON, optional, OPEN.  
**Legacy source candidate:** `data_sources` (Crosswalk MAPPED / HIGH).  
**Phase 1 rule:** the legacy values are logical domain/source labels, not operational resource locators or authorization.

Candidate v1 logical shape:

```json
{
  "schema_version": "1.0",
  "aliases": {
    "product": {
      "source_type": "google_sheets",
      "source_name": "Product"
    },
    "service": {
      "source_type": "google_sheets",
      "source_name": "Service"
    }
  }
}
```

Rules:
- Store only stable logical domain/source labels required for backward-compatible mapping/display.
- Do not store spreadsheet/document IDs, exact tab IDs, Drive URLs, source principals, credential references, access modes, allowlisted columns, row filters or enable/authorization flags.
- The Crosswalk phrases “authoritative external connection registry JSON” and “Allowed data source bindings” must be replaced; they conflict with Phase 1.
- Actual source connections, exact resources, credentials, source readers and allowed-field policy belong only in the independent Source Binding / Resource Authorization Registry and server-side resolver.
- This JSON must never be used by n8n to dynamically select a workbook, tab, credential or source-read operation.

**Unresolved:** confirm whether this alias JSON is still needed in the target schema or can be removed after migration of legacy consumers. Keep the field OPEN.

### 2.5 Business_Policies_JSON — contact windows and frequency limits only

**Current dictionary:** JSON, optional, field-definition ACTIVE; Source_Of_Truth=`Policy Admin`; Update_Method=`UPSERT`. Description refers to allowed contact hours, sending limits and time windows.  
**Nested schema:** not defined/approved.

Candidate v1 logical shape (illustrative only):

```json
{
  "schema_version": "1.0",
  "contact_windows": {
    "enabled": false,
    "time_basis": "BUSINESS_LOCAL",
    "days": ["MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY"],
    "start_local": "09:00",
    "end_local": "17:00"
  },
  "frequency_cap": {
    "enabled": false,
    "scope": "PER_CONTACT",
    "max_messages": 3,
    "window_seconds": 86400
  }
}
```

Rules:
- This field controls only business-defined contact-time windows and bounded frequency caps.
- `time_basis` must distinguish `BUSINESS_LOCAL` from `RECIPIENT_LOCAL`. The former requires a separately approved business timezone; the latter requires a separately approved recipient/contact timezone. Never fall back to server time or infer a zone from phone/country/locale.
- If a time window is enabled and the required timezone is absent, invalid, ambiguous or stale, block the scheduled action; do not guess.
- `start_local` and `end_local` use local wall-clock time. Cross-midnight windows must be explicitly represented as two bounded intervals or rejected; do not silently infer next-day behavior.
- Frequency caps are restrictions, never send permission. Scope and counter window must be explicit. A counter-store/atomic enforcement contract is required before implementation.
- Do not include contact consent, START/STOP permission, sender-line eligibility, template approval, provider plan/quota, delivery-report entitlement, API credentials, source access or external-AI permission.
- Do not include lifecycle actions, follow-up rule definitions, drafting flags or unrestricted prompt/tone text in v1.

**Unresolved:** exact day/calendar semantics, daylight-saving behavior, business-vs-recipient time basis per message type, frequency-cap scope/channel aggregation, rolling vs fixed window, enforcement database and treatment of manual messages. Parent field ACTIVE does not approve this nested schema.

### 2.6 Field_Mappings_JSON — declarative canonical/source field mapping

**Current dictionary:** JSON, optional, OPEN.  
**Legacy source candidate:** `field_mappings` (Crosswalk MAPPED / HIGH).

Candidate v1 logical shape:

```json
{
  "schema_version": "1.0",
  "mappings": [
    {
      "domain": "PRODUCT",
      "source_field_key": "source_product_name",
      "canonical_field_key": "Name",
      "transform_key": "IDENTITY"
    }
  ]
}
```

Rules:
- Map field keys only; do not embed arbitrary transformation scripts or expressions.
- Every `source_field_key` must exist in the independently verified source schema, and every `canonical_field_key` must belong to the approved domain schema.
- `transform_key` may reference only a small allowlist of versioned deterministic transformations owned by code/schema, not user-supplied code.
- A mapping does not authorize reading that source column. The Source Binding registry's allowlisted-field policy remains the permission authority.
- Reject duplicate canonical targets or ambiguous source mapping unless the domain schema explicitly allows them.

**Unresolved:** allowed transform catalogue, cardinality/rename rules, required fields, conflict handling and schema evolution behavior.

### 2.7 Relation_Rules_JSON — declarative relationship validation

**Current dictionary:** JSON, optional, OPEN.  
**Legacy source candidate:** `relation_rules` (Crosswalk MAPPED / HIGH).

Candidate v1 logical shape:

```json
{
  "schema_version": "1.0",
  "rules": [
    {
      "rule_key": "stable-rule-key",
      "domain": "SERVICE",
      "relation_key": "related_product",
      "cardinality": "MANY_TO_ONE",
      "on_missing_reference": "REJECT"
    }
  ]
}
```

Rules:
- Rules are declarative validation metadata only.
- No SQL, JavaScript, regex execution, arbitrary predicates, external API calls or dynamic node selection.
- Each relation key/cardinality/error policy must resolve against a separately versioned domain schema.
- Validation must fail closed on unknown rule keys, unsupported schema versions or missing referenced domain contract.
- These rules do not permit source reads or writes and cannot mutate the source.

**Unresolved:** supported cardinalities, relation key catalogue, referential scope, delete/update behavior and failure policy.

## 3. Source-to-target mapping posture

| Legacy field | Target JSON field | Current Crosswalk | Target Data_Dictionary | Permitted interpretation for a future migration |
|---|---|---|---|---|
| `greeting_enabled` | `Response_Style_JSON` | OPEN | OPEN | Boolean property only, after schema approval |
| `emoji_enabled` | `Response_Style_JSON` | OPEN | OPEN | Boolean property only, after schema approval |
| `offer_help` | `Response_Style_JSON` | OPEN | OPEN | Boolean property only, after schema approval |
| `supported_domains` | `Enabled_Domains_JSON` | MAPPED | OPEN | Domain selection only, after catalogue/schema approval |
| `domain_configs` | `Domain_Configs_JSON` | MAPPED | OPEN | Domain-scoped validated config only |
| `indexer_configs` | None approved | OPEN | No approved target | Keep separate; do not place in Domain_Configs_JSON |
| `data_sources` | `Data_Sources_JSON` | MAPPED | OPEN | Logical aliases only, never operational resources/permissions |
| `field_mappings` | `Field_Mappings_JSON` | MAPPED | OPEN | Declarative key mapping only, after schema approval |
| `relation_rules` | `Relation_Rules_JSON` | MAPPED | OPEN | Declarative relation checks only, after schema approval |
| No legacy source column | `Business_Policies_JSON` | None | Parent definition ACTIVE; nested schema unapproved | New bounded policy object only after approval |

## 4. Governance and update ownership

- Business Admin/owner supplies business intent and approved settings.
- A controlled Config Engine validates schema/version, tenant binding, expected prior version, business approval and field-level permissions before an update.
- A Policy Admin may manage Business_Policies_JSON under a separate approved change process; this does not permit them to grant consent or provider permission.
- LLMs may read only bounded approved projections when separately authorized. They may not author, validate-and-activate, or mutate these JSON fields.
- Store schema version, actor/approver reference, timestamp, change reason and evidence in the independent version history/audit mechanism.
- A Sheet update is not an atomic configuration deployment. Do not publish a new config until expected-version comparison, append-only history, commit/rollback and read-back can be proven.

## 5. Current implementation posture

- All JSON field definitions/statuses remain exactly as they are in the live Data_Dictionary.
- All nested schemas in this document are proposals, not accepted JSON Schemas.
- No Crosswalk row, JSON value, source record, Sheet, Registry, workflow, credential, Qdrant collection, Provider/SMS endpoint, PostgreSQL object, Docker file or runtime was changed.
- All Crosswalk Read/Write flags remain FALSE. No External-AI permission has been added.
