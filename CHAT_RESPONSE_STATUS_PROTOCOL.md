# Mandatory Chat Response Status Protocol

**Owner instruction:** Explicitly requested by the project owner on 2026-11-20.  
**Scope:** All assistant conversations and handoffs that continue, inspect, operate, or report on this project. This is a mandatory communication contract, not a suggestion.

## Absolute response-ending rule

Every assistant response must end with exactly one status tag, on the final non-empty line, with no text or punctuation after it:

1. `[STATUS: CONTINUE]`
   - Use for routine progress, status reports, completed substeps, or work that can continue without a new owner decision.
   - It means the assistant should continue autonomously when the user says "ادامه بده"; do not ask an unnecessary question or pause.

2. `[STATUS: USER_DECISION]`
   - Use only when a consequential business choice, approval, clarification, or owner confirmation is genuinely required.
   - Do not cross the relevant boundary or proceed with an irreversible/owner-governed action until the user answers.
   - State the exact decision needed and why it blocks the next step.

3. `[STATUS: GEMINI_TASK]`
   - Use when a concrete technical task must be performed by the user's Gemini agent in the user's own system (for example, inspecting a local repository, running a local test, merging local files or checking a machine-only resource).
   - State a precise task brief, required inputs, expected outputs and acceptance evidence so Gemini can execute it without ambiguity.
   - Do not use this tag when the assistant can complete the work directly with its available tools.

## Selection and precedence

- Exactly one of the three tags is permitted per response. Never emit multiple status tags.
- Choose `USER_DECISION` only for a real owner decision/approval; ordinary uncertainty or routine technical work is not enough.
- Choose `GEMINI_TASK` only when execution by Gemini in the user's environment is materially necessary; it is not a generic delegation shortcut.
- Otherwise choose `CONTINUE`, including when the current subtask is done but the project has a safe next step.
- The tag must be literally the final line. No signature, citation, footnote, link or explanatory sentence may follow it.
- Use the exact uppercase spelling and bracket syntax shown above.
- This protocol governs response formatting and handoff classification; it does not override platform/system safety rules, owner approvals, project release gates, data-access limits, or technical constraints.
- A status tag is not an approval, an execution result, or a claim that an external action succeeded.

## New-chat and agent handoff requirement

At the start of every new project conversation or agent handoff:

1. Read this file before substantive project work.
2. Read `SESSION_COORDINATION.md`, `NEXT_ACTION.md` and `CURRENT_STATE.md` to recover the latest canonical scope and continuation point.
3. Preserve the user's last explicit priorities and never treat old/historical pointers as newer than the latest top section.
4. End every response using the rule above, including short acknowledgements, status reports and handoffs.

If this file conflicts with a historical report or old session note, this file controls response-ending format; the newest approved project state controls the technical work.

