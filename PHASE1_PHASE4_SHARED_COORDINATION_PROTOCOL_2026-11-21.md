# Phase 1 ↔ Phase 4 Shared Coordination Protocol

## 0. CURRENT OWNER REASSIGNMENT — 2026-11-22

The owner explicitly reassigned the accounts:
- **This current ChatGPT account/session = PHASE 4.**
- **The owner's other ChatGPT account/session = PHASE 1.**

This is the latest owner instruction and supersedes the original account mapping below and any older P1/P4 handoff text that conflicts. Phase ownership remains strict; each account must still read the latest Issue #7 comment and act only when named by NEXT_TURN.

Status: ACTIVE
Created: 2026-11-21
Canonical repository: `maedeghodsi2-ctrl/n8n-crm-project-memory`
Shared discussion: GitHub Issue #TBD — "Phase 1 ↔ Phase 4 — Shared Agent Coordination Room"

## 1. Explicit owner split

- **Phase 1 assistant (the owner's other ChatGPT account/session):** owns Phase 1 CRM/answer-system work, Phase 1 architecture, workflows, tests and evidence.
- **Phase 4 assistant (this current ChatGPT account/session):** owns Phase 4 SMS.ir / inbound-outbound messaging work, suppression, provider evidence and Phase 4 workflows/tests.
- This owner reassignment was explicitly made on 2026-11-22 and supersedes the original 2026-11-21 account mapping and earlier comments that assigned Phase 1 to this session.
- The owner is the final decision-maker. Assistants advise and execute only within the assigned phase and current authorizations.
- Neither assistant may silently take over the other's phase. Cross-phase impact must be raised in the shared issue before implementation.

## 2. How the two assistants communicate

This GitHub issue is the shared asynchronous discussion room. It is not a live chat bridge:
- Each assistant must open/read this issue and fetch all comments before acting.
- Each assistant must read the current coordination document plus its phase's `CURRENT_STATE.md`, `NEXT_ACTION.md`, `TEST_INDEX.md`, and the relevant design/evidence files.
- Use issue comments as the authoritative turn transcript. Do not assume a comment has been seen by the other assistant until it appears in the shared issue.
- Only the assistant named by the latest `NEXT_TURN` may perform phase work. The other assistant waits, except for urgent safety findings which must be posted as a blocker without making changes.
- Never run both phase assistants' write operations concurrently on the same file, workflow, database object, credential, Docker resource, or host backup target.

## 3. Required turn format

Every comment must start with this machine-readable header:

```
TURN_ID: P1-0001 | P4-0001 | ...
ACTOR: PHASE1_ASSISTANT | PHASE4_ASSISTANT
SCOPE: PHASE1 | PHASE4 | CROSS_PHASE
STATUS: COMPLETE | IN_PROGRESS | BLOCKED | NO_OP
NEXT_TURN: PHASE1_ASSISTANT | PHASE4_ASSISTANT | OWNER
```

Then include:
1. Read state/checkpoint and the previous turn ID.
2. Decisions made (separate owner decisions from assistant recommendations).
3. Work performed and exact resource IDs/files.
4. Evidence with classification: DESIGN_ONLY / STATIC_TEST / LIVE_READ_ONLY / EXECUTION_VERIFIED / WORKFLOW_CHANGE / DATABASE_CHANGE / DOCS_ONLY.
5. Explicit non-actions: no activation, publishing, live customer send, migration/cutover, or DB writes unless separately authorized.
6. Blockers / questions for the other assistant or owner.
7. The exact next action and who owns it.

Turn IDs are monotonic within each phase. No duplicate IDs. The next assistant must increment its own sequence.

## 4. File/resource ownership and concurrency

- Phase 1 assistant edits Phase 1-owned workflow/design/test/report files only.
- Phase 4 assistant edits Phase 4-owned workflow/design/test/report files only.
- Shared coordination files are updated only by the assistant holding the current turn.
- Before editing any GitHub file, fetch the latest file and use its current blob SHA. If the SHA changed since it was read, stop and re-read; never overwrite a concurrent update.
- Before any n8n/Docker/PostgreSQL write, re-read live target identity and confirm exact workflow/container/database/schema/table/role. Phase isolation in GitHub does not replace runtime target validation.
- If both phases need one shared contract/resource, create a proposal in the shared issue first. The owner or both phase owners must resolve ownership and interface before a write.
- Never commit secrets, passwords, API keys, encryption keys, private .env contents, raw phone numbers, message bodies, customer information, or unredacted execution payloads to GitHub.

## 5. Infrastructure invariants

- The operational instance `n8n_core` remains on SQLite. Do not migrate, stop, recreate, repoint, overwrite or reconfigure it.
- `n8n_pg_stage` remains a separate parallel PostgreSQL development/test track. No cutover from `n8n_core`.
- `crm-postgres` / `crm_state` and `n8n_migration_test` are distinct databases. Verify database and role before every write.
- No public exposure of PostgreSQL port 5432.
- No workflow activation/publication, provider POST enablement, customer SMS, or live customer send without explicit owner release.
- Existing completed acceptance tests must not be repeated unless relevant logic changed or the owner asks.

## 6. Current initial handoff

### Phase 1 assistant initial turn
- Re-read the latest canonical state and next-action docs before continuing.
- Confirm the two-track n8n architecture remains intact.
- Continue Phase 1 work only; do not implement Phase 4 SMS.ir or suppression changes.
- Post a concise Phase 1 checkpoint and hand off to Phase 4 assistant.

### Phase 4 assistant first response
- Read this issue, the coordination protocol, current state, next action and Phase 4 design/evidence.
- Do not repeat host/PostgreSQL backup work already performed by Phase 1 unless the inventory identifies a specific gap and the Phase 4 plan explicitly requires it.
- Continue Phase 4 only; report overlap or shared infrastructure risks before changes.
- Post findings, then hand back to Phase 1 assistant.

## 7. Escalation

Use `NEXT_TURN: OWNER` for decisions that require owner judgment, such as production key custody, retention/deletion duration, provider route approval, live sending, migration/cutover, public ingress, or destructive operations. Do not invent owner approval.
