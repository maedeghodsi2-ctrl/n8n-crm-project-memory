> **وضعیت: قرارداد نسخه ۲ بایگانی‌شده است.** برای پرسش‌نامه فعلی از قرارداد نسخه ۳ استفاده شود: PHASE1_PHASE4_SIMPLE_BUSINESS_INTAKE_SCHEMA_AND_OWNER_CONFIRMATION_FLOW_DRAFT_2026-11-17.md. محدودیت‌های V2 دیگر به‌عنوان فهرست سؤالات پاسخ‌دهنده استفاده نمی‌شوند.

# Bounded Business Intake — Closed-Choice Schema and Validation Rules

**Date:** 2026-11-17  
**Status:** PLATFORM PRODUCT RULES DRAFT — INTERNAL REVIEW REQUIRED BEFORE USE  
**Purpose:** Prevent unbounded free-text onboarding. The respondent may choose from approved options and enter values only within explicit type, length, count, date, time and numeric limits. The respondent cannot define new platform capabilities, permissions or executable rules.

## 1. Core response model

Every question must use one of these control types: single select; multi-select with a maximum count; bounded number/date/time; structured repeat group; short text with a character limit; review-only "Other"; or Yes/No confirmation.

There should be no unbounded paragraph where a select, range, toggle, date picker or structured repeat group can express the answer.

Universal validation:
- Reject unknown enum values. Do not coerce strings into booleans, numbers or dates.
- Preserve null, omitted, false and empty list as distinct values.
- Enforce text limits after Unicode normalization; never silently truncate.
- Reject duplicate options/rows and invalid cross-field combinations.
- Store original answer, normalized candidate and validation result separately.
- An "Other" answer is REVIEW_REQUIRED. It cannot add an option, permission or schema automatically.
- Missing required input blocks only dependent features.
- No respondent value can set Business_ID, Config_Version, status, verification, permission, retention policy, credential, source locator, workflow ID or provider entitlement.

## 2. Closed-choice and range policy by question

| Q | Control / permitted answers | Hard boundary |
|---|---|---|
| Q01 Business name | Short text; optional legal name | Public name 2–80 chars; legal name 0–120; no markup/URLs |
| Q02 Business type/description | One primary internal category + up to 3 secondary categories; short description | Category from internal catalogue; description 40–500 chars. Other is review-only |
| Q03 Locations | Structured branch/service-area group | Up to 20 branches; branch name 2–60 chars; city/area 2–80. Larger lists require operator import |
| Q04 Languages | Multi-select from currently supported language list; one primary | 1 primary + up to 2 additional languages (3 total); unsupported language creates review request |
| Q05 Timezone | Select approved IANA timezone | Exactly one per business, or explicit per-branch timezone where needed; no free-text or server-time fallback |
| Q06 Opening hours | Per day: Closed or 1–2 time intervals | 15-minute step; min interval 30 minutes; max 18 hours; start before end; no overnight interval. Night operations use two linked day intervals and operator review |
| Q07 Branch variation | Yes/No; if Yes, select branch and structured differences | Must reference a Q03 branch; no unbounded branch prose |
| Q08 Goals | Multi-select approved goal catalogue | Select 1–3; Other note max 120 chars for review only |
| Q09 Success measure | Multi-select approved metric list | Up to 3; numerical targets only when metric/unit is defined; no performance guarantee |
| Q10 Products/services | Structured catalogue item rows | Up to 30; name 2–80 chars; category from approved list; description 0–240 chars; status Available/Limited/Unavailable/Seasonal/Unknown. Larger lists imported by operator after review |
| Q11 Price source/currency/unit | Select source; ISO 4217 currency; unit from allowlist | Source: price list, POS/ERP, inventory, booking system, staff confirmation, no reliable source, Other-review. Each price group has an explicit currency and unit. Unknown currency/unit blocks price answers |
| Q12 Update frequency | Single select | Real-time, several times/day, daily, weekly, monthly, manual/on request, unknown. Describes source freshness only; grants no polling |
| Q13 Promotions | Structured offer rows | Up to 5 current offers; type percentage/fixed amount/bundle; percent 0–50 in steps of 1; start/end dates required; fixed amount requires currency/unit; offer must be independently verified before use |
| Q14 Prohibited promises | Multi-select fixed list | Platform restrictions are locked. Up to 5 additional review notes, each ≤160 chars; cannot remove platform restrictions |
| Q15 Customer groups | Multi-select non-sensitive service-context list | Up to 5; no protected/sensitive attributes; Other-review ≤100 chars |
| Q16 Channels | Multi-select from platform's currently supported/approved channel catalogue | Up to 5 requested channels; no free text to create a new channel; selection is a request only, not entitlement |
| Q17 Conversation types | Multi-select approved interaction catalogue | Up to 8; only implemented/approved features appear |
| Q18 Human handoff triggers | Multi-select approved trigger list | Up to 8 additional triggers. Mandatory privacy, safety, consent, payment-risk and persistent-failure triggers cannot be removed |
| Q19 Handoff destination | Select team role from internal catalogue | Up to 3 team roles; actual person/address/phone configured and verified internally |
| Q20 Out-of-hours behavior | Single select | Queue for next staffed window; collect callback request; show business hours; safe acknowledgement. No response-time promise |
| Q21 FAQs | Structured Q/A group | Up to 15; question ≤200 chars, proposed answer ≤500 chars; unverified until source check |
| Q22 Knowledge sources | Multi-select source type + short label | Up to 8 entries; label ≤80 chars; types from catalogue. No private URL, account ID, token or permission |
| Q23 Missing/conflicting information | Single select safe response | Ask one clarification; say information needs confirmation; human handoff. Guess is never an option |
| Q24 Response tone | Single select | Neutral professional, warm friendly, formal, concise specialist, premium |
| Q25 Style details | Fixed toggles + bounded phrase lists | Greeting On/Off; emojis None/Low; response length Short/Standard; up to 10 preferred and 10 avoided terms, each ≤40 chars |
| Q26 Post-purchase event types | Multi-select lifecycle event catalogue | Up to 5; only implemented/approved event types appear. Other-review cannot trigger automation |
| Q27 Trigger offset | Structured event + anchor + integer offset | After purchase 1–365 days; before due date 1–90 days; after service 1–180 days; up to 3 triggers/event; exact event/date source must exist |
| Q28 Contact window | Weekdays + time ranges | Up to 2 windows/day; 30-minute step; each 1–8 hours; must be inside stricter platform-approved window for destination/country/provider. No 24-hour option |
| Q29 Frequency preference | Finite selection per category and total | Per category: 0, 1, 2 or 3 per rolling 7 days. Total business-initiated contacts: 0, 1, 3, 5 or 7 per rolling 7 days. Effective cap is the strictest applicable limit. No unlimited option |
| Q30 Message purpose | Multi-select purpose catalogue | Transactional, service reminder, requested support follow-up, appointment reminder, feedback, marketing; max 6. Marketing blocked until internal consent/legal/provider/template gate passes |
| Q31 Existing records/storage | Multi-select record categories + storage type | Up to 10 record categories; storage type from spreadsheet, CRM, POS/ERP, booking, inventory, database, files/manual, unknown |
| Q32 Desired system actions | Multi-select business-level intent | Up to 5: read-only lookup, create task/request, update approved record, create appointment request, add interaction note, Other-review. No Write permission is granted |
| Q33 Record identifiers | Multi-select identifier types | Up to 6: order ID, customer reference, booking ID, product/SKU, service ID, invoice ID, Other-review. Operator verifies uniqueness/joins |
| Q34 Data-quality issues | Multi-select | Up to 5: duplicates, missing values, stale values, conflicting sources, inconsistent dates, unclear identifiers, manual overwrite, unknown |
| Q35 Business rules | Select rule family + short parameterized fields | Up to 10 rules; each explanation ≤240 chars; supported templates only. Unmatched rule becomes review-only, never executable free text |
| Q36 Stop/escalation conditions | Locked platform list + optional business additions | Mandatory platform stop rules cannot be removed; up to 5 business-specific additions, each ≤160 chars |
| Q37 Synthetic examples | Structured example group | 5–10; customer question ≤300 chars; expected answer/action ≤500 chars; synthetic only |
| Q38 Summary confirmation | Yes / No / Needs correction | Confirms facts/preferences only; not technical approval, Config activation or release |

## 3. Platform limits vs business preferences

Keep two values for every setting: platform maximum/allowlist and business requested preference.

- For upper limits, use the stricter/minimum permitted value.
- For time windows, use the intersection of business preference and platform-approved window.
- For enumerated capabilities, use business selection intersected with the currently enabled platform catalogue.
- Unsupported values become REVIEW_REQUIRED; never silently add them.
- Platform safety rules always win. The business may add stricter restrictions but cannot remove platform restrictions.

## 4. Where answers must not be placed

- Branch hours, human routing, post-purchase trigger definitions and purpose categories must not be placed inside Business_Policies_JSON. Its scope remains contact windows, quiet hours and frequency caps only.
- Actual source URLs, workbook IDs, tab names, credentials, provider line IDs, API tokens and permission flags must not be placed inside Data_Sources_JSON.
- Executable logic must not be placed inside Domain_Configs_JSON, Field_Mappings_JSON or Relation_Rules_JSON.
- Respondent channel choices must not be mapped into Enabled_Domains_JSON.
- Source_Verified, Verification_Status, Effective_At, Expires_At and Updated_At are never respondent-supplied.

## 5. Controlled "Other" and change request path

An "Other" box exists only where explicitly specified and has a short character limit. It creates an internal review item with Question_ID, questionnaire version and answer. The result is one of: map to existing option, unsupported/rejected, or propose an internal catalogue/schema change. Even when a new capability is approved internally, the shared option list changes only in a new version with internal approval, impact review and synthetic tests. One respondent's answer never mutates the platform catalogue.

## 6. Required synthetic validation before use

1. Unknown enums are rejected.
2. Multi-select maximums and duplicate detection work.
3. Numeric limits, units and steps are enforced.
4. Invalid, overlapping, overnight or out-of-policy time intervals are rejected.
5. Branch, offer, FAQ, rule and example group limits are enforced.
6. Missing required values block only dependent features.
7. Other never alters catalogues or permissions.
8. Platform limits override business preference.
9. Mandatory privacy, consent, safety and stop rules cannot be removed.
10. No questionnaire value grants Read/Write/External-AI permission.
11. Respondent confirmation cannot approve Config activation or production release.
12. Corrections create new response revisions and preserve prior history.

These are proposed new intake-schema tests; they have not been executed and do not replace existing acceptance tests.

## 7. Internal catalogues still required

Before publication, the platform operator must maintain the allowed language/domain/channel catalogues, timezone picker, currency/unit lists, country/provider contact windows, frequency maxima, Phase 4 event types, handoff team-role list and implemented interaction options. If a catalogue is not ready, hide the unsupported choice and mark the dependent question pending. Do not expose free-text fallback.

## 8. Implementation boundary

Design only. No form/panel, live Sheet, dictionary, API, role, credential, provider, workflow, database or runtime change occurred. No real business data was collected and no tests were run.
