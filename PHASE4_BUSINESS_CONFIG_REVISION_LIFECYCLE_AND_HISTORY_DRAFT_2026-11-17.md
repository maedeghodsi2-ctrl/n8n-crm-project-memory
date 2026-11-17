# Phase 4 Business Configuration — Revision Lifecycle and History Model

**Date:** 2026-11-17  
**Status:** ARCHITECTURE DRAFT — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Scope:** `Pilot_Business_Config`, legacy `Business_Config_Master`, the business control-plane registry and a proposed immutable configuration revision ledger. No database, Sheet, registry, workflow or runtime change is authorized.

## 1. Problem statement

The live Data_Dictionary declares:
- `Pilot_Business_Config.Business_ID` as the PRIMARY_KEY.
- `Pilot_Business_Config.Config_Version` as a non-unique string.
- The table has one row per Business_ID in the present physical key contract.
- `Status` is required and UPSERT-managed, but its description says active/suspended/expired while the legacy Crosswalk describes `config_status` with active/draft/deprecated.
- `Effective_At`, `Expires_At` and `Updated_At` are system-generated timestamps.
- Crosswalk maps legacy `config_updated_at` to target `Updated_At`, creating an ownership conflict.

The current single-row table cannot safely hold concurrent active + draft revisions for one Business_ID, and it is not an immutable change history. Storing history in duplicate rows would violate its declared primary key.

## 2. Separate two lifecycle concepts

### 2.1 Business/deployment lifecycle

Canonical business identity and business lifecycle belong to the trusted PostgreSQL control-plane Business Registry under Phase 1. This is the state of the business/deployment itself (for example, whether its account/deployment is enabled, suspended or terminated).

- The exact production enum and transitions must come from the control-plane registry contract; do not copy the Pilot sheet's Status values into it.
- It gates whether the business may receive operational service at all.
- It is not a property of a particular configuration revision.

### 2.2 Configuration revision lifecycle

A configuration revision describes one immutable, schema-validated set of business settings. Its lifecycle is independent of the business account/deployment lifecycle.

The legacy Crosswalk describes `config_status` using active/draft/deprecated, but no independent authoritative source enum schema was inspected. These terms are candidate legacy semantics only.

**Proposed semantic split:**
- `Config_Revision_Status` (or a clarified/renamed `Pilot_Business_Config.Status`) describes one revision.
- The control-plane `Business_Status` describes the business/deployment.
- `Effective_At` / `Expires_At` describe the revision's valid time interval.
- A current row's `Status` must never be used as a substitute for Business_Status.

Candidate revision states for design review (not approved):
- `DRAFT`: revision being prepared; cannot be consumed by runtime.
- `VALIDATED`: schema and deterministic integrity checks passed; still not approved/active.
- `APPROVED`: required human/business approvals recorded; not necessarily effective yet.
- `ACTIVE`: the selected revision for the business and inside its valid-time window.
- `SUPERSEDED` or `DEPRECATED`: retained historical revision no longer current.
- `REJECTED` / `CANCELLED`: never activated.

These are candidates for a revision ledger, not a proposal to place all values in the existing single-current-row Sheet. The final state machine, exact names and transition authority require owner approval. `EXPIRED` may be a derived temporal condition from `Expires_At`, rather than a manually assigned revision state. Business suspension/expiry remains separate.

## 3. Recommended data model

### 3.1 Current configuration projection

Keep `Pilot_Business_Config` as a current-state projection with exactly one row per canonical Business_ID, if Sheets remains part of the approved admin/reporting interface.

It should contain:
- current `Business_ID` reference, allocated/verified by the control-plane;
- current `Config_Version`;
- approved, schema-validated configuration fields;
- effective/expiry timestamps and system-generated current `Updated_At`.

It should not hold multiple historical revisions in duplicate rows. It must not be the source of Business_ID authority or resource/provider permissions.

### 3.2 Immutable revision ledger

Create a separate append-only revision entity in the approved control-plane persistence layer (logical design only). Candidate fields:

| Field | Purpose |
|---|---|
| `Revision_ID` | Server-generated immutable UUID for the revision |
| `Business_ID` | FK/reference to canonical control-plane Business_ID |
| `Config_Version` | Owner-visible revision label; exact format still OPEN |
| `Revision_Status` | Controlled revision lifecycle state |
| `Schema_Version` | Business configuration schema version used to validate the snapshot |
| `Config_Snapshot` | Immutable validated configuration snapshot or a protected immutable object reference |
| `Snapshot_Hash` | Integrity fingerprint of canonical serialized snapshot |
| `Previous_Revision_ID` | Revision that this one intends to replace |
| `Source_System` | Origin of the initial/change request |
| `Source_Record_ID` | Non-secret origin record reference, if applicable |
| `Legacy_Source_Updated_At` | Original source timestamp preserved as provenance; never treated as target Updated_At |
| `Change_Reason` | Bounded human-authored change reason |
| `Requested_By` | Trusted actor reference |
| `Approved_By` | Human/business approver reference, where required |
| `Approval_Reference` | Exact approval record/evidence pointer |
| `Created_At` | Server-generated UTC creation time |
| `Validated_At` | Server-generated UTC validation time |
| `Approved_At` | Server-generated UTC approval time |
| `Activated_At` | Server-generated UTC activation time |
| `Effective_At` | UTC effective instant |
| `Expires_At` | Optional UTC expiry instant |
| `Supersedes_Revision_ID` | Prior revision being replaced, if activated |

The exact payload storage format, fields, retention and whether the full snapshot is stored as JSONB or a protected object must be decided with the control-plane schema owner. Secrets, credential IDs, source locators, customer data, consent state and provider grants are excluded.

### 3.3 Current pointer / active revision

The control-plane should maintain one authoritative current/active revision pointer per Business_ID. The current Sheet projection, if retained, is a mirror of that committed pointer.

Do not infer current revision from:
- highest lexical Config_Version;
- the last row in a Sheet;
- the newest `Updated_At` string;
- caller/LLM input;
- a status field without the trusted registry/pointer check.

The current revision must be resolved from the control-plane transaction result.

## 4. Atomic activation transaction

The target update operation must be a single database transaction (or an equivalently proven atomic control-plane operation):

1. Resolve canonical Business_ID from trusted control-plane context.
2. Lock the business configuration-current record (or acquire the reviewed per-business advisory lock).
3. Compare caller's `expected_previous_revision_id` / exact current Config_Version against the current pointer. Reject a stale writer.
4. Validate the new snapshot against its exact schema version; reject unknown fields, invalid JSON, invalid enum values and missing required values.
5. Validate field ownership, source provenance and any applicable permissions. Config content cannot grant permissions.
6. Require the exact approval evidence appropriate to the change.
7. Append the immutable revision record and snapshot hash.
8. Mark the prior current revision as superseded/deprecated as defined by the approved state machine.
9. Update the single current pointer and the current-state projection in the same transaction.
10. Commit. If any step fails, all changes roll back; no partial "history-only" or "current-only" state is accepted.
11. After commit, publish a Sheet projection/update through an idempotent outbox/projection worker. A Sheet mirror failure does not roll back the canonical committed revision; it sets a visible projection-reconciliation status and triggers bounded retry.

The transaction must guarantee at most one current active revision per Business_ID. Concurrent updates using the same expected prior version must yield one winner; the other receives a version conflict and must re-read/rebase. Do not rely on a Google Sheet upsert to provide compare-and-swap or uniqueness under concurrency.

## 5. Storage options

| Option | Atomicity / audit | Assessment |
|---|---|---|
| Current Sheet + separate history Sheet, both directly written by n8n | No proven cross-sheet transaction or compare-and-swap; partial updates possible | Not recommended as canonical write path |
| One protected Sheet tab containing one row per revision, with current revision derived from latest row | Append-only history is easier, but concurrent append and active-selection correctness still need a proven lock/transaction service | Suitable only as a manual staging/reporting surface until concurrency is proven |
| PostgreSQL control-plane current pointer + immutable revision ledger; Sheets are admin staging/read-only projection | Can enforce unique current revision, expected-version lock and atomic update in one DB transaction | **Preferred design**, subject to approved schema/role/retention and existing Phase 1 migration order |
| Database transaction plus transactional outbox, with Google Sheets mirror after commit | Canonical state is atomic; Sheet mirror is eventually consistent and reconcilable | Preferred projection pattern if the owner still needs Sheets visibility |

Do not pick a physical database name/schema or role in this draft. Existing `crm_state`, Phase 1 control-plane migrations, M005/M006 retention order and least-privilege roles must be reviewed before any schema work. Do not modify `crm_state`, n8n internal DB or Docker as part of this design.

## 6. Timestamp semantics

- `Created_At`, `Validated_At`, `Approved_At`, `Activated_At`, `Effective_At`, `Expires_At`, `Updated_At` are server-generated UTC instants with explicit RFC3339 offsets.
- `Updated_At` on the current projection means when that canonical current projection was committed/updated, not the old source's timestamp.
- Preserve legacy `config_updated_at` as `Legacy_Source_Updated_At` or a source-provenance/history attribute. Do not overwrite system-generated `Updated_At`.
- `Effective_At` must be valid and no later than `Expires_At`, where expiry is present.
- Runtime must check the exact time interval independently of revision status. An ACTIVE status does not override an elapsed expiry.
- Local contact windows/timezone conversion belong in the business policy validator; config validity instants remain UTC.

## 7. Version semantics

- Keep the owner-facing `Config_Version` as a string until its exact format is approved.
- Do not compare version strings lexicographically to determine which revision is newer.
- Use `Previous_Revision_ID` / current pointer and expected-version equality for optimistic concurrency.
- Enforce unique `(Business_ID, Config_Version)` in the revision ledger, even though Config_Version alone may repeat across businesses.
- A schema change increments `Schema_Version` separately from the business configuration's `Config_Version`.
- A failed validation or stale update creates no active pointer change.

## 8. Retention, audit and rollback

- History retention duration, deletion/purge behavior, legal holds, audit-record retention and immutable snapshot retention are still owner decisions governed by the Phase 1 retention policy process (M005). Do not invent retention periods.
- Rollback creates a new revision based on a previous approved snapshot; it does not rewrite or delete history.
- Rollback still requires expected-current-version comparison and the same approval/validation gates.
- The previous active revision remains authoritative until the replacement transaction commits.
- Any Sheet mirror drift is reconciled from the current control-plane pointer; never let a stale Sheet overwrite a newer database revision.

## 9. Decisions still open

1. Whether `Pilot_Business_Config.Status` is renamed to `Config_Revision_Status` or retains `Status` with a clarified dictionary definition.
2. Exact configuration revision lifecycle states and transitions; legacy Crosswalk wording is only candidate semantics.
3. Whether the current Sheet remains a current-state mirror/admin surface or is retired from runtime authority.
4. Exact revision ledger schema, snapshot storage, unique constraints, current pointer and transaction function.
5. Physical control-plane database/schema/role after review of Phase 1 M005/M006 sequencing and least-privilege design.
6. Retention, legal-hold, audit retention and purge policy.
7. `Config_Version` exact format and initial legacy import strategy.
8. `Legacy_Source_Updated_At` provenance field location and current `Updated_At` generation rule.

## 10. Implementation posture

**Design only.** No Sheet tab, Data_Dictionary row, Crosswalk row, PostgreSQL table/function/role, control-plane record, n8n workflow, credential, Qdrant point, Provider/SMS endpoint, Docker or runtime was changed. No permissions are granted by this document. All Phase 4 workflows remain inactive and all SMS send locks remain in place.



## 11. Phase 1 M005 retention and least-privilege dependency (2026-11-17 addendum)

The Phase 1 `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md` does not yet include the proposed Phase 4 configuration revision snapshot or its administrative audit trail as distinct retention classes. If PostgreSQL is selected for the canonical ledger, do not add the ledger after M005 is finalized without first adding owner-approved policy coverage for at least `business_config_revision_snapshot` and `business_config_revision_audit`. Snapshot retention and audit retention must be independently decided; no message-content TTL or generic audit default may be inherited.

While retained, snapshots are append-only. After the approved expiry, a controlled M005 retention operation may archive/redact snapshot content while preserving the logical revision identity and only the metadata/hash permitted by policy. A redacted snapshot cannot be used for rollback. Current/active revisions, unresolved activation/rollback operations and records under an active or unknown legal hold are not purge-eligible.

The new ledger must also preserve the existing Phase 1 least-privilege model: schema owner separate from migrator and runtime; exact controlled SECURITY DEFINER APIs; fixed search_path; no blanket grants; no direct runtime table DML/DDL. The config-specific role/API matrix is still open. See `PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md`.

No storage, table, policy, duration, role, grant, DDL or runtime behavior is approved by this addendum.
