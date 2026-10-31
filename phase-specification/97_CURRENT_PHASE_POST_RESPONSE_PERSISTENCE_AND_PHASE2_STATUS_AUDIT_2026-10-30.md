# Owner clarification — response-first sequence; extraction waits for owner instruction; Phase 2 stays frozen

**Confirmed:** 2026-10-31

This clarification supersedes any earlier implementation order in this document that suggests starting post-response extraction, Customer_State writes, conversation-log persistence, or Phase 2 work while the Response Builder is still being completed.

1. **Current priority: finish the Response Builder / answer system only.** Complete its remaining Guard integration, response-specific gates, configuration/retrieval/caller requirements, and integrated acceptance. Do not divert effort into the data-extraction/storage section now.
2. **After the Response Builder is complete:** stop before implementing the data-collection/extraction section. The owner will provide the intended design and instructions for that section. Do not pre-design it, create nodes, run tests for it, choose a storage destination, or write customer-state/conversation data before those instructions arrive.
3. **Phase 2 is frozen until all of Phase 1 is fully completed and finalized.** Do not build, enable, integrate, test, or otherwise advance Phase 2 before that point. The existing Phase 2 draft may remain untouched.
4. Do not interpret this sequencing decision as removing data extraction or Phase 2 from the overall project. It is a strict order-of-work decision: Response Builder first; owner-directed data collection next; complete and finalize all Phase 1; only then consider Phase 2.
5. Existing T-436/T-437 PASS evidence remains valid. The T-435 Guard patch is still candidate-only and has not been applied to the main workflow. Continue with response-system work only.

No workflow, node, Sheet, CRM record, customer memory, or conversation-history data was changed by this clarification. Only project documentation is updated.

---

# Current-phase persistence and Phase 2 status — read-only integration audit

**Date:** 2026-10-30  
**Scope:** Read-only inspection of main `bale_crm 2`, existing persistence harness and existing Phase 2 workflow. No main graph changes or real data writes.

## Main response workflow readback

- Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`.
- Fresh version: `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`; 72 nodes / 76 main edges; inactive, unpublished, activeVersionId null, triggerCount 0.
- Response chain is `Build Answer Context → analyses → Build Response Planning Context → Response Strategy Agent → Build Response Writer Context → Response Writer Agent → Response Guard`.
- The current main `Response Guard` is 87,261 characters and has **no outgoing connection**. No post-Guard extraction or persistence node is wired in this graph.
- `Load Customer State` is a pre-answer Google Sheets read of the `Customer_State` tab. Its current filter is only `User_ID={{$json.User_ID}}`; it is not scoped by trusted `Business_ID` plus canonical `Customer_ID`. This cannot be treated as a safe tenant-aware read/write contract until identity resolution is integrated.
- The main workflow has Google Sheets read nodes for `Business_Config_Master` and `Customer_State`; no post-answer Google Sheets update/append node or Conversation_Log node was found. The current readback therefore does not show the immediate extractor/store path described by the owner.

## Existing persistence contract — reuse; do not rerun unchanged

- Workflow: `CRM — Persistence Contract Harness (Synthetic, No I/O)`, ID `1Qlh7sSD3eaBrbNv`, inactive/unpublished, 3 nodes, no external-I/O nodes.
- Existing Execution **3017**: 12/12 scenarios, 48/48 assertions PASS.
- Covered contracts include: confirmed-delivery state commit, idempotent replay, distinct same-text events, explicit preferences, inference not overwriting explicit facts, explicit preference conflict/provenance, failed delivery, unknown delivery/reconciliation, persistence retry without resending, business isolation, missing/null/empty/unknown/zero/false semantics, and no-delivery-ack behavior.
- **Limit:** the harness is an in-memory synthetic contract model only. It does not prove a live Google Sheets mapping, a real write acknowledgement, or main-workflow integration. Reuse its assertions; do not repeat the harness test unchanged.

## Production-source boundary for conversation history

- Existing workbook audit recorded a synthetic `TEST_Conversation_Log` tab, but that does not make it an approved production store.
- The main workflow has no Conversation_Log read/write node. Do not assume `TEST_Conversation_Log` is a production destination, create a new tab, or duplicate raw history if the upstream channel already retains it.
- The current-phase obligation is: preserve the complete turn in an approved durable source (existing channel history or an explicitly approved storage binding) and persist the compact essential customer-state update to the existing production `Customer_State`/CRM schema. The source for full historical replay must be identified before claiming Phase 2 can recover every turn.

## Existing Phase 2 workflow — defer; do not rebuild

- Workflow: `n8n crm phase 2`, ID `z1ucdEDelWvLXR70`, version `ed260c89-1dfc-42c9-a27c-17d905baad4b`, inactive/unpublished, 20 nodes.
- Latest recorded Execution **2851** ended in `Scaffold Result - No LLM or Storage`, with `phase2_work_plan.status=planning_only` and `dispatch_ready=false`. The plan was blocked because LLM analysis was not enabled, provider/runtime budget fields were missing, and the configured work-unit cap was exceeded (2 planned > 1 allowed).
- The `Build Data Adapter Contract (No I/O)` is explicitly interface-only with writes disabled. The `Prepare Phase 2 History Record`, `IF History Record Ready?` and `Persist Phase 2 Analysis History (Idempotent Upsert)` nodes are currently disconnected from the executed analysis path. The DataTable persistence node was not run.
- This is a useful Phase 2 draft/scaffold, not an operational conversation-analysis pipeline. Keep it deferred; it is not a current-release prerequisite.

## Correct current-phase next work

1. Keep the T-436/T-437 tested Guard patch candidate-only until a controlled main-draft integration is authorized and reviewed against a fresh main version.
2. Trace the actual response-delivery acknowledgement boundary (the current main workflow has no sender node) before choosing where assistant-side state commits occur. Preserve inbound events even on delivery failure, but do not commit assistant response summaries/facts as delivered without a positive acknowledgement.
3. Reuse T-427's positional Customer_State adapter contract and Persistence Harness Execution 3017. Map only supported, confirmed, high-value extractor fields into the existing physical Customer_State schema.
4. Resolve trusted tenant/customer identity before any read or write; do not key persistent state by untrusted inbound Business_ID or User_ID alone.
5. Identify the already-approved source for complete conversation history. If none exists, record a separate owner decision for the storage binding; do not create a sheet/tab or write to a TEST tab by assumption.
6. Verify the compact state reload and latest 5/10 paired turns for the next answer using isolated tests. Keep deep conversation analysis in Phase 2.

## Safety

No changes were made to main `bale_crm 2`, the persistence harness, or `n8n crm phase 2`. No workflow was published/activated. No Google Sheets, CRM, Customer_State, conversation-history, Qdrant, sender, HTTP, or real-customer data I/O occurred.
