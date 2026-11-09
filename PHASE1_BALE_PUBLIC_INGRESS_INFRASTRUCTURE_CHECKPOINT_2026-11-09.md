# Phase 1 — Bale public ingress infrastructure checkpoint (2026-11-09)

## Scope and safety
- Canonical workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`.
- Last verified before the infrastructure restart: 79-node draft, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished. No publication or activation was requested or performed in this checkpoint.
- Do not call Bale `setWebhook`, do not publish/activate the workflow, and do not send real messages until the durable inbox/outbox and identity gates below are complete.
- The existing webhook node still acknowledges immediately (`onReceived`; it does not yet commit the inbound event to PostgreSQL before returning success. That is not acceptable for live event acceptance.

## Tailscale Funnel
- Windows Tailscale CLI version: 1.102.2.
- A previous foreground Funnel process (PID 16304, command line `tailscale.exe funnel 5678`) exposed a root handler mapping `/` to `http://127.0.0.1:5678`.
- After confirming the PID/command line, only that Funnel process was stopped. Both `tailscale funnel status --json` and `tailscale serve status --json` then returned empty objects `{}`.
- A background path-scoped Funnel was started with:
  ```powershell
  tailscale funnel --bg --https=443 --set-path=/webhook/bale-crm-inbound-7c249380f5a5cbe4872cae0f34f64bc1 http://127.0.0.1:5678
  ```
- Funnel and Serve status JSON both showed HTTPS 443 and exactly one configured handler:
  `/webhook/bale-crm-inbound-7c249380f5a5cbe4872cae0f34f64bc1` → `http://127.0.0.1:5678`.
- No root `/` handler appeared in that configuration.
- Provider-side (Bale infrastructure) reachability has not been independently proven. The URL was tested from the user's Windows host only.

## Docker / n8n reverse-proxy configuration
- Compose file: `D:\automation_project\docker-compose.yml`.
- Backup created before editing: `D:\automation_project\docker-compose.yml.backup_20261109_020656`.
- Replaced deprecated `WEBHOOK_URL` with:
  - `N8N_WEBHOOK_URL=https://desktop-60tp8ff.tail10f800.ts.net/`
  - `N8N_PROXY_HOPS=1`
- Kept `N8N_EDITOR_BASE_URL=https://desktop-60tp8ff.tail10f800.ts.net/` unchanged.
- `docker compose config --quiet` passed.
- Recreated only the n8n Compose service with `docker compose up -d --no-deps --force-recreate n8n`; PostgreSQL and other services were not recreated.
- After restart, the n8n container was running image `docker.n8n.io/n8nio/n8n:2.45.7`.
- Direct container inspection verified:
  - `N8N_WEBHOOK_URL` exact expected value — true
  - `N8N_PROXY_HOPS=1` — true
  - deprecated `WEBHOOK_URL` absent — true
- Local checks after restart: `http://127.0.0.1:5678/healthz` returned HTTP 200; local root returned HTTP 200.
- A PowerShell verification branch reported a false failure due to its string matching check; a subsequent exact array-membership check passed for both new variables and confirmed the old variable absent. No configuration rollback was needed.

## Public route probes performed before the n8n restart
From the user's Windows host, before the n8n container recreation:
- `https://desktop-60tp8ff.tail10f800.ts.net/` → HTTP 404.
- `/rest/settings` → HTTP 404.
- `/assets/index-D7nkGiQA.js` → HTTP 404.
- Exact dedicated path with GET → HTTP 200 and n8n HTML application shell (the workflow was inactive/unpublished; this was not a production webhook execution).
- A descendant path ending in `/extra` also returned HTTP 200 with the application shell, consistent with the path-prefix handler forwarding that path to n8n. It does not establish a functioning UI because root-relative assets/API paths were not routed.
- These probes must be repeated after the container restart. Current post-restart Funnel persistence and public-route status remain unverified.

## Remaining prerequisites before live Bale registration
1. Repeat `tailscale funnel status --json` and the public GET probes after restart; confirm only the dedicated path remains configured and root/REST/static paths remain unavailable.
2. Reconfirm the main workflow remains inactive/unpublished after the n8n restart.
3. Read-only verify the actual Bale bot identity/provider account ID and the provider-specific webhook registration/authentication contract. Do not assume Telegram semantics; do not run polling and webhook simultaneously for the same bot.
4. Replace provisional `channel_account_id=bale-primary` with a verified account mapping.
5. Resolve approved identity mapping `Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID`, physical Customer_State duplicate-column precedence, AD meaning, BD/BE consent semantics, and canonical event append shape.
6. Obtain explicit approval for isolated synthetic DDL/write target. Create distinct migration and least-privilege runtime roles; never use bootstrap/superuser `crm_app` for normal workflow writes.
7. Implement atomic durable inbox acceptance, scoped idempotency and payload-conflict handling, commit-before-ack response, worker/lease recovery, and outbound outbox/reconciliation before live use.
8. Run only already registered dependent scenarios (D01/D06/D07, E06, F02, G01–G03) when prerequisites are met. Do not add test IDs or repeat green suites. F01/F03 remain blocked by the frozen baseline/scope conflict.

## Persistence boundary
The design-only document `PHASE1_BALE_DURABLE_INBOX_OUTBOX_DESIGN_2026-11-09.md` remains the proposal. No PostgreSQL application DDL, schema, table, role, function, transaction, row, Sheets write, Qdrant mutation, Bale webhook registration, inbound live message, or outbound send was performed in this infrastructure checkpoint.


## Post-restart verification — 2026-11-09 (user-provided PowerShell output)
- After the n8n service recreation, `tailscale funnel status --json` and `tailscale serve status --json` both still show HTTPS 443 with exactly one handler:
  `/webhook/bale-crm-inbound-7c249380f5a5cbe4872cae0f34f64bc1` → `http://127.0.0.1:5678`.
- Post-restart public GET probes from the user's Windows host:
  - public root `/`: HTTP 404
  - `/rest/settings`: HTTP 404
  - `/assets/index-D7nkGiQA.js`: HTTP 404
  - exact webhook path: HTTP 200, `text/html; charset=utf-8` (n8n HTML shell; not an execution because this was GET and the webhook node is POST)
  - webhook descendant `/extra`: HTTP 200, `text/html; charset=utf-8`; path-prefix forwarding is confirmed. Do not infer that the workflow was invoked.
- Therefore the background Funnel config persisted across n8n restart; the old foreground command `tailscale funnel 5678` must NOT be re-run. No open foreground PowerShell session is needed to maintain the configured background handler.
- Assistant-side n8n MCP read-only workflow search for `bale_crm 2` returned an internal tool error during this continuation. Direct n8n connector availability is therefore **not currently confirmed**; this error is separate from Tailscale Funnel status.
- User's local n8n health checks after restart: `/healthz` HTTP 200 and local root HTTP 200. Container remains running on n8n 2.45.7. Exact env checks pass for `N8N_WEBHOOK_URL` and `N8N_PROXY_HOPS=1`; deprecated `WEBHOOK_URL` is absent.
- Post-restart workflow active/unpublished state has not been re-read successfully through MCP in this continuation. Last confirmed prior state remains inactive/unpublished; do not publish/activate or register the Bale webhook until state is re-read and all durable inbox/outbox gates pass.


## n8n MCP connectivity restored — 2026-11-09
- After the user started foreground command `tailscale.exe funnel 5678`, n8n MCP became reachable again. The previous identical read-only tool calls had returned internal errors before this command.
- Read-only workflow search succeeded: `bale_crm 2` found at ID `5JoiNHqrA5YFLnYS`, `active=false`, available in MCP.
- Full workflow detail read succeeded:
  - 79 nodes; current draft `29891f5a-6702-43e5-a485-e6567da7a465`
  - `active=false`, `activeVersionId=null`
  - Bale inbound/outbound adapter nodes are present.
  - Trigger production URL resolves to `https://desktop-60tp8ff.tail10f800.ts.net/webhook/bale-crm-inbound-7c249380f5a5cbe4872cae0f34f64bc1`
  - Trigger still responds immediately with `Workflow got started.`; durable commit-before-ack is not implemented.
- Current foreground Funnel command proxies the entire n8n root to port 5678. It was enough to restore MCP tool connectivity, but it exposes the n8n editor/API surface to the public internet (authentication may still be required); do not treat this as an acceptable permanent exposure.
- Keep the foreground terminal open only while MCP access is needed for this current work. Before leaving the instance unattended, replace the root handler with an appropriately restricted ingress/access pattern. The earlier path-scoped webhook route alone did not restore MCP connectivity.
- No workflow mutation, publication, activation, webhook registration, or message send occurred during the read-only connectivity check.


## Synthetic webhook ingress verification — 2026-11-09
- User's Windows-host HTTPS POST to the test URL was accepted in n8n test mode. Stored execution **4689** completed SUCCESS, mode `manual`/test trigger, and persisted the expected JSON body: `update_id=990000001`, synthetic group chat `chat.id=-990000001`, text `CONNECTIVITY TEST`. This proves the configured HTTPS/Funnel route from the user's host, the webhook-test URL, and HTTP POST/body parsing. It does not independently prove reachability from Bale's provider infrastructure. The first malformed curl request got HTTP 422 before a valid JSON request was sent; this did not mutate the workflow.
- A separate controlled synthetic manual execution **4690** was submitted through n8n MCP using the same synthetic group payload. It completed SUCCESS. Run data contains:
  - `Bale Inbound Webhook`: success, 1 output item
  - `Normalize Bale Ingress`: success, 0 output items
  - No later nodes ran; therefore no Identify Business, CRM lookup, LLM/model, response builder, or Bale sender was invoked.
- Final live read-back: `bale_crm 2` remains 79 nodes, draft `29891f5a-6702-43e5-a485-e6567da7a465`, `active=false`, `activeVersionId=null`. No workflow graph edit occurred in these tests.
- **Test interpretation:** test-mode POST reception and safe rejection of a group update are PASS for this narrow path. This does not validate Bale provider registration, real private-message handling, identity mapping, durable persistence, outbound send, or production-mode delivery.
- Do not ask the owner to repeat the synthetic request. Do not send a private test message to the live bot or register `setWebhook` yet: the current immediate-ack webhook lacks commit-before-ack durable PostgreSQL inbox/outbox. Keep main inactive/unpublished.
