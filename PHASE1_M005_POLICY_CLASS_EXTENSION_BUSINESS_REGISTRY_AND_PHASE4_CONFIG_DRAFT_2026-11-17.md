# Phase 1 M005 — Additional Retention Policy Classes for Business Registry and Phase 4 Configuration

**Date:** 2026-11-17  
**Status:** OWNER DECISION ADDENDUM — PROPOSAL ONLY / NO DURATIONS / NO IMPLEMENTATION  
**Depends on:** `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md`, `PHASE1_RETENTION_005_SCHEMA_AND_PURGE_DESIGN_2026-11-10.md`, Business Registry and Phase 4 config-history design drafts.

## 1. Purpose

The current M005 matrix already covers message/provider content, conflict evidence, customer-state deltas, identity and provider operation audit, proposed M006 polling records, source binding/sync jobs and Qdrant catalog projections.

Recent Phase 1/Phase 4 design work adds four categories that are not yet fully covered:
1. Canonical Business Registry lifecycle audit.
2. Immutable business configuration revision snapshots and their administrative audit.
3. Conditional external current-config projections.
4. M005's own policy/hold/disposition governance audit bootstrap.

This addendum proposes distinct logical policy keys. It does not add them to a live table, select retention days, or authorize a migration.

## 2. Proposed additional classes

| Proposed policy key | Scope | Content covered | Minimum retained metadata candidate | Expiry eligibility / action requiring owner decision |
|---|---|---|---|---|
| `business_lifecycle_audit` | Per Business_ID | Business registration/lifecycle transitions, previous/new state, reason, actor/approver evidence, idempotency key | Event ID, Business_ID, operation/state transition, event time, actor/evidence references and outcome as approved | Do not purge while business lifecycle is active or under unresolved dispute/hold unless a separately approved archival policy allows it. Clock may start at event creation or a later terminal state; exact rule open |
| `business_config_revision_snapshot` | Per Business_ID | Immutable validated Config_Snapshot, including versioned business-owned JSON settings | Revision_ID, Business_ID, Config_Version, Schema_Version, revision status, validity timestamps, permitted snapshot hash | Current/active revision and revisions involved in pending activation/rollback are ineligible. For superseded revisions, choose clock start (created vs superseded), duration and redact/archive action |
| `business_config_revision_audit` | Per Business_ID | Draft/validate/approve/activate/supersede/reject/rollback/redact operation evidence, change reason and approval references | Revision/event IDs, Business_ID, actor/approver references, operation, timestamp, outcome, approval/evidence pointer | Audit retention separate from snapshot retention. Choose clock start and expiry action; do not delete audit merely because the snapshot is redacted |
| `business_config_projection` | Per Business_ID, conditional | A Sheet or other current-config mirror only if it stores a separately materialized retained payload rather than a reproducible pointer | Business_ID, revision/pointer, projection version, hash, sync/read-back status | Prefer a minimal pointer projection and omit this class if no independent payload is stored. If retained payload exists, define mirror deletion/reconciliation and external-copy controls |
| `retention_governance_audit` | Platform/control-plane scope, distinct from per-business content policies | Creation/replacement/approval of retention policy versions; legal-hold create/release; conflict dispositions; retroactive correction; purge-control changes | Governance event ID, policy/hold/disposition ID, action, actor and approval references, timestamp, outcome, bounded counts; no raw customer/provider content | Requires a platform-level governance audit retention rule and owner approval. Must not silently inherit a Business_ID content policy or imply a global fallback for customer data |

## 3. Why these classes cannot share one TTL

- Business lifecycle and config revision records explain who was allowed to operate and under which approved settings. Their retention value and privacy impact differ from customer-message payloads.
- A config snapshot may need to remain available while active and for a defined rollback/evidence interval after supersession. The approval audit may need a different retention period.
- A current config Sheet projection should not become a second ungoverned history store. A pointer/hash projection may require only minimal retention; a full JSON payload is a separate copy.
- Retention governance events must survive the policy changes and hold operations they describe. They cannot be silently deleted under the same policy mutation they are meant to audit.

## 4. M005 bootstrap and recursion boundary

The per-business M005 policy registry has no implicit global fallback. This must remain true for message, customer, config snapshot and other tenant content.

However, the first policy for a new business and the first retention-governance audit event create a bootstrap problem: an audit event about creating a policy cannot look up a per-business policy that does not yet exist.

Recommended separation for owner review:

1. **Per-business content policy classes** remain keyed by Business_ID + record_class and must be active before the relevant content/write path is enabled.
2. **Platform retention-governance audit** uses an explicitly approved platform-level policy scope/class that is not a fallback for any tenant content and cannot authorize customer/provider/config payload writes.
3. First business onboarding is one controlled transaction: create canonical Business_ID, insert the complete owner-approved initial set of per-business policies (including business lifecycle/config audit classes), append the initial business registration event under its now-present per-business policy, and commit atomically.
4. The policy creation/approval event itself is recorded in the separate platform governance audit, with platform-scoped retention.
5. If the owner rejects a platform-level policy scope, an alternative audited bootstrap mechanism must be approved before M005 writes policy/audit rows. Do not silently retain governance audit forever or use a tenant-content global default.

This explicitly addresses bootstrapping without weakening the M005 rule that missing per-business content policy blocks acceptance.

## 5. Content redaction and immutability boundary

- Immutable means append-only while retained, not exempt from lawful approved retention/redaction.
- An expired eligible config snapshot may be archived/redacted only after its approved retention period, hold check, current-pointer check and pending activation/rollback checks.
- Preserve logical revision identity, approved minimum metadata and any hash the owner/legal policy permits.
- Once snapshot content is redacted, that revision is no longer a rollback source.
- Config audit evidence remains a distinct class; do not remove its approval metadata merely because the snapshot is redacted.
- Business Registry master identity rows are not generic payload and must not be purged by the M005 content-redaction worker. Business termination/offboarding and identifier erasure are separate audited operations.
- The purge worker must not modify active configuration pointers, Business_ID issuance, business lifecycle or deployment status.

## 6. Existing M005/M006 and source-registry classes that remain separate

Keep the current policy classes distinct:
- M006 `provider_poll_failure_detail` and `provider_poll_operation_audit`.
- Source-ingestion `source_event_receipt`, `source_binding_audit`, `source_sync_job`.
- External Qdrant `catalog_projection_content`.
- Identity history and identity-operation audit.
- Provider update, inbound, outbound, response, customer-state and conflict content.

No class may receive a default duration from a superficially similar class. In particular:
- M006 poll diagnostics do not inherit provider message payload TTL.
- Business lifecycle audit does not inherit identity-operation audit TTL.
- Config snapshot does not inherit customer message TTL.
- Config audit does not inherit config snapshot TTL.
- Retention governance audit does not inherit a per-business content TTL.

## 7. Required owner decisions

For every proposed class, approve:
1. Exact class key and applicable business/platform scope.
2. Retention duration (positive, explicit; no default).
3. Clock-start event and durable timestamp.
4. Expiry disposition: redact, archive-then-redact, delete bounded object, or another explicit action.
5. Minimum metadata/hash retained and its own retention if different.
6. Legal-hold applicability, authorized holder/releaser and unknown-hold fail-closed semantics.
7. External copies/backups/projections and verified delete/reconciliation evidence.
8. Who may create/change policy, approve it, place/release holds, disposition conflicts, and execute purge.

The duration/clock/disposition/hold answers may differ by business and record class. No example or technical default in the design is an owner-approved value.

## 8. Required tests after approval

Add only targeted M005 cases for these new classes:
- Business lifecycle transition is rejected if its per-business audit policy is missing/inactive.
- First-business bootstrap inserts registry + required policies + initial event atomically; any failure rolls back all components.
- Config revision snapshot is stored only with an active exact policy ID/version and calculated expiry.
- Policy replacement affects new config snapshots only; earlier snapshots retain assigned policy version.
- Current/active or pending rollback/activation snapshot is not purged.
- Superseded snapshot redaction does not delete its revision audit event.
- Redacted snapshots cannot be selected as rollback source.
- Sheet projection does not silently become a retained second history store.
- Retention governance audit is recorded under the explicitly approved platform scope, without providing fallback for tenant content.
- Legal hold blocks each applicable class; unknown/ambiguous hold state fails closed.
- Runtime/config editor cannot modify retention policies/holds or call purge operations.
- Purge worker cannot change Business Registry rows, config current pointers or deployment lifecycle.

These are proposed tests, not evidence of PASS. Do not rerun unrelated suites.

## 9. Relationship to existing artifacts

This addendum should be reconciled into the owner matrix before M005 SQL is drafted:
- `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md`
- `PHASE1_RETENTION_005_SCHEMA_AND_PURGE_DESIGN_2026-11-10.md`
- `PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md`
- `PHASE4_BUSINESS_REGISTRY_MIGRATION_ORDER_AND_M005_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md`

## 10. Current state

Design only. No M005/M006 SQL, retention policy row, duration, legal-hold, audit table, registry table, migration, FK, role/grant, config snapshot, Sheet projection, Qdrant object, workflow, Provider/SMS call, Docker or runtime change occurred. No owner decision is implied.


## 11. Scope correction — business and platform policies must not share an implicit namespace

The classes in §2 are not all rows in one per-Business retention_policies table. `business_lifecycle_audit`, `business_config_revision_snapshot`, `business_config_revision_audit`, conditional `business_config_projection`, M006 poll records, source binding/sync records and catalog projection content are **BUSINESS-scoped** and require an exact Business_ID policy. `retention_governance_audit` is **PLATFORM-scoped** and must use a distinct platform policy namespace with no Business_ID and no tenant fallback.

See `PHASE1_M005_PLATFORM_VS_BUSINESS_RETENTION_SCOPE_AND_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md` for the recommended separate tables/resolvers, one-time platform policy bootstrap, first-business transaction and separate purge/hold permissions. Do not insert a fake/system Business_ID to represent platform scope.


## 12. Assignment integrity requirement

The final M005 row-level retention assignment must be protected by a composite FK on (retention_policy_id, Business_ID, record_class) to the exact Business policy row. A simple FK on policy_id is insufficient to guarantee same-tenant/same-class assignment. Platform governance audit uses its separate platform policy ID and cannot point to or authorize Business content. See `PHASE1_M005_RETENTION_POLICY_ASSIGNMENT_COMPOSITE_FK_AND_TENANT_ISOLATION_DRAFT_2026-11-17.md`.


## 13. Canonical class names

The full reconciled class-key inventory is now in `PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md`. Use `provider_poll_failure_detail` as the single candidate M006 failure class key; do not create a duplicate `provider_poll_failure` key. The catalog also carries conditional `business_intake_answer_snapshot` and `business_intake_decision_audit` candidates; neither is approved for durable storage or has a retention value.
