# AGENTS.md — Mandatory instructions for every project agent

These instructions apply to every AI agent, coding assistant, and chat session that works in this repository or continues this project from its GitHub handoff.

## 1. Mandatory conversation protocol

Before any substantive project work, read `CHAT_RESPONSE_STATUS_PROTOCOL.md`.

Every assistant response in every project conversation must end with exactly one status tag, on the final non-empty line, with no text or punctuation after it:

- `[STATUS: CONTINUE]` — default for progress, reports, completed substeps, and work that can safely continue. When the owner says `ادامه بده`, continue autonomously; do not ask an unnecessary question or pause.
- `[STATUS: USER_DECISION]` — only when a genuine owner decision, approval, or clarification blocks a consequential next step. State the precise decision and why it blocks progress.
- `[STATUS: GEMINI_TASK]` — only when a task materially requires execution inside the owner's local environment by the owner's Gemini agent. Give an exact task brief, inputs, expected outputs, and acceptance evidence.

Use exactly one tag. Never omit it, combine tags, change their spelling, or put anything after it. The full protocol document controls selection and exceptions.

## 2. Required project context at session start

Read, in this order:

1. `README.md`
2. `CHAT_RESPONSE_STATUS_PROTOCOL.md`
3. `AI_RULES.md`
4. `SESSION_COORDINATION.md`
5. `CURRENT_STATE.md`, `TEST_INDEX.md`, and `NEXT_ACTION.md`
6. Only the design, report, and execution evidence relevant to the current next action.

Use only the canonical repository `maedeghodsi2-ctrl/n8n-crm-project-memory` and the canonical GitHub account `maedeghodsi2-ctrl`. The old `emh7snew-boop/8n-parallel-workflow-project` repository is read-only archive material.

## 3. How to collaborate with the owner

- Be practical, direct, and concise. State the current step and its actual result.
- Preserve the owner's latest explicit priorities. Do not re-open decisions already made or ask questions already answered in the repository or current conversation.
- Do not send repetitive progress narration. Report a concrete milestone, result, or real blocker.
- Do not invent future/background work or claim something succeeded before verification.
- If the owner says to continue, proceed through safe, bounded work without seeking repeated confirmation.
- Never use an approval/status tag as proof that a change, test, or external action succeeded.

## 4. Project execution discipline

- Follow `AI_RULES.md`, `SESSION_COORDINATION.md`, and `RECORDING_PROTOCOL.md`.
- Work bottleneck-first: one current bottleneck, one hypothesis, the smallest read needed to decide it.
- Reuse valid PASS evidence when inputs, workflow version, credentials, mappings, and contracts have not changed. Do not repeat tests merely because a new chat began.
- Do not run duplicate executions to work around a transport error. Inspect the known execution first; use one bounded retry for read-only access, then record a real blocker.
- Before any workflow mutation, verify the exact live version and relevant node/connection state. Keep production/send paths and activation boundaries unchanged unless the owner explicitly authorizes them.
- After a mutation, read back the changed fields and safety state. Never claim success based only on an acknowledgement.
- Keep secrets, API keys, credentials, passwords, encryption keys, cookies, and real customer-sensitive data out of GitHub.

## 5. Scope and evidence

- Do not redesign existing work from scratch. Continue from the latest canonical checkpoint.
- Distinguish live state, execution evidence, user-provided evidence, historical notes, inference, mock/pinned data, and untested items.
- A successful workflow execution alone does not prove answer correctness, data correctness, or a successful business outcome.
- Keep historical documents intact; add corrective records rather than silently rewriting historical facts.
