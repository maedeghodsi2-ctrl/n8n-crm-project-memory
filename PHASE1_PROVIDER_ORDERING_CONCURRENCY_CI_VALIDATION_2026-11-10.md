# Phase 1 — Provider Update Ordering Two-Session CI Validation

**Result: PASS — PostgreSQL 17.11, isolated GitHub Actions service**  
**Workflow:** Phase 1 PostgreSQL 17 validation  
**Run:** [42846452845](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/42846452845) (run number 18)  
**Run commit:** `a4419922c13b4619574f8e6df1835cebcc5b4d1e`  
**Concurrency job:** `postgres-17-identity-concurrency` / job ID `129935093746`

## Environment and safety boundary

- PostgreSQL image: `postgres:17.11`
- Database: `phase1_sandbox`, created as an ephemeral GitHub Actions PostgreSQL service.
- The job reverified normalized UTF-8 checksums for migrations 001–004, applied all four in order and executed smoke fixtures 002/003/004 before the two-session harnesses.
- The same concurrency job first ran Migration 004 scenarios A/B/C/D1/D2, then ran `database/tests/003_phase1_provider_update_ordering_concurrency_ci.py`.
- The test harness commits only synthetic provider-account, journal, cursor, batch, conflict and operator-audit data. It does not SQL-rollback this second job's committed journal/audit rows; the whole ephemeral PostgreSQL service is destroyed by GitHub Actions at job end.
- No live `crm_state`, n8n workflow, Sheet, Qdrant collection, Bale bot/account or production credential was used.

## Executed Migration 003 scenarios

| Scenario | Competing operations | Required behavior | Result |
|---|---|---|---|
| A — duplicate delivery | Two sessions submit the same provider Update ID concurrently | One `accepted_new`, one `duplicate_noop`, exactly one journal row | PASS |
| B — worker claim race | Two workers claim the same account cursor/batch | Exactly one `claimed`; the other returns `busy` | PASS |
| C — immutable conflict and stale-worker fence | Conflicting payload replay while a worker holds a batch | Conflict moves cursor to `review_hold`; old lease finalization returns `stale_lease`; generation fence advances | PASS |
| D — audited resolution and same-batch reclaim | Operator resolves the original payload conflict, then a new worker claims | Same batch UUID and frozen range are reclaimed under a strictly newer lease generation; finalize and complete succeed; watermark advances to 0 | PASS |
| E — account-wide numeric ordering | Updates 2 then 1 are recorded from two different chats | Claimed batch range is 1..2; read order is [1,2]; contiguous watermark advances to 2 | PASS |

## Observed database locking and terminal assertions

The GitHub Actions log explicitly recorded:
- Scenario A: duplicate-delivery replay waited on `Lock|transactionid`.
- Scenario B: second worker waited on `Lock|transactionid`.
- Scenarios C/D/E completed their conflict fencing, audited same-batch reclaim and numeric-order assertions.

Terminal log lines:
- `PASS: A one journal row and duplicate_noop`
- `PASS: B exactly one claim; second worker busy`
- `PASS: C conflict review_hold and stale_lease fence`
- `PASS: D same batch, new generation, cursor advanced to 0`
- `PASS: E account-wide range 1..2, ordered read and contiguous watermark 2`
- `PASS: Migration 003 provider-ordering two-session scenarios A/B/C/D/E.`

The separate job `postgres-17-sandbox` in the same run also completed sequential migration checksum/apply/smoke/reverse rollback and final schema-cleanup successfully. Both jobs concluded `success`.

## Interpretation and limits

This is an **automated two-session CI rehearsal**, not a manual execution of `database/tests/003_phase1_provider_update_ordering_concurrency_runbook.md` in the owner's Windows Docker environment. It proves the scripted Migration 003 provider-ordering scenarios on PostgreSQL 17.11 with controlled synthetic inputs. It does not validate the real Bale provider's HTTP delivery retry semantics, n8n acknowledgement mapping, a live provider payload, or the local Windows PowerShell scripts.

The 45-scenario Spec 119 acceptance register remains unchanged. No acceptance-test ID or status was added or altered by this CI report.
