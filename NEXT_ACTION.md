# NEXT ACTION — T-279: controlled context reduction with provider token measurement

## Latest verified state

T-275 PASS, final confirmation Execution 2590, 13/13 assertions. Selected synthetic service record 6601 had `Duration=25 دقیقه` and no `Availability`, while unrelated record 6602 had `Availability=موجود`. The answer retained the duration with source attribution, did not leak unrelated availability, and kept the missing field unresolved exactly once as `service_availability`. Final status `partial`, Guard `review_required`.

The final-stage Response Guard normalization fixed the duplicate unresolved alias that remained after the first targeted attempt. Executions 2588 and 2589 remain documented as partial diagnostic attempts; Execution 2590 confirms the final fix. Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `4843c869-29cb-47ce-bdfe-d988765c0f68`, updated `2026-10-15T11:52:53.423Z`, inactive/unpublished, 72 nodes / 91 edges, both TEMP nodes disabled, original TEMP route restored, Knowledge Builder route restored and Response Guard disconnected. Only the tested Response Guard `jsCode` normalization differs from the clean pretest node parameters.

Do not rerun T-275 unchanged.

## Objective — Answer System gate 13 and Retrieval Baseline area E

Demonstrate at least 10% reduction in provider-reported input tokens on a fixed, comparable request while preserving response quality. T-268 / Execution 2581 failed: writer context grew from 9,540 to 9,794 characters and provider-reported prompt tokens from 4,255 to 4,304. The change was rolled back.

## First action

Read T-268 pretest/preexecution/precleanup snapshots and raw model-node telemetry. Inspect actual provider `tokenUsage.promptTokens`, rendered Response Writer messages/context, and quality assertions. Select one removable context projection/prompt variable only after raw evidence shows it is not required for the fixed request. Record the exact baseline fixture and expected evidence/coverage/status/Guard output before changing anything.

## Definition of Done

- At least 10% fewer provider-reported input tokens on a like-for-like comparison.
- All requested parts, evidence IDs/fields, unresolved state, answer status, language/style, and Guard checks stay equivalent or improve.
- Use provider token counts, not character counts as a substitute.
- If comparable provider token metrics are unavailable, mark measurement BLOCKED with the exact evidence gap; do not claim PASS from context length alone.
- Change one projection/prompt variable only; save before/after snapshots and raw executions; roll back if quality regresses.
- Restore temporary input/routes after the test and verify workflow remains inactive/unpublished, both TEMP nodes disabled, Knowledge Builder route restored, and Response Guard disconnected.
- No live retrieval, CRM/Sheets/Qdrant writes, integration, sender, publication, or real delivery.
