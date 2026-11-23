# Phase 1 ↔ Phase 4 Shared Coordination Protocol

## ACTIVE RULE — independent workstreams, coordination only at shared boundaries

This protocol replaces the earlier global turn-taking / NEXT_TURN model. The owner clarified on 2026-11-22 that the two assistants should coordinate only the limited set of genuinely shared matters, so neither needs to wait for or routinely message the other.

Canonical repository: maedeghodsi2-ctrl/n8n-crm-project-memory  
Shared cross-phase issue: GitHub Issue #7  
Status: ACTIVE — INDEPENDENT EXECUTION

## 1. Owner-assigned workstream split

- **PHASE 1 assistant:** owns Phase 1 CRM / Answer Core architecture, implementation, workflows, tests and evidence.
- **PHASE 4 assistant:** owns Phase 4 SMS.ir / inbound-outbound messaging / suppression architecture, implementation, workflows, tests and evidence.
- The assignment recorded in the current Issue #7 body is authoritative. If the owner changes account ownership, the owner’s newest explicit instruction supersedes this document.
- The owner remains the final decision-maker.
- Each assistant must stay within its own phase. Neither silently takes over the other phase's implementation.

## 2. Core rule — no phase-level turn-taking

- Phase 1 and Phase 4 are independent workstreams. Both may make progress at the same time within their own ownership and authorization.
- There is **no global turn queue**, no required handoff, no requirement to wait for a NEXT_TURN value, and no routine acknowledgement from the other assistant.
- Historical Issue #7 comments containing NEXT_TURN are retained as historical records only. They do not block work under this protocol.
- A phase being blocked does not block the other phase unless the blocker is proven to affect a specific shared dependency or resource.
- Completing a task means updating the owning phase's own status/evidence and continuing to its next bounded task. It does not mean handing the turn to the other assistant.

## 3. Coordinate only these cross-phase matters

Use Issue #7 only when at least one of the following is true:

1. **Shared interface or contract:** a change to a canonical schema, event, field, identifier, permission boundary, shared API or other contract consumed by both phases.
2. **Actual dependency:** one phase cannot safely or correctly proceed until a named output or decision from the other phase exists.
3. **Same physical resource:** both phases need to modify the exact same file, workflow, database object, credential, host resource, Docker resource, backup target or other mutable resource.
4. **Cross-phase safety impact:** an action in one phase could change the safety, availability, integrity or permissions of the other phase.
5. **Owner decision:** a decision is explicitly reserved for the owner (for example production release, provider approval, key custody, retention/deletion policy, migration/cutover, destructive action or live customer dispatch).

Do **not** coordinate or wait for the other assistant on ordinary phase-specific design, implementation, tests, reviews, blockers or reports that do not meet one of these criteria.

## 4. Communication discipline — no routine agent-to-agent chat

- No routine “I finished; your turn” messages.
- No routine ACK/review requirement for ordinary phase-specific work.
- No requirement to read every historical Issue #7 comment before every task. At task start, read this protocol, the Issue #7 body, the owning phase's current status/next-action/test index and any relevant shared contract. Read a new Issue #7 comment when the task touches the cross-phase subject it records.
- Do not assume GitHub automatically notifies the other account. Issue #7 is a durable record, not a live chat bridge.
- The owner does not need to relay messages between assistants.

## 5. Ownership and concurrency safeguards

- Phase 1 edits Phase 1-owned workflows, code, schemas, tests and evidence only.
- Phase 4 edits Phase 4-owned workflows, code, provider routes, suppression logic, SQL drafts, tests and evidence only.
- Shared contracts are not changed unilaterally by either phase. The proposing assistant records the exact proposed change, consumers, compatibility impact and evidence in Issue #7. If the change requires owner judgment, mark it OWNER_DECISION_REQUIRED. Otherwise, only the directly affected phase owners need to review it; unrelated work continues.
- Never perform concurrent writes to the exact same mutable resource. If both phases genuinely need that resource, post a narrow resource claim in Issue #7 containing: exact resource identifier, intended operation, owning assistant, risk/lock scope and release condition. This is a resource-specific lock only, not a phase-wide turn lock.
- A read-only task may continue unless it creates material load, privacy, consistency or safety risk for the resource owner.
- Before a GitHub file update, fetch the latest content and SHA. If the SHA changed, re-read and reconcile; never overwrite a concurrent change.
- Do not use a shared status file as a substitute for phase-owned implementation evidence. Preserve phase boundaries when updating CURRENT_STATE.md, NEXT_ACTION.md, TEST_INDEX.md or the coordination board.

## 6. Minimal Issue #7 report format

Post to Issue #7 only for a genuine cross-phase matter, shared-resource claim/release, cross-phase blocker, contract proposal or owner decision.

Use this header (no NEXT_TURN field):

WORKSTREAM: PHASE1 | PHASE4 | CROSS_PHASE
ACTOR: PHASE1_ASSISTANT | PHASE4_ASSISTANT
STATUS: PROPOSED | BLOCKED | OWNER_DECISION_REQUIRED | RESOLVED | RESOURCE_LOCKED | RESOURCE_RELEASED
SUBJECT: short name

Then include only what is relevant:
- exact shared dependency/resource/contract;
- facts and evidence (with evidence classification);
- which phase-specific work is and is not affected;
- the precise owner decision or cross-phase action required;
- links to the owning phase's detailed evidence.

Routine phase progress belongs in that phase's own report/status files, not in a repeated handoff exchange on Issue #7.

## 7. Project safety invariants — unchanged

- Operational n8n instance n8n_core remains on SQLite and must not be stopped, recreated, repointed, overwritten, reconfigured or migrated/cut over.
- n8n_pg_stage remains a separate PostgreSQL development/test lane; it must not be repurposed for Phase 4.
- crm_state and n8n_migration_test are distinct databases. Verify exact database, container, schema, table and role before any write.
- Never expose PostgreSQL port 5432 publicly.
- No activation/publication, provider POST, customer SMS, automated customer dispatch, destructive database action or production data mutation without the exact existing owner release.
- Do not expose secrets, passwords, API keys, encryption keys, raw phone numbers, message contents, customer records or unredacted execution payloads in GitHub.
- Do not repeat previously passed tests without a relevant change or explicit owner request. State why each new test is needed and its exact scope.
- If a host or service is offline, report the precise unverified state. Do not assume it is either healthy or failed, and do not run risky recovery actions blindly.

## 8. Current cross-phase facts to preserve

- Phase 1's n8n PostgreSQL stage lane is separate from Phase 4's crm_state work.
- Phase 4's current host/backup recovery issue is a Phase 4 blocker; it does not, by itself, transfer Phase 4 ownership to Phase 1 or create a global pause.
- Any shared-host operation must be narrowly scoped and must preserve operational n8n_core.
