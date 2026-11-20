# Phase 4 — Inbound Processor and Resolver Hardening (2026-11-20)

## Scope and safety

This work was limited to Phase 4 inbound command resolution and synthetic acceptance harnesses. No customer message was fetched from SMS.ir. No provider API was called, no real SMS was sent, and no real customer/phone fixture was used. All inbound payloads used synthetic IDs and destinations such as `SYNTH-ONLY`.

## Accepted synthetic evidence

### 1. Inbound command contract matrix

- Workflow: `Phase 4 — SMS.ir Inbound Command Contract Acceptance` (`bZGn9gO27Dm5SCSh`).
- Evidence row: `SMSIR-INBOUND-CMD-2026-11-20-01`.
- Result: **31/31 PASS**.
- Coverage includes exact `شروع` opt-in and `توقف` opt-out, first-message STOP revocation, repeated START/STOP behaviour, no silent re-consent after STOP, Persian and Arabic digit normalization for 11/12, 12 remaining unverified, unknown sender handling, rejection of legacy `قرمز` / `آبی`, rejection of phrases that merely contain a command, missing stable ReceiveReturnId, duplicate idempotency and conflicting-ID blocking.
- This is a synthetic state-machine contract matrix; it does not by itself prove provider/operator routing or persistence for an unknown sender.

### 2. Actual inbound receipt processor integration

- Parent harness: `Phase 4 — Inbound Processor Acceptance (Synthetic Only)` (`aU3vPUFBROQ6hmuY`).
- Processor: `Phase 4 — Inbound Receipt Processor (Synthetic Acceptance Only — Not Live)` (`FBj2RpyGHzu9bnmT`).
- Atomic claim dependency: `Phase 4 — Atomic Inbound Receipt Claim (Lease)` (`uTt310wBfXonVoVc`).
- Evidence row: `PH4-INBOUND-PROCESSOR-2026-11-20-03`.
- Result: **10/10 PASS** on execution `5343`.
- Verified cases: prior-invitation START grant; first STOP immediately revokes/suppresses; STOP creates no confirmation challenge; repeated STOP is idempotent; already-suppressed STOP does not produce a false block; carrier 11 immediately opts out; carrier 12 does not reactivate or grant CRM consent; old expired confirmation expires without a new challenge; all five synthetic receipts are finalized and claims cleared.
- Evidence flags: `Raw_PII_Stored=false`, `Real_Send_Performed=false`, `Claims_Finalized=true`.
- The final cleanup node returned `verified_clean`: zero synthetic contact rows, zero invitation rows, zero inbox receipts and zero action confirmations.

### 3. Actual inbound sender and consent resolver integration

- Resolver: `Phase 4 — SMS.ir Inbound Sender and Consent Resolver` (`KVcYjDlzmSp90ebx`).
- Acceptance harness: `Phase 4 — Inbound Sender Resolver Acceptance` (`JCFoBa08yPxjsoOF`).
- Evidence row: `PH4-INBOUND-SENDER-RESOLVER-2026-11-20-02`.
- Result: **19/19 PASS** on execution `5441`.
- The harness invoked the actual resolver workflow with synthetic records; it did not merely rerun a separate copy of the resolver logic.
- Coverage includes verified invitation and sender checks, immediate STOP candidate, unknown and ambiguous sender behaviour, provider 11/12 classification, missing/invalid receive IDs, exact internal commands, legacy keyword rejection, invalid/missing/expired business command config, unknown sender STOP classification without customer mutation, and signed BIGINT boundary handling.
- The exact maximum PostgreSQL BIGINT ReceiveReturnId `9223372036854775807` was preserved as a string. `9223372036854775808` was rejected before being passed as a provider receive ID.
- Evidence flags: `Real_Provider_Called=false`, `Real_Contacts_Used=false`, `Raw_Phone_Persisted=false`, `Raw_Message_Persisted=false`.
- The harness's cleanup branch returned `verified_clean` with zero rows in all six synthetic scopes.

## Runtime changes

1. **ReceiveReturnId defence in depth.** The resolver's `Normalize Inbound SMS and Command` node now validates positive decimal IDs against PostgreSQL signed BIGINT maximum `9223372036854775807`. IDs remain strings; they are not converted to JavaScript Number.
2. **Resolve business command config from destination line.** The verified inbound destination line now provides the business ID used to retrieve the exact business command configuration. This permits exact command classification when the sender is not present in the contact registry. Unknown START is explicitly blocked as `blocked_start_sender_not_uniquely_verified`; ambiguous senders remain blocked; an unknown STOP is classified as `stop_unmatched_sender_suppression` with `action=no_customer_mutation`.
3. **Important unknown-sender limitation.** `stop_unmatched_sender_suppression` is a classification outcome only. It does not create a durable global suppression record and does not mutate a customer because no verified customer mapping exists. A future design must decide whether to persist an unknown-sender suppression key (preferably privacy-preserving) so that a later-created/imported customer cannot be messaged without checking it. Do not claim that this persistence already exists.
4. **Self-cleaning acceptance harnesses.** The inbound processor and actual resolver acceptance harnesses now branch cleanup directly from their summary stage (not from the evidence-insert stage). Each deletes only exact synthetic source tags and reads back the target registries; any remaining fixture causes the test run to fail.
5. **No-retention test settings.** Temporary manual execution-data retention used for diagnosis was restored to `saveManualExecutions=false`, `saveDataSuccessExecution=none`, `saveDataErrorExecution=none`, and `saveExecutionProgress=false` on both acceptance harnesses.

## Final locked state verified after tests

All of the following workflows were confirmed inactive after the temporary test runs:

- Main Phase 4: `4WbjLyw6AWo229Ym`.
- SMS.ir outbound Sender Adapter: `zYwfMU6WC4HgqDc2`.
- Owner one-time sender: `dqoE4XvE0qhaRYzi`.
- SMS.ir inbound intake: `pTxJ40js8cVlNUTb`.
- Inbound Sender/Consent Resolver: `KVcYjDlzmSp90ebx`.
- Inbound Processor: `FBj2RpyGHzu9bnmT`.
- Atomic Receipt Claim: `uTt310wBfXonVoVc`.
- Inbound processor, sender-resolver and command-contract acceptance harnesses.

The destructive inbound GET node remains disabled. Both Sender Adapter POST nodes (Sandbox and Production) remain disabled. The Owner Production POST remains disabled. The Main Phase 4 workflow remains inactive. Outbound customer dispatch remains blocked.

## Remaining provider and compliance gates

These synthetic tests do not authorize customer traffic. Still required:

1. SMS.ir/account evidence that the existing Advertising line is eligible for the intended service/transactional message classes, or evidence of the correct approved service line.
2. Provider evidence for recipient reachability when promotional SMS is blocked. A successful owner handset delivery is not proof.
3. Approved purpose/message-class and route scope, including any Verify template requirements. The last observed authenticated `GET /v1/templates` returned zero templates.
4. Account plan, tariff/segment-cost and debit behaviour for customer messages.
5. Provider/operator confirmation of `لغو ۱۱` / 11 / 12 handling. These external compliance controls remain separate from the locked CRM commands `شروع` (opt-in) and `توقف` (opt-out); the internal command contract must not be silently renamed.
6. Design and acceptance tests for durable privacy-preserving suppression of an unknown sender's STOP before any customer import/dispatch path is allowed.

No provider support reply or service-line approval has been received or asserted. Keep customer sends, customer POST nodes and automated lifecycle dispatch disabled until these gates are evidenced.
