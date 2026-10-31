# Owner Priority — Response Builder First; Data Extraction by Later Instruction; Phase 2 After All Phase 1

**Confirmed:** 2026-10-31

## Binding work sequence

### Current work — Response Builder only
Finish the customer-facing answer system before any work on downstream data collection. This includes the remaining response-specific implementation, Guard integration, configured business / trusted-context handling needed by answering, retrieval and caller boundary work, and integrated response acceptance.

Already accepted:
- T-436 / Execution 3511: targeted mixed Product Price + Service Availability/Duration negative control PASS by full output review.
- T-437 / Execution 3512: explicit Service Price positive regression PASS by full output review.
- Both use the same candidate Guard patch. That patch remains candidate-only and has not been applied to main `bale_crm 2`.

### After Response Builder completion — pause for owner direction
Do not implement or pre-design the data-extraction / data-collection section now. Once the Response Builder is complete, pause and wait for the owner to explain the intended approach and instructions for that section. This includes not selecting the persistence store, not creating extractor nodes, not running extraction-specific tests, and not writing to Customer_State, CRM, or Conversation_Log in advance.

### Phase 2 — frozen until the entire Phase 1 is complete
No Phase 2 workflow design, build, enablement, integration, execution, or testing is permitted until every Phase 1 component (including the owner-directed data collection section) is complete and Phase 1 is formally finalized. The existing `n8n crm phase 2` draft remains untouched.

## Immediate next technical focus
1. Re-read the current main `bale_crm 2` version and Response Guard source.
2. Reconcile the exact T-435 candidate patch with the latest main Guard source and prepare only the narrow reviewed integration; do not publish or execute the main workflow.
3. Continue remaining response-system acceptance / blockers only. Do not work on downstream extraction, persistence, or Phase 2.
4. Maintain an updated short release checklist that distinguishes accepted answer-system tests from remaining response-system integration and acceptance gates.

## Safety boundary
Main workflow stays inactive and unpublished. No real customer messages, sender path, live Sheet/CRM/Customer_State/Conversation_Log writes, Qdrant mutations, or Product Indexer route is involved in this current response-only work unless separately authorized within an approved test procedure.

## Source references
- [Spec 94](94_T434_T435_MIXED_PRICE_SERVICE_GUARD_SCOPE_2026-10-30.md) — original Guard scope defect.
- [Spec 96](96_T436_T437_MIXED_PRICE_SERVICE_GUARD_REGRESSION_2026-10-30.md) — targeted negative and positive controls PASS.
- [Spec 97](97_CURRENT_PHASE_POST_RESPONSE_PERSISTENCE_AND_PHASE2_STATUS_AUDIT_2026-10-30.md) — read-only audit only; its earlier sequencing recommendations are superseded by this owner clarification.
