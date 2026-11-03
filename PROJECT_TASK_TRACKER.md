## Phase 1 capacity checkpoint — context packer v1.1 and live large-state synthetic test (2026-11-02)

- Isolated no-I/O harness candidate **v1.1 / execution 3877** passed **69/69 cases / 167 assertions PASS_CANDIDATE**. It now includes a conservative context-token heuristic, 2,000-token dynamic budget, five latest provider-accepted turns, query-relevance ranking with Persian/Arabic digit normalization, exclusion of raw CRM/purchase/service histories, and fail-closed oversized inbound/current-request checks.
- Live Groq single-request synthetic profile test **execution 3882 PASS**: raw 801,525-char state with 1,000 facts, 100 preferences, 100 needs, 20 active cases, 20 open questions, 20 turns, 500 purchase records, 300 service records and 1,000 CRM logs was packed to 3,460 chars / 1,602 heuristic dynamic tokens. It preserved 5 recent accepted turns and query-relevant facts/current request. Groq returned valid JSON and a clarification update; no raw histories were sent.
- Account evidence: organization TPM cap is 8,000. Previous 429 was 6,627 used + 1,603 requested = 8,230. Context window (131,072) and max completion (65,536) are separate. Prompt caching is supported for GPT-OSS-120B with exact prefix; cached tokens do not count on a hit, but cache hits are not guaranteed.
- Main `bale_crm 2` remains inactive. Read-only inspection found 14 AI Agents and 15 Groq models; six core prompts total 37,490 chars (~18.7K using the conservative 2-char/token heuristic if all six were invoked uncached). Actual per-turn agent path/usage is not measured and must be instrumented before activation.
- The eight-case synthetic prompt suite execution **3883** failed before inference with intermittent HTTP 403 `Access denied. Please check your network settings.` The probe is now restored to eight cases, batch size 1, 18-second spacing, alternate existing `Groq account` credential, and remains inactive.
- Full design/limits/input rules: Spec 116. No Sheets writes, main execution, activation/publication or live messages.

---

## Phase 1 update — final Persian prompt regression PASS (2026-11-03)

- Final P01–P08 strict prompt tests passed 8/8 (3867, 3868); purchase/delivery separation, Persian language preservation and runtime-owned ID policy are tested.
- Candidate no-I/O v0.7 / 3866 passed 56/56 cases / 131/131 assertions PASS_CANDIDATE.
- Dedicated Groq credentials return organization_restricted; alternate Groq account has worked but is limited to 8K TPM and intermittent 403. No production credential changes.
- Persian probe restored to inactive baseline; main workflow remains unchanged/inactive/unpublished.
- Next: resolve or approve credential path, combine final prompt and v0.7 validator in isolated adapter, then physical mapping and concurrency work.

---

## Phase 1 update — Persian prompt and deterministic ID closure work (2026-11-03)

- P01–P08 behavior after purchase-vs-delivery rule: 8/8 PASS across 3861/3862.
- Final prompt spot checks for Persian-language values and ID omission: P08/P02/P07 pass 3863–3865; full eight-case final regression remains open.
- Candidate no-I/O v0.7 / execution 3866: **56/56 cases / 131/131 assertions PASS_CANDIDATE**, including deterministic runtime IDs and trusted supersedes validation.
- Groq dedicated CRM Questions + Customer State credentials currently return organization_restricted; separate Groq account got through model node but hit 8K TPM 429 and intermittent 403. No production credential changes.
- Persian prompt workflow restored to original inactive baseline; main workflow untouched/inactive/unpublished. No business-system or provider I/O.
- Next action: resolve/approve Groq credential path, run final 8-case prompt regression, then continue isolated adapter/mapping/concurrency work.

---

## Phase 1 update — candidate v0.6 PASS; Groq live prompt probe blocked (2026-11-02)

- No-I/O contract harness bYak3Vn29dUg1oUA / execution 3838: **53/53 cases / 113/113 assertions PASS_CANDIDATE**. The model-owned delta boundary rejects model-supplied trusted identity/version/source-turn fields and untrusted source refs; source_verified requires an allowlisted authoritative source.
- Provider-accepted Recent_Turns v0.5 / execution 3837: 46/46 cases, 102/102 assertions PASS_CANDIDATE. Recipient delivery/read remain separate.
- Created inactive synthetic Persian Groq test workflow z2N88ZLolDp9z5N9 (6 nodes) in personal project Eren work. It uses eight synthetic Persian scenarios, structured JSON output and aggregate evaluation. Groq calls failed before inference with 403 "Access denied. Please check your network settings" under three credential paths (dedicated CRM Questions, general Groq account, and Customer State smoke test). No LLM quality output was produced; workflow restored to dedicated CRM Questions credential and remains inactive.
- Next gate: diagnose Groq access from a trusted local GET /openai/v1/models call; verify API key/project and org/project model permissions, then check n8n outbound network if local succeeds. Do not share key.
- Remaining Gemini data check: typed value parity of the 10 shared Business_Profile / Business_Config_Master values. No physical Sheet writes, main workflow changes, Phase 2 or Phase 4.

---

## Phase 1 extractor output validator v0.4 — PASS_CANDIDATE (2026-11-02)

- Isolated workflow bYak3Vn29dUg1oUA / execution 3835 passed **42/42 cases and 87/87 assertions PASS_CANDIDATE**.
- Added strict no-I/O validation for the Phase 1 extraction envelope: JSON/root type, contract version, trusted identity, expected State_Version, delta allowlist, field/type/enum/provenance checks, explicit/inferred constraints, request-part lifecycle ownership, complaint resolution proof, duplicate facts, and false/zero semantics.
- Malformed output, wrong identity/version, unknown fields, missing evidence, invalid statuses and model attempts to mark answered_delivered fail closed. NO_CHANGE does not merge; FAILED/REVIEW_REQUIRED never authorize merge.
- No Groq/LLM call, Sheets/API/provider I/O, main workflow execution, activation or publication. This does not test Persian extraction quality, physical mapping, Bale delivery receipt capability or persistence concurrency.
- Current candidate baseline is v0.4 / Execution 3835, 42 cases / 87 assertions; do not merge these with accepted Response Builder 44 groups / 542 assertions through T-494.
- Specs 113/114 record the contradictory audit reconciliation, Bale conversation-scoped idempotency and validator coverage. Immediate next is the narrow Gemini correction pass from NEXT_ACTION; no Phase 2/4 or physical writes.

---

## Phase 1 supplemental audit reconciliation + candidate v0.3 (2026-11-02)

- Spec 113 reconciles the second owner/Gemini report and records material output contradictions: Recent_Turns output shows no inbound_message_id/delivery proof and fixed-slot comparisons show 0 complete match in both tested alignments; later prose incorrectly claims otherwise. X.opt_out is Boolean false and X.contact_preference is null in the code output; later prose reverses them. Customer_State.BE equals Customer_State.AW (Last_Response_At) and is not an Opt_Out write target. Business_Profile code output reports 10/10 keys matching Business_Config_Master, while final prose claims seven; value parity still needs a small rerun. The CSV parser row-width check passed, but strict=True was not used and parse error totals were hardcoded.
- Reviewed official Bale Bot API documentation: Chat.id identifies the conversation and Message.message_id is unique within the chat; successful sendMessage returns a Message but the reviewed public Bot API docs do not show a separate outbound client-delivery/read receipt. Use idempotency key Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID. Keep Platform_User_ID for separate canonical customer identity.
- Candidate harness bYak3Vn29dUg1oUA updated to v0.3 and passed execution 3834: 26/26 cases / 67/67 assertions PASS_CANDIDATE. Conversation scope is included in event idempotency; Recent_Turns eligibility requires scoped identity + delivery receipt/time/source; legacy unproven turns are excluded.
- Candidate is inactive, two nodes, no credentials, no Sheets/API/provider I/O. Main bale_crm 2 remains untouched/inactive/unpublished. Accepted Response Builder suite remains 44 groups / 542 assertions through T-494; candidate counts are separate.
- Immediate next: ask Gemini for only the contradiction-correction pass (Recent_Turns slot alignment; BD/BE/X/CRM Opt_Out semantics; Business_Profile value parity; csv.reader strict=True; actual Sheet metadata only if directly available). Do not repeat whole inventory. Then finalize schema and build the production-shaped extraction-output validator and persistence strategy. No physical writes, main execution, Phase 2 or Phase 4.

---

## Schema baseline reuse — Phase 1 (2026-11-02)

- Existing V2 synthetic workbook found in Library; it already separates Identity_Map, Conversation_Log, Customer_State and Purchase_History, and includes 18 adapter fixtures plus a Field_Crosswalk.
- Spec 109 reconciles that prior model for the current owner scope: minimum fast state only, generic Domain_Interactions, five completed exchanges, delivery-confirmed event pairing, provenance and idempotency. Analytics-heavy V2 fields are Phase 2, not fast path.
- Do not copy V2 fixture tabs over original tabs or treat synthetic rows as operational customer data.
- Next: original physical mapping and duplicate/identity semantics; then build the fast extractor delta/merge harness.

---

## Owner-directed Phase 1 task override — 2026-11-02

The owner has clarified the active scope after T-500: finish the current Phase 1 by adding a **lightweight Essential State Extractor and fast customer-state CRM update**. This overrides the old P4-first next-action wording below where it conflicts. It does not authorize Phase 2 full-history analysis or any Phase 4 work.

1. Freeze the logical customer-state fields/subschemas for fast next-turn use (Spec 107).
2. Map Customer_State and CRM_Final physical columns without deleting/renaming/reordering; resolve duplicate headers and lifecycle semantics.
3. Resolve trusted Business_ID/Channel/Channel_Account_ID/Platform_User_ID to canonical Customer_ID and Business_Config_Master config_status semantics.
4. Build synthetic-only extraction-delta, merge, provenance, idempotency, retry, state-version and no-data-loss tests.
5. Implement only in an isolated no-I/O candidate after schema/acceptance pass.
6. Assess physical write readiness separately; no live writes until explicitly authorized.

The current main graph is inactive/unpublished. Identify Business hardcodes A001; Load Customer State uses User_ID-only lookup and first-match behavior. No main execution, activation/publication, real send/receive, Sheets/CRM writes, Product Indexer work, Phase 2 or Phase 4 work is permitted by this task.

---

## Current owner-priority override (2026-10-29)

Current order is defined in [OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md](OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md). This override supersedes old 'next task' paragraphs below when conflicting: P1 request-part integration; P2 remaining Gate 10/12 tests; P3 customer memory/state rollover; P4 owner-run Gemini physical source/schema/identity reconciliation after P1–P3; P5 remaining task dependencies such as R-276, R-278 after approved source, multi-business scoping, persistence integration, QA/regression and release packaging.
Owner has deferred security hardening, general CRM graph completion, and message receive/send work. Existing tests/snapshots remain historical evidence and must not be presented as current runtime state without read-back.

---

## Blocker — T-380 post-T-379 regression preflight could not verify live n8n (2026-10-16)

- **T-380 status: NOT STARTED.** In this continuation, read-only n8n workflow reads/searches failed at the tool layer; no fresh live workflow readback was obtained. No n8n mutation, staging, execution, or publication command was issued here. Do not count T-380 as tested.
- **Authoritative last recorded baseline:** T-379 PASS, recorded in [the project status reconciliation](PROJECT_STATUS_RECONCILIATION_2026-10-16.md) and [the T-379 postpatch verification artifact](backups/bale_crm_2_t379_response_guard_promotion_postpatch_verification_2026-10-16.json). That record reports main `bale_crm 2` version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a`, inactive/unpublished, 72 nodes / 71 connection-source entries, Guard code length 85,063; isolated harness restored to original fixture + reduced Guard, inactive/unpublished, 23 nodes / 22 connection-source entries; Product Indexer unchanged. These are **previously verified values, not a fresh read during this check**.
- **T-380 hypothesis:** rerun the selected-service missing-Availability regression against the post-T-379 main Guard code, only inside the existing isolated synthetic harness. Synthetic product P1 has `Inventory=4`; selected service S1 has `Duration=25 دقیقه` but no `Availability`; unrelated service S2 has `Availability=موجود`. The expected answer preserves P1.Inventory and S1.Duration, does not borrow S2.Availability, marks exactly one canonical `service_availability` unresolved, excludes unsupported Availability from S1 evidence, stays `partial / review_required`, and includes no unsupported service availability claim.
- **Before T-380:** regain working read-only n8n access; inspect current main/harness/Product Indexer versions, activity, node/connection counts, exact fixture and Guard code, and recent execution history. Only proceed if the state matches the recorded baseline or fully reconcile the difference first. Then save a pretest snapshot, stage the exact main Guard in the harness, execute only the synthetic harness, inspect runData, restore exact original harness fixture + reduced Guard, and verify cleanup.
- **Hard boundaries:** keep `bale_crm 2` inactive/unpublished; do not run main or parent callers; no real messages/sender, HTTP/Qdrant/Sheets/CRM writes, `mode=index`, or Product Indexer draft publication. R-276 remains PARTIAL, R-278 remains BLOCKED; the 15/18 scoped evidence ratio remains the official Base-Phase count and is not production readiness.

## Latest Guard checkpoint — T-372–T-379 reconciled; T-380 blocked before start (2026-10-16)

- T-372 / Execution 2748: diagnostic partial, not promotable (empty Writer evidence fields and duplicate generic Inventory unresolved).
- T-373 / Execution 2749: diagnostic fail, not promotable (unrelated S2 still cited; false availability gap).
- T-374 / Execution 2750: diagnostic fail, not promotable (sanitizer removed valid P1 Inventory=4 because P2 lacked Inventory).
- T-375 / Execution 2751: negative control pass only; known P1 inventory preserved and unsupported P2 inventory removed.
- T-376 / Execution 2752: candidate failure caused by double-escaped regex/sentence splitting; corrected before T-377.
- T-377 / Execution 2753: PASS 14/14; P1 inventory retained, P2 missing inventory not claimed/cited, selected S1 Availability retained, Duration unresolved once, S2 excluded.
- T-378 / Execution 2754: PASS 14/14 positive control; Inventory=0 and Inventory=7 both retained/cited, S1 Availability + Duration=30 minutes, unrelated S2 not cited, Guard passed.
- T-379: PASS — the tested row-level Guard candidate was promoted to the existing main `Response Guard` only. Recorded main draft version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a`, inactive/unpublished, 72 nodes / 71 connection-source entries; Guard code 85,063 chars. No main workflow execution or publication.
- T-380 has **not started** in the current continuation because fresh read-only n8n verification could not be obtained. See NEXT_ACTION.md; do not infer current live state from the older T-379 snapshot alone.

Evidence details and official goal/task counts: PROJECT_STATUS_RECONCILIATION_2026-10-16.md and the referenced T-372–T-379 artifacts.

## Latest checkpoint — T-349/T-350 PASS; T-351 evidence gap; mixed-domain Guard patch installed (2026-10-16)

- **T-348 / Execution 2706 — diagnostic FAIL.** In the selected-service Availability-missing mixed-domain case, the pre-candidate Guard left a composite covered key that included Availability while also marking `service_availability` unresolved, and it retained `Availability` in evidence for a row where that field was absent. This prompted T-349.
- **T-349 / Execution 2707 — PASS, 8/8 assertions, candidate in isolated harness.** Product Inventory remained covered/evidenced; selected service Duration remained covered/evidenced; one canonical `service_availability` unresolved; Availability was removed from selected-service evidence; unrelated `SYNTH-T348-S2` was not cited; final state `partial / review_required`. Evidence: `backups/bale_crm_2_t349_mixed_domain_missing_availability_candidate_execution2707_2026-10-16.json`.
- **T-350 / Execution 2708 — PASS, 9/9 assertions, positive control.** Product Inventory=4 and selected service `Availability=موجود` + `Duration=30 دقیقه` all stayed covered/evidenced; unresolved remained empty; answer complete and Guard passed. Evidence: `backups/bale_crm_2_t350_mixed_domain_positive_availability_pretest_2026-10-16.json` and `backups/bale_crm_2_t350_mixed_domain_positive_availability_execution2708_2026-10-16.json`.
- **T-351 / Execution 2709 — FAIL_EVIDENCE_FIELDS_EMPTY.** Symmetric mixed-domain case: selected service Availability present but Duration absent; unrelated service had `Duration=7 دقیقه`. Ledger behavior was correct (`inventory` and `service_availability` covered; exactly one `service_duration` unresolved; no value borrowed from S2). However the Writer emitted `fields=[]` for both product and service evidence. The existing service-specific Guard check reconstructed the supported `Availability` field, but Product Inventory evidence remained `fields=[]`. This is an upstream evidence-field omission that the Guard does not currently repair; it is not counted as a full candidate pass. Evidence: `backups/bale_crm_2_t351_mixed_domain_missing_duration_pretest_2026-10-16.json` and `backups/bale_crm_2_t351_mixed_domain_missing_duration_execution2709_2026-10-16.json`.
- **Targeted mixed-domain patch installed only in the existing main `Response Guard` node after T-349/T-350 passed.** Main draft version moved from `d2f56b13-4fd7-40cb-9e98-db6e9835092d` to `4b93508f-2219-4e1e-9df7-bb8d7639c9e1`; code 74,121 → 75,083 chars. Post-readback confirmed 72 nodes / 71 connection-source entries, node names and full connection graph unchanged; main stays inactive/unpublished. No main workflow or caller execution was run. Prepatch snapshot: `backups/bale_crm_2_t352_main_guard_prepatch_snapshot_2026-10-16.json`; postpatch readback: `backups/bale_crm_2_t352_main_guard_postpatch_readback_2026-10-16.json`.
- **Cleanup verified:** synthetic harness `pQKaLWyvJKUYJ0QJ` restored to exact original fixture + reduced Guard; inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No HTTP/Qdrant/Sheets/CRM/business-data I/O, real message, webhook/sender or caller node was executed.
- **Outstanding:** T-352 should investigate deterministic handling of empty product evidence fields. R-276 remains PARTIAL; R-278 remains BLOCKED; the active Product Indexer Persian/Arabic-Indic exact-ID filter gap remains open. No production-readiness claim.

## Latest checkpoint — T-347 PASS; service field ledger fixed and installed (2026-10-16)

- **T-347 / Execution 2705 — PASS, 14/14 assertions.** Symmetric test after the T-345 patch: selected service `SYNTH-T347-S1` has `Availability=موجود` but no `Duration`; unrelated `SYNTH-T347-S2` has `Duration=7 دقیقه`. Final answer kept selected availability, disclosed duration uncertainty, did not borrow the unrelated 7-minute value, `covered_requests=["availability"]`, exactly one `service_duration` unresolved, and evidence only listed `Availability` for S1. `answer_status=partial`, Guard `review_required`. A result-serialization bug initially read execution status from the wrong response object; execution 2705 was confirmed successful, and the artifact was corrected without a rerun.
- Evidence: `backups/bale_crm_2_t347_selected_availability_missing_duration_pretest_2026-10-16.json` and `backups/bale_crm_2_t347_selected_availability_missing_duration_execution2705_2026-10-16.json`.
- Main remains draft `d2f56b13-4fd7-40cb-9e98-db6e9835092d`, inactive/unpublished, 72 nodes / 71 connection sources. Existing `Response Guard` code is 74,121 characters. The verified T-345/T-346 ledger patch is installed; no main/caller execution occurred.
- Synthetic harness restored exactly, inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No external business-data I/O.
- T-344 remains FAIL_LEDGER_AND_EVIDENCE_CONFLICT as the diagnostic that justified T-345. T-345 passed the negative case; T-346 passed the explicit-Availability positive control. R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Latest checkpoint — T-344 ledger conflict; T-345/T-346 PASS and Guard patch installed (2026-10-16)

- **T-344 / Execution 2701 — FAIL_LEDGER_AND_EVIDENCE_CONFLICT.** The customer-facing reply correctly stated Duration=25 minutes and could not confirm availability for selected service `SYNTH-T344-S1`; it did not claim the unrelated `SYNTH-T344-S2` was the selected service. Two internal consistency defects remained: `covered_requests` retained `availability_and_duration` while `service_availability` was unresolved, and evidence listed `Availability` although it was absent from cited S1. Evidence: `backups/bale_crm_2_t344_selected_service_availability_missing_pretest_2026-10-16.json` and `backups/bale_crm_2_t344_selected_service_availability_missing_execution2701_2026-10-16.json`.
- **T-345 / Execution 2703 — PASS, 13/13.** In the isolated harness, tested a candidate final-stage Guard reconciliation against the T-344 fixture. It split composite covered key `availability_and_duration`, removed the unresolved Availability component while retaining `duration`, canonicalized the unresolved part to exactly one `service_availability`, and removed unsupported `Availability` from evidence.fields. Final answer kept only the supported 25-minute duration and explicit availability uncertainty; `answer_status=partial`, Guard `review_required`. Iteration 1 / Execution 2702 was diagnostic: it removed unsupported evidence but did not split the composite request key. See `backups/bale_crm_2_t345_iteration1_execution2702_diagnostic_2026-10-16.json`, `backups/bale_crm_2_t345_iteration2_pretest_2026-10-16.json`, and `backups/bale_crm_2_t345_service_availability_ledger_fix_execution2703_2026-10-16.json`.
- **T-346 / Execution 2704 — PASS, 13/13.** Positive regression control: selected service `SYNTH-T343-S` had explicit `Availability=موجود` and `Duration=30 دقیقه`; answer retained both, `covered_requests` retained availability and duration, unresolved stayed empty and Guard passed. See `backups/bale_crm_2_t346_positive_availability_regression_pretest_2026-10-16.json` and `backups/bale_crm_2_t346_explicit_availability_after_ledger_patch_execution2704_2026-10-16.json`.
- **Patch applied after both isolated controls passed:** only the existing `Response Guard` code in `bale_crm 2` changed from version `ecea3352-c044-4d2f-856b-dbbedbf5b86e` to `d2f56b13-4fd7-40cb-9e98-db6e9835092d`; Guard code length 70,717 → 74,121. Main remains inactive/unpublished, 72 nodes / 71 connection sources; node names and connection graph unchanged. No execution of the main workflow or caller happened.
- **Cleanup verified:** synthetic harness `pQKaLWyvJKUYJ0QJ` returned to the exact original fixture and reduced Guard, inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer remains draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; no Indexer changes or external business-data I/O occurred.
- R-276 remains PARTIAL; R-278 remains BLOCKED; the active Product Indexer Persian/Arabic-Indic exact-ID filtering gap remains open. This targeted Guard fix does not close Gate 10 or establish production readiness.

## Latest checkpoint — T-339 PASS; known Inventory preserved under partial retrieval (2026-10-16)

- **T-339 / Execution 2694 — PASS, 18/18 assertions; exact main Response Guard staged in the isolated harness.** Inventory-only request; one visible synthetic row `SYNTH-T339-A` had `Inventory=4` and also `Price=89000`, but retrieval reported `partial`, coverage incomplete, with one synthetic omitted ID.
- The final answer preserved «موجودی ثبت‌شده دفتر طراحی A3 برابر با 4 عدد است.» and added the incomplete-results caveat. It did not volunteer 89000 or mention currency, did not describe the known inventory value as unconfirmed, and made no real-time availability claim. `covered_requests` contained inventory; `unresolved_requests=[]`; `answer_status=partial`, Guard `review_required`; evidence was only `SYNTH-T339-A.Inventory`.
- Cleanup verified exact restoration of the original harness fixture and reduced Guard. Harness remains inactive/unpublished, 23 nodes / 22 connection sources. Main `bale_crm 2` unchanged and inactive/unpublished at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`; Product Indexer versions unchanged. No caller, HTTP/Qdrant, Sheets/CRM or sender node ran.
- Evidence: `backups/bale_crm_2_t339_inventory_only_partial_pretest_2026-10-16.json`; `backups/bale_crm_2_t339_inventory_only_partial_execution2694_2026-10-16.json`.

## Latest checkpoint — T-338 PASS; price-only request keeps Inventory out (2026-10-16)

- **T-338 / Execution 2693 — PASS, 17/17 assertions; exact main Response Guard staged in harness.** Complete synthetic retrieval contained `SYNTH-T338-A.Price=89000` and `Inventory=4`, no configured currency unit; user asked only for Price.
- Final answer: «قیمت دفتر طراحی A3: 89,000 (واحد پول در اطلاعات منبع مشخص نشده)». No currency was invented, Inventory was not volunteered, `covered_requests=["price"]`, only `price_currency_unit` unresolved, `answer_status=partial`, Guard `review_required`; evidence cites Price only. No availability claim or unrelated question.
- Cleanup restored original fixture and reduced harness Guard exactly; node/connection counts and inactive/unpublished state verified. Evidence: `backups/bale_crm_2_t338_pretest_snapshot_2026-10-16.json`; `backups/bale_crm_2_t338_price_only_missing_currency_execution2693_2026-10-16.json`.

## Latest checkpoint — T-337 PASS with main Guard; preliminary execution 2691 limited (2026-10-16)

- **T-337 / Execution 2692 — PASS, 16/16 assertions, exact main Response Guard.** Inventory-only request over `SYNTH-T337-A` with `Inventory=4`, `Price=89000` and no configured currency unit. Final answer only gave recorded inventory; price/currency were not mentioned; `covered_requests` contained inventory; unresolved and diagnostics were empty; answer complete, Guard passed; evidence correctly cites Inventory.
- Execution 2691 was a preliminary run of the same fixture with the reduced harness Guard. It is not the authoritative Guard acceptance result. The authoritative rerun has a dedicated pretest snapshot.
- Cleanup restored the exact prior fixture and reduced Guard. Harness inactive/unpublished, 23 nodes / 22 connection sources; main workflow unchanged and inactive/unpublished; Product Indexer unchanged. Evidence: `backups/bale_crm_2_t337_main_guard_rerun_pretest_2026-10-16.json`; `backups/bale_crm_2_t337_inventory_only_main_guard_execution2692_2026-10-16.json`. Execution 2691 summary is `backups/bale_crm_2_t337_inventory_only_missing_currency_execution2691_2026-10-16.json`.
- The earlier connector-outage/blocker note saying “T-337 did not start / no test result exists” is superseded by execution 2692 and must not be treated as current state.

## Latest checkpoint — T-336 PASS; missing Price leaves known Inventory intact (2026-10-16)

- **T-336 / Execution 2690 — PASS, 17/17 assertions, exact main Guard in harness.** One visible synthetic product row `SYNTH-T336-A` had no `Price` field but had `Inventory=4`; product retrieval was `partial`, coverage incomplete, upstream result_count=2.
- Final reply: «موجودی دفتر طراحی A3 ثبت‌شده ۴ عدد است. اطلاعات قیمت در داده‌های موجود موجود نیست.» followed by the incomplete-retrieval caveat. The known Inventory remained covered and attributed to `SYNTH-T336-A.Inventory`; canonical unresolved contained exactly `product_price`. No price, currency, out-of-stock claim, live-availability claim, or unrelated question was invented. `answer_status=partial`, Guard `review_required`.
- **Cleanup verified:** original fixture and reduced harness Guard restored exactly. Harness remains inactive/unpublished, 23 nodes / 22 connection sources; main `bale_crm 2` remains unchanged at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished. No external business-data I/O/caller/sender ran.
- Evidence: `backups/bale_crm_2_t336_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t336_main_guard_execution2690_2026-10-16.json`.
- T-335 PASS 17/17 remains: price=89000 and Inventory=4 remain covered under partial retrieval with only `price_currency_unit` unresolved. T-334 PASS 14/14 under complete retrieval. T-333 is only a reduced-harness diagnostic, not a main Guard defect.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering remains unresolved and draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-335 PASS with main Guard; partial retrieval preserved known values (2026-10-16)

- **T-335 / Execution 2689 — PASS, 17/17 assertions.** Exact current main `Response Guard` code (70,388 chars) was staged temporarily in the isolated synthetic harness. Fixture had one visible product `SYNTH-T335-A` (`Price=89000`, `Inventory=4`), upstream product result_count=2, status `partial`, coverage incomplete, and no configured currency unit.
- Final answer preserved price 89000 without inventing تومان/ریال, explicitly stated the currency unit was unspecified, reported recorded inventory=4, and disclosed incomplete retrieval without describing the known Price/Inventory values themselves as unconfirmed. `covered_requests=["price","inventory"]`; only `price_currency_unit` remained unresolved; `answer_status=partial`; Guard `review_required`; evidence tied both fields to `SYNTH-T335-A`. No evidence-ID error or unrelated question/live-stock claim.
- **Cleanup verified:** exact original harness fixture and reduced Guard code were restored. Harness `pQKaLWyvJKUYJ0QJ` inactive/unpublished, 23 nodes / 22 connection sources; main `bale_crm 2` unchanged at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished. No main workflow, caller, HTTP/Qdrant/Sheets/CRM or sender ran.
- Evidence: `backups/bale_crm_2_t335_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t335_main_guard_execution2689_2026-10-16.json`.
- Prior T-333 remains `PARTIAL_HARNESS_DIAGNOSTIC_ONLY` because it used the reduced Guard; T-334 verified the same missing-currency case with complete retrieval using the main Guard (14/14). T-331 was an invalid-fixture attempt; corrected T-332 passed 14/14.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active locale-digit exact-ID filtering remains open and current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-334 PASS with main Guard; T-333 reduced-harness diagnostic (2026-10-16)

- **T-333 / Execution 2687 — PARTIAL_HARNESS_DIAGNOSTIC_ONLY.** The reduced 7,177-character harness Guard preserved Price=89000, Inventory=4, and explicitly said the currency unit was unknown; however it left `unresolved_requests=[]` while adding `currency_unit_unspecified_in_source`. Because that reduced Guard is not the live main Guard, this was not attributed to `bale_crm 2`. Evidence: `backups/bale_crm_2_t333_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t333_reduced_harness_diagnostic_execution2687_2026-10-16.json`.
- **T-334 / Execution 2688 — PASS, 14/14 assertions, actual main Guard.** Copied the exact current main `Response Guard` code (70,388 chars) into the existing isolated synthetic harness temporarily. On a complete synthetic product retrieval with `Price=89000`, `Inventory=4`, and no currency unit, the final answer preserved the numeric price without inventing تومان/ریال, stated the unit was unspecified, and reported the recorded inventory count. Final: `answer_status=partial`, `covered_requests=["price","inventory"]`, only `price_currency_unit` unresolved, `guard.status=review_required`, evidence tied to `SYNTH-T334-A.Price` and `SYNTH-T334-A.Inventory`, no `evidence_id_not_found`.
- **Cleanup verified:** restored the exact original harness fixture and reduced Guard code. Harness `pQKaLWyvJKUYJ0QJ` remains inactive/unpublished, 23 nodes / 22 connection sources (version `b8d39ea8-7c18-46cd-91e1-07b4c7331c6a`). Main `bale_crm 2` is unchanged at draft `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; Product Indexer unchanged. No main workflow execution, live caller, HTTP/Qdrant/Sheets/CRM business-data I/O or sender ran.
- **T-331 / Execution 2685 — INVALID_FIXTURE_NOT_COUNTED:** the fixture incorrectly wrapped `knowledge.service` as an object; `Build Answer Context` expects an array. Corrected T-332 subsequently passed 14/14. Do not treat T-331 as a Guard regression.
- Evidence for T-334: `backups/bale_crm_2_t334_main_guard_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t334_main_guard_execution2688_2026-10-16.json`.
- Scope remains limited: Answer System Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering gap remains open and current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-332 PASS; T-331 invalid fixture (2026-10-16)

- **T-331 / Execution 2685 — INVALID_FIXTURE_NOT_COUNTED.** The synthetic fixture mistakenly supplied `knowledge.service` as an object; `Build Answer Context` expects an array of service rows, so its output carried zero service records and the Service Evidence Analyst reported no records. The resulting `evidence_id_not_found` is not evidence of a Guard bug. No Guard code was changed.
- **T-332 / Execution 2686 — PASS, 14/14 assertions.** Corrected the fixture shape to `knowledge.service: [row, ...]` and repeated the same positive control. Service_ID 6801 (matching Peugeot 206 5W30 oil-change record) has `Duration=30 دقیقه` and `Availability=موجود`; unrelated 6802 intentionally has conflicting fields. Build Answer Context received both records; Service Evidence Analyst returned both, Strategy/Writer selected only 6801, and the final answer was: «سرویس تعویض روغن موتور با روغن 5W30 برای پژو 206 موجود است و زمان انجام آن 30 دقیقه می‌باشد.»
- Guard result: `answer_status=complete`, `covered_requests=["availability_and_duration"]`, `unresolved_requests=[]`, evidence only for record 6801 with `Availability` and `Duration`, `diagnostics=[]`, `guard.status=passed`. No booking or service-completion claim; no HTTP/Qdrant/Sheets/CRM I/O, caller, webhook or sender node executed.
- **Cleanup verified:** the exact original `T-086 Synthetic Fixture` code was restored. Synthetic harness `pQKaLWyvJKUYJ0QJ` is inactive/unpublished, 23 nodes / 22 connection sources (version `f8d94708-f80b-44cb-b36d-9b6a204c0f47`). Main `bale_crm 2` remains unchanged at draft `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; Product Indexer untouched.
- Evidence: `backups/bale_crm_2_t331_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t331_invalid_fixture_execution2685_2026-10-16.json`, `backups/bale_crm_2_t332_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t332_corrected_fixture_execution2686_2026-10-16.json`.
- Scope remains limited: T-332 closes only this synthetic positive-control case. Answer System Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering gap remains unresolved and the current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-330 Product Indexer audit; Guard T-329 PASS (2026-10-16)

| Item | Status | Result / next action |
|---|---|---|
| Answer System Guard T-321–T-329 | **PASS for the tested synthetic cases** | Final Guard canonicalizes unresolved Duration, removes it from covered_requests, retains partial/review_required. Provider-backed T-329 passed. |
| Product Indexer T-330 | **PASS — read-only audit** | Active/draft differ beyond ID normalization; current draft remains unpublished and unchanged. Active locale-ID gap stays open. |
| R-276 | PARTIAL | Parent callers remain unsafe to isolate. Do not invoke them. |
| R-278 | BLOCKED | No authorized extra-domain adapter. Do not invent one. |

- T-330 evidence: `backups/product_indexer_active_draft_reconciliation_audit_t330_2026-10-16.json`.
- Full exact-restoration snapshot of both live versions: `backups/product_indexer_active_draft_full_snapshot_2026-10-16.json` (active 13 nodes + draft 15 nodes, including definitions, connections and node groups). The snapshot itself was read-back verified; it records that no n8n change or execution occurred.
- Main workflow `5JoiNHqrA5YFLnYS` remains `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished, 72 nodes; only existing Response Guard code changed.
- Product Indexer active/draft versions remain `38f32a65-5c5e-456c-b565-893d197fc7e6` / `409272f2-39c5-4dca-a3a8-154cd040533f`; current draft not safe to publish.
## Latest checkpoint — T-290/T-291 malformed search-filter checks PASS (2026-10-16)

- **T-290 / Execution 2634 — PASS (5/5):** Service Search Webhook and request validator succeeded; the loader then rejected object-valued `filters.car` with `Filter 'car' must be a single exact value.` Only the trigger, validator and loader executed.
- **T-291 / Execution 2635 — PASS (5/5):** Product Search Webhook and request validator succeeded; the loader rejected invalid `filters.price.min="قیمت نامعتبر"` with `Numeric filter 'price.min' has an invalid value.` Only the trigger, validator and loader executed; the invalid value was not dropped into an unfiltered search.
- For both tests, HTTP Gemini, Merge, Product Operation Switch, Qdrant Search and HTTP Qdrant1 were absent from runData. Explicit `mode=search`; all HTTP nodes were supplied synthetic pins in `test_workflow`, and no HTTP node executed.
- **Post-test read-back:** Product Indexer versions unchanged (`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` draft, `38f32a65-5c5e-456c-b565-893d197fc7e6` active). Main `bale_crm 2` remains inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`; 72 nodes, TEMP nodes disabled, Guard disconnected.
- Evidence: `backups/bale_crm_2_t290_service_rejects_object_car_filter_execution2634_2026-10-16.json` and `backups/bale_crm_2_t291_product_rejects_invalid_numeric_price_filter_execution2635_2026-10-16.json`. These validate only the two malformed-filter cases, not every possible filter/alias.

## Latest checkpoint — T-288/T-289 Service Search Webhook fail-closed tests PASS (2026-10-16)

- **T-288 / Execution 2632 — PASS (5/5):** A blank query was rejected by `Validate Service Search Request` with `Service search query is required.` Only the trigger and validator appeared in runData; loader, Gemini, Qdrant search and Qdrant1 were not executed.
- **T-289 / Execution 2633 — PASS (5/5):** The Service Search Webhook rejected `domain=product` with `Service Search Webhook accepts service domain only.` Again, only the trigger and validator executed; all downstream nodes and HTTP nodes were absent from runData.
- Both were isolated `test_workflow` runs with synthetic pinned HTTP outputs; their n8n execution status was `error` by design. No network request, source/CRM/Qdrant read or write, workflow definition change, or message occurred.
- **Post-test read-back:** Product Indexer draft/active versions stayed `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` / `38f32a65-5c5e-456c-b565-893d197fc7e6`. Main `bale_crm 2` remained `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes, TEMP nodes disabled, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t288_service_search_rejects_blank_query_execution2632_2026-10-16.json` and `backups/bale_crm_2_t289_service_search_rejects_product_domain_execution2633_2026-10-16.json`. These validate two malformed/mismatched request guards only; they do not close R-276 or R-278.

## Latest checkpoint — T-287 exact vehicle filter exclusion PASS (2026-10-16)

- **Hypothesis:** Repeat the T-284 diagnostic query with exact `filters.car="پژو 206"` to verify that same-name Service records for other vehicles are excluded, rather than merely re-proving target rank.
- **T-287 / Execution 2631 — PASS, 6/6 acceptance assertions.** Target Service_ID=2048 stayed #1/10 (score 0.8438859). All ten returned records had `Car="پژو 206"`; wrong-vehicle Service_IDs 2049 (Peugeot 207) and 2050 (Samand), present in unfiltered T-284 / Execution 2628, were absent.
- The loader emitted `operation=search`, `domain=service`, `collection=services`; actual Qdrant filter was `metadata.Car = "پژو 206"`. HTTP Qdrant Product Search and parser succeeded. **HTTP Qdrant1 PUT/upsert did not execute** (absent from runData). No source Sheet, CRM, or Qdrant point writes; no messages.
- **Live post-test read-back:** main `bale_crm 2` / `5JoiNHqrA5YFLnYS` stayed at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes, zero triggers, both TEMP nodes disabled, Response Guard disconnected. Product Indexer draft/active version IDs unchanged.
- Evidence: `backups/bale_crm_2_t287_exact_vehicle_filter_diagnostic_206_execution2631_2026-10-16.json`. This establishes only this exact-filter exclusion scenario; it does not claim exhaustive filter coverage or universal semantic precision. R-276 remains PARTIAL; R-278 remains BLOCKED.

## Latest checkpoint — R-276 read-only pin/mock capability recheck (2026-10-16)

- Fresh `prepare_test_pin_data` read on main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS` still marks the four in-scope Product/Service parent callers as `nodesSkipped`: `Call 'Product Lookup'`, `Call 'Service Lookup'`, `Call 'Product Lookup'1`, and `Call 'Service Lookup'1`. They would execute normally, not use simulated child outputs.
- The connected test interface accepts `pinData` and `triggerNodeName`, but provides no per-node override for Execute Workflow child outputs. Product Lookup and Service Lookup both still contain enabled HTTP POST gateways to the Product/Service Search Webhooks.
- **Decision: no safe parent-caller run.** R-276 remains PARTIAL; do not invoke these callers, add nodes, or change the architecture under current scope. This was a read-only capability inspection; no workflow execution or definition mutation occurred.
- Evidence: `backups/bale_crm_2_t276_safe_pin_capability_recheck_2026-10-16.json`.


## Previous checkpoint — T-285/T-286 supplemental live Product semantic retrieval PASS (2026-10-16)

- **T-285 / Execution 2629 — PASS:** Query «برای سرویس تعویض روغن پژو 405، فیلتر روغن مناسبش رو هم تهیه می‌کنم؛ کدوم فیلتر روغن به این خودرو می‌خوره؟»; target Product_ID=1015 (فیلتر روغن 405) was selected from the existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.8637432**; declared top-3 criterion passed.
- **T-286 / Execution 2630 — PASS:** Query «با پژو 206 زیاد توی جاده خاکی میرم؛ چه فیلتری جلوی ورود گردوغبار به موتور رو می‌گیره؟»; target Product_ID=1002 (فیلتر هوا 206) was selected from existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.7628857**; declared top-3 criterion passed.
- **Both tests:** explicit mode=search, domain=product, no filters, all 10 IDs/scores captured. Gemini embedding POST and Qdrant search POST ran; HTTP Qdrant1 PUT/upsert did not run (node absent from actual run data). No source Sheet, CRM or Qdrant records were written; no messages sent.
- **Live safety read-back:** main workflow bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, TEMP nodes disabled and Response Guard disconnected. Product Indexer definition and draft/active version IDs unchanged. No cleanup was needed because no graph/test-pin edits were made.
- **Evidence:** `backups/bale_crm_2_t285_product_oil_filter_405_execution2629_2026-10-16.json` and `backups/bale_crm_2_t286_product_air_filter_206_execution2630_2026-10-16.json`. This broadens R-281/T-281's PASS sample without claiming universal unfiltered precision; related product distractors still appear lower in top-10.


## Previous checkpoint — T-284 supplemental live semantic retrieval PASS (2026-10-16)

- **New query / predeclared target:** «چراغ چک پژو 206 روشن شده؛ برای پیدا کردن علت خطای خودرو چه خدمتی لازم است؟» Expected Service_ID=2048 (دیاگ خودرو / پژو 206); acceptance criterion set before execution: target within top 3.
- **PASS — Execution 2628:** target ranked **#1/10**, Qdrant score **0.8438859**, result count 10. The next two results were the same diagnostic service for Peugeot 207 (2049, #2, 0.8082228) and Samand (2050, #3, 0.7635028); related/unrelated services remain lower in the unfiltered top-10. This strengthens the declared Retrieval B sample but does not establish universal precision.
- **Route and side effects:** explicit mode=search; loader emitted operation=search, domain=service, collection=services; Gemini embedding POST and Qdrant search POST ran. HTTP Qdrant1 PUT/upsert is absent from execution run data. No Sheet, CRM, Qdrant-record writes or messages.
- **No cleanup changes needed:** main bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, both TEMP nodes disabled and Response Guard disconnected. Product Indexer versions/states and definition remained unchanged.
- **Evidence:** backups/bale_crm_2_t284_service_semantic_check_engine_execution2628_2026-10-16.json. R-281 remains **PASS for its defined sample, with known specificity limits**; R-276 remains PARTIAL and R-278 BLOCKED.


## Previous checkpoint — T-276 parent caller isolation audit (2026-10-16)

- **R-276 / T-276 remains PARTIAL; no supported safe parent-caller mock route was found.** The fresh main-workflow pin preparation places all four in-scope Product/Service `Execute Workflow` nodes under `nodesSkipped`, which means they execute normally rather than being pinned. The declared `test_workflow` interface has no per-node override; the Execute Sub-workflow node schema has no mock-output parameter.
- **Why not execute:** Product Lookup and Service Lookup both contain live HTTP POST gateways (retry enabled). Running the parent callers could invoke these configured child requests; CRM callers are separately out of scope and their child reads Google Sheets.
- **Existing harness is not a caller harness:** `TEMP T-086 Answer System Integration (synthetic)` has 23 nodes and zero Execute Workflow, HTTP Request, Google Sheets, Qdrant or sender nodes. Workflow searches for caller/mock/T-276 returned no matching existing harness.
- **Read-only safety:** main `bale_crm 2` / `5JoiNHqrA5YFLnYS` remains `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled and Response Guard disconnected. No workflow execution or mutation occurred during this capability audit. Execution searches showed no newer runs after the previous T-281/T-282 suite.
- **Evidence:** `backups/bale_crm_2_t276_parent_caller_mock_capability_audit_2026-10-16.json`. Earlier isolated Product/Service subworkflow probes (Executions 2596–2601, 13/13) remain useful parser-contract evidence, but do not prove parent-caller exception recovery.
- **Project status is unchanged:** 15/18 goal groups (83.3%) have scoped positive evidence; 3/18 remain PARTIAL (Answer System gates 10/12 and Retrieval D). Tasks: 8 PASS, 1 PARTIAL (R-276), 1 BLOCKED (R-278). Not production readiness.


## Previous checkpoint — T-281 scoped semantic benchmark PASS; T-282 scoped live filter PASS (2026-10-15)

- **T-281 / R-281 — PASS for the declared baseline sample, with specificity limits.** The original four Product + three Service unfiltered smoke queries remain in scope. Four live supplemental queries also meet the declared target-rank/coverage criteria: Execution 2616 ranked Service_ID=2042 #1/10 (0.87953734); Execution 2625 ranked Service_ID=2045 #1/10 (0.8460463); Execution 2626 ranked Product_ID=1009 #1/10 (0.82050455); broad query «فیلتر برای پژو 405» (Execution 2627) returned both expected IDs 1013 and 1015 at ranks 1 and 2. Full top-10 IDs/ranks are retained. This is a PASS for the declared benchmark sample, not a universal ranking guarantee: narrow single-target top-10 precision can be 0.1 because related items/other vehicles appear lower down.
- **T-282 / R-282 — PASS within the scoped live filter matrix.** Live executions 2617–2624 verify Product brand, vehicle+category, numeric price range; Service exact vehicle, vehicle+category, vehicle+specification; plus true no-match in both collections. Price test returned IDs 1001/1006/1005 in range 1,000,000–1,400,000 and excluded 1004 (999,999). The pinned builder/parser matrix remains 52/52 (2606–2613). Exhaustive aliases and all domains are not claimed.
- **Invocation / safety:** Every execution 2616–2627 explicitly used `mode=search`; the Qdrant search POST ran and `HTTP Qdrant1` PUT/upsert did not. Gemini embedding POST and local Qdrant read-only search POST did run. No workflow definition, Sheets, CRM or Qdrant record writes, workflow activation/publication, or messages occurred.
- **Main workflow read-back:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, zero triggers, 72 nodes / 91 connections; both TEMP nodes disabled, Response Guard disconnected. Product Indexer definition remained unchanged.
- **Evidence:** `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`; T-279/T-280 evidence and limits remain unchanged.
- **Progress:** **15/18 goal groups (83.3%)** have scoped positive PASS evidence; **3/18 (16.7%) remain PARTIAL** (Answer System gates 10/12 and Retrieval D). Tasks: **8 PASS** (R-274/275/277/279/280/281/282/283), **1 PARTIAL** (R-276), **1 BLOCKED** (R-278). This is evidence coverage, not production readiness.


# Project Task Tracker — CRM Answer System and Retrieval Baseline

Updated: 2026-10-16 after T-285/T-286 supplemental live Product semantic retrieval executions 2629–2630.

## Progress snapshot

- Latest checkpoint (2026-10-15): T-279 controlled PASS and T-280 historical-snapshot PASS remain unchanged. R-281 and R-282 now PASS for their declared scoped baselines with explicit specificity/domain limits. Supplemental semantic executions 2616/2625/2626 ranked targets 2042/2045/1009 #1; broad Product Execution 2627 returned both expected IDs 1013/1015 at #1/#2. Live filter executions 2617–2624 pass the Product/Service matrix and no-match checks. Main workflow remains version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes/91 edges. R-276 remains PARTIAL; R-278 remains BLOCKED.
- Answer System acceptance: 11 of 13 gates have scoped positive passing evidence; gates 10 and 12 remain PARTIAL. Retrieval A, B, C and E have scoped positive evidence; D remains PARTIAL. Overall **15/18 groups (83.3%)** have scoped positive evidence and **3/18 (16.7%)** remain PARTIAL. This is not production readiness.
- Retrieval Baseline: A is PASS for the paired 2026-10-10 historical snapshot; B is PASS for the declared unfiltered top-rank/top-10 sample with known specificity limitations; C is PASS for the scoped live filter/no-match matrix; E is PASS for the controlled T-279 token comparison; D remains PARTIAL due extra-domain adapter genericity. Freshness after the R-280 snapshot is not asserted.
- Latest live workflow safety checkpoint after T-279 cleanup: main `bale_crm 2` / `5JoiNHqrA5YFLnYS` version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes / 91 connections, zero triggers, both TEMP disabled and Response Guard outbound disconnected. Product Indexer `HWl3w4iMas70Owsq` remains at recorded draft version `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`; explicit `mode=search` webhook requests proved a bounded live read/search route in executions 2616–2627, while the PUT/upsert branch did not run. T-276 read-only audit now confirms the current pin-preparation tool cannot isolate these parent callers; preserve PARTIAL until supported mock/pin capability or separately authorized harness exists. See `backups/bale_crm_2_t276_parent_caller_mock_capability_audit_2026-10-16.json`.

## Status rules

- DONE (scoped): the named behavior passed with input, actual output, Test/Execution IDs and cleanup evidence. It does not prove every variant.
- NEXT: the next approved test; start from a fresh live snapshot.
- OPEN: known gap or planned acceptance expansion.
- BLOCKED / DEFERRED: cannot be completed in the current base phase without missing real data or explicit authorization.
- A task closes only when its behavioral assertions pass and post-cleanup node/connection parity is verified. A successful n8n execution alone is not enough.

## Completed checkpoint

| Work item | Goal mapping | Status | Evidence |
|---|---|---|---|
| T-273: missing currency unit under partial retrieval | Answer System gate 10 | DONE (scoped, 15/15) | Execution 2586; Price=89000 preserved, no unit invented, explicit missing-unit disclosure, price remains covered, price_currency_unit unresolved, answer partial / Guard review_required. Post-cleanup exact parity. Four backups/bale_crm_2_t273_* snapshots. |
| T-274: direct inventory answer under partial retrieval | Answer System gate 10 | DONE (scoped, 10/10) | Execution 2587; recorded Inventory=4 answered and covered, evidence SYNTH-PROD-A3.Inventory, no unrelated price/currency or real-time availability claim, partial disclosure preserved. Four backups/bale_crm_2_t274_* snapshots; exact post-cleanup parity. |
| T-275: selected service duration plus missing availability | Answer System gates 2 and 10 | DONE (scoped, final 13/13; Execution 2590) | Duration=25 دقیقه answered from Service_ID 6601; selected Availability absent while unrelated 6602 had Availability=موجود; partial/review_required; canonical unresolved `service_availability` exactly once. Executions 2588/2589 retained as PARTIAL diagnostics; Execution 2590 confirms final Guard normalization. Ten `backups/bale_crm_2_t275_*` artifacts; cleanup verified. |
| T-279: controlled context reduction with quality preserved | Answer System gate 13; Retrieval area E | DONE (controlled fixed-input pair; 10/10 each; Executions 2614/2615) | Identical pinned upstream planning/strategy outputs; only `Build Response Writer Context.parameters.jsCode` differed. Provider promptTokens 4,419→3,830 (−589; −13.3288%); context 10,376→7,702 chars (−25.77%); all four requests, evidence, units, `complete` status and Guard `passed` preserved. Cleanup graph parity PASS. Raw evidence and comparison: `backups/bale_crm_2_t279_controlled_*_2026-10-15.json`. |
| T-280: paired Service source/index reconciliation | Retrieval Baseline area A | DONE (scoped historical snapshot, 11/11; Execution 2102) | 50 Sheet rows and 50 Qdrant service points; exact unique Service_ID set 2001–2050; no missing/extra/duplicates or point-vs-payload mismatch; 11 fields × 50 = 550 checks, 0 mismatches. Full paired raw data/ledger saved in `backups/bale_crm_2_t280_service_source_index_audit_execution2102_2026-10-15.json`. Snapshot is 2026-10-10, not a 2026-10-15 freshness claim. |
| T-277: mixed-domain partial/error/empty permutations | Answer System gates 3 and 6 | DONE (scoped, 35/35 across Executions 2602–2604) | Workspace error + course success (12/12); valid-empty + success (11/11); partial/truncated + success (12/12). Successful course facts and attribution preserved; no error-to-empty collapse; partial case disclosed incompleteness; cleanup restored exact 72-node/91-edge baseline. Evidence in `backups/bale_crm_2_t277_*`. |

| T-283: evidence-based base-phase acceptance closeout | All 13 Answer System gates; Retrieval Baseline A–E | DONE (scoped closeout; amended after live retrieval tests) | `BASE_PHASE_ACCEPTANCE_CLOSEOUT.md`: 18 goal groups mapped, nine success principles audited, ten task states reconciled; 15/18 groups have scoped positive evidence, three remain PARTIAL. No release authorization implied. |

| T-287: exact vehicle filter excludes similar-name services for other vehicles | Retrieval Baseline C; bounded mitigation evidence for B | DONE (one paired scenario; 6/6 assertions) | Same diagnostic query as T-284 with exact `car="پژو 206"`; target 2048 #1/10, all ten result cars matched, other-vehicle IDs 2049/2050 excluded; HTTP Qdrant1 PUT/upsert absent from runData. Evidence: `backups/bale_crm_2_t287_exact_vehicle_filter_diagnostic_206_execution2631_2026-10-16.json`. |

| T-288: Service Search Webhook rejects blank query | Retrieval input contract / fail-closed route validation | DONE (negative test; 5/5) | Execution 2632 intentionally errored at `Validate Service Search Request`; downstream loader/HTTP nodes absent from runData. Evidence: `backups/bale_crm_2_t288_service_search_rejects_blank_query_execution2632_2026-10-16.json`. |
| T-289: Service Search Webhook rejects product domain | Retrieval input contract / fail-closed route validation | DONE (negative test; 5/5) | Execution 2633 intentionally errored at `Validate Service Search Request`; downstream loader/HTTP nodes absent from runData. Evidence: `backups/bale_crm_2_t289_service_search_rejects_product_domain_execution2633_2026-10-16.json`. |

| T-290: Service filter object value fail-closed | Retrieval input/filter contract | DONE (negative test; 5/5) | Execution 2634: loader rejected object-valued car filter; no HTTP nodes executed. Evidence: `backups/bale_crm_2_t290_service_rejects_object_car_filter_execution2634_2026-10-16.json`. |
| T-291: Product invalid numeric price filter fail-closed | Retrieval input/filter contract | DONE (negative test; 5/5) | Execution 2635: loader rejected invalid price.min; no HTTP nodes executed, no fallback to unfiltered search. Evidence: `backups/bale_crm_2_t291_product_rejects_invalid_numeric_price_filter_execution2635_2026-10-16.json`. |

| T-292: Product Search Webhook rejects mode=index | Query-only gateway safety | DONE | Execution 2636 rejected mode=index before Loader; no HTTP node executed. |
| T-293: Service Search Webhook rejects mode=index | Query-only gateway safety | DONE | Execution 2637 rejected mode=index before Loader; no HTTP node executed. |
| T-294: Persian digit/grouping numeric bounds | Retrieval numeric-filter normalization | DONE (scoped live test) | Execution 2638 normalized bounds to 1,000,000–1,400,000; result prices in bounds; Qdrant upsert absent. |
| T-295: whitespace-separated numeric bounds | Retrieval numeric-filter normalization | DONE in draft (corrective retest; initial fail retained) | Execution 2639 retained as diagnostic failure; Execution 2640 passed after one regex-only correction in draft. The published active version separately passed the same space-grouped bounds in T-297 / Execution 2642. Draft remains unpublished because it differs in the upsert node and connections. |

| T-292: Product Search Webhook rejects mode=index | Query-only gateway safety | DONE | Execution 2636 rejected before Loader; no HTTP node executed. Evidence in `backups/bale_crm_2_t292_product_rejects_index_mode_execution2636_2026-10-16.json`. |
| T-293: Service Search Webhook rejects mode=index | Query-only gateway safety | DONE | Execution 2637 rejected before Loader; no HTTP node executed. Evidence in `backups/bale_crm_2_t293_service_rejects_index_mode_execution2637_2026-10-16.json`. |
| T-294: Persian numeric bounds | Retrieval numeric-filter normalization | DONE (scoped live search) | Execution 2638 parsed `۱٬۰۰۰٬۰۰۰`–`۱٬۴۰۰٬۰۰۰` to numeric bounds and returned IDs 1001/1006/1005 within range; no upsert. |
| T-295: space-separated Latin numeric bounds | Retrieval numeric-filter normalization | DONE in draft (corrective retest; initial fail retained) | Execution 2639 exposed a regex defect; Execution 2640 passed after changing only the whitespace regex. Fix remains draft-only; prepatch snapshot stored. |
| T-296: comma-grouped Latin numeric bounds | Retrieval numeric-filter normalization | DONE in draft (scoped live search) | Execution 2641 parsed bounds to 1,000,000–1,400,000 and returned three in-range records; no upsert. |

| T-297: published active Product search with car + price filters | Retrieval Baseline C / deployed runtime coverage | DONE (scoped) | Execution 2642: explicit search; 3 results matched Peugeot 206 and numeric bounds; Qdrant upsert absent. |
| T-298: active Loader rejects blank query | Search safety / deployed runtime | DONE (expected rejection) | Execution 2643 stopped in Loader before any HTTP node. |
| T-299: active Loader rejects unsupported domain | Gate 12 bounded fail-closed behavior | DONE (expected rejection) | Execution 2644 rejected policy_catalog before HTTP; does not create an adapter. |
| T-300: published active Service search with exact car | Retrieval Baseline C / deployed runtime coverage | DONE (scoped) | Execution 2645 returned ten Peugeot 206 services, target 2048 #1, no upsert. |
| T-301: active Product_ID exact filter | Retrieval Baseline C / deployed runtime coverage | DONE (scoped) | Execution 2646 returned only Product_ID 1015; no upsert. |
| T-302: active Service_ID exact filter | Retrieval Baseline C / deployed runtime coverage | DONE (scoped) | Execution 2647 returned only Service_ID 2048; no upsert. |
| T-303: active invalid numeric filter rejection | Search safety / deployed runtime | DONE (expected rejection) | Execution 2648 rejected at Loader before HTTP. |



## Latest exact-ID filter checks — 2026-10-16

| Test | Status | Evidence |
|---|---|---|
| T-304 — Product_ID string with whitespace | PASS (active) | Execution 2649: `" 1015 "` → 1015; one product; no upsert. |
| T-305 — Service_ID string with whitespace | PASS (active) | Execution 2651: `" 2048 "` → 2048; one service; no upsert. |
| T-306 — Persian-digit Product_ID | PASS in draft only; active baseline gap remains | Active Execution 2654 returned zero because `"۱۰۱۵"` stayed string; draft Execution 2661 normalized to 1015 and returned one result. No upsert. |
| T-307 — Conflicting Product_ID and Car filters | PASS (expected empty) | Execution 2655 preserved both conditions and returned zero; no upsert. |
| T-308 — Arabic-Indic Product_ID digits | IN PROGRESS | Draft/manual test `Product_ID="١٠١٥"`; expect numeric 1015, one result, no upsert. |


| T-308: active inventory numeric range | Retrieval structured numeric filters | PASS (scoped) | Execution 2656: Inventory 10–15 emitted as `metadata.Inventory` range; all seven results' inventory values in bounds; no upsert. Evidence: `backups/product_indexer_t308_active_inventory_range_execution2656_2026-10-16.json`. |
| T-309: inventory min/max aliases | Retrieval structured numeric filters | PASS (scoped) | Execution 2657: `min_inventory/max_inventory` mapped to gte/lte with exact Car; Products 1015 and 1009 returned within range; no upsert. |
| T-310: inventory strict/inclusive boundary | Retrieval structured numeric filters | PASS (scoped) | Execution 2658: `inventory_gt=13, inventory_lte=14` returned only Inventory 14; strict lower edge respected. |
| T-311: exact inventory equality | Retrieval structured numeric filters | PASS (scoped) | Execution 2659: `inventory.eq=13` emitted exact metadata match and returned Product 1015 only. |
| T-312: inventory gte/lt boundary | Retrieval structured numeric filters | PASS (scoped) | Execution 2660: `inventory_gte=13, inventory_lt=14` returned only Inventory 13. |
| T-313: malformed inventory range fails closed | Retrieval input validation | PASS (expected rejection) | Execution 2662: invalid `inventory.min` rejected before Gemini/Qdrant; no upsert. |
| T-314: Arabic-Indic Product_ID normalization in draft | ID digit normalization / draft candidate | PASS in draft/manual mode | Execution 2663, confirmatory repeat 2665: `Product_ID="١٠١٥"` normalized to numeric 1015; one result; no upsert. |
| T-315: price min/max aliases | Retrieval structured numeric filters | PASS (scoped) | Execution 2664: exact Car plus price bounds 1.2M–1.3M returned Product 1005 at 1.25M; no upsert. |
| T-316: Persian digit Service_ID normalization in draft | ID digit normalization / draft candidate | PASS in draft/manual mode | Execution 2666: `Service_ID="۲۰۴۸"` normalized to numeric 2048; one result; no upsert. |
| T-317: Arabic-Indic Product_ID on active version | ID digit normalization / active-version compatibility | DIAGNOSTIC FAIL | Execution 2667 kept `"١٠١٥"` as a string exact-match filter and returned zero results; no upsert. The draft fix is not published. |
| T-318: active Persian digit Service_ID compatibility | Exact record-ID format compatibility | DIAGNOSTIC FAIL | Execution 2669 kept `Service_ID="۲۰۴۸"` as a string and returned zero results; no upsert. Draft/manual T-316 passed, active version remains unmodified. Evidence: `backups/product_indexer_t318_active_persian_service_id_diagnostic_execution2669_2026-10-16.json`. |

## Active test backlog

| Priority | Next test / task | Goal mapping | Status | Definition of done |
|---|---|---|---|---|




| P1 | T-276 — caller-level retrieval error/empty matrix | Answer System gate 5; Retrieval areas B/C | PARTIAL — parent callers BLOCKED by live HTTP side-effect risk | Six isolated Product/Service cases pass 13/13. Audit `backups/bale_crm_2_t276_parent_caller_mock_capability_audit_2026-10-16.json` confirms all four parent Execute Workflow nodes are in `nodesSkipped`, the current node schema has no mock-output parameter, and both child workflows contain live HTTP POST gateways. Do not run without a supported isolated caller harness; native transport exceptions remain untested. |
| P1 | T-278 — configuration-driven genericity on an additional configured domain | Answer System gate 12; Retrieval area D | BLOCKED — no existing extra-domain adapter | T-256 / Execution 2568 proves only synthetic terminal Enforcer mapping (`POLICY_CATALOG_NAME`→`Name=Policy Z1`). Read-only audit `backups/bale_crm_2_t278_domain_adapter_inventory_2026-10-15.json` found no non-Product/Service adapter; Product Indexer supports product/service only. End-to-end T-278 would require new adapter/architecture, outside scope. |
| P1 | T-282 — expand exact structured-filter matrix | Retrieval Baseline C; Answer System gate 12 | PASS (scoped live baseline matrix) | Pinned executions 2606–2613 passed 52/52. Live executions 2617–2624 validate 3 Product filter types, 3 Service filter types and true no-match in both collections; no Qdrant write branch ran. Evidence `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. Broader fields/aliases/domains are not exhaustive. |


| P2 | T-281 — broaden semantic retrieval without filters | Retrieval area B | PASS (declared sample; specificity limit recorded) | Existing Product T-2168–T-2171 and Service T-2172/T-2174/T-2175 plus supplemental executions 2616, 2625, 2626, 2627, 2628, 2629 and 2630 meet declared target-rank/top-10 criteria. T-285: Product_ID=1015 ranked #1/10 (0.8637432); T-286: Product_ID=1002 ranked #1/10 (0.7628857). Evidence: `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`, `backups/bale_crm_2_t284_service_semantic_check_engine_execution2628_2026-10-16.json`, `backups/bale_crm_2_t285_product_oil_filter_405_execution2629_2026-10-16.json`, `backups/bale_crm_2_t286_product_air_filter_206_execution2630_2026-10-16.json`. No-filter distractors remain a known limitation; universal precision is not claimed. |



## Goal-to-task crosswalk

| Existing goal | Current evidence state | Task(s) to move it forward |
|---|---|---|
| Gate 1 — simple product with valid records | PASS (scoped) | Regression control only if shared Guard behavior changes; otherwise no replay. |
| Gate 2 — simple service request | PASS (scoped) | T-107 and T-275 cover duration-present and selected missing-availability interaction; broader schema combinations remain sample-bounded. |
| Gate 3 — mixed-domain request coverage | PASS with limitations | T-269 and T-277 (35/35 across reverse error/empty/partial permutations); bounded to workspace/course_session. |
| Gate 4 — empty/no-match truthfulness | PASS (scoped) | Keep as regression control for T-276/T-277; do not repeat T-116/T-257 unchanged without cause. |
| Gate 5 — retrieval errors distinct from empty | PASS on tested paths; caller coverage partial | T-276; preserve T-258/T-259 as controls. |
| Gate 6 — retain valid facts when another domain fails | PASS with limitations | T-269 plus T-277 workspace error/empty/partial with course_session success; broader domains remain sampled. |
| Gate 7 — clear short follow-up | PASS (narrow) | Expand after higher-risk partial gates. |
| Gate 8 — ambiguous follow-up clarification | PASS (narrow) | Expand after higher-risk partial gates. |
| Gate 9 — greeting without retrieval | PASS (scoped) | Regression control if routing changes; real sending remains out of scope. |
| Gate 10 — currency, inventory, duration/availability and capability boundaries | PARTIAL; currency-unit, direct-inventory, and tested service-field branches pass | T-275 confirms a mixed duration-present/availability-missing request and canonical unresolved state; T-266 covers the no-claim/no-booking boundary. Broader variants remain sample-bounded. |
| Gate 11 — multipart coverage and low duplication | PASS on representative 2/4/6/8-part cases; truncation replay passes | Existing T-264/T-267/T-270/T-271/T-272 are controls; do not duplicate without a changed variable. |
| Gate 12 — varied language/structure and no domain hardcoding | PARTIAL; `policy_catalog` terminal Enforcer behavior is scoped PASS, extra-domain end-to-end adapter BLOCKED | T-278 audit artifact; T-282 may add scoped Product/Service filter evidence but does not close the extra-domain adapter gap. |
| Gate 13 — context reduction with quality preserved | PASS (controlled fixed-input comparison) | T-279 baseline Execution 2614 vs Candidate D Execution 2615: provider promptTokens 4,419→3,830 (−13.3288%); identical pinned upstream outputs, one code-node variable changed, 10/10 quality assertions each and cleanup parity PASS. |
| Retrieval A — source/index coverage and freshness | PASS at a bounded historical snapshot (2026-10-10); freshness after that window unverified | T-280 paired audit and raw comparison artifact; do not repeat unless a newer paired snapshot is required. |
| Retrieval B — semantic retrieval without filters | PASS for declared target-rank/top-10 sample; no-filter specificity remains limited | `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`. |
| Retrieval C — PASS within scoped live matrix; Product/Service matching and no-match verified | `backups/bale_crm_2_t281_t282_live_search_suite_executions2616_2627_2026-10-15.json`; pinned matrix `backups/bale_crm_2_t282_filter_matrix_summary_2026-10-15.json`. |
| Retrieval D — config-driven relation rules/genericity | Representative domain examples pass | T-278/T-282. |
| Retrieval E — token/context efficiency | PASS (controlled fixed-input comparison) | T-279 Executions 2614/2615 reduced provider promptTokens by 589 (13.3288%); same pinned upstream outputs and model settings; response quality and cleanup checks pass. |

## Explicit scope limits

- Real CRM-history resolution stays DEFERRED until usable real CRM data is available; synthetic CRM context is not commercial validation.
- technical_specs remains future scope.
- Workflow activation/publication, real Bale delivery, real reservation/payment/scheduling execution, and unapproved CRM/Sheets/Qdrant writes are outside this base-test plan.
- Do not estimate total tests remaining from the T-number sequence. Completion is measured by goal-linked task closure, not by how many executions have run.
