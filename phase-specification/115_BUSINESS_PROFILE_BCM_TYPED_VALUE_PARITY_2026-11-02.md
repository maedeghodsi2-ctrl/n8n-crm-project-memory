# Business_Profile ↔ Business_Config_Master typed value parity

**Date:** 2026-11-02  
**Scope:** Read-only comparison of the ten shared keys. This records the owner-provided Gemini/Python output and the field-specific semantic reconciliation; it is not a live Google Sheets read or write.

## Result

The generic type detector reports 8 exact matches and 2 storage-representation mismatches. Inspection of the two raw representations shows that their ordered list members are equal:

- `business_areas`: Business_Profile stores a Persian-comma-delimited text value; Business_Config_Master stores a JSON array. Splitting the Business_Profile value on the Persian comma and trimming each member yields the same five ordered entries as the JSON array.
- `supported_domains`: Business_Profile stores a comma-delimited text value; Business_Config_Master stores a JSON array. Splitting the legacy text on commas and trimming each member yields the same four ordered entries as the JSON array.

The other eight shared keys (`business_name`, `business_type`, `business_category`, `business_summary`, `response_tone`, `greeting_enabled`, `emoji_enabled`, `offer_help`) are exact and type-compatible in the supplied comparison.

| Measure | Count |
|---|---:|
| Exact and type-compatible | 8 |
| List-representation mismatch, semantically equal | 2 |
| Semantic content differences | 0 |
| Blank | 0 |
| Total shared keys | 10 |

**Conclusion:** 10/10 shared fields have matching values at the logical/content level. Two fields have a storage-schema mismatch only: legacy text lists in Business_Profile versus JSON arrays in Business_Config_Master. The original script correctly surfaced the raw type mismatch, but its generic normalization did not perform a field-aware text-list-to-array comparison.

## Contract and handling

- Treat Business_Config_Master as the canonical structured configuration candidate for these two list fields; retain JSON arrays as the canonical representation.
- Treat Business_Profile as a read-only legacy projection for this comparison. Do not rewrite either tab or infer that a migration is approved.
- Any future adapter/validator should normalize only these named list fields using explicit field-specific delimiters, trim list members, preserve order unless the schema explicitly defines set semantics, and compare the resulting arrays. Do not globally coerce arbitrary text to JSON or split arbitrary text fields on commas.
- This result establishes value parity for the ten supplied rows only. It does not establish live sheet formula/protection/named-range metadata, broader row consistency, or production readiness.

## Scope safety

No Google Sheets read/write was performed by this assistant in this step; no cell, schema, workflow, credential, provider, or customer record was changed. No main workflow execution, activation, publication, sending, or receiving was performed.

## Next blocker

The remaining immediate engineering blocker is the Groq 403 that prevented the isolated Persian extractor prompt workflow from reaching model inference. The local authenticated GET `/openai/v1/models` diagnostic is still pending; API keys must not be pasted into chat.
