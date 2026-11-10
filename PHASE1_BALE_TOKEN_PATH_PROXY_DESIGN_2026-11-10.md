# Phase 1 — Bale Token-in-Path Isolation Proxy Design

**Date:** 2026-11-10  
**Status:** Architecture only. No proxy container, source code, Docker Compose change, secret file, credential or provider request was created.  
**Purpose:** Keep Bale's bot token out of n8n workflow parameters, execution data, request-node errors and logs.

## 1. Problem verified against installed n8n node schema

The linked n8n instance exposes:
- `n8n-nodes-base.httpRequest` version 4.5;
- `n8n-nodes-base.code` version 2;
- HTTP Request auth credential types for header/query/body/custom auth, but no dedicated credential field for injecting a secret into a URL path;
- response options `responseFormat`, `fullResponse` and `neverError`;
- Code node runs in a sandbox without `require` or network access.

Bale's getUpdates endpoint uses a URL path containing the bot token. Putting the token directly into the HTTP Request URL expression—even when its source is an n8n variable or secret expression—risks the resolved URL appearing in execution data, error text or diagnostics. This must not be assumed safe without a proven masking behavior.

## 2. Recommended topology

Use a tiny internal-only proxy service on the same private Docker network as n8n:

```text
n8n Poll Adapter
  HTTP Request (URL contains no secret)
       |
       | http://bale-poll-proxy:8080/v1/getUpdates
       | query: offset, limit, timeout
       v
bale-poll-proxy (private Docker service, no published host port)
  reads /run/secrets/bale_bot_token
  constructs upstream URL internally
  GET https://tapi.bale.ai/bot<TOKEN>/getUpdates
       |
       v
Bale API
```

The n8n workflow never receives the token and never constructs the upstream Bale URL. It receives only the HTTP status, safe response headers and raw response body from the proxy.

## 3. Proxy request contract

### Allowed route

`GET /v1/getUpdates?offset=<non-negative integer>&limit=<1..100>&timeout=<bounded seconds>`

- The proxy has a fixed upstream scheme/host/path template for the Bale getUpdates operation. No caller-controlled host, scheme, path, redirect destination or arbitrary method is accepted.
- `offset` must be a non-negative exact decimal string. The proxy validates it losslessly; it must not parse it through JavaScript Number.
- `limit` is restricted to 1–100.
- `timeout` is bounded by the approved poll lease/HTTP timeout budget. No unbounded long poll.
- Reject unknown query parameters and duplicate parameters.
- The response body is streamed/bounded and passed to n8n without JSON parse/re-serialization, preserving numeric lexemes such as `update_id`.
- Forward the upstream status code and a minimal allowlist of response headers (for example Content-Type). Strip hop-by-hop, Set-Cookie and diagnostic headers.

### Response behavior

- Return the upstream response bytes and status as received, after normal HTTP content decoding, without storing the body.
- If upstream transport fails before a response body exists, return a small sanitized proxy error with a stable error code. Never include the upstream URL or token.
- If the upstream body exceeds the configured response-size cap, abort and return a sanitized `response_too_large` error; n8n leaves safe_ack unchanged.
- Do not change `update_id`, remove unsupported updates or transform message payloads.
- Do not acknowledge, cache, retry or call getUpdates a second time inside the proxy. The durable poll cursor and retry policy remain in the database/n8n adapter.
- Do not automatically call getMe, getWebhookInfo, setWebhook or deleteWebhook. Those are separate owner-controlled diagnostics/cutover operations, not part of the polling route.

## 4. Secret handling

- Mount the new bot token as a Docker secret/file read-only into the proxy container only; never put it in environment variables, command arguments, workflow JSON, n8n credentials, node comments or Git.
- The host source file must live outside the Git repository with restrictive Windows ACLs. Do not reuse or copy the currently embedded main-workflow token; rotate it first.
- The proxy process reads the secret at startup (or via a controlled reload path), validates it is non-empty, and keeps it only in process memory. Never print the secret or URL.
- Proxy logs must contain only request ID, route name, response status, elapsed time, response byte count and sanitized error code. Do not log query strings, upstream URL, response body or authorization material.
- n8n execution output must contain only status, safe response body, and bounded metadata needed for parsing. Execution-data retention for raw getUpdates bodies must be minimized/disabled or otherwise governed; the durable journal is the canonical record.
- No host port is published. The proxy listens only on the private Docker network and is reachable only from the intended n8n service.
- The proxy must not expose a general-purpose forward-proxy, URL fetch or arbitrary path. This avoids turning it into an SSRF relay.
- Restrict outbound egress to the required Bale API host/port where the host firewall/network design allows it. TLS certificate verification remains enabled.

## 5. Container hardening requirements

The future Compose service should use:
- non-root UID/GID;
- read-only root filesystem;
- read-only Docker secret mount;
- `no-new-privileges`;
- all Linux capabilities dropped;
- no Docker socket mount;
- no host port binding;
- small CPU/memory limits and request/response timeouts;
- explicit private network membership shared with n8n only;
- a health check that checks local process/secret readability only and makes **no** Bale API request;
- bounded logs with rotation and no raw URL/body;
- immutable image/version pinning and reproducible build source.

Do not alter the existing n8n `docker-compose.yml` or network until its exact service/network names and backup/rollback plan are read from the live Docker project and the owner separately approves the Compose change.

## 6. n8n HTTP Request node configuration contract

The installed node schema is v4.5. The planned request should use:
- URL: internal proxy URL only, e.g. `http://bale-poll-proxy:8080/v1/getUpdates`;
- response format: `text`;
- full response: enabled so status code is explicitly inspected;
- never error: enabled only so non-2xx responses are routed through an explicit status check; it must not make HTTP failure look like Bale API success;
- bounded timeout below the poll lease expiry;
- no pagination feature (one provider page per lease generation);
- no auto-retry that could create a second getUpdates call under the same generation.

Exact parameter configuration must be validated against the installed v4.5 node type and a synthetic proxy/test endpoint before any provider call.

## 7. Lossless parser contract

The HTTP Request node outputs raw response text. A Code v2 node can parse the structure, but the default `JSON.parse` is not acceptable for control of potentially large integer IDs because it converts JSON numbers to JavaScript Number.

Implement a bounded import-free lossless JSON tokenizer/parser that:
- preserves every original numeric lexeme;
- identifies the exact `result[i].update_id` token;
- accepts only non-negative integer decimal tokens in the M003 `numeric(20,0)` range;
- rejects fractional, exponent, negative, null, string or missing Update IDs;
- sorts IDs numerically by decimal length then lexicographic order (no floating point conversion);
- emits canonical JSON with original numeric tokens intact, or a deterministic lossless representation whose hash and DB payload semantics are explicitly defined;
- limits nesting depth, token length, total page bytes, string length and total item count;
- never logs raw response text or malformed token;
- on parser failure, sends only page hash, item ordinal and sanitized error to Migration 006 `record_provider_poll_failure`.

A parse failure leaves the safe-ack cursor unchanged and fences the current poll generation. The operator's only initial disposition is `retry_same_offset` after a parser correction. The failure resolver cannot skip an Update ID.

## 8. Required synthetic validation before connection to Bale

All tests use a local mock server with synthetic token/payloads only.

1. Confirm the proxy reads the secret file and that the token never appears in n8n workflow JSON, execution data, logs, proxy logs or error output.
2. Confirm a valid mock Bale response is returned as raw text and a deliberately large `update_id` decimal lexeme is byte-for-byte unchanged.
3. Confirm non-2xx, timeout, invalid JSON and `ok=false` are returned as distinct sanitized outcomes and cannot enter the successful ack branch.
4. Confirm an oversized response is stopped without body logging or safe-ack advancement.
5. Confirm arbitrary host/path/method, duplicate query parameters, negative offset, limit 0/101, invalid timeout and malformed decimal offsets are rejected.
6. Confirm TLS validation is enabled and only the fixed Bale host is allowed upstream.
7. Confirm proxy crash/restart does not cache, acknowledge or lose a page; n8n repeats the same durable offset.
8. Confirm a failure record commit followed by lost response returns duplicate_noop on exact retry, and the old poll generation cannot issue another request or ack.
9. Confirm n8n's configured HTTP node returns full status + raw text, and execution-data settings do not store the raw page longer than explicitly approved.

## 9. Decision boundary

The internal proxy is the preferred first-PoC secret boundary if the installed n8n HTTP Request node cannot guarantee that a path token is never persisted. It is still a proposal, not a live implementation. Owner approval is required before changing the existing Docker Compose project/network or adding a service.

No bot token was read/copied/rotated. No proxy code/container/secret file was created. No Bale API call, Docker change, n8n workflow creation/edit/activation, database write, Sheet write or Qdrant write was performed.
