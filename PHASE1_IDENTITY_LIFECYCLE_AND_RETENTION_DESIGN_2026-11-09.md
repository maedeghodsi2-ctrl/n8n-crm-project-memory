# Phase 1 — Identity Lifecycle and Data Retention Contract
Date: 2026-11-09  
Status: **Design addendum only. No SQL, role, database row, workflow, webhook or provider state was changed by this document.**

## 1. Purpose and baseline

This addendum closes two structural gaps found by a static review of the existing Phase 1 SQL drafts:

1. A provider participant identity can be looked up, but the current package does not define a complete, audited lifecycle for creating, verifying, revoking and rebinding that identity.
2. Several tables carry a retention timestamp, but there is no approved retention policy, no complete set of content-retention fields and no bounded purge API/job. A timestamp by itself does not delete data.

The canonical runtime remains one shared CRM core with channel adapters. The existing SQL model already separates the account registry, participant identity mapping, one durable inbound inbox, one conversation coordinator row, customer-state projection, state-event journal, response result, outbound outbox, and Bale account-level provider-update journal.

The current SQL files remain frozen draft inputs:
- Migration 001: 17 base tables.
- Migration 002: 16 atomic runtime functions.
- Migration 003: 5 provider-ordering tables and 10 functions.
- Migration 004: 1 identity-operation audit table, 9 new identity helper/operator/list APIs, and one replacement of the existing inbound-acceptance API to align lock ordering.
- Migration 005 is reserved for retention policy, content redaction and purge after retention durations and legal-hold/disposition are approved.
- No migration has been applied to the live database or a disposable test database.
- Preserve the existing normalized checksums for migrations 001–003. Add any new DDL as a separately versioned migration 004; do not silently rewrite an already-referenced migration.

The owner-approved legacy-column contract is incorporated:
- Customer_State and CRM_Final remain read-only legacy sources.
- PostgreSQL is the single operational writer after approval.
- Conflicting duplicate summary/status fields are quarantined; no first/last-column-wins rule.
- BD is not consent; BE is not Opt_Out; AD is not Memory_Version.
- CRM_Final is not the canonical event ledger.
See PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md.

## 2. Static review findings against migrations 001–003

### 2.1 Customer identity table

The current customer_channel_identities table has a UUID primary key and a verified/unverified/rejected/review_required status. Its composite UNIQUE constraint includes identity_id, which by itself does not enforce uniqueness of the provider participant scope. However, Migration 001 also creates the partial unique index `customer_channel_identities_one_verified_uq` on (business_id, channel, channel_account_id, platform_user_id) WHERE verification_status='verified'. That existing index already enforces one current verified mapping per participant. Migration 004 must reuse it, not create a duplicate. Its new uniqueness gap is limited to one open unverified/review_required candidate per participant.

The current status set has no revoked or superseded state, no validity-end metadata, and no append-only identity-operation audit. The current resolve_inbound_identity function only attaches an already-existing verified mapping to an unresolved inbound row. Migration 004 adds lifecycle history, the missing open-candidate uniqueness guard, audited operator APIs and ingress serialization; the one-current-verified constraint already exists in Migration 001.

### 2.2 Retention

Migration 001 gives inbound_messages a retention_until field. Migration 003 gives provider_update_journal a retention_until field. These are metadata only.

Static inspection found:
- Neither migration defines an approved retention-policy registry or an expiry-enforcement function.
- Migration 002 defines no purge/retention function.
- provider_update_journal still requires canonical_payload to be non-null.
- inbound_conflicts, provider_update_conflicts, customer_state_events, customer_state_event_conflicts and outbound_outbox do not yet have a complete content-retention/purge contract.
- No bounded purge worker or purge audit record exists.

Therefore the current package cannot claim that provider payloads, conflict details, state deltas or outbound content are automatically deleted on expiry.

### 2.3 Correct boundaries to preserve

The existing canonical model has the right high-level separation:
- conversation_state.row_version is coordinator metadata;
- conversation_state.lease_generation is a stale-worker fence;
- received_sequence is message ordering within a conversation;
- customer_state.state_version is the customer business-state version.

customer_state is keyed by business_id + customer_id. customer_state_events has one unique logical event per inbound_message_id. The provider-update journal is account-level transport ordering and is not a second CRM inbox. Preserve these boundaries.

## 3. Canonical identity scope

### 3.1 Trusted account boundary

A customer identity may only be resolved after the receiving channel account is itself trusted:
- business_id is server/deployment configuration, never an authoritative field from the request body.
- channel is a normalized adapter constant.
- channel_account_id is an internal stable account key.
- provider_account_id is the actual provider bot/account/page/phone identity verified by an owner-controlled provider identity call.
- The channel account must be verified and enabled before a tenant-scoped inbound event is accepted.

For Bale, verify the exact bot identity with the provider's read-only account identity operation before treating the provisional bale-primary label as a verified account binding. Keep the bot token out of SQL rows, GitHub, logs and execution payloads. The existing main workflow remains inactive/unpublished; no webhook registration or live send is implied.

### 3.2 Trusted participant key

The provider participant key is exactly:

business_id + channel + channel_account_id + platform_user_id

Keep conversation_id separate. For a dispatchable private Bale text message, platform_user_id must come from message.from.id. Never substitute chat.id when the sender ID is absent. The chat/conversation endpoint is a distinct identifier and is the trusted reply destination.

A bare User_ID from the legacy Sheet, a display name, username, phone-text match or numeric equality across platforms is not a canonical identity source.

### 3.3 Canonical Customer_ID

The canonical customer identity is tenant-scoped by business_id + customer_id. Several verified channel identities may link to one customer_id, but only after an explicit, evidence-backed linking operation. Never infer a cross-channel link from similar names or provider IDs.

For a first-seen participant, support two explicit account policies:
- review: persist the trusted inbound event with identity_review and do not load customer state; an operator must establish the mapping.
- create_channel_scoped_customer: create a new tenant-scoped customer_id and verified identity mapping for this channel participant only. This does not claim that the participant is the same person as any legacy Sheet row or another channel identity.

Phase 1 v1 uses a code-fixed, fail-closed review-only policy for unknown participants. Migration 004 does not auto-create Customer_IDs. Provisioning requires an explicitly supplied existing canonical Customer_ID plus source/evidence/approval references and is restricted to crm_migrator. Cross-channel linking and reassignment to an existing customer always require a separate verified/manual operation. A configurable per-account auto-create policy is deferred and is not implemented by this migration.

## 4. Identity lifecycle

### 4.1 Historical mapping model

Treat identity rows as versioned bindings, not mutable aliases:
- A verified row is the one current binding for that scoped provider participant.
- Revoke or supersede an old row; do not delete it or rewrite historical inbound records.
- A rebind inserts a new identity_id row after the previous current row is closed.
- Old inbound rows retain the identity_id and customer_id captured at acceptance. Completed history remains historical evidence; current-state reads and commits must still check that the mapping is currently verified.

### 4.2 State transitions

Allowed lifecycle:
- unverified → verified, rejected or review_required;
- review_required → verified or rejected;
- verified → revoked or superseded;
- revoked/superseded are terminal historical states. A new binding creates a new identity_id; do not reactivate the old row in place.

Each verification/revocation/rebind must record a non-empty reason, actor/account context, evidence/source reference and approval reference where required. Do not put raw provider payloads or unnecessary PII in the audit record.

### 4.3 Required constraints

Migration 004 must preserve the existing one-current-verified partial unique index from Migration 001. Add only the new open-candidate partial unique index on (business_id, channel, channel_account_id, platform_user_id) WHERE verification_status IN ('unverified','review_required'); a preflight must stop if existing data violates it.
2. Validity metadata such as verified_at, revoked_at, valid_from and valid_until, with checks that match each lifecycle status.
3. An identity_operations audit table recording operation type, identity_id, previous/new customer_id references, actor, reason, evidence reference, approval reference and timestamp.
4. A unique operation/idempotency reference so replaying an operator action cannot apply a second rebind.
5. No per-account auto-create policy is implemented in Phase 1 v1. Unknown participants remain code-fixed review-only; policy configurability is deferred.

Do not add a second identity map table. Keep customer_channel_identities as the one authoritative mapping history.

### 4.4 Required atomic identity APIs

Implement exact, SECURITY DEFINER, fixed-search-path functions in a separate migration:
- provision_customer_identity: create an unverified candidate for an explicitly supplied existing canonical Customer_ID with source/evidence/approval references. It must not create a customer record or auto-verify a binding.
- verify_customer_identity: promote an unverified/review binding using a controlled evidence reference; reject if another current verified mapping already exists.
- revoke_customer_identity: close the current binding with reason/evidence/approval; never delete history.
- rebind_customer_identity: atomically close the prior binding and create the replacement mapping to an explicitly supplied customer_id; never infer the destination.
- resolve_inbound_identity remains the runtime attachment operation. It must only attach one exact currently verified mapping and safely requeue the affected inbound event.

Normal crm_runtime execution must not be able to call provision/verify/reject/revoke/rebind operator APIs. Migration 004 grants those exact functions to the controlled crm_migrator role only. Automatic channel-scoped customer creation and a configurable unknown-identity policy are deferred; do not expose a runtime customer-creation function in Phase 1 v1.

### 4.5 Revocation race and pending messages

A revocation cannot strand a claimed event or silently allow a stale worker to commit against a revoked identity.

The revocation function must:
- acquire locks in the implemented global order: verified channel-account SHARE → participant-scoped transaction advisory lock → operation-idempotency advisory lock → affected conversation rows → affected inbound rows → identity row → related outbox rows;
- reject with a structured pending_work outcome while any affected inbound event is accepted/queued/claimed/processing/retry/dead_letter/review_required, an unresolved NULL-identity review event exists for that participant, an active frozen response-batch range still owns it, or an outbound provider attempt is attempting/unknown;
- require the operator to drain, cancel or move pending work to identity_review before retrying the revocation;
- after the preconditions pass, atomically cancel only still-pending unsent outbox intents; preserve attempting/unknown sends as blockers; then update the identity lifecycle record and append the audit record. The identity lock is acquired before matching outbox locks, matching `claim_outbound_intent` order.

State read and state commit continue to verify the current identity row under a shared lock. Thus a concurrent worker either commits while the identity is still verified, or the revocation wins and the stale worker fails closed. No historical inbound payload or committed customer-state event is rewritten.

## 5. Retention and content minimization contract

### 5.1 Separate content from idempotency evidence

Keep the smallest metadata needed to recognize a replay after content has expired:
- scoped idempotency key;
- provider event/update/message identifiers;
- canonical payload hash;
- received/handled timestamps and terminal lifecycle status;
- customer/conversation reference only while the approved identity-retention policy permits it.

Do not keep full canonical provider payloads indefinitely merely because an idempotency row must remain available.

### 5.2 Policy registry — no invented duration

Add crm_control.retention_policies in migration 005, keyed by business and record_class, with:
- positive retention_days;
- policy_version;
- active flag and effective timestamps;
- approved_by, approved_at and non-empty approval_reference;
- optional legal_hold support on individual records.

Required record classes:
- provider_update_payload;
- inbound_canonical_payload;
- inbound_conflict_detail;
- customer_state_delta_detail;
- customer_state_event_conflict_detail;
- outbound_message_content;
- provider_receipt_detail where raw detail is retained;
- identity_history;
- customer_state_snapshot where an archive/deletion policy is approved.

Do not invent or hard-code retention durations. A production account must have an active, owner-approved policy for every content class it persists. A missing policy blocks durable acceptance of that content class; it must never silently mean unlimited retention. Synthetic policy values may be used only inside an explicitly approved disposable test database.

### 5.3 Expiry and purge behavior

Migration 005 must add row-level retention_until, content_purged_at and policy_version metadata to the relevant content-bearing records. At write time, resolve the active approved policy and calculate retention_until in PostgreSQL. Do not trust an LLM, n8n expression or caller to set an arbitrary expiry.

Add a bounded purge API/job with these properties:
- small fixed maximum batch size per call;
- uses FOR UPDATE SKIP LOCKED so parallel purge workers do not process the same row;
- is idempotent and records one audit row per purge run/class;
- clears content-bearing JSON/text/payload references while preserving only the minimum approved idempotency/status/hash metadata;
- never deletes unresolved identity_review, review_required, retryable, processing, claimed, dead-letter or unknown-send cases until an explicit disposition permits it;
- never purges a current verified identity mapping or active customer_state snapshot through the generic payload purge;
- respects legal_hold;
- returns per-table/per-class counts and the policy version applied.

The generic purge operation should redact expired content, not cascade-delete the logical inbox, customer identity, state version or send-idempotency records. Customer erasure/archive is a separate audited operation with its own referential-integrity and legal-hold checks.

### 5.4 Record-specific rules

| Record | Expiry behavior |
|---|---|
| provider_update_journal | After its event is terminal (dispatched/ignored or explicitly resolved), redact canonical_payload after retention_until; keep update ID, payload hash, handling status and inbound link. |
| provider_update_conflicts / inbound_conflicts | After conflict disposition and retention expiry, redact conflicting payload/identity/diagnostic detail; keep conflict type, hashes, counts and timestamps. |
| inbound_messages | After completed processing and expiry, redact canonical_payload and payload_reference; keep scoped key, hash, sequence, provider IDs and terminal status needed for idempotency/audit. |
| customer_state_events | After committed/no_change and expiry, redact extraction_delta, field_provenance and warnings; preserve inbound link and expected/committed state versions. Do not purge pending/conflict/review events. |
| customer_state_event_conflicts | Redact changed extraction evidence only after explicit conflict disposition and expiry. |
| outbound_outbox | After accepted/rejected/cancelled and expiry, redact message_payload; preserve send key, provider message ID, outcome and acceptance timestamp. Unknown is not purge-eligible until reconciled. |
| identity history | Keep current verified mapping while operationally active. Revoke/supersede records are eligible only under an approved identity-history policy and after no pending inbound reference requires them. |
| customer_state | Do not apply a generic TTL. Use a separate approved archive/erasure process so an active customer is not silently reset. |

External raw-object storage, n8n execution logs, Docker backups and off-host backups are separate retention surfaces. The PostgreSQL purge job does not erase those copies; each needs its own documented retention/deletion control before production use.

## 6. Migration and API plan

Do not change migrations 001–003 in place; their normalized checksums are already referenced by the sandbox preflight and checkpoint records.

Migration 004 is identity-only and has a matching rollback:
1. add validity/closure metadata and lifecycle statuses to the existing identity table;
2. reuse Migration 001's current-verified unique index and add one-open-candidate uniqueness with a duplicate-data preflight;
3. add the identity_operations audit ledger;
4. add migrator-only provision/verify/reject/revoke/rebind APIs and a bounded review-ID listing API;
5. replace accept_inbound_message with the same signature/result while adding the participant advisory lock needed to serialize ingress against identity changes;
6. guard revoke/rebind against pending inbox work, open batch ranges, ambiguous outbound sends and pending outbox cancellation.

Migration 005 is reserved for the retention policy registry, per-class row expiry/content-redaction metadata, legal holds, bounded purge APIs and purge audit. It is not part of Migration 004 and cannot be frozen until retention durations and legal-hold/conflict-disposition rules are owner-approved. Add a matching reverse-order rollback for each migration. Update migration README, checksum preflight and API contracts only after the migration text and static checks are internally consistent. Never rewrite the frozen checksum of migrations 001–003 to hide a schema change.

The current crm_app credential is a bootstrap superuser. Do not use it in customer workflows. Provision a separate schema owner/migrator and a least-privilege crm_runtime credential only after the schema and approval gates are frozen.

## 7. Dependency-ordered remaining gates

1. Verify the actual Bale bot account ID with a read-only provider identity call; confirm trusted business_id A001 and register the verified provider account ID against the internal channel_account_id.
2. Keep the Phase 1 v1 unknown-participant policy review-only. Any future move to automatic channel-scoped customer creation requires a separate design, owner approval and a new migration; legacy User_ID values are never auto-linked.
3. Approve retention durations and legal-hold/disposition policy for the listed record classes. No default durations are assumed.
4. Complete static and PostgreSQL 17 review of identity migration 004, then separately approve retention periods and freeze migration 005. The combined 001→005 package cannot be called production-ready before both are parser/apply/rollback validated.
5. Obtain explicit approval for the disposable synthetic database target/write rehearsal. The live crm_state database and Docker volume are not a test sandbox.
6. Create the separate migration/runtime roles and n8n runtime credential. Do not assign CRM PostgreSQL - Local to normal customer workflows.
7. Apply and test only against the approved disposable PostgreSQL target. The registered acceptance register remains the fixed 45 scenarios; run only D01/D06/D07 and G01–G03 after their prerequisites pass.
8. After durable ingress is proven, wire commit-before-ack, account-level ordered dispatch and the transactional outbound outbox. Keep the main workflow inactive/unpublished until explicit release approval.

## 8. Test-scope protection and stop point

This design adds no new test IDs and changes no existing scenario status. Do not repeat the 33 PASS_CANDIDATE suites or run speculative credential/model permutations. The finite test register in Spec 119 remains authoritative.

Stop architecture work when:
- exactly one current verified identity binding is database-enforced;
- identity provision/verify/revoke/rebind are audited and race-safe;
- every content-bearing class has an approved retention policy and bounded purge behavior (Migration 005, still blocked);
- the one-inbox/one-conversation-lease/customer-state/event/outbox boundaries are reconciled into migration 001–004;
- the public-provider route and commit-before-ack semantics are specified.

Only then proceed to the registered persistence acceptance and controlled release gates. A design pass is not a database transaction PASS and does not authorize real message traffic.


## Outbox lifecycle addendum — 2026-11-10

Migration 004 now coordinates identity lifecycle with the durable outbound outbox. After locking conversation/inbound rows and the identity row, the helper locks all matching pending/attempting/unknown outbox rows in identity→outbox order. `pending` intents are atomically cancelled and counted in the audited revoke/rebind result; `attempting` and `unknown` remain `pending_work` until the provider outcome is reconciled. The identity row SHARE lock in `claim_outbound_intent` serializes sender claims against this operator path. Smoke fixture: 38 source-level assertions, NOT EXECUTED. Normalized migration checksum: `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`.
