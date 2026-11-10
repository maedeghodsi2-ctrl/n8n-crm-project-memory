# Phase 1 — Separate Bale Poll Adapter n8n Workflow Design

**Date:** 2026-11-10  
**Status:** Architecture only. No n8n workflow was created, edited, executed, published or activated. No Bale API call or credential read occurred.  
**Scope:** Receive-only transport adapter for one verified Bale bot account. It does not answer customers, read Sheets/Qdrant, invoke LLMs, or send messages.

## 1. Design decision

Create a **new, separate, inactive n8n workflow** for Bale polling after the Migration 005/006 sequence, provider account, baseline and secret gates are approved.

Do not patch or reactivate the existing main workflow `bale_crm 2` (`5JoiNHqrA5YFLnYS`). That workflow is an unauthenticated early-ack webhook draft with a token embedded in the sender URL and no canonical database nodes. It remains inactive/unpublished and out of scope.

The receive adapter has exactly one responsibility: retrieve a bounded provider page, durably journal every well-formed Update ID through Migration 003, and only then advance the separate Migration 006 safe-to-ack watermark. It does not perform CRM customer-state work.

## 2. High-level topology

```text
Schedule Trigger
    |
    v
Claim one account poll lease (Migration 006)
    |
    +--> poller_busy / gap_hold / review_hold / disabled --> exit + bounded telemetry
    |
    v
Read safe_ack_update_id + lease_generation
    |
    v
Bale getUpdates(offset=safe_ack_update_id+1, limit<=100, timeout<lease)
    |
    v
Validate HTTP/API envelope and parse Update IDs losslessly
    |
    v
Normalize + sort by numeric Update ID + canonical hash
    |
    v
Loop one Update at a time
    |
    v
record_provider_update (Migration 003; one committed DB call per Update)
    |
    +--> non-durable error/uncertain commit --> stop page; no safe-ack advancement
    |
    v
Advance contiguous safe-ack prefix (Migration 006; owner + generation fence)
    |
    v
Release exact poll lease generation
    |
    v
Return counts/status only (no raw customer payload, token or full response)
```

A separate ordered provider-update worker remains responsible for Migration 003 batch processing and the canonical CRM inbox.

## 3. Proposed n8n node groups

Names are logical roles, not implemented node IDs.

### A. Scheduler and lease

1. **Schedule Trigger** — one bounded poll attempt per scheduled execution. No infinite loop inside one n8n execution.
2. **Build Poll Identity** — resolve only trusted deployment configuration: Business_ID, channel=bale and internal channel_account_id. These are not read from the provider payload.
3. **Claim Poll Lease** — call the Migration 006 claim API with a stable execution owner string, bounded lease duration and expected account scope.
4. **Lease Outcome Router**
   - `claimed`: continue with returned safe_ack_update_id, generation and next_offset.
   - `poller_busy`: exit as a successful no-op; another execution owns the account.
   - `gap_hold`, `review_hold`, `disabled` or account-not-verified: exit without a provider request and emit a compact alert.
5. **Lease Guard** — all later DB mutations carry the exact lease owner and generation. One page maximum per generation.

### B. Provider request

6. **Bale getUpdates** — use the owner-approved managed secret. Request:
   - offset = safe_ack_update_id + 1;
   - limit in the documented 1–100 range;
   - long-poll timeout shorter than the DB lease by an explicit safety margin.
7. Polling starts only after a separate owner-controlled getWebhookInfo inspection and receive-mode approval. The adapter does not call deleteWebhook or setWebhook automatically.
8. Require HTTP success, Bale API `ok=true`, and an array-valued result. An API-level `ok=false`, timeout, malformed envelope or transport error does not advance the safe-ack watermark.

### C. Lossless normalization and durable journaling

9. **Lossless Update Parser**
   - Preserve update_id as exact decimal text and validate it against the M003 numeric(20,0) range.
   - Do not stringify an unsafe JavaScript Number after JSON parsing. Use a lossless parser or preserve the original response text and its numeric token.
   - If exact decimal text cannot be preserved, record a protected page-failure event (request offset, page hash, item position and sanitized error), put the poll cursor in review_hold, and do not acknowledge the page.
10. **Normalize Update**
    - Keep provider account scope server-side.
    - conversation_id comes from message.chat.id.
    - platform_user_id comes only from message.from.id when present and valid.
    - provider_message_id comes from message.message_id.
    - provider_update_id comes from the exact update.update_id decimal string.
    - Keep chat.id and from.id separate. Never fall back from missing sender ID to chat ID.
    - Preserve unknown and unsupported Update types as canonical payload; do not drop an Update merely because it is outside current CRM scope.
11. **Canonical Hash** — hash deterministic canonical JSON for the complete Update and relevant routing metadata. Do not include local receive timestamp, random n8n execution ID or LLM-authored values.
12. **Numeric Sort** — order the bounded page by numeric Update ID for contiguous-prefix calculation. Do not use array order as ordering evidence.
13. **Loop / Journal One Update** — call Migration 003 record_provider_update once per item, in numeric Update ID order; each call must commit independently. Expected outcomes:
    - `accepted_new`: the immutable journal row is committed.
    - `duplicate_noop`: the existing row exactly matches.
    - `review_required` from record_provider_update: the original row and immutable payload-conflict evidence are committed; this holds M003 processing but is safe to provider-acknowledge after verifying that evidence.
    - A worker-created `review_required` for an unknown/unsupported event shape is already durable in the canonical journal; it is safe to provider-acknowledge while M003 remains held.
    - SQL error, uncertain commit, account disabled/unverified, invalid ID or inability to establish durable evidence: stop immediately and do not move the poll safe-ack watermark.
14. If some updates in the page commit and a later one fails, leave the safe-ack watermark unchanged. The next execution re-fetches the same offset; already committed rows return exact duplicate_noop.


### C.1 Protected parse-failure handling

A malformed/lossily parsed response is not converted to a made-up provider Update. The adapter calls the proposed Migration 006 `record_provider_poll_failure` API with only:
- account scope, lease generation and requested offset;
- SHA-256 of the exact response bytes;
- 1-based item ordinal (or NULL for response-level parse errors);
- allowlisted failure stage/code;
- optional SHA-256 of the malformed numeric token.

No raw response body, Update JSON, message text, URL, header or token is stored. The replay key includes lease generation, request offset, page hash, item ordinal and failure stage. A retry of the same failure call after an uncertain DB commit returns duplicate_noop even though the generation has been invalidated; it does not need to own the expired lease. A later attempt in a fresh generation is recorded as a new failure row. The poll cursor enters `review_hold`; safe_ack remains unchanged. The failure API clears the current lease and increments lease_generation atomically, so the failing execution is immediately fenced; it must not issue another provider request, attempt safe-ack or expect a successful lease release. Any later release call with the old generation is stale/no-op. A migrator-only resolve_provider_poll_failure operation with action retry_same_offset requires no active lease, the failure request offset to equal safe_ack_update_id+1, and no other unresolved failure at that offset before it clears the hold. It records the actor, reason, approval/evidence reference and exact failure row; if other failures remain, the cursor stays in review_hold. It only permits replay at the same offset after the parser/adapter correction is deployed. It does not advance or skip an ID. A numeric skip, where exact provider evidence establishes a missing range, uses only the combined M003+006 resolve_provider_ingress_gap resolver.

### D. Safe-ack and release

15. **Advance Poll Safe Ack** — only after all page items are known durable. Migration 006 verifies the entire contiguous numeric prefix exists in the provider journal. If a row is review_required due to provider_update_id_payload_conflict, the immutable provider_update_conflicts record must also exist. A review_required row from the M003 worker for an unknown event shape is eligible because its canonical payload is already durable; M003 processing stays held.
16. The API verifies the exact poll owner and lease_generation. A stale poller may have written idempotent journal rows after lease expiry, but it may never advance the poll cursor.
17. **Release Poll Lease** — exact owner + generation. If release fails due to n8n/DB timeout, the bounded lease expires; the next owner reads the durable cursor and repeats the same offset if needed.
18. **Return Summary** — emit only account key, page count, min/max numeric IDs, accepted_new/duplicate_noop/review_required counts, safe_ack_update_id, generation and outcome. Do not emit raw payload, message text, bot token or full request URL.

## 4. Separate ordered M003 worker

The poller does not dispatch Updates into CRM. A separate worker claims bounded account-wide ranges through Migration 003 and performs explicit event classification:

| Update class | Worker action | M003 outcome |
|---|---|---|
| Private text message, non-bot sender, valid chat.id and from.id | Call canonical accept_inbound_message (Migrations 002/004), then finalize | dispatched |
| Known unsupported event type or known out-of-scope event (group, channel, media, edited message, callback/payment, bot sender) | Do not call CRM answer path; record the explicit policy reason | ignored |
| Unknown but well-formed Update shape or missing/ambiguous participant identity | Do not dispatch; retain journal payload and set explicit error code | review_required |

Migration 003 finalize_provider_update already supports dispatched, ignored and review_required. The last outcome fences the current worker/batch and puts the provider processing cursor in review_hold. Operator resolution continues through the audited M003 hold API. The poll safe-ack watermark is intentionally independent: a fully journaled review event can be confirmed to Bale while the CRM processing worker remains held.

Unknown participant identity must remain review-only. Do not auto-create a Customer_ID, infer from chat.id, or fall back to a legacy Sheet User_ID.

## 5. Failure and recovery matrix

| Failure | Required action | Offset behavior |
|---|---|---|
| Bale HTTP/API error or timeout before a response body exists | Record compact telemetry; release/expire exact lease | Keep safe_ack_update_id unchanged; retry same offset |
| Malformed response body / unrepresentable Update ID | Record protected failure; failure API sets review_hold and fences current generation | Keep safe_ack_update_id unchanged; operator authorizes retry_same_offset after parser correction |
| Empty result array | Update telemetry; release lease | No change |
| Some journal calls committed, later call fails | Stop page; let next run replay exact page | No change; prior rows become duplicate_noop |
| review_required due immutable payload conflict, fully committed | Keep M003 processing held; continue page | May advance safe-ack through the durable conflict |
| review_required due unknown event shape, canonical payload committed | Keep M003 processing held; operator review later | May advance safe-ack |
| Missing numeric Update ID between known IDs | Set poll gap_hold; allow M003 to detect its matching processing gap | Stop before the missing ID |
| Uncertain DB commit | Re-read DB after a fresh lease; never infer commit from n8n timeout | Keep/advance only from verified durable state |
| Poll lease expires during long poll | Stale owner performs no further provider request and cannot advance; new owner reuses same offset | Stale generation fenced |
| Malformed/lossy Update ID | Protected page-failure record; failure API invalidates lease/generation; human/adapter review; never round | Keep unchanged until migrator authorizes retry_same_offset |
| Poller crashes after safe-ack DB commit but before next getUpdates request | Next owner sends same computed next_offset | That request confirms the durable page; no re-journaling loss |

A numeric gap may be skipped only by the coordinated migrator-only Migration 006 operation that advances both the M003 processing cursor and poll safe-ack watermark in one transaction with evidence, reason and approval. Never use a poll-only skip.

## 6. Security, privacy and secret handling

- The bot token must be rotated before release because the existing main draft embeds it in a sender URL.
- Bale's API URL format contains the token in the URL path. The future adapter must resolve the new token from an approved managed-secret reference and verify, on the installed n8n version, that the resolved URL is not persisted in workflow JSON, execution data, error logs or telemetry. Do not assume the token is masked without testing.
- Do not reproduce the token in this document, source, node comments, expressions, static data, logs or GitHub.
- Minimize n8n execution-data retention/capture for the raw getUpdates response. The database journal is the durable record; workflow output should contain only compact counts/IDs/status.
- No raw Update or message text is passed to LLM, Google Sheets or Qdrant by the polling workflow.
- Database functions use fixed search_path, bounded inputs, role-specific EXECUTE grants and account-scoped row locks. The workflow runtime must not receive table DML/DDL.

## 7. Deployment and activation boundary

1. Keep this workflow as a separate inactive draft until Migration 006 has been sequenced, authored, statically reviewed and validated in the disposable PostgreSQL 17 sandbox.
2. Verify the real Bale Bot ID through an owner-approved read-only getMe request and compare it to the trusted channel_accounts.provider_account_id for Business_ID A001 and internal key bale-primary.
3. Inspect getWebhookInfo using the owner-approved rotated secret; do not disable or overwrite a webhook automatically.
4. Owner approves polling mode, the exact bootstrap/cutover baseline, the migration sequence and managed-secret handling.
5. Run synthetic page, replay, conflict, gap, lease-expiry and two-poller tests in an isolated environment.
6. Only after these gates, perform a separately approved receive-mode cutover. The main bale_crm 2 workflow remains inactive/unpublished and unchanged during adapter build and rehearsal.

## 8. Existing gates and non-goals

- Keep Migrations 003/004 frozen and CI-green.
- Migration 005 remains reserved for owner-approved retention policy/purge. Migration 006 is provisional until the owner approves sequencing.
- The 45-scenario Spec 119 register remains frozen: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN. Poll parser-failure, safe-ack conflict evidence and dual-cursor gap resolution are implementation-rehearsal cases only; they are not new acceptance IDs. No new acceptance IDs.
- No real Bale call, credential read, webhook change, n8n workflow creation/edit/activation, live DB write, Sheet/Qdrant write, or customer message was performed by this design.
- Local Windows Docker execution remains separate from the GitHub Actions PostgreSQL/PowerShell CI evidence.


## 9. Lossless raw-response and poll-failure boundary

The linked n8n instance reports `n8n-nodes-base.httpRequest` version 4.5 and its node schema exposes `options.response.response.responseFormat='text'`, `fullResponse=true` and `neverError=true`. Use text mode so the response body reaches the Lossless Update Parser before any JSON.parse step; fullResponse exposes the HTTP status/headers, and neverError lets the workflow route non-2xx outcomes explicitly. The installed Code node is version 2 and runs in a sandbox without `require` or network access, so implement a bounded, import-free lossless JSON tokenizer/parser in JavaScript; do not rely on `JSON.parse` to preserve large integer tokens. Confirm body shape and error branches in a synthetic-only node test before live calls.

HTTP status, Bale API `ok` flag and response body are checked independently. A non-2xx, timeout, malformed response envelope or `ok=false` branch must never reach the successful journal/ack branch. When an HTTP error does not provide a body, emit compact telemetry and retry the same offset under a fresh lease; no raw token URL is included in the error output.

For a response body that exists but cannot be losslessly parsed, call Migration 006 `record_provider_poll_failure` with request offset, lease generation, page SHA-256, 1-based item ordinal (or NULL for response-level parse failure), allowlisted stage/code and optional hash of the malformed ID token. Store no response body, Update JSON, message text, URL, headers or token. The cursor enters `review_hold` and safe_ack remains unchanged. A migrator-only `resolve_provider_poll_failure(..., 'retry_same_offset', reason, evidence_reference)` marks the exact failure reviewed and clears the hold only after the parser/adapter fix is deployed; it does not change the offset. Any numeric skip must use the combined M003+006 gap resolver.

Bale's API embeds the token in its URL path, and the current HTTP Request node's credential schema has header/query/body auth options but no dedicated URL-path credential field. The preferred first-PoC design is an internal token-injecting proxy sidecar on the private Docker network; full service/secret/hardening contract: `PHASE1_BALE_TOKEN_PATH_PROXY_DESIGN_2026-11-10.md`. n8n calls a token-free internal endpoint; the sidecar reads the bot token from a Docker secret file, injects it into the upstream Bale path, forwards the raw response body/status, disables URL/path logging, limits response size and allows egress only to the Bale API host. It must not expose an inbound host port. A custom n8n node with a credential field is an alternative only if its code and execution behavior are reviewed. Directly resolving the token into the HTTP Request URL expression is not approved unless a synthetic test proves the resolved URL never appears in workflow JSON, execution data, node errors, logs or telemetry. Do not activate a poller before this secret boundary is proven.
