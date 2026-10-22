# ID-001 — Business/Channel/Customer Identity Bridge Contract (Draft) — 2026-10-22

**Status:** DRAFT_CREATED; mapping source and physical representation remain open.  
**Priority:** MUST / Phase 1.  
**Dependencies:** DATA-006, DATA-008, GEN-002, GEN-003, CFG-001, CHN-001, SEC-001, DATA-010.  
**Related evidence:** T-395 multi-business contract simulation (Execution 3020) is scoped in-memory evidence only; it does not certify current main workflow routing or a physical identity map. The synthetic `TEST_Channel_Identity_Map` is a test fixture, not an approved physical schema.

## 1. Purpose and non-negotiable identity rule

Resolve the business and canonical customer before loading customer state or retrieving customer history. A platform user identifier is scoped to a platform/channel account and business; it is not automatically the canonical Customer_ID.

Proposed mapping:

```
Business_ID + Channel + Channel_Account_ID + Platform_User_ID
    -> Customer_ID
```

Where a provider does not expose one of these fields, use an explicitly documented, channel-approved alternative key. Never broaden a lookup by dropping a missing key silently.

## 2. Identifier definitions

| Identifier | Definition | Usage / safety rule |
|---|---|---|
| `Business_ID` | Canonical tenant/business key | Required before state or catalog lookups. Supplied from approved workflow/channel configuration, not inferred from message text or first row. |
| `Channel` | Normalized connector name (e.g. Bale, Telegram, Instagram) | Use a controlled enum/registry. Unknown channels are not merged. |
| `Channel_Account_ID` | The specific business account/bot/page that received the message | Required when a business has multiple accounts on the same channel or when the connector provides this scope. |
| `Platform_User_ID` | Provider's native sender identifier | Preserve as a string; use provider-specific normalization only where documented. Do not coerce to an integer or change case/format generically. |
| `Customer_ID` | Canonical business-local customer identity | Persistent state key, always kept separate from `Platform_User_ID`. |
| `Conversation_ID` | Provider thread/conversation ID if supplied | Groups related turns; not a substitute for customer identity. |
| `Inbound_Message_ID` | Provider event/message ID | Idempotency component; not a substitute for Turn_ID. |
| `Turn_ID` | Internal canonical turn ID | Unique within its defined scope; preserve separately from Inbound_Message_ID. |
| `Identity_Binding_ID` | Stable record/version identifying mapping decision | Needed when mapping source supports it; if not present, diagnostics must still indicate which approved mapping rule was applied. |

## 3. Resolution algorithm contract

1. Validate inbound structure and permitted channel/account.
2. Resolve `Business_ID` from an explicit trusted workflow/channel configuration. If absent/unknown/duplicated, reject before business/customer data lookup.
3. Resolve identity using the full approved composite key. Prefer a source-managed map or an owner-approved deterministic single-business binding only when its uniqueness is guaranteed.
4. Exactly one active mapping is acceptable. Zero mappings follows an explicit new-customer/unmapped-user path only if the business has authorized it; it must not borrow another customer's history. More than one matching/overlapping active mapping is ambiguous and fails closed.
5. Validate that the resolved Customer_ID belongs to the selected Business_ID. The same Customer_ID reused across different tenants is not implicitly a shared person record.
6. Only after scope is resolved may Customer_State/history be read with the composite `Business_ID + Customer_ID` key. For an existing legacy consumer that only knows User_ID, a compatibility projection may include Platform_User_ID in `User_ID`, but the canonical Customer_ID must travel separately and must not be silently replaced.
7. Persist/use the resolution evidence in `scope` and `Provenance`; do not store raw message text as identity proof.

## 4. Resolution outcomes

| Outcome | Required result | Prohibited behaviour |
|---|---|---|
| Exact active mapping | `RESOLVED` with Business_ID and Customer_ID | No cross-tenant history search. |
| Valid new platform user, no map | `UNMAPPED_NEW_CUSTOMER` only if new-customer creation is allowed for that business | Never pick first matching state row or reuse a same-username customer. |
| Missing Business_ID | `REJECTED_MISSING_BUSINESS` | No shared/unscoped lookup. |
| Missing platform identifier and no approved alternative | `REJECTED_MISSING_PLATFORM_ID` | No username-only guess. |
| Missing/ambiguous Customer_ID mapping | `REJECTED_MISSING_CUSTOMER` or `REJECTED_AMBIGUOUS_IDENTITY` | No context for downstream agents. |
| Duplicate active bindings | `REJECTED_AMBIGUOUS_IDENTITY` | No first-row selection. |
| Mapping belongs to another business/channel account | `REJECTED_SCOPE_MISMATCH` | No automatic transfer or merge. |
| Duplicate inbound idempotency key | Continue/reconcile the same turn according to persistence contract | Do not create duplicate turn/fact or repeat delivery blindly. |

All reject outcomes must return a non-consumable error envelope with `Customer_Context=null`; a populated expected context under a rejected status is contractually invalid.

## 5. Mapping source and data lifecycle

- The logical entity name `Channel_Identity_Map` is already used in design docs and in a synthetic TEST_ tab, but the original Google workbook report says no original Channel_Identity_Map existed before the TEST_ layer. Therefore its physical existence/storage/ownership is **not approved or proven**.
- DATA-006/DATA-008 must reconcile current physical fields. Do not create or modify a tab as a side effect of this draft.
- The mapping source itself needs: Business_ID, Channel, Channel_Account_ID, Platform_User_ID, Customer_ID, status, created/updated timestamps, mapping source/provenance and optional supersession/revocation reference. Exact columns are a logical proposal only.
- Mapping updates must be versioned/auditable. A stale, revoked or replaced identity link must not continue to read another customer's context.
- Username/display name is descriptive only. Identity consolidation across different platform users or channels requires an explicit approved identity-resolution rule and evidence; similarity is insufficient.
- A tenant config can bind a connector account to a Business_ID, but it cannot by itself prove that every platform user ID maps to a canonical Customer_ID unless its mapping semantics guarantee this.

## 6. Privacy and least privilege

- Select only the resolved customer's context. Do not send a multi-customer result set to agents and expect prompts to self-filter.
- Keep different Business_IDs and Channel_Account_IDs isolated through the complete path: identity resolution, state lookup, retrieval filter, summaries, tool calls, logs, memory update and follow-up queues.
- Project only the context fields needed for the current task; profile/demographic attributes are not identity keys.
- Identity conflict, opt-out and contact permission are deterministic controls. Do not ask an LLM to choose between conflicting customer IDs.
- Synthetic test fixtures only; no real identifiers or secrets in GitHub evidence.

## 7. Required regression cases

1. Same Platform_User_ID under two different Business_IDs resolves to two isolated Customer_ID values.
2. Same username but different Platform_User_IDs does not merge.
3. Same business/platform user across two Channel_Account_IDs stays separate unless an approved cross-account rule exists.
4. Missing Business_ID rejects before state lookup.
5. Missing Platform_User_ID and no approved alternative rejects.
6. Zero/one/multiple matching map rows take distinct outcomes; multiple never selects the first row.
7. Mapping status revoked/superseded is not used.
8. A Customer_ID mapped to another business is rejected.
9. A legacy row without business scope is accepted only when the source binding proves a unique single-business boundary and source rows are all in that boundary.
10. A mixed row set with missing and present Business_ID rejects instead of partially filtering.
11. Customer_State query uses Business_ID plus canonical Customer_ID or a documented legacy bridge; User_ID-only lookup cannot claim tenant isolation.
12. Duplicate inbound message uses a scoped idempotency key and cannot create a second turn.
13. Rejected identity outcome has `Customer_Context=null` and cannot reach downstream answer agents.
14. The output preserves both canonical Customer_ID and channel-native Platform_User_ID without substitution.

## 8. Acceptance / implementation gate

ID-001 is ready to close only when the mapping source/physical representation is approved, uniqueness and status semantics are explicit, GEN-002/003 and DATA-010 agree on the key, and a no-I/O synthetic suite proves the positive and negative cases above. T-395 alone does not close this task; it did not verify the live main workflow or physical map.

This document changes design artifacts only. No sheet, workflow, caller, sender, Qdrant or Product Indexer was executed or changed.
