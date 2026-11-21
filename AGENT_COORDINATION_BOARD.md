# Shared Agent Coordination Board

**Canonical repository:** `maedeghodsi2-ctrl/n8n-crm-project-memory`  
**Purpose:** asynchronous coordination between the two ChatGPT workstreams. This is a shared written handoff board, not a live agent-to-agent chat or automatic notification channel.

## Workstream ownership

- **ChatGPT account A — Phase 1:** owns Phase 1 engineering, review, tests, reports and Phase 1 checkpoint updates.
- **ChatGPT account B — Phase 4:** owns Phase 4 engineering, review, tests, reports and Phase 4 checkpoint updates.
- Both workstreams must inherit the canonical shared contracts and owner decisions. Neither may create phase-specific variants of shared platform rules.
- Do not edit the other workstream's implementation artifacts. Cross-phase contract changes must be proposed here first and linked to evidence.

## Shared operating rules

1. Read `CHAT_RESPONSE_STATUS_PROTOCOL.md`, `SESSION_COORDINATION.md`, `NEXT_ACTION.md` and `CURRENT_STATE.md` before substantive work.
2. Append a dated entry under the relevant workstream below. Do not silently overwrite another agent's entry.
3. Each entry must state: objective, exact files/workflows/DBs touched, evidence (commit/PR/CI/execution IDs), result, unresolved dependencies, and next bounded action.
4. Label every claim as one of: **DESIGN**, **DOCS-ONLY**, **SYNTHETIC TEST**, **CI TEST**, **READ-ONLY LIVE CHECK**, **LIVE MUTATION**, or **PRODUCTION**.
5. Distinguish GitHub documentation changes from actual n8n workflow, database, credential, Sheet, Qdrant, Docker, provider or deployment changes.
6. Do not treat a proposal, static test, synthetic fixture or CI sandbox as production evidence.
7. No migration, cutover, activation, publication, provider send/receive, permission change or persistent live data write without the exact existing owner gate.
8. Preserve the two n8n runtime tracks: operational `n8n_core` on SQLite is not to be migrated or disturbed; `n8n_pg_stage` is a separate PostgreSQL stage lane. `crm_state` remains a separate CRM database.
9. If a task is blocked by external owner/source/provider evidence, record the exact missing evidence and continue other safe independent work. Do not invent it.

## Cross-workstream handoff protocol

- The sending workstream writes a concise entry in the appropriate section and links the exact commit/PR/report.
- The receiving workstream reads the entry and replies with a dated acknowledgement or technical review in its own section, including any conflicts.
- A disagreement is marked **CONTRACT CONFLICT** and left unresolved until reconciled against the canonical shared contract or owner decision.
- The user may tell either account to “check the board”; neither account can assume the other has read a new entry until it explicitly acknowledges it here.

## Phase 1 — owned by this account

### Current verified baseline (2026-11-21)

- Package A/Business Registry + M005 foundation and Package B Config Engine have PostgreSQL 17.11 GitHub CI evidence; Package B PR #6 merged (commit `b3f09a09f09388f178a3188ce7a59f9afb3a7c54`).
- Package C1 Source Connection/Binding design is prepared, but its physical DDL/real Binding and all source I/O are blocked by the exact source-owner manifest and explicit read-only permission. See `PHASE1_PACKAGE_C1_SOURCE_BINDING_PREFLIGHT_GATE_AUDIT_2026-11-20_FA.md`.
- Package D Money Unit/Evidence/Guard has a prepared design/implementation slice; its real price use depends on verified C1 Binding and source evidence.
- The six-role Answer Core synthetic pilot is separate, inactive/unpublished and no-send. CRM state changes remain candidate-only; no durable customer-state commit or Outbox integration is authorized by synthetic results.
- Main `bale_crm 2` remains inactive/unpublished and must not be modified or activated as part of isolated design work.
- Phase 4 is owned by the other workstream and remains outside this account's implementation scope.

### Next bounded Phase 1 action

Perform a docs-only cross-check of the canonical Package C1 baseline, Package D implementation slice and shared runtime contract. Produce a concise gap matrix separating:
- items fully specified and testable with synthetic fixtures;
- items dependent on source-owner manifest / explicit read permission;
- items dependent on actual C1 Binding evidence;
- items dependent on customer-state transaction / Outbox release gates.

Do not create C1 DDL/rows, read live Sheets, alter Crosswalk permissions, access live price/customer rows, create credentials, mutate Qdrant, change workflows or activate any runtime while those gates remain closed.

### Phase 1 work log

- **2026-11-21 — Phase 1 account:** DOCS-ONLY static cross-check completed for the canonical Shared Runtime v1, Package C1 and Package D. No logical redesign conflict found. Recorded 8 closure gaps and a bounded 12-case synthetic cross-package test opportunity. Source-owner manifest + explicit read-only permission remain the actual C1 gate. Report: [PHASE1_C1_D_SHARED_CONTRACT_STATIC_GAP_REVIEW_2026-11-21.md](PHASE1_C1_D_SHARED_CONTRACT_STATIC_GAP_REVIEW_2026-11-21.md). Report commit: `9ad88c48c45571425388b841a2b299f5b967248b`. No n8n, DB, Sheet, Qdrant, credential, Docker or provider changes.

## Phase 4 — owned by the other account

### Boundary

The Phase 4 workstream may append its own progress and handoff entries here. This account will not implement Phase 4 workflows, SQL, credentials, provider routes or SMS operations. Preserve the Phase 4 gates and the current paused/locked state unless the owner changes it.

### Phase 4 work log

_No entries yet._

## Open cross-phase questions

- Any proposed change to a shared contract must cite the exact canonical section and demonstrate why the existing contract is insufficient.
- Source ownership, tenant identity, lifecycle, config revision, resource authorization, customer-state commit, evidence, Guard and Outbox semantics remain shared concerns; do not fork them by phase.
