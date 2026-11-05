# Groq Credential Smoke Test — 2026-11-05

## Purpose

Verify whether Groq model nodes inside the current n8n instance can return a real inference response after the user corrected the local network/VPN issue. This is a tiny synthetic smoke test, not a response-quality or throughput benchmark.

## Safety and workflow boundary

- Main workflow: `bale_crm 2` (`5JoiNHqrA5YFLnYS`) remained unchanged at version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, 70 nodes, inactive, `activeVersionId=null`.
- No real customer input, live message, sender, Sheet, CRM, or Qdrant operation was used.
- No API key secret was retrieved, displayed, or modified.
- Temporary workflow: `TEMP - Groq Credential Smoke Test` (`lTrzpy8mTuNLvcxP`). It was expanded only for tiny one-prompt model checks, with independent branches that continue after per-credential errors.
- After all tests, the temporary workflow was restored to the original 14-node baseline and read back as inactive. Final restored draft version: `ffa3d0b8-d6d5-4d4e-acbe-3a5ae93f70e2`.

## Test method

Each credential was given the synthetic prompt:

> Reply exactly OK and nothing else.

Model: `openai/gpt-oss-120b`; temperature 0; small output cap. Customer State and Service Evidence were additionally checked on the exact GPT-OSS-120B model configured in the main workflow (execution 4208). Earlier temporary baseline checks used GPT-OSS-20B for those two roles, so execution 4208 is the authoritative model-match confirmation for those credentials.

## Results

**28 distinct Groq credentials tested: 8 returned `OK`; 20 returned HTTP 400 `organization_restricted`. No credential returned the previous Cloudflare/network HTTP 403 in these executions.** The requests are reaching Groq; the failures below are provider-reported organization restrictions, not rate-limit (429) responses.

### Successful credentials (8)

| Credential label | Assignment at test time | Result |
|---|---|---|
| `Groq account` | Main workflow legacy model nodes | PASS — `OK` |
| `task generator` | Main workflow task-generation model | PASS — `OK` |
| `qrok product api` | Main workflow product-related model | PASS — `OK` |
| `qrok crm api` | Main workflow CRM-related model nodes | PASS — `OK` |
| `qrok service api` | Main workflow service-related model | PASS — `OK` |
| `Groq CRM Dependency Check` | Main workflow dependency-check model | PASS — `OK` |
| `Groq Resolution Agent` | Main workflow resolution model | PASS — `OK` |
| `filter builder` | Not assigned to a model node in `bale_crm 2`; available in credential inventory | PASS — `OK` |

### Organization-restricted credentials (20)

| Credential label | Assignment at test time | Result |
|---|---|---|
| `Customer State` | Dedicated response role | FAIL — HTTP 400 `organization_restricted` |
| `Groq - CRM Questions` | Dedicated response role | FAIL — HTTP 400 `organization_restricted` |
| `Groq - Product Evidence` | Dedicated response role | FAIL — HTTP 400 `organization_restricted` |
| `Groq - Service Evidence` | Dedicated response role | FAIL — HTTP 400 `organization_restricted` |
| `Groq - Response Strategy` | Dedicated response role | FAIL — HTTP 400 `organization_restricted` |
| `Groq - Response Writer` | Dedicated response role | FAIL — HTTP 400 `organization_restricted` |
| `grok n1`–`grok n14` | Not assigned to a model node in `bale_crm 2` | FAIL — HTTP 400 `organization_restricted` each |

The exact provider error was:

```json
{
  "error": {
    "message": "Organization has been restricted. Please reach out to support if you believe this was in error.",
    "type": "invalid_request_error",
    "code": "organization_restricted"
  }
}
```

## Execution evidence

| Execution | Test | Outcome |
|---|---|---|
| `4203` | Initial Customer State smoke | HTTP 400 `organization_restricted` |
| `4204` | Six dedicated response-role credentials | 6/6 restricted |
| `4205` | Seven other credentials used in `bale_crm 2` | 7/7 PASS |
| `4206` | Fifteen credentials unassigned from `bale_crm 2` | 1/15 PASS (`filter builder`); 14/15 restricted |
| `4208` | Customer State and Service Evidence at exact main model GPT-OSS-120B | 2/2 restricted |

Execution 4207 stopped early because the first original branch did not yet have continue-on-error enabled; it is not counted as a test result. Execution 4208 repeated the exact-model checks with all role branches configured to continue independently.

## Interpretation

1. n8n-to-Groq request connectivity is restored sufficiently for authenticated model calls to reach Groq and receive structured provider responses.
2. The six dedicated response-role credentials currently assigned in `bale_crm 2` are not usable for inference while their organizations return `organization_restricted`.
3. Seven other credentials already used by legacy/main-workflow model nodes work for this small GPT-OSS-120B prompt.
4. Of the 15 credentials not assigned to a model node in `bale_crm 2`, only `filter builder` passed; `grok n1`–`grok n14` returned organization restrictions. Note that `grok n1` is referenced by another workflow outside `bale_crm 2`.
5. These results do not establish exact RPM/TPM/TPD limits, stable throughput, long-context performance, or Persian answer quality. Those require separate usage/limits capture and controlled benchmarks.

## Required next actions

- T-465: verify account/organization identity and account-specific model/limit status for each credential; resolve or replace the 20 organization-restricted credentials before assigning them to production model nodes.
- T-466: instrument each LLM call for prompt/completion/total tokens, latency, status, retry, and available rate-limit/usage metadata.
- T-467: profile the full workflow estate and overlapping workload before selecting role count, model split, or concurrency.
- Keep `bale_crm 2` inactive and unchanged until the credential mapping and response-path candidate pass their integration gates.
