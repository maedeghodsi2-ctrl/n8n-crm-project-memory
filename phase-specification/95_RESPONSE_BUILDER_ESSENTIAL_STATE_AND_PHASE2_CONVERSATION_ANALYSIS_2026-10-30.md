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

# Response Builder completion, essential post-response state, and Phase 2 conversation analysis

**Owner-confirmed scope clarification — 2026-10-30**

## Decision

Complete the customer-facing Response Builder and its required post-response data handling as part of the current release phase. Keep deeper conversation analysis as a separate Phase 2 capability. Do not make Phase 2 analysis a prerequisite for answering a customer.

The post-response handling has two distinct responsibilities:

1. **Immediate essential-state update (current phase):** extract only the important information needed to continue the next turn correctly and store it in the existing CRM/Customer_State sheet structure. Keep this path compact and fast so customers do not wait for a broad conversation analysis.
2. **Durable conversation record (current-phase reliability requirement):** retain the customer/assistant turn pair, with its ordering and identity, in the existing conversation-log structure (or the already-approved durable equivalent). This is a minimal append-only capture, not the deep analysis. It is the safeguard that lets Phase 2 revisit the full exchange without losing information.

**Phase 2 — deeper conversation analysis:** analyze the retained conversation history to discover and reconcile details that the immediate extractor should not spend time inferring during the response path. Enrich the long-term customer profile, intent evolution, preferences, decisions, objections, unresolved matters, and other useful context for future responses. This process must not block the live customer reply.

## Current-phase target flow

1. Resolve trusted business and customer identity.
2. Load compact durable customer state plus a bounded recent context window (target: the latest 5 or 10 paired customer/assistant turns, not 100 messages).
3. Run the existing deterministic preparation, configured-domain retrieval, question/strategy composition, Response Writer, and final Response Guard.
4. Produce/deliver only the final Guard-approved response through the separately authorized delivery path.
5. Run the **fast essential extractor** using the current customer turn, the final assistant response, and the existing compact state. Do not re-analyze the entire transcript here.
6. Persist a small, structured Customer_State update to the existing sheet schema, preserving provenance and update timestamps. Append the customer/assistant turn pair to Conversation_Log (or an approved equivalent) with a stable event/turn key so retries cannot duplicate it.
7. Make the updated compact state available to the next customer turn.

The response must not wait for Phase 2. Where the platform permits, post-response persistence should run as a separate/queued branch. If persistence cannot be completed, expose a retryable/observable failure; never silently treat an unpersisted update as saved. Do not claim successful storage before the write is acknowledged.

## What the immediate extractor should capture

Only facts and state changes that are useful for the next interaction, and only when supported by the current exchange or existing trusted state:

- confirmed customer details and relevant identity references;
- current product, vehicle, service, or other configured business need;
- confirmed preferences (including response/tone preferences when explicitly expressed);
- answers already supplied, questions still open, and clarifications still needed;
- current customer/request status and next expected action;
- newly confirmed facts, changed facts, and conflicts requiring review;
- concise continuity summary and last-interaction/update timestamps.

Each extracted value must preserve its source/provenance, confidence or confirmation status, and the time it was observed. Unknown, inferred, contradictory, or retrieval-error data must not be promoted into confirmed CRM facts. A new uncertain value must not overwrite a previously confirmed value. Apply the existing tenant and canonical Customer_ID boundaries; never key customer state on an untrusted inbound Business_ID or a platform user ID alone.

## Phase 2 conversation analysis

Phase 2 can perform the broader analysis on retained Conversation_Log history, for example:

- recover details not captured by the immediate extractor;
- track changes in customer intent, preferences, constraints, and decisions over time;
- reconcile repeated or contradictory statements with provenance;
- identify recurring needs, objections, pending commitments, and conversation outcomes;
- improve the long-term summary and response context without bloating the live prompt;
- provide quality/coverage diagnostics so information is not lost between turns.

Phase 2 may enrich or propose changes to Customer_State, but it must use explicit precedence/reconciliation rules and retain source references. It must not silently overwrite confirmed state or retroactively change a customer-facing answer.

## Acceptance criteria for the current release

- Response Writer and Response Guard produce a correct, source-backed response for configured domains; missing data, retrieval errors, and unknowns remain distinct.
- The immediate extractor runs after the final answer is determined and has a bounded input/output contract.
- Required state fields are written to the existing Customer_State/CRM storage with the correct trusted Business_ID and canonical Customer_ID.
- The relevant customer/assistant pair is durably recorded once, with ordering and a stable idempotency key, so a later analysis can recover the entire exchange.
- The next turn can retrieve the compact summary and the bounded recent paired-turn window without replaying the full conversation.
- Confirmed facts survive; uncertain facts remain unconfirmed; conflicts are retained for reconciliation; unrelated customer/tenant data never crosses boundaries.
- Persistence latency does not unnecessarily hold the customer-facing response. Failures are observable and recoverable rather than silently dropped.
- Phase 2 analysis is explicitly marked **DEFERRED / OUT OF CURRENT RELEASE SCOPE** until the current response and essential-state path is accepted.

## Dependencies and safety limits

- Trusted tenant selection and canonical customer identity are prerequisites to persistent writes. T-427 is only a synthetic identity contract; operational identity mapping remains a release dependency.
- Reuse the already-audited Google Sheets structure and existing project artifacts. Do not repeat the Gemini sheet audit, create new tabs, or request another export unless a specific unresolved schema question requires it.
- Do not execute the main workflow, connect the sender, or perform real CRM/Customer_State/Conversation_Log writes as part of isolated tests. Main `bale_crm 2` remains inactive/unpublished until the owner explicitly approves an integrated release test and publication.
- Do not reopen already accepted synthetic tests. Test only the remaining defects and integration gaps needed for this defined current-phase scope.

## Implementation order

1. Finish the current Response Guard mixed Product Price + Service field regression (T-436 negative control, then explicit Service Price positive regression).
2. Integrate the corrected Response Builder/Guard behavior into the main response path only after candidate acceptance and live readback.
3. Define and wire the fast essential extractor and minimal Customer_State update, alongside durable paired-turn capture, using the existing approved schema.
4. Close trusted Business_ID / Customer_ID operational mapping and exact-one active business configuration selection needed by the persistence path.
5. Validate bounded next-turn reload (summary + last 5/10 paired turns), idempotent persistence, conflict handling, and failure/retry behavior using isolated/synthetic tests first.
6. Run the release acceptance matrix for configured Product/Service/CRM scope. Keep Phase 2 deep analysis as a separately planned follow-on.

## Explicit non-goals for this release

- Full semantic analysis of every past conversation turn in the live response path.
- Replaying 100-message histories for each customer answer.
- New business-domain adapters that are not already configured and approved.
- Booking/transaction actions, real customer messaging, or production activation without separate owner approval.


## Read-only implementation audit correction — 2026-10-30

The main `bale_crm 2` graph currently does **not** contain a connected post-Response-Guard extractor/store branch. `Response Guard` is terminal; `Load Customer State` is only a pre-answer read and currently filters on `User_ID` alone. Therefore the immediate essential-state persistence described above is a required implementation item, not an already-integrated feature.

The current workbook audit shows `TEST_Conversation_Log` as a test artifact, not an approved production conversation store. The full-turn source must be identified (e.g. an existing channel history or explicitly approved store); do not assume the TEST tab is production or create another tab without an owner decision.

Reuse the existing synthetic persistence contract harness: Execution 3017 passed 12/12 scenarios and 48/48 assertions, including delivery acknowledgement, idempotency, retry-without-resend, provenance/conflict handling, business isolation and null/zero/false semantics. It does not prove live Sheet writes.

The existing `n8n crm phase 2` workflow remains inactive and planning-only. Execution 2851 did not run LLM analysis or storage; provider/runtime settings were incomplete and the configured work-unit cap blocked dispatch. The Phase 2 history record and DataTable persistence nodes are disconnected from the executed path. Defer it rather than folding it into the current response path.
