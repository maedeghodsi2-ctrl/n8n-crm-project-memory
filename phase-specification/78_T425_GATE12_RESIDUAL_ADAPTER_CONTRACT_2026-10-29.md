# T-425 — Gate 12 Residual Adapter Contract Candidate

Date: 2026-10-29
Status: PASS_SCOPED_GATE12_FILTER_FIELD_MODE_CONTRACT
Workflow ID: WHLi4aZI5QEXSdSx
Workflow version: e575f60c-5fa4-4a00-b262-c2213be8fa3b
Execution 3442: 6/6 cases and 38/38 assertions pass.

## New residual cases
| Case | Assertion | Result |
|---|---|---|
| G12-B3-UNKNOWN-FILTER | Unknown alias rejected, decoy record not returned, no broadened search | PASS |
| G12-B3-KNOWN-FILTER-CONTROL | Configured alias status → Status maps exactly; SYNTH-POL-01 ID preserved | PASS |
| G12-B8-PARTIAL-RECORD | Name retained, missing Owner not invented, precisely Owner unresolved, partial status | PASS |
| G12-B8-COMPLETE-CONTROL | Name and Owner kept with success status and no unresolved facts | PASS |
| G12-B10-MISSING-MODE | Missing mode rejected with search_mode_required and no records | PASS |
| G12-B10-INVALID-MODE | Unrecognized fetch_all mode rejected with search_mode_required and no records | PASS |

## Safety / scope
- Four-node candidate, inactive/unpublished, only Manual Trigger and Code nodes, no credentials, no external I/O.
- This extends contract-only evidence from T-387; it does not re-run T-387's five previous cases, including mode=index rejection.
- Aliases and policy_catalog records exist only as synthetic fixture config. No approved real non-Product/Service source/schema was queried or created.
- B3/B8/B10 have scoped synthetic contract coverage after this run. B1/B4/B5 real-source mapping cases remain BLOCKED. R-278 remains BLOCKED for end-to-end generic adapter completion until owner-run source/schema approval.
- Candidate pass is not production adapter or main workflow pass.
