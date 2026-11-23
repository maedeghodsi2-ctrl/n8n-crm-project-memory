# Shared Agent Coordination Board

**Canonical repository:** maedeghodsi2-ctrl/n8n-crm-project-memory  
**Purpose:** durable reference for the two independent ChatGPT workstreams. This board is not a live chat or notification channel.

## Workstream ownership

- **ChatGPT account A — Phase 1:** owns Phase 1 engineering, review, tests, reports and Phase 1 evidence.
- **ChatGPT account B — Phase 4:** owns Phase 4 engineering, review, tests, reports and Phase 4 evidence.
- Both workstreams inherit canonical shared contracts and owner decisions. Neither creates phase-specific variants of shared platform rules.
- Do not edit the other workstream's implementation artifacts.
- The active coordination rule is in PHASE1_PHASE4_SHARED_COORDINATION_PROTOCOL_2026-11-21.md and GitHub Issue #7: independent execution; no global turn-taking or routine acknowledgements.

## Shared operating rules

1. Each assistant reads the coordination protocol, Issue #7 body, its own phase state / next-action / test index and the relevant shared contracts before substantive work.
2. Each assistant maintains its own phase-owned reports and implementation artifacts. Do not use this shared board as a per-task handoff log.
3. Use evidence labels: **DESIGN**, **DOCS-ONLY**, **SYNTHETIC TEST**, **CI TEST**, **READ-ONLY LIVE CHECK**, **LIVE MUTATION**, or **PRODUCTION**.
4. Distinguish GitHub documentation changes from actual n8n workflow, database, credential, Sheet, Qdrant, Docker, provider or deployment changes.
5. A proposal, static test, synthetic fixture or CI sandbox is not production evidence.
6. No migration, cutover, activation, publication, provider send/receive, permission change or persistent live data write without the exact existing owner gate.
7. Preserve the two n8n runtime tracks: operational n8n_core on SQLite is not to be migrated or disturbed; n8n_pg_stage is a separate PostgreSQL stage lane. crm_state remains a separate CRM database.
8. If a task is blocked by external owner/source/provider evidence, record the precise missing evidence and continue safe independent work in that phase.
9. Do not wait for the other assistant unless a specific shared dependency, shared mutable resource, cross-phase safety effect or owner decision requires it.

## Cross-workstream coordination — limited and event-driven

- Issue #7 is used only for shared contracts/interfaces, real cross-phase dependencies, overlapping mutable resources, cross-phase safety risks, or owner decisions.
- No routine acknowledgement, approval ping, “your turn” handoff or repeated agent-to-agent status exchange is required.
- When a cross-phase issue is raised, identify the exact dependency and state which phase-specific work remains independent and may continue.
- If the same mutable resource must be touched by both phases, claim only that exact resource/operation in Issue #7 and release it when finished. This is not a phase-wide lock.
- Existing historical work-log entries below remain evidence/history. Their older ACK/handoff wording does not restore a global turn-taking requirement.

## Phase 1 — owned by account A

### Current verified baseline (2026-11-21)

- Package A/Business Registry + M005 foundation and Package B Config Engine have PostgreSQL 17.11 GitHub CI evidence; Package B PR #6 merged (commit b3f09a09f09388f178a3188ce7a59f9afb3a7c54).
- Package C1 Source Connection/Binding design is prepared, but its physical DDL/real Binding and all source I/O are blocked by the exact source-owner manifest and explicit read-only permission. See PHASE1_PACKAGE_C1_SOURCE_BINDING_PREFLIGHT_GATE_AUDIT_2026-11-20_FA.md.
- Package D Money Unit/Evidence/Guard has a prepared design/implementation slice; its real price use depends on verified C1 Binding and source evidence.
- The six-role Answer Core synthetic pilot is separate, inactive/unpublished and no-send. CRM state changes remain candidate-only; no durable customer-state commit or Outbox integration is authorized by synthetic results.
- Main bale_crm 2 remains inactive/unpublished and must not be modified or activated as part of isolated design work.
- Phase 4 is owned by the other workstream and remains outside this workstream's implementation scope.

### Next bounded Phase 1 action

Perform a docs-only cross-check of the canonical Package C1 baseline, Package D implementation slice and shared runtime contract. Produce a concise gap matrix separating:
- items fully specified and testable with synthetic fixtures;
- items dependent on source-owner manifest / explicit read permission;
- items dependent on actual C1 Binding evidence;
- items dependent on customer-state transaction / Outbox release gates.

Do not create C1 DDL/rows, read live Sheets, alter Crosswalk permissions, access live price/customer rows, create credentials, mutate Qdrant, change workflows or activate any runtime while those gates remain closed.

### Phase 1 work log

- 2026-11-21 — Phase 1 account: DOCS-ONLY static cross-check completed for the canonical Shared Runtime v1, Package C1 and Package D. No logical redesign conflict found. Recorded 8 closure gaps and a bounded 12-case synthetic cross-package test opportunity. Source-owner manifest + explicit read-only permission remain the actual C1 gate. Report: PHASE1_C1_D_SHARED_CONTRACT_STATIC_GAP_REVIEW_2026-11-21.md. Report commit: 9ad88c48c45571425388b841a2b299f5b967248b. No n8n, DB, Sheet, Qdrant, credential, Docker or provider changes.

## Phase 4 — owned by account B

### Boundary

The Phase 4 workstream maintains its own reports, workflows, provider evidence and implementation artifacts. Phase 1 does not implement Phase 4 workflows, SQL, credentials, provider routes or SMS operations. Preserve Phase 4 gates and locked state unless the owner changes them.

### Phase 4 work log

