# Groq credential restriction smoke test — 2026-11-08

## Summary

- Workflow: `TEMP - Groq Credential Smoke Test` — `lTrzpy8mTuNLvcxP`.
- Workflow remains inactive/manual-only.
- Execution 4497 tested six assigned response-role credentials.
- Execution 4498 added spare credentials `grok n1` and `grok n2`.
- Result: **8/8 credentials returned `Organization has been restricted. Please reach out to support if you believe this was in error.`**
- Models tested: `openai/gpt-oss-20b` and `openai/gpt-oss-120b`.
- No DNS resolution failure, connection timeout or 429 rate-limit error was observed in these tests.

## Results

| Credential label | Model | Result |
|---|---|---|
| Customer State | GPT-OSS-20B | Organization restricted |
| Groq - CRM Questions | GPT-OSS-120B | Organization restricted |
| Groq - Product Evidence | GPT-OSS-120B | Organization restricted |
| Groq - Service Evidence | GPT-OSS-20B | Organization restricted |
| Groq - Response Strategy | GPT-OSS-120B | Organization restricted |
| Groq - Response Writer | GPT-OSS-120B | Organization restricted |
| grok n1 | GPT-OSS-120B | Organization restricted |
| grok n2 | GPT-OSS-120B | Organization restricted |

## Interpretation

The request reached Groq and received an explicit organization-level restriction message. This is not the same as a DNS/network failure and does not look like a model-unavailable or rate-limit response. Changing the VPN is not the supported fix for this exact message.

Groq's current Model Permissions documentation describes different, explicit model-block responses:
- Organization-level model permission block: `model_permission_blocked_org`.
- Project-level model permission block: `model_permission_blocked_project`.
These are controlled under Organization → Limits and Project → Limits. The smoke test did not receive those model-permission messages.

The underlying reason for the organization's restriction is **not known** from the n8n response. Do not infer a terms-of-service, billing or geolocation cause from this evidence alone. The correct next step is to inspect the Groq Console account/organization status and contact Groq Support using the request/error information available in their console.

## Remaining coverage

- Spare credentials `grok n3` through `grok n14` have not been tested.
- No credential was recreated, deleted or edited.
- No main workflow model mapping or credential assignment was changed.
- The smoke workflow remains inactive and uses synthetic prompt text only.

## Official references

- [Groq Model Permissions](https://console.groq.com/docs/model-permissions)
- [Groq Community — Restricted access](https://community.groq.com/t/restricted-access/1393)
