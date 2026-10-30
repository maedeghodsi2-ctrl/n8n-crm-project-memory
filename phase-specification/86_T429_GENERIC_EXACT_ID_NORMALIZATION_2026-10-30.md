# T-429 — Generic Exact-ID Filter and Locale-Digit Normalization (2026-10-30)

**Status:** PASS_SCOPED_SYNTHETIC_GATE12_B9_ID_NORMALIZATION  
**Execution:** 3468  
**Workflow:** CRM T-429 Generic Exact ID Filter and Locale Digit Normalization - Synthetic No I/O  
**ID:** 4Xwgv5R9u6yKP1Fs  
**Version:** 2010246b-db49-4184-ab21-43a339986b5a  
**Topology:** Manual Trigger → synthetic fixtures → exact-ID adapter contract → assertions (4 nodes).  
**Post-run:** inactive/unpublished, activeVersionId=null, no credentials, no I/O.

## 1. Accepted result

- 15/15 cases PASS.
- 83/83 assertions PASS.
- Execution 3468 completed successfully.

## 2. Coverage

| Case | Behavior | Result |
|---|---|---|
| 01 | Latin-digit exact ID | ACCEPTED |
| 02 | Persian digits (۱۲۳) normalize to Latin text | ACCEPTED |
| 03 | Arabic-Indic digits (١٢٣) normalize to Latin text | ACCEPTED |
| 04 | Mixed digit scripts normalize consistently | ACCEPTED |
| 05 | Near-match negative (124 vs 123) | VALID_EMPTY |
| 06 | Prefix trap (1234 vs 123) | VALID_EMPTY |
| 07 | Suffix trap (123-XY vs 123) | VALID_EMPTY |
| 08 | Leading zeroes preserved (00123 != 123) | ACCEPTED exact 00123 |
| 09 | Alphanumeric ID with localized digits (AB-۱۲) | ACCEPTED exact AB-12 |
| 10 | Duplicate exact ID within tenant | REJECTED_AMBIGUOUS, no first-match |
| 11 | Same ID across different Business_ID values | scoped to exact tenant |
| 12 | Missing Business_ID | REJECTED_MISSING_BUSINESS |
| 13 | Missing ID | REJECTED_MISSING_ID |
| 14 | Unknown filter alias | REJECTED_UNSUPPORTED_FILTER |
| 15 | Zero ID | ACCEPTED; not treated as empty |

## 3. Contract behavior

- Normalize only Persian U+06F0–U+06F9 and Arabic-Indic U+0660–U+0669 digits into Latin digit characters.
- Keep the normalized ID as text; do not numeric-cast and lose leading zeros.
- Apply exact equality, not prefix/substring/fuzzy matching.
- Business_ID is mandatory and is part of every source filter.
- Zero matches remain valid-empty; more than one exact scoped match is ambiguous and fails closed.
- Filter aliases are allow-listed. Unknown aliases fail closed before record selection.

## 4. Limits

- All records and field alias mappings are synthetic/in-memory. No real source, Qdrant, Product Indexer, HTTP gateway, Google Sheet, CRM or workflow caller was queried.
- This closes only the locale-digit and near-match **generic adapter contract** slice of Gate 12 B9. It does not validate provider-specific exact-match query behavior or an approved non-Product/Service source.
- R-278 remains BLOCKED until a real source/schema and ownership contract is approved. Product Indexer locale-digit evidence in T-415/T-416 is separate and was not modified or reused as proof for this generic adapter.
- No real business/customer data or external I/O.

## 5. Next action

Reuse this suite; do not rerun unchanged. Continue with the next unproven isolated generic multi-business configuration contract (exact one active config by Business_ID; missing/duplicate/inactive config fails closed) without assuming or modifying physical Business_Config_Master headers. Keep R-278 blocked until source approval.
