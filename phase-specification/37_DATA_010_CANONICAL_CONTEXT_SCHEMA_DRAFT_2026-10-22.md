# DATA-010 — Canonical Customer Context Schema v1 (Draft)

**Status:** DRAFT_CANDIDATE — logical contract only; not approved for physical mapping or main-workflow changes.  
**Date:** 2026-10-22  
**Dependencies:** DATA-002, DATA-006, DATA-008, DATA-009, MEM-001/002/003/005/006, ID-001, CFG-001.  
**Consumers inspected read-only:** main `bale_crm 2`, draft version `c1c3005f-04cf-4aa6-9300-ceb612318b74`, inactive / `activeVersionId=null`; node `Build Customer Context`. The node currently expects a flattened input projection (Profile/Facts/Preferences objects, array-valued Needs/Pain_Points/Open_Questions/Buying_Signals/Risk_Flags, object-valued Purchase_History/Service_History/Current_State/Automation_State, and `Recent_Turns={items,max_turns}`). It derives `User_ID`/customer_exists from the platform User_ID and does not currently preserve all identity/provenance fields in its output. This is a known integration gap, not an instruction to modify that node now.

## 1. Decision this draft makes

Gemini's FX-001–FX-008 pack and T-396 use incompatible shapes. Do not compare or implement them as if they shared a schema. This document proposes one canonical envelope plus an explicitly named compatibility projection for the existing builder.

The intended logical layers remain separate:
1. **Scope / identity:** which business, channel account and platform user are bound to which canonical Customer_ID.
2. **Current inbound:** the message currently being answered; never a historical Recent_Turn.
3. **Customer context:** compact profile/state/summaries, current preferences/facts, prior exchanges and legacy history snapshots.
4. **Provenance and diagnostics:** source refs, evidence class and warnings alongside values, not inferred from free text.
5. **Lifecycle:** processing, response preparation and delivery are separate.

This is a candidate schema; it becomes approved only after the physical DATA-006/DATA-008 crosswalk, identity contract ID-001, and the owner/domain config scope are reconciled. Exact read-only node findings (including lost Customer_ID/inbound IDs, User_ID-only customer_exists logic, and the implicit max-turns default of 20) are documented in [42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md](42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md).

## 2. Top-level adapter result envelope

An adapter call returns exactly one envelope. It must never return a consumable context if its status is rejected/blocked.

| Field | Type | Rule |
|---|---|---|
| `contract_version` | string | Exact value `crm.customer-context/1.0.0` for this draft contract. A breaking shape change increments version. |
| `adapter_status` | enum | `ACCEPTED`, `ACCEPTED_WITH_WARNINGS`, `REJECTED_MISSING_BUSINESS`, `REJECTED_MISSING_CUSTOMER`, `REJECTED_AMBIGUOUS`, `BLOCKED_AMBIGUOUS_HEADER`, `INVALID_INPUT`. |
| `error` | object or null | For rejected/blocked status, include stable `code` and safe diagnostic; otherwise null. No raw secrets. |
| `scope` | object or null | Required for accepted outputs; contains all identity namespaces separately (below). |
| `Current_Inbound` | object or null | Required for accepted outputs. Kept outside `Customer_Context.Recent_Turns`. |
| `Customer_Context` | object or null | Must be non-null only when `adapter_status` is accepted. For every rejected/blocked/invalid status, it is **null**. |
| `Provenance` | array | Per-field source/evidence metadata. Never fabricate provenance if unavailable. |
| `Source_Refs` | string array | Record/turn refs actually used by this adapter invocation, deduplicated and scoped. |
| `Warnings` | string array | Non-fatal data limitations, inference limitations or legacy-schema caveats. |
| `Diagnostics` | array | Stable diagnostic codes suitable for tests/logging; must not contain customer secrets or credential data. |

### 2.1 Scope / identity

```json
{
  "Business_ID": "BIZ_SYN_A",
  "Customer_ID": "CUST_SYN_001",
  "Channel": "bale",
  "Channel_Account_ID": "account-synthetic-01",
  "Platform_User_ID": "900001",
  "Identity_Binding_ID": "MAP-SYN-001",
  "Binding_Type": "EXPLICIT_SINGLE_BUSINESS",
  "Binding_Provenance": ["SYNTHETIC_CONFIG"]
}
```

- `Business_ID` and `Customer_ID` are canonical scope keys. An accepted context requires an explicit, unambiguous mapping.
- `Platform_User_ID` is the identifier supplied by a channel (often legacy `User_ID`). It is **not** a synonym for `Customer_ID`.
- Never merge customers based only on display name/username. A platform ID collision across businesses/channels must not mix history.
- `Channel` / `Channel_Account_ID` may be explicitly unknown only if the approved first-release channel contract permits it. Their absence must not broaden the identity search silently.
- A source containing mixed rows with and without business scope cannot be made safe by a binding that only describes one of them; reject/block unless a separately defined rule proves scope.

### 2.2 Current inbound

```json
{
  "Turn_ID": "TURN_SYN_101",
  "Inbound_Message_ID": "MSG_SYN_101",
  "Conversation_ID": "CONV_SYN_001",
  "Customer_Message": "سلام، روغن ۵W30 موجود داری؟",
  "Received_At": "2026-10-01T10:00:00+03:30",
  "Source_Ref": "INBOUND-SYN-001"
}
```

- `Turn_ID` and `Inbound_Message_ID` are separate identifiers.
- Current inbound is mandatory for accepted request contexts and remains separate throughout the flow.
- Recent history filters out the current inbound by matching either available stable identity (`Turn_ID`, `Inbound_Message_ID`) before selecting the last five exchanges.
- `Received_At` is a timezone-aware timestamp if the source provides one. Never attach a timezone to a date-only value by guesswork.
- Current inbound does not become an old completed exchange merely because a legacy snapshot repeats its text/ID.

## 3. Customer_Context contract

The following shapes are the **canonical logical context**. Values may be projected into the existing flat `Build Customer Context` input only through a named and tested projection; do not blur canonical shape with the legacy node's current input shape.

| Field | Canonical type | Meaning / constraints |
|---|---|---|
| `Profile` | object | Minimal customer attributes required for the current task. Do not add age/gender/city to every prompt by default. |
| `Facts` | object | Only sourced facts. Missing Facts remains `{}`; never construct facts from Customer_Insights or an LLM guess. Detailed field provenance is in `Provenance`. |
| `Preferences` | object | Preference key/value projection for compatibility. Explicit/inferred/unknown, source turn, observed time and status are held in `Provenance`; do not mark a preference explicit without evidence. |
| `Needs` | string array | Explicitly sourced or separately classified needs; if semantically extracted from current text, the extraction step and its evidence/provenance must be recorded. |
| `Pain_Points` | string array | Sourced observations; distinguish explicit customer statements from inferred analysis in Provenance. |
| `Complaints` | object | Current complaint/issue projection. Multi-complaint history requires stable issue references; do not conflate multiple cases into an unkeyed status. |
| `Current_State` | object | Versioned current projection: `intent`, `active_entities`, `constraints`, `decision`, `next_action`, `open_questions`, `source_turn_ids`; optional domain state must be explicitly sourced/classified. |
| `Purchase_History` | object | For a legacy flat row, a `source_type=legacy_snapshot`, `authoritative=false` object only. It cannot be represented as transaction events unless an approved transaction source actually supplies those events. |
| `Service_History` | object | For a legacy flat row, a `source_type=legacy_snapshot`, `authoritative=false` object only. It cannot assert a verified service event without an approved event source. |
| `Active_Cases` | array of objects | Current keyed cases only. An unlinked free-text complaint is not enough to invent a structured case. |
| `Recent_Turns` | object | `{ "max_turns": 5, "items": [...] }`, chronological oldest-to-newest. The baseline is five previous completed exchanges. |
| `Conversation_Summary` | string | Compact rolling summary of current topic/options/constraints/decision/open questions. Not a transcript and not a replacement for source events. |
| `Memory_Summary` | string | Compact durable memory for future sessions, with important assertions traceable through Provenance. |
| `Customer_Insights` | string array | Qualitative analysis/inferences. Never silently copied into Facts. Unknown/low-confidence insight stays labelled as such in Provenance. |
| `Open_Questions` | array | Unresolved question/candidate objects or documented string entries, consistently typed per the final sub-schema. Resolved questions must not remain active. |
| `Priority_Signals` | object | Sourced/inferred urgency/priority indicators with freshness and provenance; not facts by default. |
| `Buying_Signals` | string array | Analysis signals; source/time and explicit-vs-inferred class live in Provenance. |
| `Risk_Flags` | array | Time-bounded keyed flags where applicable; include source/status/expiry semantics in Provenance. |
| `Automation_State` | object | Internal workflow state only; never a substitute for delivery acknowledgment. |
| `Last_Message_At` | timestamp or null | Time of inbound receipt/accepted processing according to the approved lifecycle rule. |
| `Last_Response_At` | timestamp or null | Time of confirmed delivery only. Null when no reliable delivery acknowledgment is available. |
| `Memory_Version` | integer or null | Version of persisted state, not a count of rows or model calls. |
| `Processing_Status` | enum/string or null | Processing lifecycle; separate from response and delivery. |
| `Response_Status` | enum/string or null | Response preparation/finalization lifecycle; does not itself prove delivery. Legacy literal values may be preserved separately. |
| `Delivery_Status` | enum | `not_attempted`, `pending`, `confirmed`, `failed`, `unknown`, or `unknown_legacy`. A bare legacy `Response_Status=sent` is insufficient to make this `confirmed`. |
| `Followup_State` | value or null | Projection only; multiple follow-ups require per-task keyed records. |
| `Next_Followup_At`, `Last_Followup_At` | timestamp/value or null | Keep date-only values as date-only; enum and time semantics need final follow-up contract. |
| `Contact_Preference` | value or null | Preference is distinct from contact permission/consent. |
| `Opt_Out` | boolean or unknown/null | Hard suppression; unknown is not false. Never override from inference. |

### 3.1 Recent_Turns item

```json
{
  "turn_id": "TURN_SYN_202",
  "inbound_message_id": "MSG_SYN_202",
  "customer_message": "کیفیت برام مهمه",
  "assistant_response": "برای انتخاب دقیق‌تر، کیفیت و مشخصات را بررسی می‌کنم.",
  "created_at": "2026-10-05T11:00:00+03:30",
  "delivery_status": "unknown_legacy",
  "source_refs": ["FIX-REC-202"]
}
```

An item is eligible only if the source record has a non-empty customer message and a non-empty paired assistant response. If a failed/pending/unknown delivery record still contains a response, whether it counts as a “completed exchange” must follow the final product rule; default safely to including only exchanges defined as complete by the approved contract. Do not invent previous turns absent from the input history.

## 4. Provenance sub-schema

Each material state value needs an explicit provenance record when provenance exists. Unknown provenance must be represented rather than implied.

```json
{
  "field_path": "Customer_Context.Preferences.brand",
  "evidence_class": "unknown",
  "status": "current",
  "source_refs": ["FIX-REC-008"],
  "source_turn_id": null,
  "observed_at": null,
  "confidence": null
}
```

Allowed `evidence_class`: `explicit`, `derived`, `inferred`, `unknown`.  
Allowed status should distinguish at least `current`, `stale`, `superseded`, `resolved`, where relevant. A missing source turn is null/absent according to one schema rule, never a fabricated ID. `Provenance` is an array on the outer envelope; `Source_Refs` contains only references actually used.

## 5. Status and fail-closed rules

1. If Business_ID is missing/ambiguous, status is a specific rejection and `scope=null`, `Customer_Context=null`.
2. If canonical Customer_ID is missing/ambiguous, reject; do not treat a platform User_ID or username as Customer_ID without ID-001 mapping.
3. If duplicate headers make a source field ambiguous (the current reported Customer_State issue), use `BLOCKED_AMBIGUOUS_HEADER` for any mapping relying on those unresolved positions; do not select a duplicate by name or row order.
4. All rejected/blocked outputs have `Customer_Context=null`; they never carry a populated context that a downstream Agent could accidentally consume.
5. Missing/null/empty string/empty array/empty object/0/false/literal `unknown`/source error are distinct states. A normalization may produce a consumer default only if the original state is retained in field provenance/diagnostics where it affects behaviour.
6. A row with `Assistant_Response` present but no reliable receipt can preserve response text, but `Delivery_Status=unknown_legacy` and `Last_Response_At=null`.
7. Never synthesize `Response_Status=sent` from a missing field or from current inbound text. If legacy source literally has `sent`, preserve it in a `Legacy_Response_Status` field/metadata; do not interpret that literal as delivery confirmed without receipt evidence.
8. Any semantic extraction of Needs/intent from the current inbound is a distinct classifier/planner responsibility. The deterministic legacy adapter may map explicit fields and must label any classifier-derived field with source input and classifier evidence.
9. `Facts` remain empty when only `Customer_Insights` contains a qualitative inference such as “probably owns a Peugeot 206”.
10. Purchase/service counts and recent-item snapshots from the legacy row stay non-authoritative until DATA-002/DATA-007 identify and approve event sources.

## 6. Compatibility projection for current Build Customer Context

The inspected node currently accepts the following **flat, legacy-shaped inputs**: `User_ID`/`Current_User_ID`, `User_Message`/`Current_User_Message`, `User_Profile`/`Current_User_Profile`, lower-case `business_id`, `Profile`, `Facts`, `Preferences`, `Needs`, `Pain_Points`, `Complaints`, `Current_State`, `Purchase_History`, `Service_History`, `Active_Cases`, `Recent_Turns={items,max_turns}`, `Conversation_Summary`, `Memory_Summary`, `Customer_Insights`, `Open_Questions`, `Priority_Signals`, `Buying_Signals`, `Risk_Flags`, `Automation_State`, `Last_Message_At`, `Last_Response_At`, `Processing_Status`, `Response_Status` and `Memory_Version`.

That current interface is a **compatibility projection**, not the canonical envelope. Before any integration change, a projection must explicitly map:
- canonical `scope.Business_ID` to consumer `business_id`;
- `scope.Platform_User_ID` to legacy `User_ID`, while preserving `scope.Customer_ID` as a separate field;
- `Current_Inbound.Customer_Message` to the current user message fields and retain inbound/turn IDs separately;
- canonical `Recent_Turns.items` to the nested `Recent_Turns.items` wrapper and filter current inbound by stable IDs;
- canonical values to the exact input types currently validated by the node (object/array/string), without silent coercion.

The existing node currently computes `customer_exists` from `input.User_ID` and its Recent_Turns map does not preserve Inbound_Message_ID or Delivery_Status. These are explicit GEN-003 / DATA-010 integration gaps to plan later; no main code was changed here.

## 7. Acceptance tests for DATA-010 (contract, not yet executed)

- **S1 Accepted scope:** valid Business_ID + Customer_ID mapping produces an accepted envelope and distinct identity values.
- **S2 Fail-closed business:** missing/ambiguous business produces a rejection with `Customer_Context=null`.
- **S3 Fail-closed customer:** missing/ambiguous Customer_ID produces a rejection with `Customer_Context=null`.
- **S4 Tenant collision:** the same Platform_User_ID in two businesses never exposes the other tenant's history.
- **S5 Current inbound de-dup:** current Turn_ID and Inbound_Message_ID are absent from Recent_Turns even if legacy row repeats them.
- **S6 Five turns:** the five expected source exchanges actually exist in input, both sides are non-empty and order is chronological; no expected history may be invented.
- **S7 Incomplete history:** an actual incomplete source record exists in input and is excluded for the exact defined rule.
- **S8 Sent/delivery:** legacy `sent` without response-receipt evidence never becomes Delivery_Status=confirmed.
- **S9 Fact/insight:** insight-only source keeps Facts empty and preserves the Insight separately.
- **S10 Preference provenance:** preference without turn evidence uses `evidence_class=unknown`; no explicit claim is created.
- **S11 Values:** missing/null/empty/0/false/unknown/source-error semantics stay distinct where behavior depends on them.
- **S12 Schema/projector:** compatibility projection matches inspected builder input types and preserves identity, current-inbound IDs and provenance in its output contract.
- **S13 Legacy snapshots:** purchase/service snapshots remain `authoritative=false`.
- **S14 Invalid schema:** duplicate-header-dependent mapping blocks before any downstream context is consumed.

## 8. Open decisions and implementation gate

- DATA-008 must non-destructively resolve/confirm actual Customer_State header positions before physical mapping; this document cannot resolve repeated names from a report alone.
- DATA-002/DATA-006/DATA-007 must mark the source of truth, exact physical fields, freshness and authoritative Product/Service/Purchase sources.
- ID-001 must specify the exact key and approved mapping source for Business_ID/Channel/Account/Platform_User_ID to Customer_ID.
- CFG-001/SCOPE-001 must define business-level currency/unit, locale/tone, approved domains and source rules; there is no global currency/industry default.
- ARCH-001 must make agent role/projection boundaries and provider quota/latency budgets explicit.
- Before implementation, owner-dependent first-release channel/domain choices remain proposals/open in their respective tasks. Do not ask again for already known generic/multi-business/memory/provenance goals.
- This draft changes documents only. No Sheet, main node/workflow, caller, sender, Qdrant or Product Indexer was changed or executed.
