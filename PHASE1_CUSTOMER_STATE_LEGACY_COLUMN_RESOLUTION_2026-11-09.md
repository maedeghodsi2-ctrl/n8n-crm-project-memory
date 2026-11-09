# Phase 1 — Customer_State Legacy Column Ambiguity Resolution
Date: 2026-11-09
Status: **Logical resolution approved as the working implementation contract. Legacy Sheet remains read-only. No Sheets writes, PostgreSQL DDL, n8n workflow mutation, or provider traffic occurred.**

## 1. Decision in one paragraph

We will stop trying to guess which duplicate physical Google Sheets column is "the real one." The current original `Customer_State` tab is a legacy input artifact, not the operational write target. PostgreSQL will become the canonical operational state/event store after its migration and least-privilege gates pass. The original `Customer_State` and `CRM_Final` tabs will remain read-only. Every physical cell is preserved by column position during any future legacy import. A canonical value is produced only when the copies agree, one copy is populated, or a safe typed merge rule exists (timestamps/version counters). Conflicting summaries/statuses are quarantined as legacy conflicts; neither first nor last duplicate column silently wins.

This resolves the ambiguity without repeated owner/Gemini audits and without risking an incorrect overwrite of historical customer data.

## 2. What the evidence actually establishes

### Source limitations
- Spec 83 records an owner-supplied ordered header/sample report: 58 positions in `Customer_State` (A:BF) and 49 in `CRM_Final` (A:AW). It is not a fresh all-row Google Sheets read performed in this session.
- The sample suggests that the later block can contain newer values (e.g. timestamps/status/version), but Spec 83 explicitly says one sample does not prove all-row writer precedence.
- The old Gemini audit summaries contain contradictions. The later contradiction-reconciliation note in `CURRENT_STATE.md` says the code output had `Automation_State.opt_out=false` and `contact_preference=null`; later prose reversed those values.
- The same later audit explicitly says `Customer_State!BE` equaled `Customer_State!AW` (the reported `Last_Response_At`) and is **not an Opt_Out target**. Thus the `BE=Opt_Out` header is not a trustworthy semantic mapping. Treat BE as a mislabelled/ambiguous legacy timestamp cell, not consent.
- Main `bale_crm 2` currently has one `Load Customer State` read node with lookup `User_ID` and `returnFirstMatch=true`. It is not a writer. The main workflow is inactive/unpublished. Current active workflows `aliagha` and `Product Indexer` were inspected: neither has a Google Sheets node. No active workflow writer exists from which duplicate-column write precedence could be inferred.
- T-451 and T-427 are synthetic adapters; they prove logical/positional handling but do not establish all-row live Sheet values or an operational writer.

Conclusion: no defensible source evidence supports a blanket "always choose the rightmost duplicate" rule. We will not invent one.

## 3. Deterministic resolution for all nine duplicate pairs

The following is the exact adapter rule for a future read-only legacy import. It preserves all source values and creates a canonical projection only under deterministic conditions.

| Duplicate pair | Logical field | Canonical import rule | Runtime use |
|---|---|---|---|
| Q / AG | Conversation_Summary | If equal after trim, use the value. If only one non-empty, use that one. If both differ, set canonical summary to unknown and preserve both under `legacy_variants` with `review_required`. | Conflicting legacy summary is not passed to the answer prompt as an authoritative summary. |
| R / AH | Memory_Summary | Same equal/single/conflict rule as above. | Conflicts remain audit-only; do not choose one silently. |
| S / AI | Customer_Insights | Same equal/single/conflict rule. | Not part of the Phase 1 canonical state; analytics-heavy insights remain out of fast memory. |
| Y / AV | Last_Message_At | Parse valid timestamps and choose the maximum timestamp. Preserve invalid raw values and flag them. If none parse, canonical value is unknown. | Legacy timestamp only; inbound event time in PostgreSQL is authoritative going forward. |
| Z / AW | Last_Response_At | Parse valid timestamps and choose the maximum. Preserve it only as `legacy_last_response_at`; never reinterpret it as provider acceptance or recipient delivery proof. | New operational fields are `last_response_accepted_at` and optional `last_recipient_delivered_at`; this legacy field cannot populate them. |
| AA / AY | Processing_Status | Equal/single rule; if both populated and differ, preserve both and mark conflict. | Never controls the new inbox state machine. PostgreSQL inbox/batch statuses control processing. |
| AB / AZ | Response_Status | Equal/single rule; if both populated and differ, preserve both and mark conflict. | `sent` / `completed` is not provider acceptance or delivery evidence. Do not use for Recent_Turns eligibility. |
| AC / AX | Memory_Version | If both are non-negative integers, preserve both and record the maximum as a legacy counter only. If one is valid, record it as a single legacy counter. If neither is valid, keep both raw and mark conflict. | Never use this value as PostgreSQL `State_Version`; new state versioning starts independently. |
| E / BF | Updated_At | Parse valid timestamps and choose the maximum; preserve invalid raw values and flag them. | Legacy import audit only; PostgreSQL `updated_at` is written by the DB transaction. |

### General merge rules
1. Missing, null and empty string are distinct raw values. For this adapter, only null/empty are treated as empty candidates; false and zero remain valid data.
2. For text/status fields, exact agreement or one populated copy is safe. Two distinct populated values produce a conflict, not a last-column-wins decision.
3. For same-semantic monotonic timestamps, take the latest valid timestamp; keep every raw cell as evidence.
4. For Memory_Version, max numeric value is only a legacy counter. It is not concurrency control and is never used as State_Version.
5. All original values remain in a raw positional object (e.g. `Q`, `AG`) even when a canonical value is produced.
6. No write-back to any duplicate column is permitted. New operational updates go only to PostgreSQL.

## 4. AD, BD and BE are resolved separately from the nine pairs

| Physical cell | Header from supplied inventory | Resolved contract |
|---|---|---|
| AD | Memory_Version | Mislabelled/unmapped raw field. The supplied sample contains a service label (e.g. oil-change label), not a version. Never parse it as a memory counter. Preserve it verbatim. |
| BD | Contact_Preference | Raw legacy value only. The sample false value does not establish consent, opt-out, or a usable channel preference. Never treat `false` as permission to contact. |
| BE | Opt_Out | Do not use as Opt_Out. The later audit says it equals `Customer_State!AW` (Last_Response_At) in the inspected sample. Treat it as a suspected legacy timestamp alias only when it exactly matches AW in the same row; otherwise retain as unclassified raw data. Never cast it to boolean. |

### Canonical communication-control fields
- Use the named fields inside the structured `Automation_State` JSON (`opt_out` and `contact_preference`) only when the individual key is present and has a valid type.
- `Automation_State.opt_out=true` is a hard suppression.
- `Automation_State.opt_out=false` means only "explicitly not opted out" for that structured record; it is not proof of a preferred channel or permission for proactive messaging.
- Missing/null/malformed `opt_out` is `unknown`, not false. Proactive outreach stays blocked under unknown consent.
- `Automation_State.contact_preference` is separate from opt-out/consent. Null means no declared preference.
- Do not overwrite these structured values using BD or BE.
- A direct response to an inbound message must still obey provider reply-window and consent rules; the canonical opt-out hard gate takes precedence.

## 5. Canonical mappings from unique columns

For a legacy import, the following supplied positions remain candidate source values and are preserved positionally:
- F Profile
- G Facts
- H Preferences
- I Needs
- J Pain_Points
- K Complaints
- L Current_State
- M Purchase_History (snapshot only)
- N Service_History (snapshot only)
- O Active_Cases
- P Recent_Turns (legacy items are not eligible for the canonical five-turn window unless required IDs and provider acceptance proof exist)
- T Open_Questions
- U Priority_Signals, V Buying_Signals, W Risk_Flags are not part of the Phase 1 fast state unless a separately approved hard-control requires them
- X Automation_State, parsed strictly by JSON key and value type

Identity:
- Column A `User_ID` is only a legacy/platform identifier; it is not canonical `Customer_ID`.
- The new identity key remains `Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID`.
- Original sheet columns do not provide the complete identity key. A bare User_ID/username/first-match row is not an acceptable customer resolver.
- Unknown/ambiguous provider identity is quarantined before customer-specific state load. A verified new contact may receive a newly generated canonical Customer_ID in the approved tenant/account scope; it must not be merged to a legacy customer based only on a matching numeric ID or username.

Recent turns:
- Earlier Gemini findings showed legacy Recent_Turns contains text pairs without inbound IDs and send/delivery proof. Do not import those pairs into canonical `Recent_Turns`.
- Only structured turns with scoped inbound identity and confirmed provider acceptance evidence may enter the five-turn window. Recipient delivery/read remains a separate unknown state unless the provider actually supplies receipts.

## 6. CRM_Final is not the event store

The 49-column `CRM_Final` tab is mixed interaction history plus repeated snapshots. Its A:F fields are event-like, but the remaining columns repeat profile, analysis, purchase/service and memory snapshots. It lacks the full trusted business/channel identity and modern idempotency/state-delta lifecycle.

Decision:
- Keep `CRM_Final` historical and read-only for this Phase 1 runtime.
- Do not append canonical events into it and do not use it as the idempotency authority.
- Use PostgreSQL `inbound_messages` for accepted provider events, `customer_state_events` for extraction/state deltas, `response_results` for Guard-approved response results, and `outbound_outbox` for send intent/provider outcome.
- If a reporting export is later needed, build a separate projection from PostgreSQL; do not write the operational state back into the legacy 49-column hybrid.

## 7. New canonical PostgreSQL authority

- `crm_runtime.inbound_messages`: durable accepted inbound event, scoped idempotency and per-conversation sequence.
- `crm_runtime.customer_state`: canonical snapshot keyed by approved `Business_ID + Customer_ID`, with its own `state_version`.
- `crm_runtime.customer_state_events`: append-only extraction delta/provenance journal.
- `crm_runtime.response_batches` and `response_results`: processing watermark and computed/Guard-approved result, not provider delivery.
- `crm_runtime.outbound_outbox`: send intent and provider acceptance/rejection/unknown lifecycle.
- `crm_runtime.conversation_state`: sole conversation sequence/lease/fencing row.

This removes the duplicate legacy-sheet write-precedence problem from the active runtime entirely. The Google Sheet is not a competing current-state store.

## 8. Local deterministic contract check

A small deterministic resolver check was run during this session (in memory; no n8n workflow or external system). **14/14 assertions passed**, covering:
- identical duplicate text;
- single-populated fallback;
- conflicting summary quarantine;
- summary/memory/insight duplicate preservation;
- latest valid timestamps for message/response/update time;
- conflicting processing status quarantine;
- equal response-status handling without interpreting `sent` as delivered;
- monotonic numeric legacy Memory_Version;
- AD service-label exclusion;
- BD false not interpreted as consent;
- BE matching AW treated as a timestamp alias, not Opt_Out.

This is a local design-contract check, not the registered n8n C01/C02/C04 execution and not a live Sheet all-row audit. No test ID has been added and no frozen suite status is being silently changed.

## 9. What is now decided vs. what cannot be truthfully claimed

**Decided and ready to implement**
- No duplicate sheet column will be overwritten.
- No rightmost-column guess.
- Exact conflict/fallback/timestamp/version rules are fixed above.
- BD is not consent; BE is not Opt_Out; AD is not Memory_Version.
- `Automation_State.opt_out` and `Automation_State.contact_preference` are separate typed fields; unknown stays unknown.
- PostgreSQL is the sole operational write target; `Customer_State` and `CRM_Final` remain read-only legacy sources.
- The new event journal is PostgreSQL-native; CRM_Final is not reused as a ledger.

**Not claimed**
- We have not independently fetched every live row of the original Google Sheet in this session. The supplied report/sample is limited and contradictory in places.
- We have not applied DDL, inserted synthetic rows, written any Sheet cell, or modified n8n workflows.
- We have not proven historical provider receipts for the legacy Recent_Turns pairs.

The remaining physical-data limitation no longer blocks the Phase 1 runtime schema: the resolver safely preserves/quarantines ambiguous legacy values and all new operational updates are PostgreSQL-first. It must be recorded as a legacy migration limitation, not reopened as another round of Gemini questions.
