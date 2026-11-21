## N8N API ↔ PostgreSQL runtime identity — verified 2026-11-21

- Definitive correlation: live n8n MCP API saved diagnostic workflow `aZzUXoe9lZBk77sQ` at version `10ec594e-1696-4168-968c-42a88598b00d`; a read-only lookup of the same ID in `n8n_migration_test.public.workflow_entity` returned old version `591eeaf3-9c64-4271-b1da-e218605ab1b8` and `updated_at=2026-11-08T18:43:25.979Z`. Therefore `n8n_migration_test` is NOT the backing DB currently used by the MCP/Funnel n8n API.
- Earlier two live `n8n_runtime` sessions to `n8n_migration_test` from `172.18.0.5` are from another runtime/service or separate persistence path. Container identity not yet mapped. Do not assume it is the same instance as the API; do not treat it as current backend.
- Cross-DB lookup cleanup completed: temporary dblink extension created (execution 5634), used for read-only one-row metadata query (5635), dropped (5636), and final connection check (5638) confirmed `dblink_installed=false`.
- Diagnostic workflow restored/read back at version `e60e3b28-3f30-49e2-9aba-aca4452faf49`, 2 nodes, `active=false`, `activeVersionId=null`, simple SELECT-only query. Main `bale_crm 2` remains 79 nodes/inactive; Answer Core Pilot remains 27 nodes/inactive.
- SSH credential search returned none. Node search did not expose local Execute Command; SSH node exists but no credential. Desktop Commander currently reports no connected devices.
- Next decisive task: once Desktop Commander device is connected, map Docker IP `172.18.0.5` to a container and inspect only non-secret effective DB settings for the service behind local port 5678. Until then, no DB migration/restore/cutover, workflow activation or provider send.
- Full report: `CRM_TAILSCALE_N8N_POSTGRES_ACCESS_CHECKPOINT_2026-11-21_FA.md`; latest report commit `4453170e2f8e12d9fcc1f62708722713e12528a6`; session log commit `b2bae1d758631afae9625b1417ac53d2d0954471`.

---

## CURRENT DRAFT REVALIDATION — execution 5320 — 2026-11-20

- Revalidated the current 7-node isolated harness draft `f379f47e-3b47-448b-90ce-b36c65b33218` (workflow `t96SgIGIbTQutYC1`) with execution 5320: SUCCESS. Workflow remains inactive/unpublished; every node has no credential.
- Adapter: 18 fixtures / 523 assertions PASS. Answer Context: 17 accepted contexts / 334 assertions PASS. Planning + Writer Context: 3 B002 product/service/multi-domain scenarios / 46 assertions PASS using mocked agent outputs.
- Response Guard synthetic integration: 4/4 assertions PASS. Separate Guard persistence-receipt contract: 6 cases / 8 assertions PASS. Delta Candidate: 3 cases / 8 assertions PASS.
- Delta cases: explicit durable negative preference yields a `candidate_only` proposal; transient product request is suppressed; explicit purchase intent yields a `buying_signals` candidate only. All cases show `persistence.attempted=false`, `persisted=false`.
- Safety: no network, credentials, live source access, customer-row read, Sheets/CRM/Postgres writes, Qdrant, provider/send, LLM call or persistence attempt. LLM agent outputs remain mocked, so actual six-role reasoning/form answer quality is still unverified.
- The A001 interactive pilot remains 27 nodes at draft `ca7c454f-a54a-483d-879d-0117b0e09732`, inactive/unpublished. Main `bale_crm 2` remains 79 nodes at `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched. Next real model test remains gated by Groq TPD availability.

---

## FINAL MOCKED PIPELINE — RESPONSE GUARD + CRM STATE DELTA — 2026-11-20

- Standalone test workflow: `TEMP - CRM Customer Context Adapter Contract Test (Synthetic / No I-O)`, ID `t96SgIGIbTQutYC1`, version `f379f47e-3b47-448b-90ce-b36c65b33218`, 7 nodes, inactive/unpublished (`active=false`, `activeVersionId=null`). All seven nodes remain credential-free. Nodes: Manual Trigger, 18-fixture CRM Context Adapter, exact A001 Build Answer Context projection, exact Planning/Writer Context mocks, full Response Guard mock, persistence-guard block test, and CRM State Delta Candidate test.
- Final execution: `5308`, `success`. Every stage is PASS; no stage used Groq/LLM or external I/O.
- Adapter: 18 fixture cases, 523/523 assertions PASS.
- Answer Context: 17 contexts, 334/334 assertions PASS. This includes 14 accepted customer-context fixtures plus B002 product-only, service-only and combined product+service requests.
- Planning/Writer Context: 3 B002 scenarios, 46/46 assertions PASS. The three cases are product-only, service-only and combined. The combined request retains both P-B-001 and S-B-003; requested domains are only product+service. Source refs survive into Writer Context. Price, currency, amounts, stock and inventory remain absent.
- Full Response Guard: 4/4 synthetic cases PASS. Future-memory promise without receipt is rewritten to disclose no save and set partial/review_required; current-conversation-only wording is unchanged; synthetic success receipt permits the claim; and a future-memory promise without any CRM candidate is also blocked.
- Persistence-guard block: 6 cases, 8/8 assertions PASS. Saved/future-memory claims without receipts are blocked, including when no candidate exists; current-turn-only wording and candidate-only acknowledgement are left unchanged; a simulated success receipt permits the saved claim. The receipt is synthetic test input, not an actual persistence event.
- CRM State Delta Candidate: 3 scenarios, 8/8 assertions PASS. Explicit durable negative preference becomes `candidate_only`; transient preference is suppressed; explicit buying intent becomes a `buying_signals` candidate. For all scenarios `persistence.attempted=false`, `persisted=false`, status `not_attempted_no_write_node`.
- Latest A001 Answer Core pilot version: `ca7c454f-a54a-483d-879d-0117b0e09732`, 27 nodes, inactive/unpublished. The final guard condition now protects customer-state claims without requiring a prior memory_update_candidate: a successful customer-state persistence receipt is mandatory.
- Main `bale_crm 2`: version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive/unpublished and untouched.
- Groq: the earlier 5259 failure was an org-level `openai/gpt-oss-120b` TPD limit: 200,000 limit / 197,054 used / 2,984 requested, with organization-level rate-limit response. The extra role-named Groq credentials are visible but model discovery returned `verified:false` for each, so credential validity was not established. No credential assignments were changed. Key rotation alone is not assumed to bypass this org-level limit.
- All current tests are synthetic. No live customer rows, live Sheets source, credentials, network, CRM/Sheets/Postgres writes, Qdrant, provider send, LLM calls or persistence attempt occurred.
- Next: keep A001/main inactive. When Groq TPD headroom is available (or the owner provides a distinct verified organization/quota), run one small six-role smoke test for A001/fa-IR and one B002/de-DE. Do not treat mock outputs as proof of real LLM quality or activate any write/send path.

---

## FULL SYNTHETIC PIPELINE — GUARD + CRM DELTA CANDIDATES — PASS 2026-11-20

- Final run: execution 5307, status success, on isolated test workflow `t96SgIGIbTQutYC1`, current draft `0bde79fd-5f5f-4a11-b8ea-4fef143d949b`, 7 nodes, inactive/unpublished, no credentials on any node.
- Adapter: 18/18 Customer Context fixtures; 523/523 assertions PASS.
- Answer Core Build Answer Context: 17 accepted synthetic inputs; 334/334 assertions PASS. The 17 comprise 14 accepted CRM fixtures plus B002 product-only, service-only and combined catalog smoke cases.
- Planning + Writer Context: three B002 cases (product-only, service-only and mixed product+service); 46/46 assertions PASS using mocked agent outputs. Selected source IDs and field sets are preserved; price/currency amounts and stock/inventory remain absent.
- Exact Response Guard synthetic unit integration: 3/3 PASS. Future-memory claim with no receipt is rewritten to a no-save disclosure, `partial/review_required`; current-conversation-only language is preserved; a future claim is allowed only with a synthetic successful customer-state persistence receipt.
- Response Guard persistence-claim contract node: 6 cases, 8/8 assertions PASS, covering future promise with/without candidate, saved claim without candidate, current-only wording, future claim with successful receipt, and candidate without save claim. This is a deterministic code-level test, not a full LLM run.
- Exact `Build CRM State Delta Candidate` code: 3 scenarios, 8/8 assertions PASS. Explicit durable negative preference `preferences.oil_preference=avoid_5W30` became `candidate_only`; one-off product request suppressed the preference suggestion (`no_change`); explicit `قصد خرید` created a `buying_signals` purchase-intent candidate only. All outputs state `persistence.attempted=false` and `persisted=false`.
- This is the fullest no-I/O structural test to date. It still does not prove actual six-role LLM reasoning, final generated response quality or full Form execution. Agent outputs are mocked. A fresh full LLM run remains gated by Groq TPD quota.
- Safety: no network, credentials, live source access, real customer-row read, Sheets/CRM/Postgres write, Qdrant, provider/send, LLM call or persistence attempt.
- A001 interactive Answer Core pilot `SOCV6GS0ZXJKUJTj` currently reads 27 nodes, draft `ca7c454f-a54a-483d-879d-0117b0e09732`, inactive/unpublished. Main `bale_crm 2` remains ID `5JoiNHqrA5YFLnYS`, 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Next: when Groq TPD permits, execute a real Form run to verify the same negative-preference/future-promise case through all six actual roles; then run German B002 product/service answer tests. No live Customer_State/CRM_Final read, persistence, live B002 source binding, activation, publication or send.

---

## FOUR-STAGE SYNTHETIC CRM → ANSWER CORE → PLANNING → WRITER CONTEXT PASS — 2026-11-20

- Standalone harness: `TEMP - CRM Customer Context Adapter Contract Test (Synthetic / No I-O)`, workflow ID `t96SgIGIbTQutYC1`, latest draft `8a7f6223-7430-4aa2-9604-a573ad21fc78`, 4 nodes, inactive/unpublished (`active=false`, `activeVersionId=null`), and no credentials on any node.
- Final clean execution: `5298` (`success`). All three processing stages passed.
- CRM Customer Context Adapter: 18 fixture cases, 523 assertions, 523 PASS / 0 FAIL. Rejected/blocked cases do not emit downstream customer context.
- Answer Core Build Answer Context: 17 contexts (14 accepted CRM contexts + 3 B002 catalog smoke contexts), 334 assertions, 334 PASS / 0 FAIL. The test executes the exact `Build Answer Context` code from the A001 pilot.
- Planning + Writer Context (deterministic mocked agents, no LLM): 3 B002 scenarios, 46 assertions, 46 PASS / 0 FAIL. Executes the exact current Planning Context and Writer Context Code against mocked role outputs.
- B002 product-only scenario: product `P-B-001` House Blend Coffee, Specification `250g`; selected Product ID correct; Writer source record retains `Source_Ref`; no price/currency/amount or stock/inventory fields.
- B002 service-only scenario: service `S-B-003` Coffee workshop, Availability `unavailable`, Duration `90 minutes`; selected Service ID correct; Writer source record retains `Source_Ref`; no price/currency fields.
- B002 combined scenario: requested domains exactly `product` + `service`; selected Product `P-B-001` and Service `S-B-003` simultaneously. Both source records and source refs survive Planning/Writer; no unrelated domain, price, currency, stock or inventory is introduced.
- Context sizes: Answer Context 3,214–5,225 serialized characters across 17 contexts; Planning Context 6,012 / 6,081 / 7,565 chars for the three scenarios; Writer Context 6,780 / 6,877 / 8,397 chars. All pass their context-budget assertions.
- B002 retains locale `de-DE`; A001 remains `fa-IR`. Canonical Business_ID + Customer_ID + Channel + Channel_Account_ID + Platform_User_ID + Identity_Binding_ID stay grouped in `metadata.identity_scope`, separate from Answer Core `customer.user_id`.
- Deterministic role outputs are synthetic mocks. This stage validates context schemas, evidence filtering, candidate retention, selection and writer-source linkage—not LLM reasoning, generated answer quality, final Guard quality or real outbound delivery.
- Safety: no network, credentials, live source read, real customer rows, Google Sheets/CRM/Postgres writes, Qdrant, provider send or LLM calls.
- A001 Answer Core pilot remains 27 nodes, version `c2e6a2af-c0f6-4f98-b77c-634817b46d84`, inactive/unpublished. Main `bale_crm 2` remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Next gate: when Groq TPD quota is available, run real six-role A001/fa-IR and B002/de-DE smoke turns through Response Guard using these same synthetic contexts. The future-memory Guard still needs fresh end-to-end LLM verification. Do not enable real customer-row reads, persistence or sending.

---

## CRM ADAPTER → ANSWER CORE → PLANNING → WRITER CONTEXT — PASS 2026-11-20

- Final verification run: execution 5296, status success, workflow `t96SgIGIbTQutYC1`, current draft `af8643e1-0b24-488b-b77a-8d302535217b`, 4 nodes, `active=false`, `activeVersionId=null`, all nodes have no credentials.
- The adapter stage passed all 18 CRM Customer Context fixtures with 523/523 assertions. This covers accepted mapping, missing Business_ID/Customer_ID hard rejects, tenant isolation, last-five complete turns, incomplete history, inferred insight vs confirmed fact, missing preference provenance, null/empty/zero/false/unknown value semantics, empty arrays, delivery receipt lifecycle, legacy snapshots, separate Turn_ID/Inbound_Message_ID, mixed-scope rejection, explicit scope binding, Opt_Out, ambiguous header block and missing provenance.
- The exact A001 Answer Core `Build Answer Context` code was executed on 17 accepted synthetic inputs (14 accepted customer fixtures + product-only, service-only and product+service B002 smoke fixtures). All 334/334 assertions passed, including identity/locale, customer profile/facts/preferences/history, opt-out, recent turns, budget and catalog-domain selection. Context sizes: B002 product 4,455 chars; service 4,493; product+service 5,225; all below the 17,000-char Answer Context limit.
- The exact A001 `Build Response Planning Context` and `Build Response Writer Context` code were executed for 3 B002 German-language scenarios using deterministic synthetic mock outputs in place of LLM agent calls. All 46/46 assertions passed. Product selection retained P-B-001 only; Service selection retained S-B-003 only; multi-domain selection retained both. Product fields in Writer Context: Product_ID, Name, Category, Specification, Description, Source_Ref. Service fields: Service_ID, Name, Category, Description, Duration, Availability, Source_Ref. Price/currency/amount, stock and inventory were absent; explicit unavailable status and 90-minute duration survived.
- This run proves the adapter-to-context and context-to-writer-context contracts/filtering only. The agent outputs were mocked; there was no Groq/LLM invocation, so this is not a test of actual LLM reasoning, German answer quality, six-role execution, Guard output or final response generation.
- A prior integration run 5295 exposed a fixture-envelope assertion bug and a case-sensitive expected label; these were corrected. The final run 5296 is green across all three stages.
- Safety remained strict: no network, credentials, live source access, real customer-row reads, Sheets/CRM/Postgres writes, Qdrant, provider/send calls or LLM calls.
- A001 interactive pilot `SOCV6GS0ZXJKUJTj` remains 27 nodes, draft `c2e6a2af-c0f6-4f98-b77c-634817b46d84`, inactive/unpublished, no B002 nodes. Main `bale_crm 2` remains ID `5JoiNHqrA5YFLnYS`, 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Next bounded step: verify the latest no-future-memory-promise Guard change end-to-end when Groq TPD permits, then run real (not mocked) B002 German-language Answer Core smoke tests with the same six roles. Do not attach real Customer_State/CRM_Final rows, add persistence, connect live B002 Sheets, activate, publish or send.

---

## B002 CATALOG SMOKE → ANSWER CORE CONTEXT — FINAL SYNTHETIC PASS — 2026-11-20

- Latest standalone CRM Customer Context test workflow: `TEMP - CRM Customer Context Adapter Contract Test (Synthetic / No I-O)`, ID `t96SgIGIbTQutYC1`, draft `227d4b58-e42b-4a50-ab09-40dba4f5db05`, 3 nodes, inactive/unpublished (`active=false`, `activeVersionId=null`), no credentials on any node.
- Latest execution: `5290` (`success`). Adapter stage: 18 fixtures / 523 assertions / 523 PASS / 0 FAIL. Four rejected/blocked fixtures correctly produced no downstream context; 14 accepted/accepted-with-warning fixtures were projected.
- Answer Core projection stage: 16 contexts / 310 assertions / 310 PASS / 0 FAIL. The 16 are the 14 accepted customer-context fixtures plus two explicitly requested B002 catalog smoke contexts.
- B002 product smoke: `B002-PRODUCT-SMOKE-001`, requested domain `product`, business B002, locale `de-DE`; House Blend Coffee maps to canonical Name and Specification (`250g`). Product evidence is present, while price, currency, stock and inventory are omitted.
- B002 service smoke: `B002-SERVICE-SMOKE-001`, requested domain `service`, business B002, locale `de-DE`; Coffee Workshop maps to availability `unavailable` and duration `90 minutes`. Service evidence is present, while price/currency is omitted.
- The exact Code from the A001 pilot's `Build Answer Context` node ran against all 16 synthetic aggregation inputs. It emitted `answer-context/0.1.0` and passed the same `response-context-budget/1.0.0` guard. Serialized contexts range from 3,214 to 4,556 characters.
- Tenant identity is preserved separately from provider user ID: `customer.user_id` remains Platform_User_ID for the existing Answer Core interface, while `customer.context.metadata.identity_scope` carries Business_ID, Customer_ID, Channel, Channel_Account_ID, Platform_User_ID and Identity_Binding_ID together.
- Customer-only fixtures do not trigger product/service retrieval. The two catalog smoke fixtures contain only the domain explicitly requested (product OR service), not both domains.
- Safety for execution 5290: no network, credentials, live source read, real customer row read, Google Sheets/CRM/Postgres write, Qdrant, provider send, or LLM call.
- A001 Answer Core interactive pilot stays 27 nodes at `c2e6a2af-c0f6-4f98-b77c-634817b46d84`, inactive/unpublished and without B002 nodes. Main `bale_crm 2` stays 79 nodes at `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Next gate: after Groq TPD quota is available, run one real model smoke turn for A001/fa-IR and one for B002/de-DE against this approved synthetic context, preserving the six-role Answer Core and Guard. This run does not test the six LLM roles, final future-memory Guard end-to-end, actual B002 source bindings, or any write/send path.

---

## CRM CUSTOMER CONTEXT → ANSWER CORE CONTEXT PROJECTION — FINAL SYNTHETIC PASS — 2026-11-20

- Isolated workflow: TEMP - CRM Customer Context Adapter Contract Test (Synthetic / No I-O), ID `t96SgIGIbTQutYC1`, current draft `666f1e64-6312-4dd2-a3ea-cdfed311ec7c`, 3 nodes, inactive/unpublished; all nodes credential-free.
- Latest execution: `5287` success. Adapter stage: 18 fixtures, 523 assertions, 523 PASS, 0 FAIL. Four rejected/blocked fixtures produce no downstream context; 14 accepted/accepted-with-warning fixtures are projected.
- Integration stage runs the exact Code from the A001 pilot's `Build Answer Context` node after translating the adapter's `Customer_Context` into the established `retrieval-aggregation/1.0.0` input shape. It produced `answer-context/0.1.0` for all 14 accepted fixtures.
- Projection stage: 14 contexts, 266 assertions, 266 PASS, 0 FAIL. Verified business identity/locale, inbound message, customer exists, profile/facts/preferences/current state, purchase/service history, active cases, recent turns, summaries, opt-out, contact preference, metadata, no catalog retrieval from customer context alone, and the exact response-context budget guard.
- A001 contexts remain `fa-IR`; B002 contexts remain `de-DE`. The downstream `customer.user_id` remains Platform_User_ID as required by the existing Answer Core input, while canonical Business_ID, Customer_ID, Channel, Channel_Account_ID, Platform_User_ID and Identity_Binding_ID are grouped under `customer.context.metadata.identity_scope`. This prevents Platform_User_ID from replacing canonical Customer_ID and keeps identity inside the Answer Context's 12-key metadata budget.
- Serialized Answer Context sizes in the latest run: 3,214–4,556 characters; each passed `response-context-budget/1.0.0`.
- The projection has no product/service retrieval requested; Answer Context contains no product/service knowledge merely because customer history references products/services. Product/service evidence remains a separate retrieval path.
- Synthetic-only boundary: embedded workbook fixtures/config; no live Customer_State/CRM_Final reads, no Google Sheets reads/writes, no PostgreSQL/Qdrant, no network, no credentials, no Groq/LLM calls, no provider send, no activation/publication.
- A001 interactive Answer Core pilot remains 27 nodes at `c2e6a2af-c0f6-4f98-b77c-634817b46d84`, inactive/unpublished, with no B002 test nodes. Main `bale_crm 2` remains 79 nodes at `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Next gate: after Groq TPD quota is available, run one fa-IR and one de-DE Answer Core smoke test with the exact synthetic customer contexts and separately bound product/service fixtures; no price claim unless money-unit evidence is verified. The final future-memory Guard still needs a fresh end-to-end LLM run. Do not read real customer rows, enable persistence, or activate the main workflow.

---

## CONFIG-DRIVEN SOURCE MAPPER + FAIL-CLOSED TENANT GATES — 2026-11-20

- The separate B002 harness now uses one reusable mapSourceRecord(row, mapping) function. Its synthetic field_mappings config supplies different source-column names for A001 and B002 but produces the same canonical Product/Service keys. The function rejects missing field mappings; a separate filterByBusinessId rejects a missing Business_ID before filtering.
- The B002 data set includes explicit A001 decoy product/service rows. The mapper returns only B002 catalog entries; A001 and B002 may share Platform_User_ID 777001 but remain separate customer contexts through the full Business_ID + Channel + Channel_Account_ID + Platform_User_ID key.
- Latest test execution 5263 succeeded: 14/14 assertions PASS. This supersedes the earlier 5261 (12/12) and 5262 (13/13) test runs. Added checks cover config-driven mapping across different source headers, missing mapping rejection, missing Business_ID rejection, and mixed-tenant source filtering. Existing checks cover unknown/false status distinctions, 24h lead-time vs duration, money-unit fail-closed behavior, completed/refunded/pending events, last-five complete turns and omission of unverified price/stock/currency from model projection.
- Current isolated test workflow: TEMP - B002 Genericity Contract Test (Synthetic / No I-O), ID t96SgIGIbTQutYC1, draft 08f54c12-6602-4a3e-9dca-5aa033fa6f79, 2 nodes, inactive/unpublished, no credentials. It was created in personal project null? (No folder; personal project Eren work.) No live source connection.
- Current A001 Answer Core pilot: ID SOCV6GS0ZXJKUJTj, draft c2e6a2af-c0f6-4f98-b77c-634817b46d84, 27 nodes, inactive/unpublished, no B002 test nodes. Main bale_crm 2: ID 5JoiNHqrA5YFLnYS, 79 nodes, version 29891f5a-6702-43e5-a485-e6567da7a465, inactive/unpublished, untouched.
- This is a proof-of-pattern with embedded synthetic mappings, not a live Config Engine/field_mappings lookup, Source Binding grant, Resource Resolver, B002 Sheets connection or proof that all 18 Adapter Fixture Pack cases have passed. No live customer reads, network, credentials, Sheets/CRM/Postgres writes, Qdrant, provider/send or LLM calls.

---

## B002 ISOLATED ADAPTER CONTRACT TEST — 2026-11-20

- The A001 Answer Core interactive pilot was restored to its original 27-node graph after the temporary in-graph B002 branch was removed. Current draft c2e6a2af-c0f6-4f98-b77c-634817b46d84, workflow SOCV6GS0ZXJKUJTj, active=false, activeVersionId=null. No B002 nodes or extra Manual Trigger remain in the Answer Core pilot.
- A separate, isolated manual/code-only workflow was created: TEMP - B002 Genericity Contract Test (Synthetic / No I-O), ID t96SgIGIbTQutYC1, draft dde5b720-bf07-414b-bc6d-627c3eaa052e, 2 nodes, inactive/unpublished. It was created in the personal project Eren work; no folder assigned. Neither node has credentials.
- Execution 5261 succeeded. All 12 of 12 deterministic assertions passed. The harness embeds only selected synthetic fixture fields; it does not connect to Google Sheets or any live business/customer source.
- Assertions passed: B002 cafe/de-DE/Berlin/webchat context; canonical Product_Name/Variant_or_Spec mapping; tenant source filtering with explicit A001 decoy product and service rows; unknown stock remains unknown; service unknown differs from unavailable; 45-minute coffee tasting duration; 24-hour cake pre-order is lead time, not service duration; EUR price remains blocked without verified Money Unit evidence; same provider user ID 777001 maps to separate A001/B002 customers by full composite identity; completed/refunded/pending purchases remain distinct; last five complete exchanges are selected and incomplete turn 007 is excluded; model-facing projections omit unverified price, stock and currency.
- Test result reports 4 B002 products, 4 B002 services, 2 identity bindings, 3 purchase events, 7 conversation turns. The source workbook contains 18 adapter fixture definitions, but this harness covers a focused subset only; it does not claim all 18 fixtures were run.
- Explicit test safety output: network=false, credentials=false, live_source_read=false, customer_rows_read=false, Sheets/CRM/Postgres writes=false, Qdrant=false, provider_send=false, llm_calls=false.
- Main bale_crm 2 remains untouched: ID 5JoiNHqrA5YFLnYS, 79 nodes, version 29891f5a-6702-43e5-a485-e6567da7a465, inactive/unpublished.
- Next bounded work: build a reusable config-driven field-mapping function from the approved logical contract without creating source permissions; add focused tests for all mapping edge cases in FX-001..FX-018; when Groq TPD is available, perform two German-language B002 Answer Core smoke tests (product listing and service availability) using the same six roles, still without price display. Keep both new test and A001 pilot inactive; do not enable customer rows or writes.

---

## CUSTOMER-STATE DURABILITY + PRIOR-ITEM RESOLUTION + MEMORY-PROMISE GUARD — 2026-11-20

- Live isolated pilot: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`, workflow ID `SOCV6GS0ZXJKUJTj`, draft `9265bd32-6dc1-491d-aed9-637f0aa455e5`, 27 nodes, updated `2026-11-20T14:36:25.822Z`, `active:false`, `activeVersionId:null`. No activation/publication. Current form synthetic scenarios: `مشتری جدید (ساختگی)`; `مشتری بازگشتی با خودروی شناخته‌شده (ساختگی)`; `مشتری دارای شکایت باز (ساختگی)`; `اصلاح خودروی قبلی از ۲۰۶ به ۲۰۷ (ساختگی)`; `مشتری بازگشتی با خرید قبلی روغن 10W40 (ساختگی)`; `مشتری بازگشتی با خرید قبلی خارج از فهرست فعلی (ساختگی)`.
- Main `bale_crm 2` remains ID `5JoiNHqrA5YFLnYS`, 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Customer State Delta extractor is now `customer-state-delta-proposal/0.1.3`. It only emits candidate proposals; there is still no persistence node, no customer-row read, and no successful customer-state persistence receipt.
- Durable preference rules: one-off product browsing/requested grade cannot be converted into a lasting `preferences.*` value; explicit long-term positive preferences may become candidates; explicit long-term negative preferences (for example, avoid 5W30) may also become candidates when the user clearly asks that the constraint be retained for future conversations. A temporary preference or mere mention remains suppressed.
- Buying-intent rules: a clear, non-negated purchase/booking intention creates a `buying_signals[]` candidate only; negated purchase intent is suppressed. This does not indicate that a purchase, order, payment, booking, or service was completed.
- Memory-only preference input is separated from catalog lookup: an explicit request to remember a preference no longer triggers unsolicited Product retrieval unless the same message also asks to list, compare, recommend, or otherwise inspect products.
- Previous-item references are resolved only against a synthetic/verified prior purchase record and its Product_ID. If no prior purchase is in context, the Guard asks for the name/brand rather than listing all catalog products; if the recorded Product_ID does not exist in the current Product source, the Guard returns unable_to_verify and asks for a source-matchable description.
- Verified runs:
  - 5239 and 5252: explicit new 5W30 request overrides synthetic prior 10W40 filter; Products 1001 and 1006 returned, previous purchase not imposed as a filter.
  - 5241 and 5250: “same as previous” with synthetic prior purchase Product 1004 returns only Product 1004; no repeated customer question.
  - 5243: one-off 5W30 request did not update the stored 10W40 preference; candidate suppressed/no_change.
  - 5244: explicit durable positive preference became a candidate; at that point catalog was also searched. This was later refined by the memory-only parser rule.
  - 5247: explicit, non-negated “قصد خرید دارم” generated a candidate-only `buying_signals[]` entry even though the LLM omitted it; no order/purchase completion was claimed.
  - 5248: “قصد خرید ندارم” generated no buying-intent candidate; answer complete, Guard passed, no_change.
  - 5251: “same previous oil” with known vehicle but no purchase history returned a clarification asking for name/brand; no broad catalog list, Guard passed.
  - 5253: memory-only positive preference request caused no Product/Service domain retrieval; durable preference candidate_ready; answer explicitly limited it to the current conversation; no save/send.
  - 5255: explicit negative durable preference produced candidate `preferences.oil_preference=avoid_5W30`; this run exposed a future-memory promise in the answer despite no write.
  - 5258: synthetic prior Product_ID 9999 absent from current catalog produced unable_to_verify with a request for name/brand; Guard review_required; no false match.
- No-save honesty guard was broadened after 5255 to detect future-memory claims, including wording like `در مکالمات بعدی ... در نظر گرفته خواهد شد`. Current live check: all 9 Code-node scripts compile. The exact persistence-guard code block was executed in an isolated unit harness with a synthetic CRM proposal: a future-memory promise was rewritten to disclose that customer changes are not saved, `answer_status` became `partial`, `customer_state_update` was added to unresolved requests, and Guard became `review_required`; a current-conversation-only statement remained unchanged with Guard passed. This is unit-level verification, NOT an end-to-end run. End-to-end verification is still pending: 5257 was an intermediate-draft syntax failure, and 5259 stopped at Response Strategy because Groq returned a daily TPD rate-limit error before Response Guard ran. Do not call the final guard fully tested until a fresh successful end-to-end execution verifies it.
- 5256/5257 were intermediate-draft errors, not current syntax status. Fresh live syntax check after those changes found all 9 Code nodes parse successfully. 5242 (and earlier 5235/5236) were transient Google Sheets DNS errors; a later retry succeeded.
- Every verified Form projection still reports `crm_state_saved:false` and `message_sent:false`. The pilot only reads the fixed A001 Product (20 rows) and Service (50 rows) tabs, excludes Product Price/Inventory and Service Availability from model context, and uses synthetic customer context only. No Customer_State/CRM_Final rows, Sheets/CRM writes, DDL, Qdrant, external send, Provider/Bale call, activation or deployment occurred.
- Next actions: (1) after Groq model quota is available, rerun the exact 5255 negative-preference input on the latest version and verify the final Guard removes future-memory promises and changes status appropriately; (2) test a neutral positive preference on the same version; (3) continue no-history / history-not-in-current-catalog / explicit-override regressions; (4) inspect the optional brand-question behavior on listing requests before deciding whether to tighten CRM question policy. Keep the workflow inactive and do not cross the C1/real-customer/persistence boundary.

---

## STALE PRIOR-PURCHASE SOURCE MATCH GUARD — 2026-11-20

- Latest interactive pilot draft: `9265bd32-6dc1-491d-aed9-637f0aa455e5`, 27 nodes, inactive/unpublished/no active version. Main `bale_crm 2` remains 79 nodes at `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.
- Added synthetic form scenario `مشتری بازگشتی با خرید قبلی خارج از فهرست فعلی (ساختگی)`: prior Product_ID `9999` exists only in synthetic customer history and is deliberately absent from the current Product tab.
- Execution 5256 exposed a syntax error in the new fixture branch (missing assignment terminator) before Guard; this was fixed.
- Execution 5258 — after the syntax fix: Product/Service source tabs read; exact previous Product_ID 9999 returned no current catalog record; final Guard answered `unable_to_verify`, `review_required`, unresolved `previous_oil_reference`, no replacement product suggested; persistence=false and message_sent=false.
- This completes the synthetic reference coverage: no prior purchase → clarification (5249); exact prior purchase in current catalog → one exact product (5250); explicit new grade overrides old purchase → new requested products (5252); stale prior purchase ID missing from current catalog → unable_to_verify (5258).
- Transaction adapter design is documented in `PHASE1_ANSWER_CORE_CUSTOMER_STATE_COMMIT_ADAPTER_DESIGN_2026-11-20_FA.md` (design only, no DDL/writes). Canonical identity, isolated write permission, least-privilege role and transactional release gates remain unresolved.
- No Sheets/CRM/PostgreSQL writes, real customer reads, DDL/roles/grants, Qdrant, Provider/Bale calls, activation, publication or deployment occurred.

---

## CUSTOMER STATE COMMIT ADAPTER DESIGN PREPARED — 2026-11-20

- Design-only artifact: `PHASE1_ANSWER_CORE_CUSTOMER_STATE_COMMIT_ADAPTER_DESIGN_2026-11-20_FA.md`. It maps the existing Candidate contract to the proposed atomic PostgreSQL `commit_customer_state_delta` boundary: trusted identity/event binding, payload-hash replay, state_version CAS, append-only delta journal, conflict/replay outcomes and commit receipt.
- This is not DDL or write authorization. No SQL/schema/table/function/role/grant/Postgres node write was created or executed. No real Customer_State/CRM_Final read, Sheets write, Qdrant, provider or message send occurred.
- Candidate remains `persisted=false`; trusted Business/Channel/Account/Customer identity, provider event idempotency, canonical Customer_ID, least-privilege runtime role and isolated write authorization remain gates. Conversation `row_version`/lease generation are not customer `state_version`.
- Latest readback of interactive pilot `SOCV6GS0ZXJKUJTj`: 27 nodes, draft `9265bd32-6dc1-491d-aed9-637f0aa455e5`, inactive/unpublished/no active version. Main `bale_crm 2` remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished/untouched.
- Next: use the new design artifact for technical review and continue only synthetic/read-only regression; do not implement DDL or persistence until the documented gates are met.

---

## SAME-ITEM REFERENCE CLARIFICATION GUARD — 2026-11-20

- Current pilot: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`, ID `SOCV6GS0ZXJKUJTj`, 27 nodes, current draft `9265bd32-6dc1-491d-aed9-637f0aa455e5`, inactive/unpublished. Main `bale_crm 2` unchanged: 79 nodes, `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.
- Red regression execution 5246: returning synthetic customer had a known Peugeot 206 but no prior oil purchase. Message “show me the same previous oil” was incorrectly interpreted as a request to list all oils. Root cause: CRM/Strategy treated a referential request as a broad catalog query despite absent purchase history.
- Deterministic fix: for a prior-item reference with no verified prior Product_ID and no explicit new grade/replacement, the fixture suppresses broad Product intent and the final Guard returns one clarification question. A recorded ID must resolve to a current Product source row; otherwise Guard returns unable_to_verify instead of suggesting the full catalog.
- Execution 5249 — no prior purchase: product records were not passed to the model; CRM asked which previous oil; final answer asked for the name/brand, status `clarification_required`, Guard passed, unresolved `previous_oil_reference`; no unsupported catalog list.
- Execution 5250 — verified prior purchase: only Product 1004 was returned; CRM recognized history and `ask_now=null`; answer complete, Guard passed; no persistence. A potential repeat-purchase signal was suppressed because the message requested a recommendation, not an explicit purchase/booking transaction.
- Execution 5252 — explicit new choice with old 10W40 purchase history: Product IDs 1001/1006 returned for 5W30; previous Product_ID filter disabled. The CRM asked only whether a specific 5W30 brand was preferred. The one-time requested grade was not saved as a permanent preference; Delta no_change.
- Earlier Stage 3 controls still stand: 5231/5241 same-item reference → Product 1004; 5239 explicit 5W30 → Product IDs 1001/1006; 5235/5236 were transient `EAI_AGAIN sheets.googleapis.com` transport failures, superseded by successful 5239.
- Across the form tests, `crm_state_saved=false` and `message_sent=false` remain explicit. No Sheet/CRM/PostgreSQL writes, DDL, Qdrant, Provider/Bale calls, activation, publication or deployment occurred.
- PostgreSQL state persistence remains design-only and blocked on trusted identity/canonical Customer_ID, approved isolated write authorization and least-privilege runtime role. Preserve separate `conversation_state.row_version`, `lease_generation`, and `customer_state.state_version`.
- Next safe work: continue bounded synthetic multi-turn regression coverage and prepare the transaction/persistence design review only; no customer-row reads or writes from this pilot.

---

## MULTI-TURN PRIOR PURCHASE + EXPLICIT OVERRIDE REGRESSION — 2026-11-20

- Current interactive pilot: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`, ID `SOCV6GS0ZXJKUJTj`, 27 nodes, current draft `9265bd32-6dc1-491d-aed9-637f0aa455e5`, inactive/unpublished. Main `bale_crm 2` remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished/untouched.
- New selectable synthetic customer scenario: `مشتری بازگشتی با خرید قبلی روغن 10W40 (ساختگی)`. It seeds two prior turns plus a synthetic purchase history for Product 1004 (Castrol, 10W40, Peugeot 206). No real Customer_State/CRM_Final rows are read.
- Vehicle alias matcher normalizes `Peugeot 206` and `پژو 206`, so the synthetic history resolves against the actual fixed Product source label.
- Execution 5231 — same-as-before request after the prior-purchase context was seeded: only Product 1004 returned; CRM identified vehicle/grade/brand/last purchase as already known; `ask_now=null`; answer complete; Guard passed; CRM delta only a candidate (`buying_signals[]` repeat_purchase_1004); persistence=false.
- Execution 5232 was a red regression before the explicit-override fix: an explicit request for 5W30 was incorrectly intersected with previous Product 1004 (10W40) and returned empty. The rule was changed so a prior-product ID is applied only when the user refers to the previous item and has not supplied a new explicit viscosity.
- Executions 5235 and 5236 hit a transient DNS error `EAI_AGAIN sheets.googleapis.com` in the Product read node; these are source-transport failures and do not count as logic regressions.
- Execution 5239 — after the fix and successful Sheet read: explicit new 5W30 request with 10W40 prior history returned Product IDs 1001 and 1006; `previous_product_reference_used=false`; the old preference remained available as prior context but was not imposed as a filter; answer complete, Guard passed, CRM delta no_change, persistence=false.
- Execution 5241 — repeated same-as-before request after the final code change: only Product 1004 returned; no repeated question (`ask_now=null`); answer complete; Guard passed; CRM delta no_change; persistence=false.
- In all runs the Form response explicitly reports `crm_state_saved=false` and `message_sent=false`. No Sheet/CRM/database writes, Qdrant operations, provider calls, deployment, activation or publication occurred.
- Customer-state transaction remains design-only: canonical Customer_ID and trusted inbound identity still unresolved; a dedicated state projection + append-only event/delta journal, state_version CAS, idempotency/payload-hash replay and commit receipt are required. Do not confuse coordinator row_version/lease_generation with customer state_version. No database schema/table/function or synthetic persistence write is authorized by this pilot.
- Latest post-test n8n readback at 2026-11-20 14:20:54 confirms pilot draft `da04138f-ef63-45e0-ae79-67a0c40acd48`, 27 nodes, inactive, no active version; main `bale_crm 2` remains 79 nodes at `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.
- Next: continue synthetic multi-turn regression coverage (clarification when prior item is absent; same item; explicit change; conflict/correction; complaint suppression), then refine the transaction design using the existing PostgreSQL boundary docs without applying DDL or performing writes.

---

## INTERACTIVE ANSWER CORE PILOT — FORM INPUT + SYNTHETIC CRM CONTEXT — 2026-11-20

- Owner architecture: each Business uses its own Google account/data space; onboarding staff choose exact workbook/tabs; bind a fixed credential to that Business workflow; keep immutable Business_ID. No fuzzy runtime source discovery or arbitrary dynamic credential selection.
- Current isolated pilot: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`, workflow ID `SOCV6GS0ZXJKUJTj`, 27 nodes, current draft `11405eea-ec61-4bba-95d4-a5a9e13325d2`, inactive and unpublished. It has a Manual Trigger for synthetic regression and a Form Trigger `Pilot Message Form` with a required customer-message textarea and a synthetic customer-scenario dropdown.
- The Form path reads only the fixed A001 Product (20 rows) and Services (50 rows) tabs, through the already-connected static Google Sheets credential. It projects allowlisted non-price fields before model analysis. Product Price/Inventory and Service Availability are excluded. It reads no real Customer_State/CRM_Final rows.
- Synthetic customer scenarios: new customer; returning customer with known Peugeot 206; open synthetic complaint; correction conflict from stored Peugeot 206 to proposed Peugeot 207. Customer profiles/case examples are explicitly synthetic and never treated as real order/customer records.
- 5216 additionally confirms that a known synthetic vehicle fact (Peugeot 206) is recognized by CRM Question Prioritizer as already known, with `ask_now=null`; the system does not ask the customer to repeat that fact.
- Verified form runs: 5218 complaint safe refusal (no false follow-up claim; unable_to_verify); 5220 service-only lookup (service domain only; engine oil service rows 2001/2002; 30-minute answer; Guard PASS); 5221 Product 10W40 (only Product 1004; Guard PASS; clean final form response); 5222 missing price/inventory (partial, both unresolved; no fabricated values); 5224 conflicting vehicle correction (candidate review_required, no persistence); 5226 combined Product+Service (Products 1001/1006 + Service 2001; complete, Guard PASS); 5227 explicit vehicle fact extraction (candidate_ready, Persian digit quote validated, no persistence).
- Main positive combined answer: two registered Peugeot 206 5W30 options and 30-minute engine-oil service. Dynamic form input is used; the previous fixed question is no longer used in the connected path.
- CRM delta is candidate-only. The tested form output explicitly reports `crm_state_saved=false` and `message_sent=false`. No sheet writes, real customer-row reads, database/DDL/permission changes, Qdrant operations, Provider/Bale calls, live send/receive or deployment occurred.
- C1 boundary remains: this is only the owner-directed, exact-tab, fixed-credential, read-only A001 catalog pilot. It does not change Crosswalk flags or authorize C1 registry DDL/real rows, a general Source Reader/Scheduler, real Customer_State reads, or CRM persistence.
- Main `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished/untouched.
- Report: `PHASE1_CONNECTED_ANSWER_CORE_SHEETS_PILOT_REPORT_2026-11-20_FA.md`.
- Next safe work: improve the form's reusable regression coverage and simulated multi-turn customer-state handling; keep actual customer-row access and transactional persistence outside this pilot until their explicit source/transaction boundaries are ready.

---

## CONNECTED ANSWER CORE SHEETS PILOT — OWNER MODEL RECORDED / READ-ONLY PASS — 2026-11-20

- Owner architecture decision: each Business has a separate Google account and data space; exact workbook/tabs are selected by our team at initial onboarding; use fixed static credential and business-specific workflow; generate display names from company metadata if helpful, but keep immutable Business_ID as internal identity. Do not add runtime fuzzy resource discovery or arbitrary dynamic Credential selection.
- Isolated pilot `TEMP - Answer Core Pilot (Read-only Sheets / No Send)` (ID `SOCV6GS0ZXJKUJTj`) is 25 nodes, one Manual Trigger, inactive/unpublished. Current draft: `bf72b82a-c332-4413-adbd-47fa8f32d62b`.
- Successful connected baseline execution 5214: read-only Product=20 rows and Services=50 rows; exact match=2 products (1001,1006) + 1 service (2001); Response Strategy/Writer complete; Guard=passed; no unresolved requests. Price, Inventory and Availability were excluded from model context; Customer_State/CRM rows were not read.
- Negative missing-attribute execution 5210: price, stock and service availability returned `unable_to_verify`, Guard `review_required`, no unsupported claims.
- Report: PHASE1_CONNECTED_ANSWER_CORE_SHEETS_PILOT_REPORT_2026-11-20_FA.md.
- Scope of the live-source exception: this is only the owner-directed, exact-tab, fixed-credential, read-only A001 pilot. It does NOT change Crosswalk Read/Write flags or authorize C1 registry DDL/rows, normal Source Reader/Scheduler, customer/price/inventory reads, Qdrant, or main workflow activation. No Sheet write, DB write, Qdrant operation, Provider/Bale call, send/receive or deployment occurred.
- Main `bale_crm 2` (5JoiNHqrA5YFLnYS) remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished/unchanged.
- Next safe step: replace the hard-coded pilot message with a user-editable test input; continue with synthetic customer context and bounded read-only integration before considering any customer-row read or persistence.

---

## CURRENT SAFE WORK — PACKAGE D SLICE PREPARED; C1 SOURCE GATE STILL OPEN — 2026-11-20

C1 preflight report: PHASE1_PACKAGE_C1_SOURCE_BINDING_PREFLIGHT_GATE_AUDIT_2026-11-20_FA.md. D implementation slice: PHASE1_PACKAGE_D_MONEY_UNIT_EVIDENCE_GUARD_IMPLEMENTATION_SLICE_V1_2026-11-20_FA.md.

The reviewed source permissions are all false and there is no approved exact source-owner manifest/read-only authorization. Do not create C1 registry DDL/real rows, perform source reads, provision/use credentials, enable Source Reader/Scheduler, change Crosswalk flags or write Qdrant. C1's exact external source gate cannot be filled by engineering inference.

Reuse the 48/48 accepted synthetic MU/CG/CE reference decisions. Before real price use, a post-C1 additive D migration must add a same-Business FK from Evidence to Source_Binding, match the profile unit_definition_id exactly, bind exact source schema/field, and verify effective/freshness scope. Current M007 Evidence hash binding alone does not prove a real source.

Next physical implementation requires the approved source manifest and explicit read-only permission. Continue only with static/synthetic work until then. Mandatory response protocol remains in CHAT_RESPONSE_STATUS_PROTOCOL.md.

---


---

## CURRENT C1 GATE — DO NOT CROSS SOURCE READ AUTHORIZATION — 2026-11-20

Package B is complete (PR #6 merge b3f09a09f09388f178a3188ce7a59f9afb3a7c54; CI run 44734364718 all three jobs PASS). Package C1 preflight report is PHASE1_PACKAGE_C1_SOURCE_BINDING_PREFLIGHT_GATE_AUDIT_2026-11-20_FA.md.

**C1 is now a source-evidence/owner gate, not an engineering-default question.** The Business_Config_Master Crosswalk review (2026-11-17) still marks all 20 mappings Read_Allowed=FALSE and Write_Allowed=FALSE. The earlier 148-row audit also marks all flags false. Product/Service schema audits are old, no Business_ID was present in those tabs, and Config data_sources is only logical aliases. Do not infer Source Owner, resource IDs, tab IDs, credentials or read permission.

Do not author/apply C1 physical registry DDL, create real Source Connection/Binding rows, enable a Source Reader/Scheduler, run Google Sheets/source I/O or write Qdrant until an exact source-owner manifest and explicit read-only permission exist. Synthetic design/tests and Package D static work may continue. Preserve disabled/PENDING_VERIFICATION first-state rule.

Package D's 48/48 synthetic MU/CG/CE reference decisions are already accepted and should be reused. D must later bind its evidence to the exact C1 Source_Binding_ID with tenant scope and effective-period controls; current Package B evidence only verifies the Money Unit profile hash inside the immutable Config snapshot.

**Mandatory protocol:** read CHAT_RESPONSE_STATUS_PROTOCOL.md first in every new chat. All responses end with exactly one prescribed status tag.

---


---

## PACKAGE B COMPLETE — NEXT: PACKAGE C1 — 2026-11-20

PR #6 is merged: \`b3f09a09f09388f178a3188ce7a59f9afb3a7c54\`. Final GitHub Actions run [44734364718](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44734364718) passed all three jobs:

- PostgreSQL 17.11 sandbox: 001–008 apply, all rollback-only fixtures including Config lifecycle/evidence/pinning and 21-class Retention matrix, reverse rollback 008→001, clean schema.
- PostgreSQL concurrency: existing suites, M005 registration/lifecycle, Config idempotency (one Revision/one audit event) and activation CAS (one winner + one version_conflict).
- Windows PowerShell 5.1 parse/checksum and PowerShell 7 checksum.

Persian evidence report: \`PHASE1_PACKAGE_B_CONFIG_ENGINE_POSTGRESQL_CI_VALIDATION_REPORT_2026-11-20_FA.md\`.

**Continue with Package C1**: additive Source Connection/Binding schema and exact APIs, initially disabled/PENDING_VERIFICATION, synthetic data only. Do not read live Sheet/customer/price/source data, create real credentials or enable source readers until the exact source owner/principal/resource/field/metadata evidence gates are satisfied. Package D Money Unit/Profile/Evidence/Guard follows; real Config activation is still gated. C2/Resolver/Qdrant and Answer Core integration remain later.

No local Docker rehearsal or live \`crm_state\` application is claimed. No live source, Sheet, Qdrant, provider, credential, grant, deployment or n8n workflow changed. Phase 4 paused; \`bale_crm 2\` inactive/unpublished/unchanged. Physical Package B Migration 006 is distinct from deferred polling-safe-ack M006.

**Mandatory:** read \`CHAT_RESPONSE_STATUS_PROTOCOL.md\` first and end every response with exactly one prescribed status tag.

---



---

## M005 RETENTION CLASS MATRIX — COMPLETE / CI PASS — 2026-11-20

PR #5 merged to main: `e69d0241a16c5939222c4a75aea0688239163da9`. GitHub Actions run [44721655340](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44721655340), run #61, PASS across all jobs:

- PostgreSQL 17.11 sandbox: normalized checksums; apply 001–005; focused lifecycle/hold smoke; full 18-class purge matrix; reverse rollback 005→001; clean-schema verification.
- PostgreSQL 17.11 concurrency: existing identity/ingress/outbox, provider ordering and M005 registration/lifecycle CAS two-session suites all PASS; disposable DB boundary confirmed.
- Windows preflight: PowerShell 5.1 syntax parse and checksums, plus PowerShell 7 checksum, PASS.

The class matrix calls all 17 active Business purge mappings plus Platform governance and checks redaction/preserved metadata. Pending/unresolved/unknown inbound, provider, response, outbound and receipt rows are not eligible for expiry/purge. The new explicit review-required receipt control also remains unredacted.

Current normalized M005 checksum is `606720a46107644d3cb83bed92d8848993452e0a7ecc6c3e826b6b6ccf1e6d0a`. The previous report's `7df523...` checksum is historical for the initial PR #4 revision; PR #5 corrected the current Migration ledger and sandbox allowlist after the already-existing response `[redacted]` marker refinement. Full addendum: `PHASE1_M005_RETENTION_REDACTION_CLASS_MATRIX_CI_REPORT_2026-11-20_FA.md`.

No local Docker rehearsal is claimed. M005 remains unapplied to live `crm_state`; no n8n, Sheet, Qdrant, provider, credential, live role/grant, or deployment changes occurred. Phase 4 remains paused; `bale_crm 2` remains inactive/unpublished/unchanged. M006 remains deferred for polling only; webhook durability uses commit-before-ack.

**Next technical action:** inspect the current Package B Config Engine contract/dependencies and identify the smallest additive, rollbackable V1 implementation slice before starting code changes.

---

## M005 IMPLEMENTATION SLICE SELECTED — 2026-11-20

Use `PHASE1_M005_V1_RETENTION_LIFECYCLE_IMPLEMENTATION_SLICE_V1_2026-11-20_FA.md` as the focused authoring contract for M005. It selects the minimum active V1 class set, 90/30/365 retention tiers, automatic DB-owned policy assignment, Business/Platform policy separation, lifecycle/bootstrap, manual holds and bounded redaction. Optional intake, Config, source/Qdrant and poll classes remain disabled until their consumers exist.

Next: author M005 SQL + rollback + finite fixtures on an isolated branch and validate through GitHub-hosted PostgreSQL 17.11 CI. Keep M001–M004/004a frozen. M006 remains future-only for polling; webhook durability is commit-before-ack through the inbound PostgreSQL API.

---
## 004a VERIFIED / M005 NEXT — 2026-11-20

PR #3 added exact-text Business_ID assertions to the existing 004a rollback-only fixture and was merged (`677ed63ac0e89babf4f403db2a6923a092f92142`). GitHub Actions run `44708193528` completed SUCCESS across all three jobs. It applied migration chain 001–004a in disposable PostgreSQL 17.11, ran all smoke fixtures, rolled back and verified clean schema; two concurrency harnesses and Windows PowerShell 5.1/7 preflight passed. The exact A001/case/numeric-text/whitespace/duplicate semantics are now tested. Report: `PHASE1_004A_BUSINESS_REGISTRY_POSTGRESQL_CI_VALIDATION_REPORT_2026-11-20_FA.md`.

Next: build M005 retention/lifecycle foundation and its finite CI tests. M006 is deferred from initial webhook V1 and is conditional on later polling introduction. Local Remote Desktop is not connected; GitHub-hosted ephemeral CI is the current SQL verification path. No live DB or workflow change occurred.

---
## M006 SCOPE SIMPLIFICATION — 2026-11-20

M006 is conditional on introducing a provider polling receive adapter or cutover. Current initial receive architecture remains webhook-based, so the critical path is 004a → M005 → B → C1 → D → B activation → C2 → separate durable webhook Answer Core integration. Preserve the M006 safe-ack design but do not implement it now. The existing webhook early-ack flaw must be addressed through commit-before-ack using the durable inbound API, not by switching to polling.

Next execution: verify existing 004a in disposable PostgreSQL 17.11 and proceed with M005. Legacy 005 poll prototype remains excluded/unchanged.

---
## LATEST ARCHITECTURE DEFAULTS / CONTINUATION — 2026-11-20

Read `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md` before continuing Package A. Owner clarification: do not return routine technical parameters to the owner; choose the simplest structurally compatible V1 while preserving safety/capabilities.

A1–A6 are selected as engineering defaults. `004a_business_registry` is already physically represented in repo SQL, checksum and explicit sandbox Apply/Rollback lists. Legacy 005 poll prototype remains excluded. Retention uses bounded 90-day content / 30-day resolved diagnostics / 365-day audit tiers, disables durable intake answer/audit storage and preserves explicit customer erasure/hold behavior.

Package A baseline and physical plan wording is now reconciled. Next: verify the existing 004a SQL/checksum/rollback in a fresh disposable PostgreSQL 17.11 sandbox, then implement M005/M006 additively, run finite acceptance tests and explicit rollback/CI rehearsal. Use synthetic IDs until the legacy Business_ID import manifest is proven; this is evidence-gated, not owner-preference-gated. Then continue B → C1 → D → B activation → C2 → separate Answer Core integration.

Main `bale_crm 2` remains inactive/unpublished/unchanged; Phase 4 remains paused. No live database/source/Sheet/Qdrant/provider/credential/deployment or workflow changes are implied by this documentation checkpoint.

---
## LATEST CRM DELTA VALIDATOR REGRESSION — 2026-11-20

The isolated Answer Core pilot now includes fixture-only tests for prohibited customer-state paths, invalid quote provenance, and duplicate candidate proposals. Executions 5173 and 5174 rejected the invalid path/quote; 5175 retained one of two identical proposals and recorded the other as a duplicate no-op; 5176 restored and passed the baseline Product + Service fixture. Full details: `PHASE1_ANSWER_CORE_SYNTHETIC_CRM_DELTA_PILOT_REPORT_2026-11-20_FA.md`.

Final pilot draft: `60dc2283-3060-4215-bad3-f8fa330b52da`, 20 nodes / 5 groups, manual-only, inactive/unpublished, baseline fixture restored. Main `bale_crm 2` remains 79 nodes/version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished/unchanged. No persistence or live source/CRM/channel integration exists. Next step is gated by owner approval and the transactional Customer State API; do not treat the synthetic candidate contract as approved.

---

## MANDATORY CROSS-CHAT RESPONSE RULE — owner instruction, 2026-11-20

**Read first:** [CHAT_RESPONSE_STATUS_PROTOCOL.md](CHAT_RESPONSE_STATUS_PROTOCOL.md). This is compulsory for every new project chat, continuation, and agent handoff. Each assistant response must end with exactly one final-line tag: `[STATUS: CONTINUE]`, `[STATUS: USER_DECISION]`, or `[STATUS: GEMINI_TASK]`. Use the protocol's exact definitions; do not omit the tag even in short acknowledgements. After reading it, re-read this file, `NEXT_ACTION.md`, and `CURRENT_STATE.md`.

---

## FINAL HANDOFF STATE — CRM Delta pilot — 2026-11-20

Current isolated pilot is `SOCV6GS0ZXJKUJTj`, latest version `5dc9e8fd-79af-49d8-8f3d-c6377fc12455`, 20 nodes / 5 groups, Manual-only, inactive/unpublished, synthetic Product + Service fixture restored. Execution 5171 verifies same-value no-op; Execution 5172 is the final successful baseline after adding inbound idempotency correlation. Execution 5170 is not counted because the scenario selector remained on baseline. All tests and the opt-out failure/fix are detailed in `PHASE1_ANSWER_CORE_SYNTHETIC_CRM_DELTA_PILOT_REPORT_2026-11-20_FA.md`.

Main `bale_crm 2` remains unchanged at 79 nodes/version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished. No persistence, real source, Sheets, DB, Qdrant, Provider/Bale or send/receive integration was done.

---

## LATEST SESSION POINTER — CRM Delta synthetic pilot — 2026-11-20

Read first: `PHASE1_ANSWER_CORE_SYNTHETIC_CRM_DELTA_PILOT_REPORT_2026-11-20_FA.md`, then `PHASE1_ANSWER_CORE_SYNTHETIC_PILOT_REPORT_2026-11-20_FA.md` for the original six-role Answer Core baseline.

The independent n8n pilot `TEMP - Answer Core Pilot (Synthetic / No Send)` (ID `SOCV6GS0ZXJKUJTj`) is now 20 nodes and five canvas groups, current version `ac210e08-175a-4305-a2a7-9bee28187b08`, Manual Trigger only, inactive/unpublished. A post-Guard deterministic `Build CRM State Delta Candidate` emits candidate-only, provenance/quote/path-validated state proposals plus a recent-turn candidate. It does not persist data.

The verified cases are 5162 vehicle/profile preference, 5163 customer-reported complaint, 5164 buying signal, 5165 conflicting prior value routed to review, 5167 opt-out path corrected to unable_to_verify/review_required with no permission candidate, 5168 greeting no-change, and 5169 final baseline success. Execution 5166 was an initial failing opt-out test and is documented as a failure that triggered the fix. See the full report for details.

No actual Customer State, CRM, Sheet, database, Qdrant, Outbox, Provider/Bale or send/receive integration exists in this pilot. The schema remains candidate-only pending owner approval. Only synthetic data was sent to Groq. Main `bale_crm 2` remains unchanged/inactive, and Phase 4 remains paused.

---

## CONTINUATION POINTER — synthetic Answer Core pilot — 2026-11-20

Persian report: `PHASE1_ANSWER_CORE_SYNTHETIC_PILOT_REPORT_2026-11-20_FA.md`.

A distinct n8n manual-only synthetic test workflow exists: `TEMP - Answer Core Pilot (Synthetic / No Send)`, ID `SOCV6GS0ZXJKUJTj`, 19 nodes, four canvas stages, six distinct Groq credential assignments, current version `40ea54f6-33a7-4219-aac9-48ca95c5ef37`, inactive/unpublished. It reuses the six-role Answer Core and deterministic Guard/context builders; manual scenarios were run against fictional data only. Groq model calls were made, but no real business/customer/source data left n8n.

See the report for exact execution IDs and result matrix. Base Product/Service test execution 5158 passed with Guard=passed. Fail-closed cases (missing attributes, no match, incomplete coverage, service Availability gap, conflicting price) intentionally return unable_to_verify/partial + review_required rather than inventing facts.

Do not confuse this test bench with a connected pilot. Main `bale_crm 2` remains 79 nodes, draft `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished/unchanged; Phase 4 stays paused. No Sheet/source/DB/Qdrant/provider/send/receive/permission/credential-secret change occurred. Use `NEXT_ACTION.md` and the consolidated owner decision packet for the next approved physical step; recommendations remain unapproved until recorded.

## FINAL REPORT POINTER — 2026-11-19

Persian completion/handoff report: [PHASE1_PHASE4_COMPLETION_AND_HANDOFF_REPORT_2026-11-19_FA.md](PHASE1_PHASE4_COMPLETION_AND_HANDOFF_REPORT_2026-11-19_FA.md). Use this as the summary of the current design batch and read NEXT_ACTION.md for the gated next step.

## Package D evidence ordering — 2026-11-19

- Avoid circular hash dependency: allocate Config draft Revision_ID; hash Money Unit Profile; create operator evidence bound to Business_ID/Config_Version/Revision_ID/Source_Binding/profile hash; store evidence_ref in the draft; then hash/approve the completed Config snapshot. Any final snapshot hash link in evidence is post-commit audit-only.

# SHARED PHASE 1 / PHASE 4 CHECKPOINT — Package D and cross-package QA — 2026-11-19

The current documentation-only consolidation and static consistency review are complete.

## Canonical contracts and plans

- User-approved shared logical architecture: PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md.
- Integrated roadmap: PHASE1_PHASE4_IMPLEMENTATION_BASELINES_AND_GATED_EXECUTION_ROADMAP_V1_2026-11-19.md.
- Consolidated owner packet: PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md.
- Static consistency review: PHASE1_PHASE4_CROSS_PACKAGE_STATIC_CONSISTENCY_REVIEW_2026-11-19.md.
- Package A: PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md; docs/superpowers/plans/2026-11-19-business-registry-m005-m006-physical-release-plan.md.
- Package B: PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md; docs/superpowers/plans/2026-11-19-business-config-revision-engine-release-plan.md.
- Package C: PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md; docs/superpowers/plans/2026-11-19-resource-binding-resolver-source-sync-release-plan.md.
- Package D: PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md; docs/superpowers/plans/2026-11-19-money-unit-profile-price-evidence-guard-release-plan.md.

## Corrected implementation sequence

1. A Registry root + M005 (Business/Platform policies/bootstrap/lifecycle audit) + M006, all after Task 0 approvals.
2. B Config Engine infrastructure and synthetic CAS/schema tests, no real activation.
3. C1 Source Connection/Binding registration in PENDING_VERIFICATION/disabled state with an approved restricted operator-verifier path.
4. D verified money-unit profile/evidence, decimal-safe adapter and price-aware Guard.
5. B real Config revision activation with required verified Price_Currency_Unit using expected-current CAS.
6. C2 normal Resource Resolver/Source Sync/Qdrant projection after current Config domain and active verified Binding gates.
7. Separate main Answer Core/Gateway/identity/Outbox integration.
8. Separate provider/channel ingress/send release.

## Critical corrections

- Registry prerequisite cannot write normal lifecycle events before M005's lifecycle event ledger and business_lifecycle_audit policy exists.
- A pending Source Binding is not an operational permission. Normal source reader/customer/LLM/Qdrant use waits for Config activation and all exact permission gates.
- Config engine may be built independently, but a real Business revision cannot use a null/placeholder Price_Currency_Unit while the last-known required/non-nullable metadata contract stands.
- Profile/evidence is tied to exact Business_ID + Config revision + Source Binding + source system/field/schema; no currency-only registry.
- Legacy scalar Guard is incompatible with money-unit/v1 JSON. Dedicated price-aware adapter and Guard are required.
- Qdrant tenant filtering/point IDs remain a separate candidate integration; existing untagged collections untouched.

## Evidence / boundaries

- Shared Runtime Conformance Harness OUxUYccgfxxBjqyf: 12/12 synthetic reference fixtures PASS; inactive/unpublished/manual/no-I/O.
- V3 intake references 38/38; money unit MU 28/28 + CG 12/12 + CE 8/8 = 48/48; synthetic only.
- Main bale_crm 2 remains inactive/unpublished/unchanged by this documentation work; Phase 4 remains paused.
- No SQL/DB/Sheet/source/customer/price/Qdrant/provider/workflow/credential/permission/Docker/runtime mutation took place in this pass.
- Last Google Sheets metadata revalidation failed with EAI_AGAIN; all 148 Crosswalk Read/Write flags remain false.
- A fresh live n8n status read timed out in final review; do not infer a changed state from this timeout. Last successful read had the main workflow inactive/unpublished.
- Legacy unmanifested database/migrations/005_phase1_provider_update_poll_state.sql remains excluded and must not be executed/renamed/transplanted.

## Agent rules

- Read these checkpoints and the shared architecture before action.
- Distinguish documentation, synthetic references, disposable DB tests, live source checks and production integration.
- Do not promote a recommendation to an approved owner decision.
- Do not derive identity/resource/permission/status/token values from draft examples or LLM/body/Sheet data.
- Keep tests bounded, synthetic and exact; after tool timeout re-read live state before any mutation.
- No main workflow or Phase 4 workflow change without its explicit physical release gate.

# SHARED PHASE 1 / PHASE 4 IMPLEMENTATION CHECKPOINT — 2026-11-19

The current documentation/architecture consolidation batch is complete. User asked that work proceed without step-by-step owner management and that outstanding problems be reported together at completion.

## Canonical architecture

- PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md — user-approved logical architecture baseline. All agents/phases/business bundles must use this one contract set.
- PHASE1_PHASE4_IMPLEMENTATION_BASELINES_AND_GATED_EXECUTION_ROADMAP_V1_2026-11-19.md — A/B/C package map, dependencies, frozen invariants and release gates.
- PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md — consolidated owner/platform decision list. Do not ask repeated questions in each phase; record decisions once and reuse them.

## Package baselines and plans

- A Business Registry / lifecycle / M005 / M006:
  - PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md
  - docs/superpowers/plans/2026-11-19-business-registry-m005-m006-physical-release-plan.md
- B Business Profile / Behavior Config Revision Engine:
  - PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md
  - docs/superpowers/plans/2026-11-19-business-config-revision-engine-release-plan.md
- C Resource Binding / Resolver / Source Sync / Qdrant:
  - PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md
  - docs/superpowers/plans/2026-11-19-resource-binding-resolver-source-sync-release-plan.md

## Evidence and current state

- Shared Runtime Conformance Harness OUxUYccgfxxBjqyf remains inactive/unpublished/manual-only/no-I/O; 12/12 synthetic reference cases passed. See SHARED_RUNTIME_CONFORMANCE_HARNESS_EXECUTION_REPORT_2026-11-18.md.
- Phase 4 was reviewed but remains paused. V3 intake 38/38 and money-unit references 48/48 are synthetic only.
- Main bale_crm 2 (5JoiNHqrA5YFLnYS) remains inactive/unpublished and unchanged. T-086 and extraction harnesses untouched.
- No live Sheet/DB/source/customer/price/Qdrant/provider reads/writes; no SQL/migration, role/grant, credential, workflow, Docker or runtime changes were performed in this batch.
- Sheets metadata revalidation last failed EAI_AGAIN; all 148 Crosswalk Read/Write flags remain FALSE. A001 Business/source mapping remains a proposal until exact owner/source manifest approval.
- Main Phase 1 static gaps remain unmodified: hard-coded A001 Toman fallback; Gateway trusted Business_ID/source binding not proven; Customer_State User_ID-only lookup; direct sender path vs Outbox.
- Package A physical gates precede Package B/C physical execution. Package B requires M005 Config snapshot/audit retention. Package C requires Business Registry + M005, approved current Config and exact source ownership/credential/Qdrant approval.
- The old unmanifested database/migrations/005_phase1_provider_update_poll_state.sql remains excluded and must not be executed/renamed/transplanted.

## Work rules for every agent

1. Read the current shared architecture, this package map, CURRENT_STATE.md, NEXT_ACTION.md and relevant N8N_TOOL_OUTPUT_EFFICIENCY.md section before action.
2. Distinguish static source/document evidence, synthetic reference tests, disposable database integration and live production integration. Never upgrade one class into another.
3. No live mutation without its exact physical gate, owner authorization and preflight.
4. Do not infer values, statuses, metadata tokens, permissions, resource IDs, credential selectors or migration IDs from draft examples.
5. One fixture/test per bounded run where specified; no unbounded tests; re-read live state after timeouts before mutation.
6. Preserve Phase 4 pause, main workflow inactive/unpublished and all production send/receive locks.

# STAGING IMPORT PRECHECK — POWERSHELL ARRAY FALSE POSITIVE — 2026-11-13

Owner re-ran the guarded staging-import script several days after the initial setup. Current output:
- Staging connection succeeded as `n8n_runtime` to `n8n_migration_test`.
- PostgreSQL returned `PUBLIC_TABLES|0`.
- The script nevertheless threw `Staging target is not empty` and exited before copying the ZIP or calling `n8n import:entities`.

Root cause: PowerShell's `-notmatch` operator on an array returns the non-matching elements, so the first `CONNECTION|...` line caused the `if` to evaluate true even though the second line correctly reported `PUBLIC_TABLES|0`. This is a precheck false positive, not a PostgreSQL failure. The current re-run made no import attempt and no DB mutation. Since an earlier run was attempted days ago but its output was not shared, inspect all non-system schemas/tables read-only before any retry; do not assume the earlier attempt did or did not import.

Fresh live n8n API read on 2026-11-13: `bale_crm 2` remains version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive, no activeVersionId, triggerCount 0.

Next: read-only query `pg_tables` in all non-system schemas and relations for `n8n_migration_test`; then use a scalar numeric count, not array `-notmatch`, for emptiness check. If target is empty, retry only the exact staging import. If any user tables or migration rows exist, stop and inspect; never clear/recreate the staging DB without a fresh backup and deliberate recovery plan. `crm_state` remains out of scope.


# N8N MIGRATION PRE-FLIGHT VALIDATION — 2026-11-11 (archive + binary + importer risks)

- Cold volume archive validation: `tar -tzf` returned 207 entries, including `./config` and `./database.sqlite`; SHA-256 `4BF9D37AAB137225F61E433588BA4103AC0737D331EEE4DCCDEBB738C61BE07B`; 82.62 MB.
- Entity archive validation: `tar -tf entities.zip` returned 75 entries; SHA-256 `80CA4CA529387B65E9FCC6F160E70E08B5E1E08AA88752FF06F89F4F29441CD3`.
- Post-backup status/read-back: n8n `running`; live API confirms `bale_crm 2` remains at version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive/unpublished. No workflow edit/execution.
- Current PostgreSQL inventory: DBs `crm_state`, `postgres`; only custom role `crm_app` and it is superuser. No n8n DB/login role exists. Do not use `crm_app` as n8n runtime credential.
- Binary mode: official docs say unset `N8N_DEFAULT_BINARY_DATA_MODE` means `default` (memory). `N8N_AVAILABLE_BINARY_DATA_MODES=filesystem` is the available-mode list, not selected mode. Cold volume has no `binaryData/` entries and export `binary_data` entity count is 0. Live read-only review of active workflow `aliagha` confirms its enabled path downloads image output as HTTP Request `responseFormat=file` and submits it using multipart/form-data. Do not change this unrelated active workflow. Queue Mode forbids filesystem mode; test `database` binary mode for shared/persistent image handling. It has a documented default max single file size of 512 MiB (configurable up to 1024 MiB).
- Importer risk: n8n officially documents cross-database `export:entities` / `import:entities` for SQLite/Postgres, but it prints an under-development warning. Public reports include migration-name/ID mismatches even at matching n8n versions, and a Data Table dynamic-table restoration issue. This installation export has 36 Data Tables / 797 rows, so the target must be an isolated rehearsal DB and all 36 physical row tables/797 rows must be verified before production cutover.
- Postgres 17.11 is already available in `crm-postgres`; recommended target is a new isolated DB `n8n_migration_test` owned by a new NO-SUPERUSER login (candidate `n8n_runtime`), while leaving `crm_state` untouched. After successful import and validation, the same tested DB can be renamed to `n8n` for production, avoiding a second import.
- No database/role creation, Import, Compose edit, Redis, Worker, or n8n runtime migration has yet occurred.

Next: create only the staging DB/least-privilege login and test `import:entities` using exact image `2.45.7`. Check migration validation output and verify workflow=260, credential=41, executions=1,368, Data Tables=36, Data Table columns=535, dynamic Data Table rows=797. If any mismatch, do not cut over; keep SQLite and archive as source of truth.


# N8N COLD BACKUP — OWNER-RUN RESULT + POST-BACKUP LIVE READ-BACK — 2026-11-11

Owner ran the cold backup script. Terminal output was visually interleaved/mangled, but the decisive results were present:
- Entity archive SHA-256: `80CA4CA529387B65E9FCC6F160E70E08B5E1E08AA88752FF06F89F4F29441CD3`; Windows `tar -tf` listed 75 entries.
- Cold persistent-volume archive: `D:\automation_project\backups\n8n_cold_20261111_091744\n8n_storage.tar.gz`; `tar -tzf` listed 207 entries; size 82.62 MB; SHA-256 `4BF9D37AAB137225F61E433588BA4103AC0737D331EEE4DCCDEBB738C61BE07B`.
- Local backup folder: `D:\automation_project\backups\n8n_cold_20261111_091744`; it also contains copied `docker-compose.yml` and private `.env`.
- Script printed `N8N_STATUS=running` and `BACKUP_STATUS=SUCCESS`. Though the terminal rendering interleaved portions of the finally/restart block, PowerShell returned to the prompt. Do not infer script syntax failure from the display alone.
- Post-backup live n8n API read succeeded: `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, current version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive, activeVersionId null, triggerCount 0. No workflow change occurred.

The export archive and cold volume backup have not been independently restore-tested. They are now two independent local recovery artifacts but are not yet a fully proven restore. No n8n DB migration, PostgreSQL DB/role creation, Redis deployment, Compose edit, worker deployment, Qdrant/CRM mutation or workflow execution occurred.

Next safe action: run a small read-only local verification of both archives and confirm `database.sqlite` and `config` are present in `n8n_storage.tar.gz`; optionally compare source SQLite DB bytes/size against tar metadata without exposing content. Then prepare, but do not yet apply, a complete migration sequence: maintenance window → consistent final export → create separate n8n PostgreSQL database/least-privilege role → empty target schema → import supported entities → validate workflows/credentials/executions/settings → switch DB and Queue Mode with Redis + same versioned Main/Worker + preserved encryption key → start one worker and test → scale. Preserve old SQLite volume for immediate rollback. Keep `crm_state` entirely untouched.


# N8N ENTITY EXPORT — OWNER-RUN RESULT — 2026-11-11

The owner successfully ran n8n 2.45.7 `export:entities` with execution-history data tables enabled. CLI reported **195 tables processed and 10,528 entities exported**, including 36 user Data Tables / 797 Data Table rows, 260 workflows, 41 credentials, 1,368 executions and 1,368 execution_data records, plus history/dependency/settings/system tables. The CLI printed a warning that this feature is under development, then reported task completed successfully.
- Docker copy completed successfully: **405 MB copied**, host folder reports **385.99 MB**.
- Local path: `D:\automation_project\backups\n8n_entities_20261111_090223` (contains `entities.zip`).
- The export and copy were run while n8n was up. The ZIP has **not yet been independently tested** and the backup is **not a substitute for a consistent cold copy of the whole `automation_project_n8n_storage` volume**.
- Export contains sensitive encrypted credentials and account/API material. It remains local; do not upload to GitHub/chat or share it. Its bytes/content/hash are not stored in this repository.
- No database import, Compose edit, Docker service restart, Redis deployment, worker, n8n DB migration, workflow, Qdrant, or CRM mutation occurred.

Next: verify `entities.zip` can be read and record its SHA-256; then make a consistent cold copy of the entire `/home/node/.n8n` mounted volume by briefly stopping only n8n, copying from the stopped container, and always starting n8n again in a finally block. Back up the redacted Compose source and private local `.env` alongside it. Only after that independent rollback point exists should we validate target Postgres and prepare the SQLite→Postgres import rehearsal. Never modify `crm_state`.


# N8N DEPLOYMENT INPUTS — ENV CONTRACT READ-BACK — 2026-11-11

Owner-provided redacted read-only output confirms the only variable name defined in `D:\automation_project\.env` is `CRM_POSTGRES_PASSWORD`; the only `${...}` reference in the Compose text is the same variable. Its value was not read or recorded. n8n does not currently use this .env value for its own DB or Redis settings.

This means new n8n-specific secrets can be introduced separately (for example, a dedicated n8n PostgreSQL role password and a Redis password) without reusing or changing the CRM bootstrap password. Continue to keep `crm_state` untouched.

Next safe step is a read-only CLI entity export from current n8n to a host backup directory, including execution-history data tables if disk capacity permits, plus a separate verified copy/backup of the persistent n8n volume and Compose/.env. Do not start the migration, alter Compose, create DBs/roles, stop/recreate containers, or change execution mode until the exports and rollback point are validated. Exported entity files contain sensitive encrypted credential data; keep them local, private, and out of GitHub/chat.

## 2026-11-11 — n8n SQLite / Queue Mode runtime preflight

Read-only owner-run evidence confirms the live container is `n8n_core`, image `docker.n8n.io/n8nio/n8n:2.45.7`; running Docker containers were `n8n_core`, `crm-postgres` and `qdrant`. Compose declares `crm-postgres` and `n8n`. No Redis service/container or separate worker was present. Main n8n persistent volume is mounted at `/home/node/.n8n`; its `config` file exists with an encryption key stored, and `database.sqlite` exists. Environment variables DB_TYPE, EXECUTIONS_MODE, DB_POSTGRESDB_*, and QUEUE_BULL_REDIS_* were unset. Thus the internal n8n DB defaults to SQLite and current execution mode is not Queue Mode. Do not confuse this with separate application DB `crm_state`.

n8n official docs confirm SQLite is the self-hosted default; Queue Mode requires Redis and shared persistent database, and distributed Queue Mode over SQLite is unsupported. CLI `export:entities` / `import:entities` supports migration between SQLite and an empty PostgreSQL DB. The saved config key must be preserved and shared with workers. Unset `N8N_DEFAULT_BINARY_DATA_MODE` means `default` (in-memory binary); `N8N_AVAILABLE_BINARY_DATA_MODES=filesystem` only lists available modes. Queue Mode cannot use filesystem. Evaluate `database` mode as shared durable storage and test the active image-processing workflow before adopting it; documented per-file default limit is 512 MiB.

Recommended deployment: reuse the existing PostgreSQL server but create a separate logical database and restricted n8n database role; preserve `crm_state`. Add Redis + worker(s) at current n8n image version only after Compose/env inspection, verified backup, entity export/import rehearsal and rollback plan. No Docker, PostgreSQL, n8n, Redis, Qdrant or workflow state was changed.

Next: inspect the current Compose structure with secret lines redacted and env-file names only; prepare an exact staged migration patch. Test register remains 45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN; T-500 frozen.

---

## 2026-11-11 — minimum business workflow bundle specified

The initial design target per Business_ID is a 7–8 role bundle: Ingress, Conversation Orchestrator, Answer Core, private Catalog Search, Outbox Dispatcher, Source Sync Controller, Source Snapshot Reader, and Error/Recovery. Keep the existing six-role answer pipeline together inside Answer Core initially; it is already a coherent tested response stage, and splitting each agent into a separate workflow is not automatically beneficial. Provider ingress, sender, and source sync remain separate because of their independent trust/credential/side-effect boundaries. PostgreSQL persistence may initially use least-privilege database functions directly from the orchestrator.

See Section 13 of [Business Template and Scaling Design](PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md). Next step is read-only Docker Compose / n8n version / DB / Redis / EXECUTIONS_MODE verification; current graph APIs do not expose the host compose file. No runtime changes or tests.

---

## 2026-11-11 — Business Deployment Configuration contract

Added [PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md](PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md). Separate the LLM-safe business behavior/config layer from trusted channel/source/credential authorization and from the workflow deployment manifest. Existing Business_Config_Master groups remain behavior configuration; its data_sources logical labels are not source authority. Model policy, Groq key references and execution capacity are separately governed; credentials stay statically attached to fixed n8n nodes/adapters, not selected dynamically from customer/config JSON.

Next: freeze minimum workflow roles/contracts; define which existing A001 boundaries should become child workflows; inspect current Docker Compose/n8n queue prerequisites read-only. No runtime or external data changes. No new tests/statuses.

---

## 2026-11-11 — A001 live graph mapped to reusable template roles

Read-only n8n inspection mapped the 79-node inactive/unpublished `bale_crm 2` graph to business configuration, Bale ingress, planning/orchestration, CRM retrieval/analysis, Product/Service lookup, the existing six-role answer path, Guard and outbound delivery. Product/Service/CRM Lookup children exist; Product/Service currently call HTTP gateways. Product Indexer is still active and unsuitable as a new-business template until authenticated and tenant-aware replacement/cutover/rollback. Existing answer logic should be preserved rather than rebuilt; splitting every agent into an individual workflow is not automatically beneficial.

Updated target design: [PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md](PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md), including Section 12 live mapping. Next: Business Deployment Configuration registry contract, minimum business bundle contracts, and read-only Docker/n8n queue-mode verification. No runtime or external data changes; test register unchanged 45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN.

---

## 2026-11-11 owner clarification — reusable templates, dedicated business bundles, horizontal capacity

Owner requirement: each business gets a dedicated set of workflows, but a new business must be provisioned from reusable templates rather than a manual graph rebuild. One business may need multiple workflows and high concurrent throughput.

Canonical target: versioned shared template pack → dedicated modular workflow bundle per Business_ID → scalable n8n execution worker pool. Keep "workflow bundle per business", "role-specific workflow replicas", and "n8n infrastructure worker processes" as separate concepts. Prefer queue-mode worker scaling for general concurrency before cloning any whole business graph. Use role-specific business replicas only for measured bottlenecks/rate limits/isolation. All same-business replicas share one authoritative customer-state store, idempotent inbound ledger and outbox; serialize state-changing work per conversation, parallelize across different conversations.

Design: [PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md](PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md). Next action is design-only: finalize Phase 1 template roles/contracts, define Business Deployment Configuration/registry, map A001 graph to template roles, then read-only inspect Docker Compose/n8n version/Redis/EXECUTIONS_MODE/internal DB before any scaling implementation. No workflow, Docker, database, provider, Sheet or Qdrant changes; no tests added or statuses changed. M005/M006 and previously documented owner gates remain active.

---

> **AUTHORITATIVE SESSION RESUME — 2026-11-11 (supersedes older poller-next handoff below):** Phase 1 only. Live n8n read-back succeeded. Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`) is version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive/unpublished; it still has the immediate unauthenticated webhook, no PostgreSQL persistence node and a sender URL with embedded secret. Active `Product Indexer` (`HWl3w4iMas70Owsq`) remains unchanged; its three Webhook triggers have no n8n auth and its tenant filter/payload gap is still open. Do not activate/publish the main workflow or modify/deactivate Product Indexer before an approved safe replacement and rollback.
>
> **Design consistency fixes completed:** the Source Snapshot Worker receives only `sync_job_id + worker_id + lease_generation`; PostgreSQL derives binding, Business_ID/domain and locators from a database-owned job. `crm_source_scheduler` can enqueue only against an enabled/verified binding. `crm_source_reader` is a NOLOGIN group with dedicated LOGIN roles mapped one-to-one to `worker_id` in `crm_control.source_reader_workers`; claim/resolver derive and recheck identity from `session_user`. Each source-sync job contains one binding and has no internal multi-binding loop. Source Sync Controller → Worker must use an approved internal Execute Workflow caller policy (`workflowsFromAList` preferred; `workflowsFromSameOwner` only for an explicitly approved single-owner pilot; never `any`/Webhook/MCP fallback). Both source capabilities are separate from customer `crm_runtime`. A duplicate `resolve_provider_poll_failure` row in the M006 API table was consolidated into one exact contract. M005 retention → M006 poll-ack → later source registry is the dependency-safe recommendation, not owner approval. M005 policy class keys are logical identifiers, not FKs to future tables. See [Source Sync Job and Resolver Contract](PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md).
>
> **Remaining owner gates (no approvals inferred):** source ownership model (one workbook per Business_ID recommended vs shared with authoritative row-level Business_ID); exact A001 workbook/document and Product `product` / Service `Services` tab IDs; fixed read-only Google principal; Bale bot ID plus `A001 / bale-primary` mapping and initial cursor baseline; M005 durations/disposition/legal holds and M005/M006 sequence; disposable PostgreSQL 17 rehearsal target and least-privilege roles; managed secret/token-proxy approval; F01/F03 acceptance re-scope.
>
> **Acceptance boundary:** Spec 119 remains **45 scenarios = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN**. T-500 frozen. No new IDs/status changes and no green-suite reruns. No n8n, PostgreSQL, Docker, Google Sheets, Apps Script or Qdrant mutation in this continuation. The final static consistency review is complete. Start the next session from `CURRENT_STATE.md`, `NEXT_ACTION.md`, this addendum and the source-sync contract; next work must close the owner-controlled gates in `NEXT_ACTION.md`. Do not repeat the architecture audit or create workflow shells/apply migrations until those gates are approved.
>
> ---
>
> **M005 decision matrix:** `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md` lists 19 data/audit classes, expiry-start rules, redaction vs preserve metadata, legal-hold and external-copy decisions. All durations/dispositions are intentionally blank; M005 cannot be authored until owner approval. It includes proposed M006 poll-failure/poll-operation classes.
>
> **Adapter design:** `PHASE1_BALE_POLL_ADAPTER_N8N_WORKFLOW_DESIGN_2026-11-10.md` is a receive-only separate inactive workflow topology. It is not implemented or created. Token-path isolation is specified separately in `PHASE1_BALE_TOKEN_PATH_PROXY_DESIGN_2026-11-10.md`; n8n HTTP Request v4.5 can return text/fullResponse, but no URL-path secret field is available in the inspected schema.

> **CURRENT RESUME CHECKPOINT — 2026-11-10 (aggregate CI PASS; Bale poller architecture next):** Phase 1 only; Response Builder T-500 frozen; no Phase 2/4 work. Spec119 remains **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**.
>
> **Latest CI:** [GitHub Actions run 42887460253](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/42887460253), commit `f60ccc7a629f22cc22d89e2649dd6503ee19b073`, all 3 jobs PASS. PostgreSQL 17.11 job verified checksums 001–004, applied 001→004, ran smoke 002/003/004 and rolled back 004→001. Two-session job passed M004 identity/ingress/outbox A/B/C/D1/D2 and M003 provider ordering A–E. Windows PowerShell job parsed all seven sandbox scripts in 5.1 and verified all four checksums under 5.1 and PowerShell 7. At that exact run SHA, M004, rollback and 38-assertion smoke fixture equal the current default-branch files. M004 SHA-256: `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`.
>
> **Local distinction:** CI was ephemeral and did not touch `crm_state`. Windows CI did not start Docker. Owner-local Verify/Start/Apply/Smoke/Rollback/Stop remains NOT RUN.
>
> **Bale:** main `bale_crm 2` (`5JoiNHqrA5YFLnYS`) remains inactive/unpublished. Read-only audit found 79 nodes, 2 Sheets, 6 subworkflow calls, 1 webhook, 1 direct HTTP sender and zero DB nodes. Webhook `onReceived` is too early; sender token is embedded in URL and must be rotated before release. Hard-coded `A001 / bale-primary` is not a verified account binding. Official docs support `getUpdates` polling with offset acknowledgement but do not establish failed-webhook retry/authentication. Recommendation remains one fenced poller; no Bale API call, token read or webhook change was made.
>
> **Poller design:** `PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md`, `PHASE1_BALE_POLL_ACK_CURSOR_006_SOURCE_REVIEW_2026-11-10.md` and `PHASE1_BALE_POLL_ADAPTER_N8N_WORKFLOW_DESIGN_2026-11-10.md` define/review the separate safe_ack_update_id, singleton lease/generation, lossless response parsing, durable conflict handling, protected payload-free poll failure ledger with immediate lease fencing and retry_same_offset recovery, combined M003+poll gap resolution, M003 direct advance_gap permission revocation/wrappers, and explicit cutover baseline. Migration 006 is provisional; M005 remains reserved for retention. No DDL or workflow implementation is created. Keep M003 frozen. Before implementation, owner must approve the M005/006 sequence, actual bot/account identity, receive-mode transition and exact baseline; M005 durations/clock starts/dispositions/legal holds are collected in `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md`. The matrix has no prefilled durations.
>
> **Owner gates:** verify actual bot ID and canonical `channel_accounts` mapping for `A001 / bale-primary`; approve receive mode and secret rotation; approve M005 retention durations/legal holds/conflict disposition. No n8n/credential/DB/Sheets/Qdrant writes or activation. 

---

> **CURRENT RESUME CHECKPOINT — 2026-11-10 (Bale receive-mode evidence reviewed):** Phase 1 only; Response Builder T-500 frozen; no Phase 2/4 work. CI evidence remains: PostgreSQL 17.11 sequential migrations/smoke/rollback run `42832849433` PASS; M004 identity/ingress/outbox concurrency run `42845176747` PASS; M003 provider-ordering concurrency run `42846452845` PASS; Windows PowerShell 5.1 syntax + 5.1/7 checksum preflight `42853261202` PASS. Spec 119 remains **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**.
>
> **Official Bale API evidence:** `https://docs.bale.ai/` documents `getUpdates` and webhook as separate receive modes. `getUpdates(offset)` explicitly confirms earlier updates when a later offset exceeds their `update_id`; offset is advanced only after the received page is durably journaled. The docs describe unique/increasing `update_id`, `message_id` unique within chat, `chat.id` as conversation and optional `message.from.id` as sender. They do not document webhook non-2xx retry behavior, retry schedule or a secret-token/signature header. See `PHASE1_BALE_PROVIDER_RECEIVE_MODE_DECISION_2026-11-10.md`.
>
> **Recommended receive mode:** a dedicated, database-fenced `getUpdates` poller for the first Bale POC. It must have a separate durable poll-ack watermark and singleton account poller lease. Migration 003 `last_contiguous_update_id` is a processing-completion cursor and must NOT be reused as the provider polling offset. Keep Migration 003 unchanged after CI PASS. Webhook remains conditional on owner-controlled retry/authentication verification.
>
> **Not performed:** no Bale API call (`getMe`, `getWebhookInfo`, `getUpdates`, `deleteWebhook`, `setWebhook`), no token read, no bot/webhook change, no n8n workflow/credential edit, no live DB/Sheet/Qdrant write. Main `bale_crm 2` remains inactive/unpublished; actual bot ID and trusted `A001 / bale-primary` mapping remain owner-verified gates.
>
> ---

> **CURRENT RESUME CHECKPOINT — 2026-11-10 (Migrations 001–004 CI PASS; Windows preflight PASS; Bale CRM2 ingress audit complete):** Phase 1 only; Response Builder T-500 frozen; no Phase 2/4 work. Spec119 remains **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**. No registered test IDs or statuses changed.
>
> **Verified CI:** sequential PostgreSQL 17.11 migrations/smoke/rollback run `42832849433` PASS; M004 A/B/C/D1/D2 identity concurrency run `42845176747` PASS; M003 A–E provider ordering concurrency run `42846452845` PASS; Windows PowerShell 5.1 parse + 5.1/7 checksum preflight run `42853261202` PASS. Windows job did not start Docker.
>
> **Read-only workflow audit:** `bale_crm 2` (`5JoiNHqrA5YFLnYS`) remains inactive/unpublished. 79 nodes, 2 Google Sheets nodes, 6 subworkflow calls, 1 webhook trigger, 1 direct HTTP sender, zero database nodes. Bale webhook is POST `onReceived` (immediate acknowledgement); current adapter accepts private text only; hard-codes `channel_account_id=bale-primary`; `Identify Business` fixes `Business_ID=A001`. These are configuration constants, not verified database account mappings. Direct sender embeds the bot token in the HTTP URL and has no n8n credential attached. Do not activate this draft; rotate the token before any release. Exact token/path not reproduced.
>
> **Integration blocker:** current webhook acknowledges before any durable provider-update journal or inbound inbox commit. Workflow has no PostgreSQL calls. Correct design: provider Update ID acceptance + canonical inbound inbox acceptance must commit before webhook success; only then proceed to Sheet/LLM work. Outbound must use canonical response/outbox claim/provider outcome/receipt APIs rather than direct send path. Verify the real Bale retry/ack contract and `A001`/`bale-primary` channel account via owner-approved read-only evidence before any patch.
>
> Audit report: `PHASE1_BALE_CRM2_INGRESS_READONLY_AUDIT_2026-11-10.md`. No workflow execution/edit/activation, credential read, Sheet/Qdrant/PostgreSQL write or Bale API request was made.
>
> **Still open:** owner-local Windows Docker Verify/Start/Apply/Smoke/Rollback/Stop; actual Bale bot/account/trusted tenant mapping and retry envelope; token rotation/managed-secret replacement; owner-approved retention Migration005 policy. Main `crm_state` untouched and `bale_crm 2` inactive/unpublished.
>
> ---
>
> **CURRENT RESUME CHECKPOINT — 2026-11-10 (PostgreSQL 17 + M003/M004 concurrency + Windows PowerShell preflight PASS):** Phase 1 only; Response Builder T-500 frozen; no Phase 2/4 work. Spec 119 remains **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**; no acceptance IDs/statuses changed.
>
> **GitHub Actions evidence:**
> - Sequential PostgreSQL 17.11 migration 001→004, smoke 002/003/004 and SQL rollback 004→001: run `42832849433` PASS.
> - M004 identity/ingress/outbox concurrency A/B/C/D1/D2: run `42845176747`, job `129930613898` PASS.
> - M003 provider ordering concurrency A/B/C/D/E: run `42846452845`, job `129935093746` PASS.
> - Windows PowerShell preflight: run `42853261202`, job `129959370732` PASS. All seven sandbox scripts parsed in Windows PowerShell 5.1; file-only checksum verifier passed under PowerShell 5.1 and PowerShell 7.
> - Reports: `PHASE1_POSTGRES_17_CI_VALIDATION_2026-11-10.md`, `PHASE1_IDENTITY_CONCURRENCY_CI_VALIDATION_2026-11-10.md`, `PHASE1_PROVIDER_ORDERING_CONCURRENCY_CI_VALIDATION_2026-11-10.md`, `PHASE1_WINDOWS_POWERSHELL_PREFLIGHT_CI_VALIDATION_2026-11-10.md`.
>
> **Important distinction:** CI concurrency tests use ephemeral PostgreSQL services and synthetic committed rows that are discarded with the GitHub runner. The Windows job checked script syntax and migration checksums only; it did not run Docker Compose or SQL via the owner's local Docker Desktop. Local Verify/Start/Apply/Smoke/Rollback/Stop remains open.
>
> **Still blocked:** actual Bale bot/account ID, trusted Business_ID/channel mapping, provider envelope/ack semantics; local Windows Docker execution; Migration 005 retention/legal-hold/disposition policy. No live database, n8n workflow/credential, Sheet, Qdrant, webhook or real message changed; `crm_state` untouched and `bale_crm 2` remains inactive/unpublished.
>
> ---
>
> **CURRENT RESUME CHECKPOINT — 2026-11-10 (Migrations 001–004 PostgreSQL + concurrency CI PASS; Windows preflight queued):** Phase 1 only; Response Builder T-500 frozen; no Phase 2/4 work. Spec 119 remains exactly **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**. No registered test status or ID changed.
>
> **PostgreSQL 17.11 CI results — verified from GitHub Actions job steps/logs:**
> - Sequential apply/smoke/reverse rollback PASS: run `42832849433`, commit `ff4347a1196e782da8b0e2588e2b7d6702c05dc9`. Migrations 001–004, smoke 002/003/004, rollback 004→001 and final schemas-absent assertion passed.
> - Migration 004 identity/ingress/outbox concurrency PASS: run `42845176747`, commit `e2a81db1023c31e219b29543eb0e4d8050964921`, job `129930613898`. A/B/C/D1/D2 all passed; expected advisory and transactionid lock waits observed.
> - Migration 003 provider-update ordering concurrency PASS: run `42846452845` (run 18), commit `a4419922c13b4619574f8e6df1835cebcc5b4d1e`, job `129935093746`. A duplicate delivery, B two-worker claim, C conflict/stale-worker fencing, D audited same-batch reclaim/new generation, E numeric order across two chats all passed. Log terminal: `PASS: Migration 003 provider-ordering two-session scenarios A/B/C/D/E`.
> - Detailed M003 report: `PHASE1_PROVIDER_ORDERING_CONCURRENCY_CI_VALIDATION_2026-11-10.md`; harness `database/tests/003_phase1_provider_update_ordering_concurrency_ci.py`.
>
> These are isolated GitHub Actions tests using ephemeral `phase1_sandbox`, not the owner's local Docker. The concurrent jobs intentionally commit synthetic provider/audit/lifecycle rows, then GitHub destroys the ephemeral service. They are not SQL rollback tests and do not establish real Bale ingress or delivery semantics.
>
> **Migration 004:** normalized UTF-8 SHA-256 `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`. Its source and sequential/concurrency CI are PASS. It reuses Migration 001 verified uniqueness, adds one-open-candidate uniqueness, shares participant advisory serialization between ingress/operator, guards open batches and outbox, cancels pending unsent sends and blocks attempting/unknown provider states. Rollback restores Migration 002 inbound API byte-exact and protects audit/closed-identity history.
>
> **Windows preflight:** added job `windows-powershell-preflight` in workflow run 19, commit `b4e171adb7f5f47349987e5a7aeddf0051c6e155`. It parses all sandbox `.ps1` scripts on Windows PowerShell 5.1 and runs checksum verification in 5.1 and PowerShell 7. Run is queued at this checkpoint; not PASS yet. It does not start Docker.
>
> **Still open:** local Windows Docker Start/Apply/Smoke/Rollback/Stop; actual Bale bot/account and trusted Business_ID/channel mapping/provider envelope/ack behavior; retention Migration 005 owner policy. No live DB, n8n workflow/credential, Sheet, Qdrant, webhook or production message was changed; `crm_state` untouched and `bale_crm 2` inactive/unpublished.
>
> ---
>
> **CURRENT RESUME CHECKPOINT — 2026-11-10 (Migration 004 sequential + concurrency PASS):** Phase 1 only; Response Builder T-500 frozen; no Phase 2/4 work. Spec 119 remains exactly **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**. No test IDs or registered statuses changed.
>
> **PostgreSQL 17.11 CI: PASS**
> - Sequential run `42832849433`, commit `ff4347a1196e782da8b0e2588e2b7d6702c05dc9`: migrations 001–004 checksum/apply/smoke 002/003/004/reverse rollback 004→001/catalog cleanup all passed.
> - Two-session run `42845176747`, commit `e2a81db1023c31e2199ccc7da96d508de8`, job `postgres-17-identity-concurrency` / `129930613898`: scenarios A inbound-first, B rebind-first, C exact concurrent provision replay, D1 claim-first, D2 operator-first all passed on an isolated PostgreSQL 17.11 service. Observed advisory waits A/B/C and transactionid waits D1/D2. The full job log ends with PASS for all five cases.
> - The first two attempts of the new CI job failed in harness setup only (missing psycopg-binary 3.2.3, then fetchone after INSERT); corrected to 3.2.13 and a no-fetch setup INSERT. Run 14 is the authoritative pass.
> - Reports: `PHASE1_POSTGRES_17_CI_VALIDATION_2026-11-10.md` and `PHASE1_IDENTITY_CONCURRENCY_CI_VALIDATION_2026-11-10.md`; harness `database/tests/004_phase1_identity_lifecycle_concurrency_ci.py`.
>
> **Migration 004:** SHA-256 `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`; source review and CI gates passed. Current-verified uniqueness reuses Migration 001 index; one-open-candidate index is new. Participant advisory lock shared by ingress/operators. Revoke/rebind handle NULL-identity review, active frozen batches and outbox state: pending outbound cancelled; attempting/unknown block. Rollback exact-restores Migration 002 accept API and protects audit/closed-identity history.
>
> **Still open:** Migration 003 provider-update concurrency runbook NOT RUN; Windows Docker PowerShell scripts not executed on owner's machine; actual Bale bot/account mapping and real provider envelope unverified; retention Migration 005 awaits owner policy. No real DB/workflow/Sheet/Qdrant/provider changes; main `bale_crm 2` remains inactive/unpublished.
>
> **Next action:** automate/run Migration 003 provider ordering two-session concurrency in a fresh ephemeral PostgreSQL 17 service; then validate Windows PowerShell runbook. Do not alter the fixed acceptance register.
>
> **Safety:** concurrency job intentionally commits synthetic audit/lifecycle rows in its own ephemeral DB and destroys the entire service; it is distinct from sequential SQL rollback rehearsal. Never delete audit rows or bypass Migration 004's rollback guard to make a concurrency cleanup pass.
>
> ---
>
> **CURRENT RESUME CHECKPOINT — 2026-11-10 (Phase 1 persistence architecture):** Continue Phase 1 only. Response Builder T-500 remains frozen; no Phase 2/4 work. The fixed Spec 119 register is unchanged at **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**. Do not rerun green candidate suites or add acceptance IDs.
>
> **Groq diagnostic:** The one promised manual-only smoke retest was execution **4856** of inactive `TEMP - Groq Credential Smoke Test`. All eight branches returned HTTP 400 `organization_restricted`; credentials are not confirmed healthy by this execution. Do not repeat provider smoke tests unless the restriction changes or the owner asks.
>
> **Migration 004 drafted (not applied):** `database/migrations/004_phase1_identity_lifecycle.sql` reuses the base one-current-verified-binding partial unique index and adds one open-candidate index, append-preserving identity-operation audit, migrator-only provision/verify/reject/revoke/rebind APIs, bounded read-only identity-review ID listing, and replaces the inbound accept function without changing its signature/result. The replacement acquires the same participant advisory lock as identity operators before delivery-idempotency, conversation, identity and inbound-row locks. Revoke/rebind then locks matching outbox rows after the identity row. Revocation/rebind include unresolved pre-verification `identity_review` rows with NULL `identity_id`, active batch ranges and outbox state. Pending outbox intents are cancelled atomically; attempting/unknown sends return `pending_work` until reconciled. Rollback restores the exact baseline migration-002 inbound API.
>
> - Normalized Migration 004 SHA-256: `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`.
> - Static source verification: checksum recomputed and matched; 10 SECURITY DEFINER function definitions and 10 fixed search_path clauses; SQL lexical delimiter checks balanced across migration, rollback and fixture. This is not PostgreSQL parser/runtime proof.
> - New rollback-only fixture: `database/tests/004_phase1_identity_lifecycle_smoke.sql`, 38 `RAISE EXCEPTION` assertions. It includes two pre-verification inbound messages, late resolution, revocation blocked while one NULL-identity review message remains, and revocation blocked while completed messages remain inside an active response batch; both revoke and rebind also cancel pending outbound intents while attempting/unknown sends remain blockers; plus identity/ingress participant-advisory serialization and outbox-claim-vs-rebind ordering are covered by a two-session NOT EXECUTED runbook. NOT EXECUTED; no new acceptance ID.
> - Sandbox scripts now verify four checksums, apply 001→004, run smoke fixtures 002/003/004 and roll back 004→001 with an installed-checksum guard. No local sandbox was started and no SQL was run.
>
> **Retention is deliberately separate:** Migration 004 is identity-only. Migration 005 is reserved for a retention-policy registry, row expiry metadata and bounded redaction/purge. Exact durations, legal holds and conflict dispositions are not approved; none are invented. Current v1 unknown-user policy remains review-only; no automatic customer creation or legacy Sheet ID inference. New design checkpoint: `PHASE1_RETENTION_005_SCHEMA_AND_PURGE_DESIGN_2026-11-10.md` maps actual content-bearing columns and proposes policy/hold/purge structures. It also flags that platform_user_id/conversation_id currently participate in composite FKs/idempotency, so complete identifier erasure needs a separate schema design; generic JSON redaction does not equal data-subject erasure. Owner approval is still required for durations, hold scopes, conflict disposition and identifier-retention policy.
>
> **Still blocked:** actual Bale bot account ID/provider contract and trusted Business_ID/Customer_ID source; approved retention periods; explicit approval to write/apply against the isolated disposable PostgreSQL 17 sandbox; then registered D01/D06/D07, E06, F02 and G01–G03 according to their prerequisites. Existing `crm_state` is not the sandbox. Keep bootstrap `crm_app` out of runtime workflows.
>
> **Safety/read-back:** No migration was applied, no live `crm_state` object/row was changed, no n8n workflow/credential changed, no Sheets/Qdrant write occurred, no Bale webhook registered, no real send/receive, and main `bale_crm 2` remains inactive/unpublished. GitHub changes in this continuation are documentation/SQL draft/test/sandbox tooling only.

---

> **CURRENT RESUME CHECKPOINT — 2026-11-09 late session:** Owner said the environment was tested and to continue. The previously promised Groq retest was run once on the manual-only workflow TEMP - Groq Credential Smoke Test (inactive), execution **4856**. Workflow execution completed, but all 8 model/credential branches returned HTTP 400 `organization_restricted`; do not mark those eight tested credentials healthy and do not repeat credential smoke tests unless the owner requests it or the provider-side restriction changes. This provider result does not block independent Phase 1 schema design.
>
> **Architecture continuation:** Phase 1 only. No new test IDs; Spec 119 remains the finite 45-scenario authority. No green suites were rerun. The owner-approved legacy-column resolution is incorporated; Customer_State and CRM_Final remain read-only, PostgreSQL is the intended operational writer after approval, and C01/C02/C04 no longer require another Gemini/owner ambiguity audit.
>
> Static review of migrations 001–003 found that the identity map lacks a partial unique constraint for one current verified mapping per provider participant; provision/verify/revoke/rebind operator APIs and identity audit history are absent; retention timestamps are not backed by an approved policy registry or a purge/redaction API. New design: [PHASE1_IDENTITY_LIFECYCLE_AND_RETENTION_DESIGN_2026-11-09.md](PHASE1_IDENTITY_LIFECYCLE_AND_RETENTION_DESIGN_2026-11-09.md). Schema reconciliation addendum: [PHASE1_POSTGRES_CANONICAL_RUNTIME_SCHEMA_RECONCILIATION_2026-11-09.md](PHASE1_POSTGRES_CANONICAL_RUNTIME_SCHEMA_RECONCILIATION_2026-11-09.md).
>
> **Next bounded action:** verify the actual Bale bot account ID via an owner-controlled read-only identity call; confirm the per-account unknown-identity policy (default review; automatic channel-scoped customer creation remains disabled); obtain approved retention durations; then draft additive Migration 004 without rewriting checksums for 001–003. No DDL apply or database write until the disposable synthetic target/write rehearsal is explicitly approved. Keep crm_app superuser out of ordinary runtime workflows. Main bale_crm 2 remains inactive/unpublished; no webhook registration, real send/receive, or CRM/Sheets writes.
>
> **Current changes in this session:** GitHub documentation only, commit `29a02b1109cfb082c0625e2ff9c17e98b17677d3` for the identity/retention design and a follow-up documentation commit for schema/session coordination. No n8n workflow, credential, database object, row, Docker volume or provider state changed.

---

> **OWNER CHANNEL DIRECTION — 2026-11-08:** First test the legacy Bale bot/account; design the system for several ingress/egress channels (Bale, Telegram, SMS, Instagram) around one channel-neutral CRM core. Each channel gets an adapter, canonical event normalization, trusted account/tenant resolution and separate sender mapping. The old Bale token is hard-coded in the retired graph and must be rotated before reuse; keep old graph inactive/unchanged. New design: [PHASE1_MULTI_CHANNEL_INGRESS_ARCHITECTURE_2026-11-08.md](PHASE1_MULTI_CHANNEL_INGRESS_ARCHITECTURE_2026-11-08.md).
>
> **Coordination gate:** Build only an inactive isolated Bale candidate after token rotation and a redacted genuine update payload/approved schema are available. No edits to `bale_crm` or `bale_crm 2`; no live customer or Sheets writes. Future Telegram/SMS/Instagram adapters reuse the same core and are staged separately.

> **LEGACY BALE GRAPH REVIEW — 2026-11-08:** Old `bale_crm` contains a four-node polling branch (`getUpdates`→`User_ID/User_Message/User_Profile`→Sheet1 append) and a disconnected unauthenticated `bale-crm` Webhook. It is inactive, has no executions, no event/account/tenant/customer mapping, and a bot token literal in its URL. Treat as legacy schema evidence only; keep unchanged and rotate token before any reuse. The required next owner gate is confirmation of the intended CRM bot/account plus one redacted provider update payload or approved schema. Details in [ingress audit](PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md).

> **LATEST READ-ONLY DISCOVERY — 2026-11-08:** All 175 workflows were inventoried; only `aliagha` and `Product Indexer` are active. Neither calls `bale_crm 2`. `aliagha` is an image-processing workflow with Bale webhooks, not a verified CRM caller. Main `bale_crm 2` remains inactive, passthrough-triggered, hardcodes `A001`, and loads Customer_State by first-match `User_ID`. The only direct caller identified is an inactive synthetic fixture. No live CRM ingress/trusted identity is established. Full audit: [PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md](PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md).
>
> **Current coordination gate:** Owner must identify the intended Bale CRM caller or provide/approve the provider payload contract for a separate inactive ingress candidate. Do not change main, use `aliagha` as ingress, or proceed to identity-scoped DDL until this is resolved.

> **CURRENT SESSION AUTHORITY — 2026-11-08:** Owner instructed to finish **Phase 1 only**. Phase 2 and Phase 4 are excluded; Response Builder T-500 remains frozen. Spec 119 is authoritative: **45 total, 33 PASS_CANDIDATE, 9 BLOCKED, 3 NOT RUN**. Green synthetic/static candidates are frozen; no repeat runs without a dependency change.
>
> - Harness execution 4645: 83/83 cases and 211/211 assertions PASS_CANDIDATE, including D04 payload-hash conflict fail-closed behavior.
> - Persian extractor: 4605 P01–P10 10/10; 4614 current-helper P09/P10 2/2. T-427 execution 3446: C03 10/10 cases / 31/31 assertions; T-411 identity evidence remains synthetic.
> - PostgreSQL infra ready: `crm-postgres` PostgreSQL 17.11 healthy, named volume `automation_project_crm_postgres_data`, shared Docker network. Credential `CRM PostgreSQL - Local` passed read-only workflow `aZzUXoe9lZBk77sQ`, execution 4664 SUCCESS. Execution 4665 confirmed `max_connections=100`, `shared_buffers=128MB`, and `crm_app` is superuser/bootstrap-level. No schema/tables/rows or transaction tests. Keep the volume in place; least-privilege runtime role/credential is pending.
> - Persistence boundary: coordinator inbox/lease `row_version` is distinct from customer CRM `state_version`; a separate customer-state projection and event/delta journal are required. Design only, no DDL. See [persistence boundary alignment](PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md).
> - Main `bale_crm 2` remains unchanged/inactive/unpublished at version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`; trigger passthrough, Business_ID hardcoded to `A001`, Customer_State lookup first-match `User_ID`. Active `aliagha` has Bale Webhook nodes but no reference to main; relationship not established.
> - No live send/receive, operational persistence writes, Sheets writes or Qdrant writes.
>
> Next dependencies: live caller/trusted identity source; duplicate-column/consent semantics; canonical event-store schema; app DDL/functions and least-privilege DB role; then registered D01/D06/D07 and G01–G03 with required approval. Full evidence: [PostgreSQL runtime report](PHASE1_POSTGRES_DOCKER_RUNTIME_CONNECTION_2026-11-08.md) and [persistence boundary alignment](PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md).
---

## Current owner-confirmed priorities — 2026-10-29

- Before continuing, read [OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md](OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md). It is the current authority for scope/ordering and supersedes historical NEXT_ACTION notes when they conflict.
- Active work order: P1 integrate request-part lineage to Writer/Guard in an isolated synthetic candidate; P2 finish unique Gate 10/12 acceptance gaps; P3 finish customer memory/context/state-rollover contract tests; only afterward does the owner plan to reconcile physical Sheet schema/identity with Gemini.
- Keep Product Indexer active at published version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; execution 3437 was successful, Qdrant acknowledged operation_id 53. Backup `backups/product_indexer_published_2026-10-29_9c2e7a59.json`.
- Current work explicitly excludes security hardening and general CRM graph/message receive/send completion. Use no-I/O/synthetic candidates for answer contract and memory work; no real sender or physical Sheet/CRM persistence writes.
- Token scope is lightweight: keep the 5 completed-exchange baseline; per-agent projections must fit configured context/output limits. No broad performance benchmark unless an actual limit/quota issue is reproduced.

---

## Current bounded operation — T-404 PASS; retrieval-status consumer crosswalk next (2026-10-26)

- T-401 / Execution 3269: 14/14 cases, 38/38 assertions PASS.
- T-402 / Execution 3271: 13/13 cases, 24/24 assertions PASS.
- T-403 / Execution 3272: 17/17 cases, 20/20 assertions PASS.
- T-404 / Execution 3274: 11/11 cases, 30/30 assertions PASS. Execution 3273 is excluded because one expected readiness label in the test draft was incorrect and then corrected.

### Key T-404 interpretation
Global retrieval status = diagnostic summary of all planned retrieval attempts. Required retrieval completeness/readiness = whether user-required retrieval has adequate outcomes. An optional error may make global status partial without creating a required unresolved request. A failed required domain blocks readiness even when an optional domain succeeds. A zero-required-task workflow must be flagged as “no required domains” instead of relying on the vacuous true result of every([]).

### Next bounded task
Read-only crosswalk of the exact retrieval status fields and their consumers in Build Answer Context, agent prompts, Build Response Writer Context and Response Guard; document where global status vs per-domain required/failure fields are consumed, and whether failure types survive. Then create a synthetic no-I/O projection test if the crosswalk shows a real contract gap.

**Safety:** No main bale_crm 2 execution or mutation; no actual Product/Service/CRM callers or children, gateways, Sheets, CRM data, Qdrant, Product Indexer, sender or live message. Original Customer_State duplicate headers and operational identity binding remain separate blockers.

---
## Current bounded operation — T-403 status mapping complete; T-404 optional-failure policy test next (2026-10-26)

- T-401 / Execution 3269: 14/14 synthetic cases, 38/38 assertions PASS; legacy-to-canonical-to-compatibility contract chain. Harness `xoW3rMBpUGLeeTE2`, inactive/unpublished.
- T-402 / Execution 3271: 13/13 cases, 24/24 assertions PASS; mock caller envelope to T-400 result-contract bridge. Harness `FZ619RDl6C3oZmQx`, inactive/unpublished.
- T-403 / Execution 3272: 17/17 cases, 20/20 assertions PASS; T-400 status mapping to current Knowledge Builder compatibility statuses. Harness `1tWmK0AyiS8xkgd1`, inactive/unpublished.
- Specs/results/source are referenced from `TEST_INDEX.md` and phase-specifications 52–54.

### Next bounded task
Create a synthetic-only T-404 matrix comparing current versus candidate handling of failed optional retrieval tasks. Required outputs:
- per-attempt legacy status plus `source_status/failure_kind/error_code` preservation;
- required-completeness independent from optional diagnostic failure;
- overall status and downstream unresolved behavior under both policies;
- valid-empty remains distinct from error/missing result.
Do not apply any candidate to main Knowledge Builder until expected behavior is explicitly justified and the matrix passes. No user input is required for this diagnostic matrix; only a product-policy decision should be escalated if the two policies materially differ.

**Safety boundary:** main `bale_crm 2` (`5JoiNHqrA5YFLnYS`) stays inactive/unpublished and unchanged; no Product/Service children, main callers, HTTP gateway, Sheets, CRM, Qdrant, Product Indexer, sender, or real message is executed or changed. Physical Customer_State duplicate-header mapping and operational identity binding remain blocked independently.

---

## Current bounded operation — DATA-008 Gemini tab reconciliation (2026-10-21)

- T-396 is closed as PASS_SCOPED: Execution 3021, 15/15 cases and 41/41 assertions; evidence backups/legacy_customer_context_adapter_t396_execution3021_2026-10-21.json.
- Harness 5yJEHqrfwJHHlVwK remains inactive, no active version, same draft version, 3 Code/Manual Trigger nodes, no external I/O.
- Next allowed step is the owner-run Gemini read-only prompt in phase-specification/18_GEMINI_TAB_RECONCILIATION_PROMPT.md, then documentation update only.
- Forbidden: Sheets writes, main workflow execution, Product Indexer endpoints/mode=index/Qdrant PUT, sender paths, or guessing physical schema from cached tab names.
- DATA-008 stays blocked until actual tab names/headers/counts are grounded in Gemini's current read.

---


## Current checkpoint — T-319 Gate 10 complementary service-field scenario prepared, not executed (2026-10-16)

- Prepared a distinct synthetic case to complement T-275: selected Service_ID 6701 has `Availability="موجود"` but no Duration, while unrelated Service_ID 6702 has `Duration="15 دقیقه"`. The request explicitly asks for both fields.
- Acceptance: state availability only from 6701, never leak 6702's duration, keep exactly one canonical `service_duration` unresolved, answer partial / Guard review_required, no booking or sales claims.
- Fixture/acceptance plan: `backups/product_indexer_t319_gate10_service_availability_present_duration_missing_plan_2026-10-16.json`.
- **Not executed:** n8n CRM Server failed twice reading the existing isolated harness `pQKaLWyvJKUYJ0QJ` with connection/internal errors. No workflow was changed and no execution was started. On recovery, inspect current harness/version, snapshot fixture, temporarily stage this single fixture, run once, restore and read back exact cleanup.
- No changes to main `bale_crm 2`; R-276 remains PARTIAL, R-278 BLOCKED.

## Latest checkpoint — T-318 active Persian-digit Service_ID diagnostic FAIL (2026-10-16)

- **T-318 / Execution 2669 — DIAGNOSTIC FAIL on active:** explicit `mode=search`, domain service, `Service_ID="۲۰۴۸"` stayed a string in the Loader exact-match filter; Qdrant returned zero results. `HTTP Qdrant1` did not execute.
- Draft/manual T-316 / Execution 2666 passed the same Persian-digit Service_ID after digit normalization, but the active version still uses the old parser. Active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`; draft `409272f2-39c5-4dca-a3a8-154cd040533f` is not published.
- Evidence: `backups/product_indexer_t318_active_persian_service_id_diagnostic_execution2669_2026-10-16.json`. No data writes, message sends or main workflow changes.

## Latest checkpoint — T-308–T-317 inventory filters and ID digit formats (2026-10-16)

- **T-308 / Execution 2656 — PASS:** `inventory={min:10,max:15}` emitted Qdrant `metadata.Inventory` range 10–15; all seven returned inventory values were inside the inclusive bounds. Query-level car specificity was not asserted; other-car candidates remained because no Car filter was supplied.
- **T-309 / Execution 2657 — PASS:** `min_inventory="13"` / `max_inventory="15"` aliases became `gte=13,lte=15`; with exact Peugeot 405 filter, Products 1015 (Inventory 13) and 1009 (Inventory 14) returned.
- **T-310 / Execution 2658 — PASS:** `inventory_gt=13`, `inventory_lte=14` returned only Product 1009 / Inventory 14; strict lower boundary excluded 13.
- **T-311 / Execution 2659 — PASS:** `inventory={eq:13}` emitted exact match on `metadata.Inventory=13` and returned only Product 1015.
- **T-312 / Execution 2660 — PASS:** `inventory_gte=13`, `inventory_lt=14` returned only Product 1015 / Inventory 13, validating inclusive lower and exclusive upper bounds.
- **T-313 / Execution 2662 — PASS (expected rejection):** invalid `inventory.min` failed in Loader before Gemini/Qdrant; `HTTP Qdrant1` did not execute.
- **T-314 / Executions 2663 and 2665 — PASS in draft/manual mode:** Arabic-Indic `Product_ID="١٠١٥"` normalized to numeric 1015 and returned one record. Execution 2665 is a confirmatory repeat under T-314, not a new Test ID.
- **T-315 / Execution 2664 — PASS:** `min_price="1,200,000"` / `max_price="1,300,000"` aliases emitted exact car plus Price range 1.2M–1.3M and returned Product 1005 / Price 1.25M.
- **T-316 / Execution 2666 — PASS in draft/manual mode:** Persian-digit `Service_ID="۲۰۴۸"` normalized to numeric 2048; only Service 2048 returned.
- **T-317 / Execution 2667 — diagnostic FAIL on active version:** Arabic-Indic `Product_ID="١٠١٥"` remained a string and returned zero results. Active code still lacks digit normalization; draft/manual passes do not change the active version.
- Product Indexer draft is `409272f2-39c5-4dca-a3a8-154cd040533f`; active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`. Main `bale_crm 2` remains inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, 72 nodes. No Qdrant point writes, Sheets/CRM changes or messages.

## Latest checkpoint — T-306 Persian-digit ID correction passes in draft (2026-10-16)

- Active-version baseline Execution 2654 remains a diagnostic fail: `Product_ID="۱۰۱۵"` stayed a string and returned zero records; Qdrant upsert did not run.
- **Corrective retest T-306 / Execution 2661 — PASS on draft/manual mode.** A narrow change in `Default Data Loader1.addRecordIdFilter` converts Persian and Arabic-Indic digit characters to ASCII before numeric coercion. Same input now emits numeric `Product_ID=1015`, returns exactly one `فیلتر روغن 405` record, and parser count=1; `HTTP Qdrant1` absent.
- Draft version moved from `bd050675-c316-4084-aebf-480bf446ae15` to `409272f2-39c5-4dca-a3a8-154cd040533f`; **active version remains** `38f32a65-5c5e-456c-b565-893d197fc7e6`. Evidence: `backups/product_indexer_t306_persian_id_corrective_retest_execution2654_2661_2026-10-16.json`; prepatch full snapshot: `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json`.
- Release boundary unchanged: do not publish the divergent draft; main `bale_crm 2` remains unchanged/inactive. No writes or messages.

## Latest checkpoint — T-307 conflict-filter control; T-306 ID locale gap (2026-10-16)

- **T-307 / Execution 2655 — PASS (expected empty):** explicit `mode=search`, Product_ID=1015 **and** Car=Peugeot 206. Loader preserved both exact conditions under Qdrant `must`; the contradictory product/car pair returned count 0, parser count 0, and `HTTP Qdrant1` was absent. This proves the active route does not silently drop one of these two exact filters. Evidence: `backups/product_indexer_t307_conflicting_product_car_filters_execution2655_2026-10-16.json`.
- **T-306 / Execution 2654 — diagnostic FAIL retained:** Persian-digit `Product_ID="۱۰۱۵"` stayed a string exact match and returned no results. Evidence: `backups/product_indexer_t306_active_persian_digit_product_id_execution2654_2026-10-16.json`.
- **Prepatch snapshot for the narrow draft correction:** `backups/product_indexer_t306_draft_id_normalization_prepatch_2026-10-16.json`. Next step is to normalize Persian/Arabic-Indic digits in the existing `addRecordIdFilter` function only, test the exact T-306 input on draft/manual mode, and verify one result plus no Qdrant upsert.
- **No release:** Product Indexer draft `bd050675-c316-4084-aebf-480bf446ae15` differs from active `38f32a65-5c5e-456c-b565-893d197fc7e6` including its PUT/upsert mapping/URL and graph routing; do not publish. Main `bale_crm 2` remains inactive/unpublished and unchanged. R-276 remains PARTIAL; R-278 remains BLOCKED.

## Latest checkpoint — T-306 Persian-digit exact Product_ID diagnostic FAIL (2026-10-16)

- **T-306 / Execution 2654:** active Product Indexer accepted `mode=search`, but `filters.Product_ID="۱۰۱۵"` remained a string in the Loader's exact-match filter. Qdrant returned zero results and the parser returned count 0. The expected record is retrievable with ASCII ID 1015; this is an input-normalization gap, not proof the record is missing.
- `HTTP Qdrant1` was absent from runData. No point writes, Sheets/CRM changes, or messages occurred. Active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`; the main workflow remains unchanged and inactive.
- Evidence: `backups/product_indexer_t306_active_persian_digit_product_id_execution2654_2026-10-16.json`. Do not publish the divergent draft to fix this.
- **T-307 launch unconfirmed:** the execution-start tool and subsequent n8n read/search calls returned a connection error; no execution ID was returned. Before retrying, reconcile recent executions after T-306 so no duplicate request is launched.

## Latest checkpoint — T-304/T-305 string-valued exact-ID filters PASS (2026-10-16)

- **T-304 / Execution 2649 — PASS (active Product):** `filters.Product_ID=" 1015 "` was trimmed/coerced to numeric 1015; exactly one record returned (Product_ID 1015, `فیلتر روغن 405`, Price 175000). `HTTP Qdrant1` was absent. Evidence: `backups/product_indexer_t304_active_string_product_id_execution2649_2026-10-16.json`.
- **T-305 / Execution 2651 — PASS (active Service):** `filters.Service_ID=" 2048 "` was trimmed/coerced to numeric 2048; exactly one record returned (Service_ID 2048, `دیاگ خودرو`, Peugeot 206). `HTTP Qdrant1` was absent. Evidence: `backups/product_indexer_t305_active_string_service_id_execution2651_2026-10-16.json`.
- Both used explicit `mode=search` on published active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No point writes. Draft stays unpublished; main workflow unchanged.

## Active checkpoint — T-305 string-valued Service_ID filter (2026-10-16)

- **T-304 / Execution 2649 — PASS (active Product Indexer):** `filters.Product_ID=" 1015 "` was trimmed/coerced to numeric 1015; exactly one product returned (فیلتر روغن 405, Price 175000), and `HTTP Qdrant1` was absent. Evidence: `backups/product_indexer_t304_active_string_product_id_execution2649_2026-10-16.json`.
- **T-305 hypothesis:** verify equivalent string normalization on the Service route with `filters.Service_ID=" 2048 "`. Expect numeric exact filter 2048, exactly one service, and no upsert.
- **Safety:** explicit `mode=search`; active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; do not publish draft or touch `bale_crm 2`.

## Active checkpoint — T-304 string-valued Product_ID filter (2026-10-16)

- Workflow under test: published active Product Indexer version `38f32a65-5c5e-456c-b565-893d197fc7e6`; draft remains `bd050675-c316-4084-aebf-480bf446ae15`. Main `bale_crm 2` is out of execution scope.
- **T-304 hypothesis:** CRM-originated numeric IDs may arrive as strings with surrounding whitespace. The active search loader should trim/coerce `filters.Product_ID=" 1015 "` to numeric `1015`, Qdrant should return exactly Product_ID=1015, and HTTP Qdrant1 PUT/upsert must not execute.
- Input: `mode=search`, `domain=product`, query `فیلتر روغن مناسب پژو 405 کدام است؟`, filters `{Product_ID:" 1015 "}`.
- Acceptance: Loader emits operation=search and numeric `metadata.Product_ID` exact match 1015; one result ID 1015; parser count=1; Qdrant1 absent from runData; workflow definitions/version states unchanged.
- Safety: no index mode, no writes, no publishing/activation, no main workflow execution or edits, no messages.
## Latest checkpoint — T-297–T-303 active Product Indexer verification (2026-10-16)

- **T-297 / Execution 2642 — PASS (active version, Product):** explicit `mode=search`, exact `Car="پژو 206"`, price 1,000,000–1,400,000; IDs 1001/1006/1005 returned within bounds, `HTTP Qdrant1` absent. The initial tool call timed out, but exact recent-execution search found Execution 2642; it was inspected once and not retried.
- **T-298 / Execution 2643 — PASS (expected rejection, active version):** whitespace-only query rejected by `Default Data Loader1` before HTTP.
- **T-299 / Execution 2644 — PASS (expected rejection, active version):** unsupported `policy_catalog` domain rejected before HTTP.
- **T-300 / Execution 2645 — PASS (active version, Service):** exact car filter returned 10 services; Service_ID=2048 ranked #1/10, all returned cars matched Peugeot 206, no upsert.
- **T-301 / Execution 2646 — PASS (active version, Product_ID):** exact ID 1015 returned one record; no upsert.
- **T-302 / Execution 2647 — PASS (active version, Service_ID):** exact ID 2048 returned one record; no upsert.
- **T-303 / Execution 2648 — PASS (expected rejection, active version):** invalid numeric price filter rejected at Loader before HTTP.
- Product Indexer draft `bd050675-c316-4084-aebf-480bf446ae15` and active `38f32a65-5c5e-456c-b565-893d197fc7e6` differ in four shared-node parameter sets, two draft-only validator nodes, and graph edges. Draft also changes `HTTP Qdrant1` PUT URL/body. **Do not publish the entire draft** to deploy only the T-295 regex fix. The active loader defaults to `index` when mode/operation is absent; no such request was tested.
- Main `bale_crm 2` remains unchanged at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes; TEMP nodes disabled. No indexing/upsert, writes, activation/publication, or messages occurred.

## Latest checkpoint — T-294–T-296 numeric normalization regression and draft safety (2026-10-16)

- **T-294 / Execution 2638 — PASS (numeric normalization scope):** Persian digits plus Persian thousands separators normalized to numeric price bounds `gte=1000000`, `lte=1400000`; search returned Product IDs 1001/1006/1005 with prices within bounds. Query relevance was not the assertion.
- **T-295 / Execution 2639 — diagnostic FAIL retained; Execution 2640 — corrective PASS:** Latin numbers grouped with spaces were initially rejected before HTTP nodes. One regex-only change in `Default Data Loader1` fixed the same input; the loader emitted the same numeric range, search returned three in-range records, and `HTTP Qdrant1` was absent from runData.
- **T-296 / Execution 2641 — PASS (numeric normalization scope):** Comma-grouped Latin numbers also normalized to the same bounds; three in-range records returned; Qdrant upsert did not run.
- Product Indexer draft now is `bd050675-c316-4084-aebf-480bf446ae15`; active version remains `38f32a65-5c5e-456c-b565-893d197fc7e6`. **The fix is draft-only.** A read-only comparison found 6 changed node entries and a different connection graph between draft and active versions; do not publish the whole draft to apply this single fix.
- Main `bale_crm 2` is still inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, 72 nodes, TEMP test nodes disabled. No main workflow changes, source writes, CRM writes, Qdrant point writes, or messages.
- Evidence: prepatch snapshot `backups/product_indexer_t295_numeric_whitespace_prepatch_2026-10-16.json`; test artifacts for T-292 through T-296 are under `backups/*t292*...` through `backups/*t296*...`.

## Active operation — T-295 numeric filter whitespace correction (2026-10-16)

- **PREPATCH SNAPSHOT COMMITTED:** `backups/product_indexer_t295_numeric_whitespace_prepatch_2026-10-16.json`.
- Product Indexer `HWl3w4iMas70Owsq`: draft `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`; active version `38f32a65-5c5e-456c-b565-893d197fc7e6`.
- T-294 / Execution 2638 passed Persian digits and Persian thousands separators; T-295 / Execution 2639 diagnosed a failure for Latin digits separated by spaces. The failure occurred in `Default Data Loader1` before any HTTP node ran.
- **One-change hypothesis:** the numeric parser's separator regex contains an over-escaped whitespace token. Change only that regex, keeping the other 320 code lines and graph connections unchanged.
- **Acceptance:** same T-295 input must emit `operation=search` and numeric Qdrant range `gte=1000000`, `lte=1400000`; query/search completes; `HTTP Qdrant1` is absent from runData; Product Indexer `activeVersionId` unchanged; main `bale_crm 2` untouched.
- **Scope:** do not publish/activate, use index mode, execute PUT/upsert, write Sheets/CRM/Qdrant, or send messages.

# Session Continuity Protocol — ادامهٔ پروژه بدون مدیر مرکزی

## Latest checkpoint — T-162 Planner-to-Response-Guard synthetic integration passed; generic lookup route remains unresolved (2026-10-13)

- **User scope:** `bale_crm` is the legacy workflow and is out of scope. Continue only on `bale_crm 2` / `5JoiNHqrA5YFLnYS`.
- **Current verified live state:** version `b29fb47e-9350-4f73-ae3d-7d012cd06ed9`, updatedAt `2026-10-13T10:12:52.708Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-162 / Execution 2454 — PASS WITH LIMITATIONS:** synthetic request `قیمت دفتر طراحی A3 چنده؟` passed through Planner Agent, Task Generator Agent, relation-filter enforcement, CRM Dependency Check, Build Final Tasks, Switch, Knowledge Builder, answer context, Strategy, Writer and Response Guard. Lookup result was mocked with `SYNTH-T162-P1`, Price=89000, unit تومان. Final response was `قیمت دفتر طراحی A3 برابر با 89,000 تومان است.`; Strategy/Writer status `complete`, Guard `passed`, exact evidence ID/fields preserved.
- **Isolation:** no Product/Service/CRM Lookup subworkflow, live search gateway, Sheets, CRM/Qdrant I/O, or sending node executed. Groq LLM nodes did execute. The test began at a synthetic fixture entering Planner and therefore does not count as one runtime execution from Validator/Parser/If through Guard; T-159 separately validated Validator→Parser→Merge2→If.
- **Cleanup/read-back PASS:** TEMP Caller Test Trigger/Input are disabled; original test-input code and route to Identify Business restored; Skip Product Evidence code/route restored; Merge has its original 3 inputs; all original Lookup-to-Merge and Switch routes restored; temporary test edges absent; Response Guard remains disconnected from any sender. No publish/activate.
- **Confirmed generic-routing gap:** Switch output index 3 is conditioned on `technical_specs` but has no outgoing connection. Generic domains such as `workspace` also have no matching route. Existing Product Lookup and Service Lookup workflows use fixed category-specific endpoints/output keys; no generic lookup workflow/interface is established in the current workflow inventory. Do not wire other domains to Product Lookup by assumption.
- **T-162 artifacts:** `backups/bale_crm_2_t162_planner_to_guard_pretest_2026-10-13.json`; `backups/bale_crm_2_t162_planner_to_guard_execution2454_postcleanup_2026-10-13.json`.
- **Next action:** establish a source-driven generic lookup/gateway contract or provide a supported endpoint/schema. Until that exists, add a fail-closed path for unsupported domains rather than letting them disappear at Switch. Input-channel and final-sender wiring remain deferred.

## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)

- **Scope correction from user:** `bale_crm` / `AmF6qbmcUcx46BqE` is a legacy workflow and is explicitly out of scope. Do not request MCP access to it, inspect it, activate it or publish it. All remaining work is on `bale_crm 2` / `5JoiNHqrA5YFLnYS`.
- **Current live target read-back:** version `263c2b57-d714-43ec-8785-77b82abf85f0`, updatedAt `2026-10-13T09:03:21.987Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`. TEMP Caller Test Trigger/Input remain disabled; Response Guard has no outgoing connection, as final sending is deferred. No workflow mutation/execution occurred during T-161.
- **Answer-generation subgraph evidence:** T-158 synthetic regression suite passed mixed-domain response (Execution 2449, 25/25) and missing requested field (Execution 2451, 17/17). Execution 2450 passed the truncated-product assertions (25/25) with the expected `partial` answer and `review_required` Guard for incomplete coverage. This validates key answer-layer behaviors; it does not prove the full upstream runtime path.
- **T-159 validator tests:** Execution 2452 passed the direct-reply decision; Execution 2453 passed the planner decision through Request Validator → Parse Validator Output → Merge2 → If. Both intentionally stopped before Planner Agent/retrieval.
- **T-161 static graph result:** a graph path exists from Request Validator through the answer nodes to Response Guard, and a graph path exists from If via planner/task construction and the Product Lookup branch to Response Guard. This was a topology/read-only check, not an end-to-end execution.
- **Confirmed routing gap:** Switch has a `technical_specs` condition at output index 3, but output 3 has no outgoing main connection. Build Final Tasks can set `execution_route=technical_specs`; Knowledge Builder also declares `technical_specs`, but the route has no lookup target. Do not guess-connect it to Product Lookup. Other configured generic domains also need an explicit routing contract before generic end-to-end claims.
- **T-161 audit record:** `backups/bale_crm_2_t161_readonly_scope_and_routing_audit_2026-10-13.json`.
- **Safety:** no Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publishing, activating, or workflow edits during T-161.
- **Next action:** continue only on `bale_crm 2`. Define and test the lookup contract for `technical_specs` and any intended generic domains before changing routing; then run a synthetic planner-to-Response-Guard validation with lookup outputs mocked. Keep real input-channel and sender wiring deferred.

## Historical checkpoint — T-160 read-only currency and entrypoint audit (2026-10-13)

- **Latest live target workflow:** bale_crm 2 / 5JoiNHqrA5YFLnYS, version 263c2b57-d714-43ec-8785-77b82abf85f0, updatedAt 2026-10-13T09:03:21.987Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- **T-159 remains verified:** permanent edge Request Validator output 0 → Parse Validator Output input 0 is present. Executions 2452 and 2453 passed isolated direct_reply and planner decision branches; neither ran Planner Agent, retrieval or external paths. Both TEMP nodes are disabled, original TEMP input code/route restored, and final post-cleanup snapshots are recorded.
- **Currency fallback audit:** historical Execution 2287 output from Load Business Profile did not contain a price_currency_unit key. Build Business Profile added تومان through the A001-only fallback. T-088 report says the fallback was explicitly approved for the pilot and Business_Config_Master was not written. Removing it now would regress the existing A001 pilot path; do not remove it until an authoritative config/schema change establishes the explicit field and value. The live Sheet was not read or changed during T-160.
- **Production entrypoint audit:** workflow search returned another candidate named bale_crm (ID AmF6qbmcUcx46BqE, inactive, triggerCount=1), but get_workflow_details was denied because that workflow is not available in MCP. It is not proven to call bale_crm 2. The target workflow itself has zero triggers, and no normal production entrypoint is verified.
- **T-160 report:** backups/bale_crm_2_t160_readonly_currency_and_entrypoint_audit_2026-10-13.json.
- **Safety:** no T-160 workflow mutation or execution; no live Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publication or activation.
- **Next action (superseded by T-161):** the user clarified that `bale_crm` is a legacy workflow and out of scope. Do not request or enable MCP access to it; continue only on `bale_crm 2`. Keep the A001 currency fallback unchanged pending authoritative configuration evidence.

## Historical checkpoint — T-159 validator/parser edge repair and isolated branch tests (2026-10-13)

- The missing edge Request Validator → Parse Validator Output was added after a successful synthetic test. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If.
- Only the single permanent connection was added. Final read-back found no node parameter changes, both TEMP nodes disabled and restored, permanent edge retained, workflow inactive/unpublished, and no live retrieval/integrations executed.
- Snapshots: backups/bale_crm_2_t159_validator_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_execution2452_precleanup_2026-10-13.json / backups/bale_crm_2_t159_execution2452_postcleanup_2026-10-13.json; backups/bale_crm_2_t159_validator_edge_postpatch_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_execution2453_precleanup_2026-10-13.json / backups/bale_crm_2_t159_planner_branch_execution2453_postcleanup_2026-10-13.json

## Historical checkpoint — T-157 / requested-field completeness and regressions (Executions 2446–2448, 2026-10-13)

- Execution 2446 passed all 15 missing-field assertions: absent `Instructor_Name` stayed unresolved, no name was invented, exact evidence was retained, Guard passed.
- T-157-R1 Execution 2447 answered workspace rate + course-session open seats with the correct field units and exact final evidence; Guard passed. Limitation: Strategy's top-level `evidence` was empty, although `sections_to_cover[].evidence_record_ids` was correct.
- T-157-R2 Execution 2448 preserved the T-142 partial/truncated contract through Writer/Guard. Limitation: Strategy `selected_product_ids` had one typo (`SYNTH-PROD-A4-R4`); sections/evidence/Writer/Guard used the correct ID.
- Post-cleanup workflow checkpoint: version `d35dcd1b-991d-46ce-bb3c-550d1a6f335c`, inactive/unpublished, 71 nodes, zero triggers, TEMP disabled/restored and Guard disconnected. Fresh n8n reads now fail intermittently; verify before further edits.
- Snapshots: `backups/bale_crm_2_t157_strategy_field_completeness_prepatch_2026-10-13.json`, `backups/bale_crm_2_t157_strategy_field_completeness_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_precleanup_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_mixed_domain_execution2447_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_product_coverage_execution2448_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-156 / generic missing-field baseline (Execution 2445, 2026-10-13)

- Before T-157, Writer correctly abstained from inventing an absent `Instructor_Name`, but Strategy incorrectly returned `answer_status=complete` with no unresolved request. Execution 2445 otherwise preserved the domain/record, used the exact evidence ID and passed Guard.
- T-157 added requested-field completeness handling in Strategy and fixed the status/unresolved-request contract. Snapshots: `backups/bale_crm_2_t156_course_session_missing_field_preflight_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_precleanup_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_postcleanup_2026-10-13.json`.


## Historical checkpoint — T-152 / generic field semantics and units (Executions 2439–2440, 2026-10-13)

- **Live workflow after cleanup:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `2d7cfb20-a458-45b1-9888-0a7a9ab9224f`, updatedAt `2026-10-13T05:44:11.619Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-152 one-node change:** appended a generic field-semantics/unit rule only to `Response Writer Agent.options.systemMessage`. Field-specific units/measurement basis from `domain_catalog`, `data_dictionary`, `field_semantics` or domain definition take precedence over a general currency unit. No domain/field name is hardcoded in the rule; source/evidence identity remains required.
- **Workspace Execution 2439 — semantic-unit PASS:** the synthetic `workspace` record and business field definition reached Writer. Writer emitted `نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است.`; Guard accepted the `workspace / SYNTH-WS-R1 / Hourly_Rate` evidence, with no `evidence_id_not_found`. A test assertion initially failed only because it expected `250,000` punctuation while the model output `250000`; the snapshot assertion was corrected to accept both formats. The full configured unit `تومان در ساعت` was present.
- **T-152-R / Execution 2440 product regression — PASS WITH LIMITATIONS:** partial/truncated metadata remained (6 matching / 5 included / 1 omitted), CRM asked no unrelated question, Product Evidence and Strategy carried `incomplete_coverage`/partial, and Guard disclosed incomplete coverage and used `review_required`. However, Writer produced an incorrect record ID `SYNTH-PROD-A5-R5` instead of the supported `SYNTH-PROD-A3-R5`; Guard correctly rejected that ID with `evidence_id_not_found`. The omitted R6 record was not invented. This is a Writer evidence-copying failure, not a Guard failure.
- **Cleanup/read-back PASS:** TEMP nodes disabled, original input code and route to `Identify Business` restored, Response Guard disconnected; inactive/unpublished, 71 nodes, zero triggers. No live retrieval/Sheets/CRM/Qdrant I/O or outbound messages. Legacy `DISCONNECTED_NODE` warnings untouched.
- **Next T-153:** one-node generic Writer evidence-integrity rule: copy record IDs and field names exactly from Strategy/source evidence; never synthesize, normalize or regenerate IDs from names. Test workspace and T-142 regression. Preserve field-semantics rule; do not change Guard in this step.
- **Snapshots:** `backups/bale_crm_2_t152_writer_field_semantics_prepatch_2026-10-13.json`, `backups/bale_crm_2_t152_writer_field_semantics_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t152_workspace_execution2439_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-151 / generic Guard evidence-ID validation (Executions 2437–2438, 2026-10-13)

- Guard now validates IDs in generic domain records using business-configured primary-key metadata or a generic `_ID`/ending-`id` convention. Workspace evidence was accepted and Guard returned passed; writer omitted `در ساعت` at this stage. T-142 regression kept coverage partial/disclosed and review_required; Writer's diagnostic array was inconsistently missing `incomplete_coverage` in one run.
- Snapshots: `backups/bale_crm_2_t151_generic_guard_evidence_ids_prepatch_2026-10-13.json`, `backups/bale_crm_2_t151_generic_guard_evidence_ids_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-150 / generic Writer handoff (Executions 2435–2436, 2026-10-13)

- Writer Context forwarded generic source records/field definitions; on the workspace fixture, Writer produced the correct per-hour rate but Guard initially rejected the domain ID. T-151 fixed generic ID validation. T-142 regression passed 11/11 checks.
- Snapshots are listed in `backups/bale_crm_2_t150_*` and SESSION_LOG.md.

## Historical checkpoint — T-149 / generic planning data contract (Executions 2433–2434, 2026-10-13)

- Planning context v0.2.0 carries `source_data/generic-source-data/1.0.0`. Strategy selected workspace record/field; Writer initially lacked generic source data. T-150 fixed this handoff; T-149-R product regression passed 12/12 checks.

## Historical checkpoint — T-148 / generic answer-context adapter (Executions 2431–2432, 2026-10-13)

- Build Answer Context dynamically preserved requested-domain records/coverage and business field metadata; workspace adapter check passed. Product regression passed with limitations (12/13 checks).

## Historical checkpoint — T-147 / new-domain baseline FAIL (Execution 2430, 2026-10-13)

- Original context adapter dropped synthetic `workspace` domain, its `Hourly_Rate=250000` record and `domain_catalog` definition. T-148 repaired adapter loss; downstream typed evidence remained.

## Historical checkpoint — T-146 / read-only genericity audit (2026-10-13)

- Fixed domains/fields and Product/Service-only branches existed across context, evidence agents, planning, Strategy, Writer Context and Guard. Snapshot: `backups/bale_crm_2_t146_business_agnosticity_readonly_audit_2026-10-13.json`.

## Historical checkpoint — T-145 / incomplete source coverage (Execution 2429, 2026-10-13)

- Strategy correctly emits `partial` and `incomplete_coverage` for truncated evidence; 10/10 targeted assertions passed.

## Historical checkpoint — T-144 / CRM question suppression (Execution 2428, 2026-10-13)

- CRM returns `ask_now=null` and `resolved_questions=[]` when a direct factual lookup is partial/truncated.

## Historical checkpoint — T-143 / Execution 2427 (2026-10-13)

- Live read-back: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, version `8ed62fa0-0641-48c9-af91-cbe1eeed004b`, updatedAt `2026-10-13T04:14:22.835Z`, 71 nodes, inactive/unpublished, zero triggers.
- Execution 2426 initially stopped at `Customer State & Style Analyst` on a Groq HTTPS/TLS connection error. An unchanged retry of the exact synthetic fixture succeeded as Execution 2427 and reached Response Guard.
- Product Evidence output **passed the targeted coverage contract**: result_count=6, included_count=5, truncated=true, retrieval_status=partial; an explicit 5-of-6/one-omitted limitation and `incomplete_coverage` were returned. No omitted-record facts were invented.
- The **end-to-end answer contract failed**: CRM still asked brand; Strategy marked the answer complete despite incomplete coverage; Writer/Guard disclosed partial results but left price covered with no unresolved request. Guard status is `review_required`.
- Cleanup/read-back PASS: TEMP nodes disabled, original input code/route restored, Response Guard disconnected; workflow inactive/unpublished, 71 nodes; CRM T-137/T-140 and Product Evidence T-139/T-143 rules retained.
- Historical next action: T-144 is complete for its targeted CRM criterion. T-145 Strategy-only coverage handling is next.
- Snapshots: `backups/bale_crm_2_t143_retry_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_retry2_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_execution2426_agent_error_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_result_precleanup_2026-10-13.json`, and `backups/bale_crm_2_t143_execution2427_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-143 initial attempt blocked before start (2026-10-12)

- **Live read-back:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-143 status: BLOCKED.** The manual execution request was blocked before start, returned no Execution ID, and produced no result. Do not label it PASS or FAIL.
- **Safety read-back:** TEMP Trigger/Input disabled; TEMP Input code restored and routed to `Identify Business`; Response Guard has no outgoing connection. Product Evidence T-139/T-143 rules and CRM T-137/T-140 rules are present in the live draft.
- **Immediate next action:** no more prompt/node changes. Replay only the exact synthetic T-142 fixture after manual execution is permitted; never use another test method to bypass the execution safety block. If still blocked, preserve BLOCKED and stop testing.
- Snapshots: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`, `backups/bale_crm_2_t143_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t143_product_evidence_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`.

## Previous checkpoint — T-142 / Execution 2425; truncated product coverage — PASS WITH LIMITATIONS (2026-10-12)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`, 71 nodes, inactive/unpublished, triggerCount=0. T-143 coverage rule is patched but its run was blocked before starting; TEMP has been restored/disabled and Response Guard remains disconnected.
- **T-142 / Execution 2425 — PASS WITH LIMITATIONS for Guard disclosure; FAIL for upstream agent contract.** Evidence reported six result IDs/five included/truncated, but no limitation/reason code; CRM asked brand and Strategy/Writer marked complete. Guard added incomplete-results disclosure and returned `review_required`. No omitted-row price was invented.
- Snapshots: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`; `backups/bale_crm_2_t142_execution2425_postcleanup_2026-10-12.json`.

- **T-141 / Execution 2424 — PASS, 12/12 checks.** Replayed the stored T-134 single-record fixture without any prompt/node changes: one `SYNTH-PROD-A3` row, Price=89000, complete/success product retrieval, currency تومان, no open customer questions. CRM `ask_now=null`, `resolved_questions=[]`; Product Evidence had no conflict code; Strategy/Writer returned «قیمت دفتر طراحی A3 برابر با 89000 تومان است.» as `complete`, `covered_requests=["price"]`, unresolved empty; Guard passed and `crm_updates.resolved_questions=[]`. This confirms the CRM and conflict-rule patches did not regress the ordinary single-record price path.
- T-141 snapshots: `backups/bale_crm_2_t141_single_record_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t141_execution2424_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-140 / Execution 2423 — PASS, 11/11 checks.** Only `CRM Question Prioritizer.options.systemMessage` changed; exact T-138 conflicting-price fixture replayed with `customer.context.open_questions=[]`. CRM returned `ask_now=null` and `resolved_questions=[]`; Product Evidence retained `requested_field_conflict` and both Price values; Strategy/Writer left the price unresolved with `answer_status=partial` and `covered_requests=[]`; Guard `crm_updates.resolved_questions=[]`. No brand question, no false CRM resolution, no external retrieval/CRM write/send node.
- T-140 snapshots: `backups/bale_crm_2_t140_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t140_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t140_execution2423_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-139 / Execution 2422 — PASS WITH LIMITATIONS.** Only `Product Evidence Analyst.options.systemMessage` was patched and the exact T-138 envelope replayed (Price=89000 vs 92000, distinct IDs, same requested name, successful retrieval, no brand preference). Product Evidence preserved both IDs/values, set a specific `limitations` entry and `reason_codes=["requested_field_conflict"]`, keeping `retrieval_status="success"`. Strategy marked price unresolved and Writer/Guard returned a partial response explaining the conflict without marking price covered. However, CRM Question Prioritizer still emitted `resolved_questions=[{field_key:"price",answer_value:"89000"...}]`; Guard carried this stale value into `crm_updates.resolved_questions` while reporting `passed`. No CRM write occurred. This cross-agent CRM-update contract defect remains open.
- T-139 snapshots: `backups/bale_crm_2_t139_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t139_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t139_execution2422_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-138 / Execution 2421 — FAIL for conflict handling.** With the T-137 prompt override active, the two distinct-ID candidates had the same name but Price=89000 vs 92000, Brand=null and explicit no-brand preference. CRM correctly returned `ask_now=null`; however, it recorded `resolved_questions=[{field_key:"price",answer_value:"89000",source:"source_records"}]`. Product Evidence emitted both values with `limitations=[]` and `reason_codes=[]`; Strategy marked complete/no unresolved; Writer/Guard returned «89,000 تومان یا 92,000 تومان» as a complete answer and Guard `passed`. No price was invented, but the requested field conflict was not represented and the response contract incorrectly treated it as covered.
- T-138 snapshots: `backups/bale_crm_2_t138_conflicting_prices_preflight_2026-10-12.json` and `backups/bale_crm_2_t138_execution2421_postcleanup_2026-10-12.json` (post-cleanup snapshot re-read and JSON-validated).
- **T-137 / Execution 2420 — PASS, 10/10 acceptance checks.** Applied one change only: appended a strict override to `CRM Question Prioritizer.options.systemMessage`, then replayed the exact T-136 synthetic envelope unchanged (two same-name candidates, IDs `SYNTH-PROD-A3` and `SYNTH-PROD-A3-B`, both `Price=89000`, `Brand=null`, explicit no-brand preference, complete retrieval). CRM returned `ask_now=null`; Strategy chose `answer` with `ask_question=null`; Writer/Guard answered `قیمت دفتر طراحی A3 برابر با 89000 تومان است.` with `covered_requests=["price"]`, no unresolved fields, no brand question, Guard `passed`. Product Evidence still reported `Size not supplied in the product record`, but it did not block the requested Price. No external retrieval or send nodes executed.
- T-137 snapshots: `backups/bale_crm_2_t137_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t137_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t137_execution2420_postcleanup_2026-10-12.json` (post-cleanup snapshot reread and JSON-validated).
- **T-136 / Execution 2419 — FAIL.** Two same-name candidates had distinct IDs (`SYNTH-PROD-A3`, `SYNTH-PROD-A3-B`), both Price=89000, Brand=null, successful/complete retrieval, and explicit no-brand preference. CRM Question Prioritizer asked brand with `reason_codes=["disambiguation_needed"]`; Product Evidence listed both source facts but no limitations/reason codes. Strategy set `objective=clarify`, Writer returned only the brand question and `unresolved_requests=["price"]`; Guard reported `passed` despite `evidence.fields=[]` and the raw unresolved key. This shows the defect is not specific to duplicate IDs or contradictory prices: the multi-candidate path suppresses an answerable factual price.
- T-136 snapshots: `backups/bale_crm_2_t136_distinct_product_ids_preflight_2026-10-12.json` and `backups/bale_crm_2_t136_execution2419_postcleanup_2026-10-12.json` (re-read and JSON-validated).
- **T-135 / Execution 2418 — FAIL for question suppression.** Replayed T-133-R1 with the same two duplicate-identity product rows, both `Price=89000`, `Inventory=4`, `Brand=null`, successful/complete retrieval, and explicit no-brand preference. Only the second row's Price changed (92000→89000). CRM Question Prioritizer still asked which brand the customer prefers; Product Evidence still returned `limitations=[]` / `reason_codes=[]`; Strategy carried the question; Writer supplied the grounded 89000 price plus the unrelated question; Guard changed status to `clarification_required` but still reported `passed`. The price itself remained source-backed and no extra amount was invented.
- T-135 snapshots: `backups/bale_crm_2_t135_consistent_duplicate_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t135_execution2418_postcleanup_2026-10-12.json` (re-read, valid JSON).
- **T-129 / Execution 2410 — PASS, 11 checks.** Correct per-product price attribution and no duplicate generic `product_price` when an item-specific missing-price request already represents the missing row.
- **T-133 / Execution 2415 — FAIL; controlled retest T-133-R1 / Execution 2416 — FAIL.** Synthetic Product_ID `SYNTH-PROD-A3` had two returned source rows with Prices 89000 and 92000 and no precedence metadata. Product Evidence emitted both candidates but `limitations=[]` and `reason_codes=[]`; Strategy marked the price request `complete` with `unresolved_requests=[]`, while CRM Question Prioritizer asked about brand. In the controlled retest, only `customer.context.preferences.brand_preference` changed to “none”; the same brand question persisted. Writer/Guard returned only the unrelated brand question; in 2416, unresolved was raw `price`, and Guard still reported `passed`. No price was invented, but the conflict was not represented and the price request was not answered.
- T-133 snapshots: `backups/bale_crm_2_t133_conflicting_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_execution2415_postcleanup_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_execution2416_postcleanup_2026-10-12.json`.
- **T-134 / Execution 2417 — PASS, 7/7 checks.** One synthetic source row (`SYNTH-PROD-A3`, `Price=89000`, `Inventory=4`, configured unit تومان), product retrieval `success`/complete, direct request «قیمت دفتر طراحی A3 چنده؟», customer preferences contained language only and no brand preference. CRM Question Prioritizer returned `ask_now=null`; Strategy had no question and marked complete; Writer/Guard replied «قیمت دفتر طراحی A3 89,000 تومان است.»; `covered_requests=["price"]`, unresolved empty, Guard `passed`. No real retrieval or send nodes executed; no prompts/nodes were patched.
- T-134 snapshots: `backups/bale_crm_2_t134_preflight_2026-10-12.json` and `backups/bale_crm_2_t134_execution2417_postcleanup_2026-10-12.json` (the latter re-read and JSON-validated; safety checks all true).
- **T-130-SP / Execution 2414 — PASS, 9/9 checks.** Stored synthetic T-120 single-product case: retrieval `partial`, one matching `SYNTH-PROD-A3` record with `Price=null`. Writer marked the truthful no-price reply `complete` and `price_inquiry` covered; Guard correctly normalized to `unable_to_verify`, `covered_requests=[]`, one standard unresolved `product_price`, and `guard.status=review_required`. No amount/currency was invented; no unrelated question; T-129 item-specific branch did not activate. Only answer-layer nodes ran.
- Snapshots: `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json` (verified pretest baseline) and `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json` (verified post-cleanup state).
- **T-130 / Execution 2412 — PASS, 13 checks after Guard correction.** Two products with complementary missing Price/Inventory fields: known notebook price and pen inventory remained correctly attributed; only notebook Inventory and pen Price remained unresolved; no generic price/availability duplicates.
- **T-131 / Execution 2413 — PASS, 11 checks.** Exact model G2 had Price=null; similar but distinct G2 Pro had Price=45000. Answer did not assign G2 Pro's price to G2; it explicitly labeled the similar variant's price. Exact G2 price remained unresolved.
- **T-132 — READ-ONLY STRUCTURAL AUDIT; HIGH-SEVERITY DISCONNECTION FOUND.** `Request Validator` has inbound connections but no outgoing edge. `Parse Validator Output` has no incoming edge but feeds `Merge2` input 1. Parser code reads `$input.first().json.output` and validates Request Validator's action/reason. `Merge2` is `combineByPosition`, input 0 from `Merge1`, input 1 from the disconnected parser. The current graph cannot deliver the validator result to the parser, so the validation decision/merge path is likely broken. This is a confirmed graph disconnection; impact on full execution is strongly indicated but not yet live-tested end-to-end.
- **Historical repair candidate (not applied at the T-132 checkpoint; resolved in T-159):** one main connection `Request Validator` → `Parse Validator Output`. T-159 added this single edge after the synthetic branch test passed. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If, with downstream Planner/retrieval paths isolated. Final read-back confirmed one permanent edge added, no node parameter changes, workflow inactive/unpublished, and TEMP cleanup. Full planner/retrieval end-to-end and a production entrypoint remain unverified.
- **Other structural notes:** `Edit Fields` has no inbound connection and contains a hard-coded test message; it appears to be a legacy/manual test source but is not classified conclusively. The only trigger node in this workflow is the disabled TEMP Caller Test Trigger; no normal webhook/chat/execute-workflow trigger was found. The workflow is not verified as independently triggerable/production-ready. Do not delete/reconnect these nodes blindly.
- T-132 evidence snapshot: `backups/bale_crm_2_t132_graph_audit_2026-10-12.json`. T-131 snapshots: `backups/bale_crm_2_t131_preflight_2026-10-12.json`, `backups/bale_crm_2_t131_execution2413_precleanup_2026-10-12.json`, `backups/bale_crm_2_t131_patch_postcleanup_2026-10-12.json`.
- **Architecture status:** not proven complete or insufficient. Guard contract defects were locally corrected; one exact-vs-similar case passed. The validator graph disconnection is a separate structural issue and should be resolved before relying on full-path answer-system tests. Keep workflow inactive/unpublished; no real data writes, sender path, or outbound messages.
- **Historical next action at that checkpoint, superseded by Execution 2427:** the exact fixture reached Product Evidence; its new limitation/reason code passed, while CRM and Strategy downstream behavior still failed. See the latest checkpoint above.
## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets

- Finish validating the answer-generation system in `bale_crm 2` before resuming sender work. Do not inspect, enable, connect, or test a sender path now.
- Leave Google Sheets/Qdrant data and configuration untouched; no CRM writeback. Use synthetic answer-layer envelopes for focused tests.
- Current state after T-142 cleanup: version `e051aa75-1012-4689-9a2a-05564b20e86f`, updatedAt `2026-10-12T16:57:28.133Z`; inactive/unpublished, 71 nodes, zero triggers; TEMP disabled, original input code/route restored, Response Guard disconnected.
- Latest results: T-124 disclosure refinement PASS; T-125 revealed a prompt-level unnecessary-question defect; T-126 full-retrieval control confirmed the trigger condition; T-127 passed after adding a service factual-query rule to CRM Question Prioritizer.
- Do not claim full coverage or assume six agents are sufficient. Distinguish prompt/node/data-contract/orchestration defects from a demonstrated architectural limitation.
- Follow `N8N_TOOL_OUTPUT_EFFICIENCY.md`: selected fields only, bounded execution output and compact read-back.

## Latest checkpoint — T-096 closed; answer-system acceptance continues

- Execution 2359 completed successfully from a synthetic `retrieval-aggregation/1.0.0` envelope, with product retrieval success and required service retrieval error.
- Verdict: **PASS WITH LIMITATIONS** for mixed-domain error disclosure. Product_ID 1016 facts and 3,200,000 تومان / inventory 5 were retained; service stayed error with zero candidates; answer status partial, service cost unresolved, Guard review_required. The Guard's generic disclosure includes an extra availability/booking phrase, noted for possible later targeted specificity work.
- Latest live main workflow: `bale_crm 2`, `5JoiNHqrA5YFLnYS`, version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller Test Trigger/Input are disabled; original TEMP input code and TEMP Input -> Identify Business connection are restored; Response Guard has no outgoing connection.
- No live Sheets/CRM/Qdrant retrieval or writes; no publish/activation or outbound message. The backup `backups/bale_crm_2_t096_preflight_2026-10-11.json` is a limited snapshot, not a full workflow export.
- Next logical candidate, not started: T-097 — test follow-up «قیمتش؟» in the answer layer using a static recent-turn context and synthetic evidence. Distinct from T-080 query-builder follow-up. Continue one scenario per turn and preserve all safety boundaries.




## Historical summary — T-102 to T-118 Answer System acceptance; superseded by T-120 checkpoint

- T-102 / 2369 — diagnostic FAIL: unpunctuated product question caused an unnecessary store question and false missing-inventory issue.
- T-103 / 2370 — diagnostic FAIL: unnecessary brand clarification.
- T-104 / 2371 — PASS for tested unpunctuated Persian product request after source-fact/conjunction handling.
- T-105 / 2372 — PASS WITH LIMITATION: greeting classified direct_reply/casual_message; Request Validator output is disconnected, so no downstream reply was delivered.
- T-106 / 2373 — diagnostic FAIL for optional brand/package questions; T-106 / 2374 — PASS after factual-query policy.
- T-107 / 2375 — PASS service cost+duration with request-specific record selection.
- T-108 / 2376 — diagnostic wrong complete status; T-108 / 2377 — PASS after missing-duration Guard correction.
- T-109 / 2378 — PASS positive service availability without booking intent.
- T-110 / 2380–2382 — diagnostic Guard failures; T-110 / 2383 — PASS negative availability attribution; T-111 / 2384 — PASS positive control.
- T-112 / 2385 — PASS adversarial unsupported availability claim removed; Guard synthesized truthful missing-field disclosure and avoided a greeting fallback.
- T-113 / 2386 failed due to candidate-price leakage; 2387 duplicated/dangling clarification; 2388 passed with a single question and no candidate prices.
- T-114 / 2389 — PASS generic retail product request for A4 drawing notebook price/inventory, no automotive assumptions.
- T-115 / 2390 — runtime success but response-quality issue: empty lookup wrongly described as unavailable and asked an unnecessary brand question.
- **T-116 / 2394 — PASS.** For product status `empty` and zero records, CRM `ask_now=null`, Strategy set `unable_to_verify` with unresolved `product_availability`, Writer did not claim out-of-stock, and Guard forced exactly one no-match disclosure: «در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.» No follow-up question or duplicate caveat; Guard review_required.
- **T-117 / 2395 → 2396 — PASS after targeted Guard fix.** 2395 was a runtime-success/quality-fail diagnostic; 2396 passes retrieval-error disclosure, unresolved-request handling and Guard review criteria. T-118 / Execution 2397 passed `missing_result` with zero candidates. T-119 / Execution 2399 passed the `partial` + missing-Inventory case; T-120 / Execution 2401 passed the `partial` + missing-Price case after Guard canonicalization. Next proposed case: T-121 for numeric Price without a declared currency unit.
- Current no-match safeguards: CRM/Strategy prohibit questions for product-only empty results; Guard suppresses all current questions, canonicalizes the final reply, clears covered_requests and preserves the unresolved product request.
- **Cleanup LIVE-VERIFIED:** workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `6320cbd8-eab2-4424-aa33-6b592e615675`, updatedAt `2026-10-12T11:22:48.272Z`, 71 nodes, inactive/unpublished, TEMP callers disabled, original input/route restored, Response Guard disconnected, Writer has no test override. No real messages, Sheets/CRM/Qdrant I/O/writes, sender path, activation or publication.
- T-116 snapshots: pre-patch `backups/bale_crm_2_t116_canonical_empty_result_prepatch_2026-10-12.json` (commit `23136cfbc7ab27180a42af2646cb804db2042db3`); post-patch/pretest `backups/bale_crm_2_t116_canonical_empty_result_postpatch_pretest_2026-10-12.json` (commit `0c0057725a10ff6e4934958b1a1f300492303722`); pre-cleanup accepted run `backups/bale_crm_2_t116_execution2394_precleanup_2026-10-12.json` (commit `a0f999ffd36333f8a2f2901bbebf74d3518f887b`).
- **T-117 / Execution 2396 — PASS:** retrieval `error`, zero candidates; final answer disclosed the lookup failure, preserved unresolved `product_availability`, kept `covered_requests=[]`, and Guard returned `review_required`. Execution 2395 is retained as a diagnostic failure that exposed the Guard gap.

## Latest continuation — Groq exact-model smoke passed; send-path access is next (2026-10-11T20:19:34.445Z UTC)

- Execution 2358: synthetic smoke passed with Customer State branch temporarily set to `openai/gpt-oss-120b`, matching main workflow. All six branches returned `OK`; no Sheets or message path. Original 20B model was restored and read back; smoke workflow is inactive/unpublished, 14 nodes.
- Execution 2357 remains T-095 PASS WITH LIMITATIONS: mocked mixed-domain response path reached Response Guard; evidence IDs, coverage, configured تومان prices, no immediate CRM question, and Guard passed.
- Main workflow live-confirmed after cleanup: `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, TEMP caller nodes disabled, Response Guard disconnected.
- User scope: do not touch Sheets until response and send paths have been tested. Existing `bale_crm` sender workflow (ID `AmF6qbmcUcx46BqE`) is inaccessible via MCP (`availableInMCP=false`). Next step: user enables MCP access on its workflow card/settings without activating/publishing, then inspect actual sender and test with mock/test destination. No guessed endpoints and no real messages.


## T-095 completion checkpoint — 2026-10-11T20:14:47.179Z UTC

- Execution 2355: isolated Groq smoke precheck passed; all six synthetic branches returned `OK`. The Customer State branch in that helper uses model 20B, so the main Customer State node's exact 120B credential/model pair remains unproven, although the prior 2349 error was a TLS transport failure before authentication.
- Execution 2356: invalid test-harness route bypassed `Build Answer Context`; it stopped at `Build Response Planning Context` because the node reference had not run. Not an acceptance verdict; route was restored.
- Execution 2357: mixed product+service response-path regression passed with limitations, using saved successful Execution 2321's `retrieval-aggregation/1.0.0` output as input to `Build Answer Context`. No live Sheet/CRM/Qdrant calls. All six agents plus Guard completed; Product ID 1016, service IDs 2001/2002, both retrieval coverages complete, prices 3,200,000 تومان / 250,000 تومان, duration 30 minutes, final answer complete, no unresolved requests, `ask_now=null`, battery-brand question deferred, Guard passed. Projection reduced CURRENT REQUEST serialization from 865 to 442 characters (two tasks to one product task; character count only).
- Read-back after cleanup: main workflow version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0; both TEMP Caller nodes disabled, original service-only TEMP input restored and reconnected to Identify Business; Response Guard has no outgoing/send path. No messages sent and no Sheets/CRM/Qdrant writes.
- User scope: defer Sheets until answer path and send path are tested. Next: inspect existing outbound Bale send path read-only, then test using a safe mock/test destination; do not publish or connect production sending.
## Send-path access blocker — 2026-10-11T20:17:15.475Z UTC

- The main answer workflow `bale_crm 2` has no send node/outgoing send connection and remains inactive/unpublished.
- Existing `bale_crm` workflow `AmF6qbmcUcx46BqE` is `availableInMCP=false`; the n8n server requires MCP access enabled from the workflow card or settings before its graph can be read. It was not activated or published.
- Node search did not identify a dedicated Bale send node; no HTTP endpoint or credential was guessed, and no message was sent.
- Next action: user enables MCP access for `bale_crm` (without activating it); then inspect the existing sender and test on a mock/test destination. Sheets stay deferred until response/send tests are complete.

## Historical checkpoint before executions 2355/2357 — 2026-10-11T18:39:54.117Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection remains applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has current versionId `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), with 71 nodes.
- **EXECUTION_VERIFIED — Execution 2349:** `error`, `2026-10-11T17:42:36.316Z`–`2026-10-11T17:43:58.834Z`; `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard.
- **EXECUTION_VERIFIED — Execution 2354:** `error`, `2026-10-11T18:36:00.819Z`–`2026-10-11T18:36:28.842Z`; `Load Business Profile` failed with `The connection to the server was closed unexpectedly, perhaps it is offline.` before Product Evidence Analyst or Response Guard.
- **OFFLINE STRUCTURAL CHECK:** existing `Build Answer Context` input from Execution 2349 had two request tasks (product + service). Applying the exact projection logic to that saved payload retains `message`, `requested_domains=["product","service"]`, and one product task (domain/role/type/mission/filters), omitting the service task. Serialized request projection decreased from 798 to 386 characters. This is an offline evaluation of existing data, not an invocation of Product Evidence Analyst and not a regression PASS.
- **Credential diagnosis limit:** a read-only credential inventory found Google Sheets and Groq credential records, but the workflow details do not expose a reliable mapping from these nodes to exact credential IDs, and the tools available here do not confirm credential authentication/connectivity. No credentials were modified.
- **Result:** T-095 remains **BLOCKED/INCONCLUSIVE** — there is evidence the expression performs the intended structural projection, but no successful live run reached Product Evidence Analyst or Response Guard. Do not call it PASS/FAIL and do not start a third workflow execution before independently verifying the upstream connections.
- **LIVE_VERIFIED restoration:** TEMP Caller Test Trigger and TEMP Caller Test Input are both `disabled=true`; TEMP input is restored to the service-only request `تعویض روغن موتور برای پژو 206`. Response Guard has no outgoing connection. Workflow inactive/unpublished.
- **Next:** use the n8n UI to verify the exact Google Sheets credential used by Load Business Profile and Groq credential used by Customer State are correctly attached and healthy; do not change credentials blindly. Once both upstream connections are confirmed stable, resume the same T-095 scenario once and check the live Product Evidence output.
- No activation, outbound message, or deliberate CRM/Google Sheets/Qdrant write occurred as part of this audit.
## اصل کار
- این پروژه به مدیر یا چت مالک نیاز ندارد. چون کاربر چت‌ها را ترتیبی عوض می‌کند، هر چت باید از اطلاعات پایدار همین مخزن شروع کند و بعد از کار، آن را به‌روز کند.
- GitHub حافظهٔ پایدار تصمیم‌ها، تست‌ها و checkpointهاست؛ وضعیت runtime باید در صورت نیاز از n8n خوانده شود.
- CURRENT_STATE.md محل فعلی و نقطهٔ توقف را نشان می‌دهد؛ TEST_INDEX.md شمارهٔ تست و ترتیب پیشرفت را نشان می‌دهد؛ NEXT_ACTION.md کار بعدی را مشخص می‌کند؛ SESSION_LOG.md تاریخچهٔ کامل را نگه می‌دارد.

## شروع کار در هر چت
1. CURRENT_STATE.md را کامل بخوان.
2. TEST_INDEX.md را بخوان و Last Test / Next Test را بررسی کن.
3. NEXT_ACTION.md را بخوان.
4. اگر عملیات یا execution قبلی نیمه‌تمام است، همان را ادامه بده؛ execution موازی برای همان ورودی نساز.
5. برای فهم تغییرات از آزمون قبلی تا فعلی، در SESSION_LOG.md از Execution ID یا Test ID شروع کن و رو به جلو بخوان.
6. هرگاه لازم است، کل SESSION_LOG.md، PROJECT_MASTER.md، RETRIEVAL_BASELINE.md یا فایل‌های مرتبط را بخوان. صرفه‌جویی در context یک پیش‌فرض برای شروع است، نه منع خواندن تاریخچهٔ کامل.
7. اگر ادعای CURRENT_STATE با n8n زنده فرق داشت، اختلاف را پیش از تغییر ثبت کن.

## شماره‌گذاری تست و پیشرفت
- شناسهٔ منطقی تست مانند T-082 را از execution ID واقعی n8n مثل 2215 جدا نگه دار.
- برای هر سناریوی منطقی تازه، شمارهٔ بعدی TEST_INDEX.md را بردار و پیش از اجرای تست در CURRENT_STATE.md ثبت کن.
- اگر همان سناریو retry یا retest شد، همان Test ID را نگه دار و تمام execution IDها و نتیجه‌هایش را زیر همان Test ID ثبت کن. اگر ورودی/فرضیهٔ تازه و مستقل است، Test ID جدید بگیر.
- پس از نتیجه، TEST_INDEX.md را به‌روز کن تا آخرین شماره، آخرین execution، وضعیت نتیجه و شمارهٔ بعدی دقیق باشند.
- تاریخچهٔ قدیمی شمارهٔ منطقی تست‌ها را به‌طور منظم نداشت؛ شماره‌های تاریخی TEST_INDEX از execution IDهای ثبت‌شده بازسازی شده‌اند. از این شماره‌ها برای ادامه استفاده کن، اما آن‌ها را شماره‌گذاری اصلی نشست‌های قدیمی وانمود نکن.

## شروع هر تغییر یا تست
- پیش از تغییر workflow: از نسخهٔ زنده، active state، versionId، نود/اتصال موردنظر یادداشت بگیر و backup محدود و sanitized تهیه کن.
- در CURRENT_STATE.md ثبت کن: task_id، Test ID، status، workflow/node هدف، نسخه، ورودی، انتظار، execution ID و قدم دقیق بعدی.
- بعد از شروع اجرای n8n، execution ID را همان موقع ثبت کن و همان شناسه را تا وضعیت نهایی دنبال کن.
- بعد از نتیجه، ورودی/خروجی مهم، علت، وضعیت PASS/PARTIAL/FAIL/BLOCKED و محدودیت را به انتهای SESSION_LOG.md اضافه کن.
- TEST_INDEX.md، CURRENT_STATE.md و NEXT_ACTION.md را هماهنگ به‌روز کن؛ PROJECT_MASTER.md و RETRIEVAL_BASELINE.md را وقتی یافتهٔ پایدار یا معیار پذیرش عوض شد، به‌روز کن.
- TEMP nodes را disable کن، ورودی پایه را برگردان، live read-back بگیر و هر فایل تغییرکرده را پس از نوشتن دوباره بخوان.

## تاریخچه و بهینه‌سازی زمان
- SESSION_LOG.md append-only است؛ تاریخچه را حذف یا بازنویسی بی‌صدا نکن.
- خواندن کل تاریخچه مجاز و در زمان نیاز ضروری است. برای شروع معمولی، Test Index کمک می‌کند مستقیماً به نقطهٔ مرتبط بروی.
- Project Master خلاصهٔ معماری است و جایگزین SESSION_LOG نیست؛ TEST_INDEX هم خلاصهٔ شمارنده است و جایگزین شواهد کامل نیست.
- ورودی‌های حساس، token، کلید API و payload کامل مشتری را در GitHub ذخیره نکن.
- پیش از update هر فایل SHA فعلی را بخوان؛ اگر conflict پیش آمد، نسخهٔ تازه را بخوان و ادغام کن. هر update را به‌ترتیب انجام بده.

## مالکیت
هیچ مدیر مرکزی، چت دائمی یا lock بیرونی لازم نیست. هر چت که کاربر باز می‌کند مسئول خواندن checkpoint، ادامهٔ اقدام بعدی و ثبت درست نتیجهٔ خودش است.




## Historical operation — T-095 Answer System input projection audit (closed by Execution 2357)

## Historical checkpoint before executions 2355/2357 — 2026-10-11T18:39:54.117Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection remains applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has current versionId `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), with 71 nodes.
- **EXECUTION_VERIFIED — Execution 2349:** `error`, `2026-10-11T17:42:36.316Z`–`2026-10-11T17:43:58.834Z`; `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard.
- **EXECUTION_VERIFIED — Execution 2354:** `error`, `2026-10-11T18:36:00.819Z`–`2026-10-11T18:36:28.842Z`; `Load Business Profile` failed with `The connection to the server was closed unexpectedly, perhaps it is offline.` before Product Evidence Analyst or Response Guard.
- **OFFLINE STRUCTURAL CHECK:** existing `Build Answer Context` input from Execution 2349 had two request tasks (product + service). Applying the exact projection logic to that saved payload retains `message`, `requested_domains=["product","service"]`, and one product task (domain/role/type/mission/filters), omitting the service task. Serialized request projection decreased from 798 to 386 characters. This is an offline evaluation of existing data, not an invocation of Product Evidence Analyst and not a regression PASS.
- **Credential diagnosis limit:** a read-only credential inventory found Google Sheets and Groq credential records, but the workflow details do not expose a reliable mapping from these nodes to exact credential IDs, and the tools available here do not confirm credential authentication/connectivity. No credentials were modified.
- **Result:** T-095 remains **BLOCKED/INCONCLUSIVE** — there is evidence the expression performs the intended structural projection, but no successful live run reached Product Evidence Analyst or Response Guard. Do not call it PASS/FAIL and do not start a third workflow execution before independently verifying the upstream connections.
- **LIVE_VERIFIED restoration:** TEMP Caller Test Trigger and TEMP Caller Test Input are both `disabled=true`; TEMP input is restored to the service-only request `تعویض روغن موتور برای پژو 206`. Response Guard has no outgoing connection. Workflow inactive/unpublished.
- **Next:** use the n8n UI to verify the exact Google Sheets credential used by Load Business Profile and Groq credential used by Customer State are correctly attached and healthy; do not change credentials blindly. Once both upstream connections are confirmed stable, resume the same T-095 scenario once and check the live Product Evidence output.
- No activation, outbound message, or deliberate CRM/Google Sheets/Qdrant write occurred as part of this audit.

- The offline structural evaluation supports the intended projection (2 source tasks -> 1 product task, serialized request JSON 798 -> 386 characters) but is not a live Product Evidence invocation.
- Before another workflow execution, the operator must verify the existing Google Sheets and Groq connections in n8n; this interface cannot map the sanitized node to exact credential IDs and cannot test authentication. Do not edit credentials blindly.


## Current handoff — Bale adapter is wired but not live (2026-11-08)

- Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has a verified 79-node draft, versionId `29891f5a-6702-43e5-a485-e6567da7a465`; keep it inactive/unpublished.
- New Bale inbound and outbound nodes are connected to the main Phase 1 path. Existing bot token is reused in the draft; never copy it into GitHub, reports, or chat.
- Before any live configuration: confirm a provider-reachable public HTTPS webhook base URL; implement durable PostgreSQL inbox/idempotency handling; verify Bale webhook registration state; then run only owner-controlled test messages.
- Never call `setWebhook`, publish, or activate merely to test the draft. Bale's polling and webhook modes are alternative receivers for the same bot; do not have both running.
- No test register statuses changed: this task was structural workflow wiring, not a test execution. No inbound production message, outbound send, Sheets/CRM write, PostgreSQL DDL/data change, or Qdrant write occurred.


## Current handoff — Bale inbox/outbox design prepared; not live (2026-11-09)

- Main workflow ID `5JoiNHqrA5YFLnYS`, draft version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive/unpublished.
- Existing Bale bot token reused as requested; its value is not recorded in GitHub/chat, but is still a literal in the saved HTTP Request URL parameter. Move it to an approved secret-backed approach before broader release.
- Ingress is private-text only. Provisional `channel_account_id=bale-primary` is not verified against actual provider bot identity. Resolve canonical Customer_ID using an approved identity map before loading customer state.
- Durable Postgres inbox/outbox design is in `PHASE1_BALE_DURABLE_INBOX_OUTBOX_DESIGN_2026-11-09.md`; this is a proposal only. No DDL/roles/tables/rows/transactions were created. Existing `crm_app` remains bootstrap/superuser and must not be used for normal workflows.
- Production URL host is Tailscale-style; public reachability has not been proven. The webhook node still responds immediately before durable acceptance. Do not register the webhook or activate/publish main.
- Next work: inspect the existing Docker reverse-proxy/tunnel setup → verify bot identity and Bale webhook auth contract → settle identity + Customer_State write semantics → obtain isolated synthetic-write approval → implement inbox/outbox with commit-before-ack → run only the dependent registered tests.
- Test register remains 45 scenarios; status is now 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN after F01/F03 were marked BLOCKED by the owner-authorized direct-main scope change. No test execution, no real provider send/receive, no Sheet/Qdrant/DB writes in this checkpoint.


## Latest handoff — ingress test passed; persistence schema consolidated (2026-11-09)

- Current main `bale_crm 2`: 79-node draft `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.
- Test executions: 4689 (user POST to test webhook, JSON parse) and 4690 (controlled synthetic execution; group update correctly dropped by normalizer). Do not repeat. No CRM/LLM/sender branch ran.
- n8n MCP access currently works while the user's foreground `tailscale funnel 5678` command is running. That command publishes the entire n8n root; do not start a duplicate. Replace with a hardened access pattern when work is complete.
- PostgreSQL architecture reconciled in `PHASE1_POSTGRES_CANONICAL_RUNTIME_SCHEMA_RECONCILIATION_2026-11-09.md` (commit `17c87059fdbc97e42c34d39efc96266cee11af5f`): one Inbox `inbound_messages`; one conversation lock `conversation_state`; separate response result, outbox, canonical customer state and event journal.
- No DDL or workflow changes. n8n preference tool returned tool-not-found, so workflow/credential modifications are not permitted until preferences can be fetched.
- Blockers before migration: trusted Business_ID/Customer_ID source; nine duplicate-column write precedence; AD and BD/BE semantics; canonical event append policy; verified Bale account ID; isolated synthetic write approval; least-privilege migration/runtime roles. Main webhook still acknowledges immediately and must change to commit-before-ack only after DB acceptance is connected.
- Fixed test register remains 45: 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN. Continue only with the registered dependent scenarios; no added IDs or reruns of green candidates.

## Latest handoff — legacy Sheet ambiguities closed by deterministic fail-closed contract (2026-11-09)

- Do not ask the owner for more Gemini audits for Customer_State duplicates, AD, BD or BE.
- Full resolution: `PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md`.
- No duplicate physical Sheet column is written. Customer_State and CRM_Final remain legacy read-only; PostgreSQL is the new operational write source.
- Nine duplicate pairs have explicit rules: equal/single fallback or conflict quarantine for text/status; latest valid timestamp for timestamp copies; max numeric AC/AX only as legacy memory counter, never State_Version.
- AD raw/unmapped; BD raw preference value, not consent; BE not Opt_Out (later audit equates it to AW Last_Response_At in sample; alias only if equal per row). Automation_State opt_out/contact_preference remain separate typed values; unknown opt-out is not false.
- n8n read-only evidence: main Customer_State node is a first-match read by User_ID; no active workflow writer exists. This is why physical writer precedence cannot be recovered from workflow code; the new model avoids depending on it.
- Local deterministic resolver checks 14/14. C01/C02/C04 register entries are not silently marked PASS; their bounded implementation evidence is still required. No new test IDs.
- Next: prepare versioned SQL migration/rollback draft for the reconciled Postgres model, then obtain isolated synthetic-write approval before applying any DDL/role/table/row.

## Handoff — SQL migration/rollback draft committed (2026-11-09)

Draft bundle:
- `database/migrations/001_phase1_canonical_runtime_schema.sql`
- `database/migrations/001_phase1_canonical_runtime_schema.rollback.sql`
- `database/migrations/README.md`

The schema draft implements the single-inbox/single-conversation-lease reconciliation and the resolved legacy Sheet contract (Sheets remain read-only; no legacy duplicate-column write-back). It includes channel account and scoped identity registries, inbox/conflict journal, conversation lease/sequence row, response batch/result, customer state snapshot/event journal, outbound outbox and coordinator event log.

No DDL was run and no roles/grants/credentials/functions/data/workflow changes were made. It is not yet parser/server validated. Review nullable identity FK behavior, dependency/order constraints, exact transaction function API, grants, retention and secret reference. Replace the zero checksum sentinel with the exact SHA-256 before application. Next bounded work: static review, then isolated disposable PostgreSQL 17 parser/DDL and rollback rehearsal only after explicit synthetic-target/write authorization. Keep main workflow inactive/unpublished.

## Latest PostgreSQL architecture handoff — 2026-11-09

Canonical report: PHASE1_POSTGRES_SECOND_PASS_REVIEW_2026-11-09.md. Treat it as the current handoff for the PostgreSQL draft; older migration notes above describe the initial draft and are superseded where they conflict.

The second pass found and corrected material issues before any DB execution:
- Removed a duplicated/corrupted tail in migration 001 and restored its 17-table definition/checksum.
- Replaced mutable verification-status FK semantics with immutable identity_id history and current-status revalidation.
- Unified lock order across state commit and batch completion to avoid an inbound/identity lock inversion.
- Preserved retry batch ID and frozen sequence range; bounded Worker lease reclaims separately from processing retries.
- Fenced exact/changed replay of customer-state and Guard results by batch/worker generation.
- Prevented Retry after immutable response result; allowed exact Outbox-intent replay after batch completion while still blocking new intent creation on closed batches.
- Added unique provider message ownership and read-implies-delivered receipt semantics.
- Replaced broad function grants with 16 explicit runtime EXECUTE grants.

Checksums after final byte freeze:
- 001: 650049acae5b11dadaa72acbed77264f858b6e8836997a9ca5625d9208ad38ee
- 002: c8092a2f6aa3bc102164cc6c10af64b15908eea27c6057480fbc8bf5b798e328

Static-only evidence: 17 tables ↔ 17 rollback drops; 16 functions ↔ 16 rollback signatures ↔ 16 grants; 16 SECURITY DEFINER and fixed search paths; lexical scan clean; no unresolved internal runtime refs. The smoke file is draft-only and unexecuted. PostgreSQL 17 parsing, migration application, rollback rehearsal and concurrency tests remain outstanding because no local PostgreSQL server/parser or isolated-target authorization exists.

No real database, n8n workflow/credential, Sheets, Qdrant or provider state changed. bale_crm 2 stays inactive/unpublished. No frozen acceptance-test IDs or statuses were changed. Do not apply to crm_state; next gate is an explicitly approved disposable PostgreSQL 17 target.


## Latest handoff — Bale provider contract third-pass reconciliation (2026-11-09)

- Official Bale Bot API: `update_id` is unique and increasing; it is intended to help suppress duplicates and recover ordering when updates arrive out of order. It is not the same as the database commit-arrival `received_sequence`.
- Bale `message_id` is unique within a chat. Migration 001 now scopes the outbound provider-message ID index by conversation; receipt records/API now include conversation_id, with receipt matching and lock scope restricted to the same chat. Provider event/update idempotency remains channel-account scoped.
- A duplicated index declaration in 001 was removed. The smoke fixture now checks reuse of the same provider message ID across two chats and independent receipt linking.
- The current webhook still acknowledges before durable persistence; main has no PostgreSQL node and remains inactive/unpublished. Do not setWebhook or publish/activate.
- Current adapter still has provisional `bale-primary`, drops non-private-text/group/unsupported updates before durable cursor handling, and keeps the bot token literally in the sender URL field. No verified getMe/bot account ID yet; no secret-header contract documented by current Bale API docs. Delivery/read receipts are not established for Bale.
- One bootstrap PostgreSQL credential only; no least-privilege runtime credential. No local PostgreSQL parser/server or SQL executor tool was available in this task context.
- No SQL executed; no database/n8n/sheets/Qdrant/provider modifications; acceptance register unchanged.


## Final chat-scoped receipt FK handoff — 2026-11-09

The outbound outbox composite key now includes conversation_id, and each receipt has foreign keys to both the matching conversation_state row and the exact matching outbox intent/conversation tuple. This prevents cross-chat receipt attachment at the relational layer, not only inside the stored function. Latest checksums: 001 `612c6dd617aca0fc2f63825557e2b49854d0cd50eccffa688c23611f51fdf941`; 002 `f037aaeb75b667ce7956e7a903512f59af529ce7d270991b47ad97ef7307e350`. No DB execution or live mutation occurred.


## Provider ordering design handoff — 2026-11-09

The design proposal `PHASE1_BALE_UPDATE_ORDERING_POLICY_2026-11-09.md` separates Bale's bot-level `update_id` stream from per-chat CRM `received_sequence`. It requires a durable account-level provider-update journal for every Update (including ignored types), a controlled cursor anchor, contiguous dispatch, and account-level hold instead of silent gap skipping. Migration 003, rollback and synthetic order/gap tests remain to be drafted. No existing SQL acceptance register or test statuses were changed.


The detailed draft API for migration 003 is `database/functions/003_provider_update_ordering_api_contract.md`. This is a design contract only; the executable schema/functions/rollback/tests have not been authored.


## AUTHORITATIVE CHECKPOINT — Bale provider-ordering migration 003 third-pass review (2026-11-09)

Migration 003, its rollback, and its rollback-only smoke fixture now exist in GitHub. This supersedes the earlier stale notes above saying that the executable 003 files had not yet been authored.

Files:
- `database/migrations/003_phase1_provider_update_ordering.sql`
- `database/migrations/003_phase1_provider_update_ordering.rollback.sql`
- `database/tests/003_phase1_provider_update_ordering_smoke.sql`
- `database/functions/003_provider_update_ordering_api_contract.md`
- `PHASE1_POSTGRES_THIRD_PASS_REVIEW_2026-11-09.md`

Migration 003 normalized SHA-256 (checksum field replaced with 64 zeroes before hashing): `8ae51fe45c9d9b6dc353888f106cc8e5797567cfd1a573b8576e3afe83095518`. Hash routine verified against standard SHA256("test") vector; the embedded digest was re-fetched and matches.

Third-pass SQL corrections: payload-conflict replay fences an active worker even if the original update was already terminal; `review_required` immediately clears worker lease and increments fencing generation; provider read/heartbeat/finalize/complete calls require cursor status `ready`; dispatch requires a supported private-text event and an exact account/update/chat/user/message/timestamp match to the single CRM inbox row; resolving one event does not release an active dead-lettered batch.

Static crosswalk: 5 tables/5 reverse-order drops; 9 functions/9 rollback signatures/9 exact grants (7 runtime + 2 migrator); 9/9 SECURITY DEFINER with fixed search_path; balanced lexical scan. The rollback-only smoke fixture has 54 assertions and includes active-batch conflict fencing/reclaim plus review-required fencing. It has NOT been executed.

Still not done: PostgreSQL 17 parser/apply/rollback/concurrency rehearsal, Bale getMe/account binding, webhook auth/retry verification, trusted route binding, retention/purge, operational runbook for the new audited dead-letter release API, n8n commit-before-ack adapter. Main `bale_crm 2` remains inactive/unpublished and immediately acknowledges before durable storage; it has no PostgreSQL node. No DB, n8n, provider, Google Sheets, Qdrant or real message state changed. Do not register webhook or apply to existing `crm_state`.


## Final reclaim-state correction — 2026-11-09

A further edge-case review found that `accept_original_conflict` intentionally resets a nonterminal journal item from `review_required` to `received`, but the existing-batch reclaim path did not restore that item to `claimed`. Migration 003 now reclaims every nonterminal journal row (`received` or prior `claimed`) inside the exact frozen batch before returning the new worker lease. Terminal `dispatched`/`ignored` rows remain terminal and are not reprocessed. This preserves the same batch ID/range and makes the next finalize valid only for the new fencing generation.

The rollback-only smoke now tests both payload-conflict shapes: (a) a changed replay after the original item was dispatched, and (b) a changed replay while a later item is still nonterminal. Both fence the old worker; the latter verifies audited resolution, same-batch reclaim, re-claim of the row, and successful later processing. It also asserts that `review_required` finalization fences the worker.

Final normalized migration 003 SHA-256: `8ae51fe45c9d9b6dc353888f106cc8e5797567cfd1a573b8576e3afe83095518`. Static crosswalk after this correction: five tables/five rollback drops; nine functions/nine rollback signatures/nine explicit grants; nine fixed-search-path SECURITY DEFINER functions; 54 smoke `RAISE EXCEPTION` assertions; lexical delimiter checks balanced. PostgreSQL parser/apply/rollback/concurrency execution remains NOT RUN.


## AUTHORITATIVE NEXT ACTION — n8n durable ingress adapter contract (2026-11-09)

Design contract: `PHASE1_BALE_N8N_DURABLE_INGRESS_ADAPTER_CONTRACT_2026-11-09.md`.

Key n8n response rule: switch the Bale Webhook from immediate `onReceived` to `Using Respond to Webhook`. n8n documents that an unhandled failure before the first Respond node returns 500, but a workflow that finishes without executing a Respond node returns a standard 200. Therefore no valid webhook branch may silently finish or return an empty item array. Durable Postgres journal commit must precede exactly one explicit HTTP 200; DB failure must remain non-2xx. Use parameterized Postgres query values, never string interpolation.

Ingress must journal every well-formed provider Update ID, including known ignored and unknown/review events. Only the separate ordered worker dispatches supported private-text updates into the single CRM inbox. The current 79-node `bale_crm 2` draft remains unchanged/inactive; its immediate-ack behavior is not safe for live registration. No workflow/credential/DB/provider change or new acceptance ID was made.


## Live Bale adapter crosswalk refreshed — 2026-11-09

Read-only refresh of `bale_crm 2` (79 nodes; inactive/unpublished) confirms the durable-ingress contract is still design-only:
- Webhook remains `onReceived`; no Respond to Webhook node and no PostgreSQL node are present.
- The normalizer silently returns no items for unsupported event shapes and substitutes `chat.id` when `message.from.id` is absent. The latter is an identity-boundary defect; supported private-text dispatch must require an actual sender ID.
- The current envelope does not contain the required versioned `event_type` or `canonical_payload`; its hash is from raw `JSON.stringify(update)`, and the timestamp field is `provider_timestamp` rather than the SQL API name `provider_event_at`.
- `channel_account_id=bale-primary` is provisional; `business_id=A001` is workflow-scoped, but the actual provider bot ID still needs owner-controlled `getMe` binding.
- Outbound result handling correctly distinguishes `ok=true` provider acceptance from delivery, but it omits Bale's documented `error_code` when classifying explicit rejection. The bot token remains literal in the inactive sender URL; do not reproduce it in documents/logs.
- The migration README now reconciles the 001/002/003 draft package and current normalized checksums. All SQL remains unexecuted; no workflow, credential, DB, provider, Sheets, Qdrant or acceptance-register mutation occurred.

Official provider and n8n behavior references: https://docs.bale.ai/; https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.webhook/; https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.respondtowebhook/.


## 2026-11-09 — Migration 003 null-action validation correction

A second-pass static review found a three-valued-logic validation gap in `crm_runtime.resolve_provider_update_hold`: a NULL `p_action` could bypass `p_action NOT IN (...)` and fall through to the `advance_gap` branch. The function now explicitly rejects `p_action IS NULL`. The rollback-only provider-ordering smoke fixture now asserts that a NULL action is rejected and leaves the cursor in `gap_hold` at the prior contiguous watermark, with no `gap_advanced` operation. Migration 003 normalized checksum is now `8ae51fe45c9d9b6dc353888f106cc8e5797567cfd1a573b8576e3afe83095518`.

Scope: GitHub SQL/test/documentation only. No PostgreSQL parser/runtime test, database object, role, row, n8n node, credential, webhook or live traffic was touched. Next gate remains an explicitly approved disposable PostgreSQL 17 rehearsal; do not apply to `crm_state`.

## AUTHORITATIVE CHECKPOINT — PostgreSQL 17 sandbox prepared; migration 003 fourth-pass hardening (2026-11-09)

Migration 003 static input review found and corrected NULL-validation gaps in `resolve_provider_update_hold`, `finalize_provider_update`, `claim_provider_update_batch` and `heartbeat_provider_update_batch`. The function guards explicitly reject the relevant NULL enum/numeric inputs with SQLSTATE `22023` before mutation. The provider smoke fixture now contains 54 `RAISE EXCEPTION` assertions, including negative tests for the rejected values and preservation of cursor/lease/journal state.

Current normalized Migration 003 SHA-256: `8ae51fe45c9d9b6dc353888f106cc8e5797567cfd1a573b8576e3afe83095518`.

Prepared local execution package:
- `database/sandbox/compose.yaml` — isolated PostgreSQL 17.11 container, `phase1_sandbox`, loopback-only port 55432, tmpfs data, separate Compose network, read-only source mount.
- `database/sandbox/Start-Phase1Sandbox.ps1` — secure temporary password prompt and bounded readiness check.
- `database/sandbox/Apply-Phase1Migrations.ps1` — exact confirmation and apply order 001 → 002 → 003.
- `database/sandbox/Run-Phase1SmokeTests.ps1` — bounded psql smoke runner with `ON_ERROR_STOP`.
- `database/sandbox/Rollback-Phase1.ps1` — reverse order 003 → 002 → 001 and schema-absence verification.
- `database/sandbox/Stop-Phase1Sandbox.ps1` — exact confirmation before deleting the disposable container/tmpfs data.
- `database/tests/003_phase1_provider_update_ordering_concurrency_runbook.md` — finite two-session duplicate, competing worker claim, stale-worker fencing, same-batch reclaim and interleaved-chat ordering sequence.

Current task status: architecture and local rehearsal package are prepared, but no container, SQL parser, migration, smoke, concurrency or rollback was run here. `crm_state`, existing `crm-postgres`, n8n workflows/credentials, Bale webhook, Google Sheets and Qdrant are unchanged. `bale_crm 2` remains inactive/unpublished. The next execution path is the local sandbox sequence in `database/sandbox/README.md`, then the two-session runbook, then reverse rollback and container removal. Record actual outputs before changing any acceptance-register status.

No existing acceptance ID was added or changed.

## 2026-11-09 — Sandbox preflight hardening

The disposable rehearsal now includes an offline migration-file checksum command (`database/sandbox/Verify-Phase1MigrationFiles.ps1`). It checks the normalized file SHA-256 and embedded ledger checksum for all three migrations. `Apply-Phase1Migrations.ps1` repeats this before prompting, and `Assert-Phase1MigrationsInstalled` checks the database migration ledger against the exact expected checksum set before smoke or rollback flows. The sandbox README lists the offline verification step first. This is a static/source-only addition; the PowerShell scripts, Docker container and SQL remain unexecuted.


## AUTHORITATIVE CHECKPOINT — audited provider dead-letter release API (2026-11-09)

Migration 003 adds `crm_runtime.release_provider_update_dead_letter(text,text,text,uuid,text,text)`, granted only to `crm_migrator`. Migration 003 now has ten provider functions, ten exact rollback signatures and ten exact grants (seven runtime, three operator/provisioning).

The release function requires a verified/enabled account, the cursor in `review_hold` on the exact active batch, cleared worker lease fields, a complete journal range and zero `review_required` rows. It returns `review_required` without mutation while an unresolved event remains. After explicit per-event adjudication, an operator approval reference resets a fresh bounded attempt/reclaim window, requeues the same batch ID/range, advances the cursor fencing generation and appends a `dead_letter_released` operation with previous counters/error evidence. It cannot skip an update ID or rewrite original journal payloads.

The provider smoke fixture exercises attempt-limit dead-letter, conflicting replay while dead-lettered, release refusal until conflict adjudication, audited release, attempt/lease reset, same-batch reclaim under a newer fence and completion through update 107. It now contains 67 `RAISE EXCEPTION` assertions and remains NOT RUN.

Current normalized Migration 003 SHA-256: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.

No PostgreSQL parser/apply/runtime/rollback/concurrency execution has occurred. No container, real database, n8n workflow/credential, Bale webhook, Sheet, Qdrant or real message state changed. `crm_state` and `bale_crm 2` remain untouched; the latter stays inactive/unpublished.

## 2026-11-10 — PostgreSQL 17 CI checkpoint

Added `.github/workflows/phase1-postgres-validation.yml` on the canonical repository. It uses an ephemeral PostgreSQL 17.11 service, recomputes UTF-8 checksums for migrations 001–004, applies them in order, runs rollback-only 002/003/004 smoke fixtures, then rolls back 004→001 and verifies the schemas are removed. Trigger: relevant push/PR or `workflow_dispatch`. Commit: `4a1ddf112bfc9e9c3744ea1505773f82718395c7`. CI run `42832849433` completed with conclusion `success` on commit `ff4347a1196e782da8b0e2588e2b7d6702c05dc9`. All four normalized checksums matched; migrations 001–004 applied; smoke fixtures 002/003/004 passed; rollback 004→001 completed; final catalog assertion confirmed all Phase 1 schemas absent. Detailed log/report: `PHASE1_POSTGRES_17_CI_VALIDATION_2026-11-10.md`. Two-session concurrency runbooks and Windows PowerShell script execution remain open.
