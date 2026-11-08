# Phase 4 Gemini credential 2 re-test — 2026-11-08

## Outcome

**Blocked by Google Cloud API service configuration, not VPN/network routing.**

- Credential: `Google Gemini(PaLM) Api account 2` (n8n credential ID `CJxqK8Kdslncck9A`).
- API: `gemini-embedding-001:embedContent`.
- Temporary workflow: `rpC10dFg6ZWXz0bi`, inactive/manual-only.
- Corrected execution: **4510**.
- The first attempt, 4509, failed in n8n expression parsing before an HTTP request. Its `jsonBody` was corrected to match the exact expression from Phase 4 Main and was read back byte-for-byte identical before retry.
- Execution 4510 reached Google and returned `SERVICE_DISABLED`:
  `Gemini API has not been used in project 118658555246 before or it is disabled. Enable generativelanguage.googleapis.com for project 118658555246 then retry.`
- HTTP-node execution time: 616 ms.
- No embedding vector was returned.
- No Google Sheets or Qdrant write occurred.

## Comparison with the other Gemini credential

- Other credential `Google Gemini(PaLM) Api account` (n8n ID `N6TCXEMwftLEQiU2`) succeeded in execution **4506**, returning a 3072-dimensional vector in 1030 ms.
- Therefore the current Docker/VPN route can reach Gemini Embedding. The Phase 4 credential-2 blocker is specific to Google Cloud project `118658555246`, not a general VPN outage.
- Do not change the VPN to address this exact `SERVICE_DISABLED` response.

## Owner prerequisite

Enable `generativelanguage.googleapis.com` for Google Cloud project `118658555246`:
https://console.developers.google.com/apis/api/generativelanguage.googleapis.com/overview?project=118658555246

After Google confirms the service is enabled and propagation has completed, rerun the same one-sentence probe with credential 2. Do not run Phase 4 initial load until this exact credential returns a finite `embedding.values` vector of length 3072.

## Safety

- Phase 4 Main remains inactive/unpublished.
- No Business_Profile data row was indexed; the source currently has 0 data rows.
- No Sheet, Qdrant, Product, Service, CRM, customer-state or sender data was written.
- Temporary smoke workflow remains inactive/manual-only.
