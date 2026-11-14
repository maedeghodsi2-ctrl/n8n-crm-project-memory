# n8n Dual-Environment and Failover Design — Draft

**Date:** 2026-11-14  
**Status:** RECOMMENDED DESIGN / OWNER INPUTS AND IMPLEMENTATION GATES OPEN  
**Scope:** Protect the currently running n8n environment while preparing a separate recoverable environment and a controlled failover path. This is a design document only.  
**Authoritative baseline:** Current production A remains untouched and authoritative until a separately approved cutover.

## 1. Required outcome and non-negotiable constraints

The owner requires two environments that can be kept in sync and provide an alternate route, without interrupting the currently running agent. Local CPU/RAM are constrained.

The design must therefore:
- keep current production A running and unchanged during architecture, provisioning, rehearsal, and evidence collection;
- place B on a separate physical host/VPS for actual host-failure resilience;
- prevent A and B from independently consuming the same business event or sending the same SMS;
- distinguish n8n's internal instance state from business/CRM operational state;
- preserve a recoverable source of truth and a tested rollback path;
- fail closed when state ownership, provider permission, consent, or send outcome is uncertain.

An absolute zero-interruption guarantee cannot be made before the full path has been rehearsed. The first milestone is **no change to A while B is designed and prepared**, not an untested live failover promise.

## 2. Important architecture distinctions

### 2.1 Queue Mode is not two-environment replication

n8n Queue Mode is one logical n8n deployment: a Main receives triggers and schedules, Redis holds queued execution IDs, and Workers execute jobs against the same PostgreSQL database. Main and Workers must use the same n8n version and the same encryption key. n8n explicitly does not support distributed Queue Mode over SQLite.

Queue Mode is a scale-out execution model. It does not synchronize two separate n8n databases, workflows, execution histories, or credentials between independent environments.

### 2.2 Multi-main is not a general-purpose second-site replica

n8n Multi-main HA is an Enterprise feature within Queue Mode. Multiple Main processes participate in one logical deployment and share PostgreSQL and Redis with leader election. It does not turn two separately administered databases or two independently active n8n installations into a safe active-active pair.

Do not assume this feature is available until the exact n8n plan/license is confirmed.

### 2.3 Import/export is a snapshot, not continuous synchronization

n8n entity export/import can support a controlled migration or restoration exercise, but it is not live bidirectional replication. It also does not remove the need to verify imported workflows, credentials, Data Tables, binary handling, and execution history.

The existing 2026-11-11 export and cold volume archive are local recovery snapshots; they are not live synchronization and are not yet proven restore points.

## 3. Recommended topology

### Environment A — current production (protected)

- Existing host and current `n8n_core` deployment remain in service.
- Current SQLite database and persistent volume remain authoritative for n8n's internal state.
- No stop, restart, image upgrade, Compose edit, DB switch, Redis/Worker deployment, workflow edit, credential change, or trigger change during B's preparation.
- No second copy of production webhooks or schedules is activated.
- A remains the only active ingress and scheduler owner until an explicitly approved transition.

### Environment B — separate-host standby

- Provision on a physically separate VPS/host, not as a second full stack on the constrained local PC.
- Pin the same tested n8n release as A during the first rehearsal; do not combine environment failover with an untested version upgrade.
- Use its own n8n internal database and its own Redis if Queue Mode is selected for B.
- Keep B isolated: no public production webhook, no active production schedule, no provider POST, and no production report-poll path until a controlled failover is approved.
- Recreate or securely provision B's credentials through a secret-management process. Never commit API keys, SMS.ir secrets, database passwords, or raw encrypted credential exports to GitHub.
- Queue Mode may be evaluated for B as a single logical deployment using PostgreSQL + Redis. It is not a substitute for the shared business-state layer described below.

This gives independent host recovery without creating two active production writers.

## 4. Four synchronization planes — keep them separate

### Plane A — workflow and non-secret configuration

GitHub remains the durable, reviewable release source for workflow definitions, schemas, policies, runbooks, and versioned configuration that is safe to store as text.

Promotion should be one-way: development/review branch → reviewed release → B staging → production release. Production must not push unreviewed changes back into a release branch.

If the installed n8n plan supports native Source Control/environments, evaluate it. n8n's native source-control capability is plan-gated (Business/Enterprise). Otherwise use a controlled export/import process for sanitized workflow JSON and review diffs before import. This plane does not transport usable credential secret values.

### Plane B — credentials and cryptographic material

Credential values live in a secret manager or are recreated manually in B under a controlled procedure. GitHub contains references and setup instructions only.

For Main/Worker processes inside one Queue Mode deployment, the exact same `N8N_ENCRYPTION_KEY` must be configured for all processes. For a separate standby, choose and document a credential migration strategy before attempting to import encrypted credentials: either securely transfer the original key with the protected backup, or recreate credentials in B. Never assume encrypted credential exports will decrypt under an unrelated key.

SMS.ir Sandbox and Production keys, sender lines, and approvals remain environment-specific. A Sandbox credential or simulation never proves Production entitlement.

### Plane C — n8n internal instance state

Each independent environment has its own n8n internal database. Do not claim that A's SQLite execution history, internal Data Tables, credentials, or workflow runtime state is continuously mirrored to B.

A controlled snapshot restore/import may be rehearsed later, but it must be isolated and fully validated. The existing `n8n_migration_test` database needs a read-only inventory across all non-system schemas/relations before any further import attempt. Do not drop, truncate, recreate, or retry an import based only on a public-table count or a PowerShell array check.

### Plane D — business/CRM operational state

Business state that must survive a host failure must not depend solely on either n8n internal database or local Data Tables.

Recommended target: a separately provisioned, durable, access-controlled operational state service on a host/provider independent from A. It must be a new, explicitly named Phase 4/CRM state boundary; it must **not** reuse or modify the existing `crm_state` database. Its scope and schema must be approved before implementation.

At minimum, the external state contract should cover:
- durable inbound event/inbox record and provider event ID;
- ordered processing status and lease generation;
- outbound outbox item and stable business idempotency key;
- one durable Attempt per authorized send attempt;
- provider message reference and delivery-reconciliation state;
- consent/permission and business/provider authorization snapshot references;
- append-only audit evidence and operator adjudication for ambiguous outcomes.

Google Sheets can remain a governed business-source/configuration system; Qdrant remains a derived retrieval index. Neither should be treated as the authoritative transactional inbox/outbox or send-idempotency ledger.

Do not create a second operational database writer until the ownership and replication model is explicit. Preferred initial rule: one authoritative operational-state database shared by whichever environment currently holds the active-writer lease.

## 5. Ingress, schedules, ownership, and failover

### Normal operation

1. A single external ingress endpoint routes production traffic to A.
2. A receives the event and commits it to the durable inbox before acknowledging success.
3. One active scheduler/worker claims eligible work using a database-backed lease and monotonically increasing fencing generation.
4. A durable outbox row is created before dispatch. Each business action carries a stable idempotency key.
5. Immediately before an external side effect, the sender revalidates that its lease generation is current and that consent, source, provider line, message class, template, and release gates still pass.
6. Provider outcomes that are ambiguous remain `unknown`; they must not be blindly resent. Reconcile provider evidence or require operator review.

### Failover to B

1. Detect A failure through an external health check; do not infer failure from a single transient timeout.
2. Stop routing new ingress to A and wait for the documented lease/timeout boundary.
3. Atomically acquire the active-writer lease in the operational state service with a strictly greater fencing generation.
4. Confirm B's source/config version, provider authorization, consent state, and inbox/outbox backlog.
5. Route ingress to B. Enable exactly one scheduler/dispatcher owner.
6. B resumes only unclaimed or safely reclaimable work. Existing Attempts with unknown provider outcome remain held for report reconciliation/operator decision.
7. A, if it returns, must be fenced from claiming, scheduling, or sending until a deliberate failback procedure completes.

If the durable state service or fencing check is unavailable, both environments must fail closed for outbound SMS. Availability is not more important than preventing duplicate or unauthorized customer messages.

### Delivery semantics limitation

A database lease prevents two valid workers from owning the same current generation, but it cannot by itself guarantee exactly-once delivery across an external SMS provider. If SMS.ir does not provide a usable idempotency token for the exact endpoint, a timeout after provider acceptance can be ambiguous. In that case preserve the Attempt as unknown, query the permitted report endpoint when entitled, and otherwise require manual adjudication. Never equate HTTP timeout with send failure.

## 6. SMS.ir release boundary remains separate

The architecture does not authorize any provider action.

Keep unchanged:
- all Phase 4 workflows inactive;
- all four SMS.ir Sandbox/Production POST/GET nodes disabled;
- manual send authorization false;
- no real contacts or live customer data in synthetic acceptance;
- Sandbox reports are not expected to be stored by SMS.ir, so do not add a Sandbox report-GET test;
- Production report entitlement, retention/latency, and rate/poll constraints must be supported by account-specific evidence;
- STOP/consent and the current finalized inbound keywords remain governed by the existing Phase 4 policy.

Only after the real-evidence gates are satisfied may a separate owner-approved release plan consider any live provider request.

## 7. Decision gates and acceptance criteria

### Gate A — owner/environment facts

Before selecting the final topology, establish:
- exact n8n plan/license (Community, Business, or Enterprise);
- whether a separate VPS/host is available and its CPU/RAM/storage/network budget;
- where the public ingress/DNS/load-balancer control will live;
- acceptable Recovery Point Objective (RPO) and Recovery Time Objective (RTO).

No infrastructure change is made by resolving these facts.

### Gate B — read-only staging reconciliation

Inspect `n8n_migration_test` read-only across every non-system schema, table, relation, and n8n migration ledger. Record the result. If any unexpected objects/rows exist, stop and investigate. Only a demonstrably empty or understood isolated target may be considered for a separately approved rehearsal. Leave `crm_state` untouched.

### Gate C — isolated B build

Provision B on the second host with no production ingress, schedules, sends, or customer side effects. Validate DNS/TLS, backup/restore, secret provisioning, pinned n8n version, and access boundaries.

### Gate D — operational state and fencing

Approve and test the external state schema, inbox/outbox, unique constraints, leases, fencing, idempotency, Attempt transitions, and audit path using synthetic events only. Demonstrate:
- one event is committed once despite duplicate ingress;
- only one worker can hold a valid lease;
- an expired/stale worker cannot finalize or send;
- a newer generation can safely reclaim eligible work;
- an ambiguous send is not automatically retried;
- if state storage is unavailable, outbound work is blocked.

### Gate E — failover rehearsal

Use synthetic traffic and a reversible test route. Demonstrate A→B takeover, stale-A fencing, B recovery, backlog replay/deduplication, and controlled failback. Record measured RPO/RTO. Do not use customer traffic or real SMS during this gate.

### Gate F — production transition

Requires explicit owner approval after all prior gates have evidence. Treat production transition as a separate change window and release. Keep current A's storage intact for rollback. No automatic active-active mode by default.

## 8. Immediate next actions

1. Resolve Gate A's first required fact: whether a physically separate VPS/host is available for B. This is the main architecture fork because another local copy would not protect against local hardware failure and may overload the current machine.
2. Once the second-host decision is known, confirm the n8n plan/license and choose either a single-main Queue Mode standby or an Enterprise Multi-main architecture only if its shared-state topology is actually intended.
3. Perform the read-only `n8n_migration_test` inventory; do not resume entity import yet.
4. Keep the existing Phase 4 SMS.ir and Google Sheets gates unchanged until their independent evidence is available.

## 9. Official n8n references reviewed (2026-11-14)

- Queue Mode: https://docs.n8n.io/hosting/scaling/queue-mode/
- Multi-main: https://docs.n8n.io/hosting/scaling/queue-mode/#multi-main-setup
- Source Control / Environments: https://docs.n8n.io/source-control-environments/
- Database configuration: https://docs.n8n.io/hosting/configuration/supported-databases-settings/

These references describe n8n product capabilities; they do not establish the owner's current plan entitlement, provider account permissions, or the health of the local deployment.


## Owner constraint update — no VPS or second machine available (2026-11-14)

The owner clarified that no VPS is available now and the second computer/system is not accessible. This supersedes separate-host provisioning as an immediate implementation step.

### Current operating decision

- Keep Environment A as the only active environment and sole live n8n installation.
- Defer building/provisioning Environment B until a second host becomes available. Do not block Phase 4/SMS.ir work on that future resource.
- Do not create a second full n8n stack, Redis, or another database-backed runtime on the same constrained local PC merely to claim two environments exist. It would compete with the running agent and would not protect against host failure.
- Do not enable duplicate production webhooks, schedules, SMS sending, or report polling.
- Preserve the future two-environment design as a later release target, not a current implementation claim.

### Owner-provided live runtime observation (2026-11-14)

Read-only PowerShell output supplied by the owner:
- n8n_core — docker.n8n.io/n8nio/n8n:2.45.7, status Up 15 hours;
- crm-postgres — postgres:17-alpine, status Up 15 hours (healthy);
- qdrant — qdrant/qdrant, status Up 15 hours;
- /home/node/.n8n/config exists and contains an encryptionKey property.

The secret value was not read, copied, or recorded. This confirms the key property exists in the current config; it does not verify the actual key value, credential decryption, backup integrity, or restore success. This is a point-in-time observation only.

### What is feasible now

1. Continue Phase 4 independent synthetic/no-send validation and provider-evidence preparation on the current n8n instance.
2. Keep all Provider HTTP nodes and production paths locked; no real SMS or Production report lookup is authorized by this update.
3. Preserve workflow definitions, contracts, test evidence, and runbooks in the canonical GitHub repository.
4. Protect existing local backups and plan a non-disruptive, consistency-verified backup/restore exercise. The 2026-11-11 snapshots are not live synchronization and remain unverified as restore points.
5. Do not stop/restart n8n, edit Compose, migrate SQLite, touch crm_state, or deploy Queue Mode/Redis/Workers under this constraint.

### Current architecture label

The honest current state is single-host / single-active-instance with documented recovery design, not high availability and not dual-environment failover. Future second-host deployment remains deferred, not cancelled.
