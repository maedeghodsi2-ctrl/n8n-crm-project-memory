# Phase 4 — Business Config Registry Projection Map (Draft)

**Date:** 2026-11-13  
**Status:** DESIGN ONLY — NO LIVE PROJECTION OR WRITE AUTHORIZED  
**Target:** `Phase4_Business_Config_Registry` (`0nH231oWMq0blXVe`)  
**Source target:** `Pilot_Business_Config`, only after the Phase 1 configuration-source cutover is proven.  
**Evidence:** Read-only n8n Data Table schema inspection and row-count read on 2026-11-13; 2026-11-08 Data_Dictionary snapshot. No source Sheet was read in this step.

## 1. Actual destination schema (read live)

| Registry field | n8n type | Intended mapping / derivation | Current status |
|---|---|---|---|
| Business_ID | string | Trusted tenant/source binding; source row is a consistency check only | BLOCKED — trusted binding + exact match required |
| Config_Version | string | Exact `Pilot_Business_Config.Config_Version` after source cutover | BLOCKED — migration and single-active rule not proven |
| Config_JSON | string | Deterministic JSON serialization of approved allowlisted configuration fields | BLOCKED — payload schema and per-field read grants missing |
| Enabled | boolean | Derived only from an approved lifecycle rule using exact Status enum, effective/expiry window, verified source and uniqueness | BLOCKED — Status enum/semantics not verified |
| Verified | boolean | Derived only from a trusted evidence verifier; never cast from source text | BLOCKED — `Source_Verified` is STRING in Data_Dictionary |
| Source_System | string | Exact source-record provenance from verified source binding | BLOCKED — source record binding unknown |
| Source_Record_ID | string | Exact stable source record ID from verified source binding | BLOCKED — stable source ID not verified |
| Effective_At | string | System-generated effective instant, serialized as validated RFC3339 | BLOCKED — destination string vs dictionary TIMESTAMP |
| Expires_At | string | System-generated expiry instant or null, serialized as validated RFC3339 | BLOCKED — destination string vs dictionary TIMESTAMP |
| Updated_At | string | System-generated commit/update instant, serialized as validated RFC3339 | BLOCKED — destination string vs dictionary TIMESTAMP |
| Verification_Status | string | Exact verifier state from a versioned enum and evidence record | BLOCKED — status enum and evidence contract missing |

Fresh row read returned **0 rows** for this Registry. This confirms the destination is empty at the time of inspection; it does not establish that its upstream Google Sheets sources are empty.

## 2. Config_JSON candidate payload boundary

The following are candidate payload members only. Each field remains individually OPEN/read-denied/write-denied until its Data_Dictionary contract, source binding, privacy class, intended consumer and purpose are approved.

- Scalar candidates: `Locale`, `Timezone`, `Price_Currency_Unit`.
- Structured candidates: `Response_Style_JSON`, `Enabled_Domains_JSON`, `Domain_Configs_JSON`, `Data_Sources_JSON`, `Business_Policies_JSON`, `Field_Mappings_JSON`, `Relation_Rules_JSON`.

Do not include `Business_ID`, `Config_Version`, `Status`, source/provenance fields or timestamps inside Config_JSON; those have separate Registry columns. Do not include arbitrary Notes, unknown fields, credentials, tokens, API keys or unapproved profile/CRM/customer data.

The serializer must:
1. use a fixed allowlist and fixed output key order/version;
2. validate each JSON field against its own schema before serialization;
3. preserve false, zero, empty arrays and explicit null semantics according to the field contract;
4. reject malformed JSON, unknown keys, duplicate keys, incompatible schema versions and unresolved OPEN fields;
5. produce a stable canonical JSON string/fingerprint for read-back comparison;
6. never turn a JSON-looking text cell into an object unless that exact field's parser is approved.

## 3. Boolean and lifecycle derivation

- `Enabled` is not a direct copy/cast of `Status`. It may be true only when the source status is the exact approved active token, exactly one active config exists for the trusted Business_ID, the record is verified, and the system time is within the effective/expiry window. The exact Pilot_Business_Config status enum must be observed and approved first.
- `Verified` is not a direct copy/cast of `Source_Verified`; that field is STRING in the Data_Dictionary snapshot. A trusted verification operation must validate the bound source record, evidence, verifier and timestamp, then output a boolean.
- `Verification_Status` requires a declared finite enum and state transitions. Unknown values fail closed.
- Phase 1 requires exactly one active config for a Business_ID. Zero, multiple, stale, expired, mismatched or unverified rows block. Never use first-match or a legacy source fallback.

## 4. Timestamp contract

Data_Dictionary defines `Effective_At`, `Expires_At`, and `Updated_At` as TIMESTAMP and system/event-pipeline managed. The live n8n Registry columns are strings. Before any write, define:
- accepted input timestamp syntax and timezone requirements;
- null/expiry semantics;
- normalized UTC serialization (RFC3339 with explicit `Z` offset);
- parser rejection conditions for invalid or timezone-ambiguous values;
- generated-vs-source timestamp ownership for each field.

The write adapter must serialize explicitly; the read-back adapter must parse the exact string and compare the instant, not the display text. No locale-dependent date formatting or implicit JavaScript string coercion.

## 5. Phase 1 → Phase 4 cutover gate

The Phase 1 logical configuration source was `Business_Config_Master`; `Pilot_Business_Config` is the Phase 4 normalized target candidate, not an automatically authorized replacement. Before using it:
1. Verify the current source workbook/tab binding and exact 20 live headers.
2. Read Business_ID and config-version metadata using the trusted tenant scope; verify uniqueness, exact status values, no duplicate active records and full pagination.
3. Reconcile every in-scope incumbent config record against the target version; do not dual-read or dual-write.
4. Approve a cutover reference and disable the old source from runtime use after successful validation.
5. Test stale-version conflict, expiry, duplicate active row, missing row, malformed JSON, source mismatch and read-back in an isolated synthetic target.

## 6. Non-mapping boundaries

- Business_Profile fields do not populate Outbound Line or Message Template Registry.
- Provider line and template evidence remain separate, provider-derived records. Business config cannot establish SMS.ir line purpose, service-line eligibility, message class, provider approval, sender identity or template registration.
- `Business_Config_Master` historical Crosswalk MAPPED statuses are migration candidates only and grant no runtime read/write permission.
- `Business_Profile.Timezone` and `Pilot_Business_Config.Timezone` remain an unresolved ownership collision.
- `Price_Currency_Unit` is in the config target, but Data_Dictionary says its source of truth is Business Profile and no corresponding Business_Profile field exists. Do not invent a source.
- `Source_Verified` is STRING; no boolean coercion.
- No credentials/secrets may be placed in Config_JSON or any Registry.

## 7. Release posture and next step

- Destination Registry: 0 rows at 2026-11-13 read.
- Outbound Line Registry: 0 rows at 2026-11-13 read.
- Message Template Registry: 0 rows at 2026-11-13 read.
- Live Google Sheets source read is blocked by DNS; current source row counts are UNKNOWN.
- All Phase 4 workflows remain inactive; all Sender Sandbox/Production POST and Poller Sandbox/Production GET nodes remain disabled; manual send authorization remains false.

Next action is a successful read-only Google Sheets refresh after connectivity is restored. Do not create a live Registry row or enable any source/Provider path before the cutover, field-approval and synthetic read-back gates pass.
