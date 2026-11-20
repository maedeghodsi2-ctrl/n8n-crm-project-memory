# Phase 4 — Unknown-sender STOP suppression design and HMAC prerequisite (2026-11-20)

## Decision

An inbound `توقف` or provider/operator `11` must prevent later outbound messaging even when the sender is not yet mapped to a CRM customer. The current resolver can classify an unknown sender's exact `توقف` as `stop_unmatched_sender_suppression`, but returns `action=no_customer_mutation`; it does not persist a durable unknown-sender block. This document defines the target design and records why it was not implemented in this pass.

## Why the current flow cannot create the key yet

The current inbound path:
1. Normalizes and resolves the inbound sender against the business's contact-permission registry.
2. Resolves the inbound destination line and its business ID.
3. Classifies exact business commands and the provider/operator 11/12 signals.
4. Discards the raw sender mobile and message text after matching.
5. Writes a PII-minimized receipt with an opaque sender reference only when a contact mapping exists.

For an unknown sender there is no `recipient_reference` and therefore no stable key that can be used to match a later contact import. The raw mobile must not be written into the receipt ledger or suppression table.

## Read-only database capability check

A temporary manual-only SELECT branch was added to the existing inactive cleanup workflow, executed once, and removed immediately afterward. It made no schema or data changes.

Observed result:
- PostgreSQL version number: `170011` (17.1).
- Execution role: `crm_app`.
- `pgcrypto` extension: **not installed**.
- `hmac(bytea,bytea,text)` function: unavailable / not executable.
- Existing `phase4_smsir.inbound_receipt_ledger` has no sender-phone or sender-HMAC column; its `sender_reference` is text.
- Existing `phase4_smsir.inbound_action_confirmation` is keyed to known business/customer/recipient references and is not a global unknown-sender suppression store.

No attempt was made to install extensions, change DB roles, change DB configuration, change secrets or expose any raw mobile.

## Proposed target design (not yet deployed)

Create a separate table such as `phase4_smsir.inbound_sender_suppression` only after secure key access is provided. Candidate columns:

| Field | Purpose |
|---|---|
| `suppression_id` | UUID primary key |
| `business_id` | Scope the stop to the business whose line received it |
| `channel` | `sms` |
| `sender_key_hmac` | HMAC-SHA-256 of the normalized E.164 sender number; no raw number |
| `hmac_key_version` | Key version for controlled rotation |
| `provider_name` / `provider_environment` | Provider provenance |
| `suppression_source` | `stop_internal_opt_out` or `carrier_stop_11` |
| `first_receive_id` / `last_receive_id` | Exact BIGINT receive IDs as database BIGINT |
| `first_seen_at` / `last_seen_at` | Audit timestamps |
| `suppression_status` | Starts active; release only through an explicit verified reactivation policy |

Recommended uniqueness: business + channel + HMAC key version + sender HMAC. Repeated STOP/11 for the same business and key version must be idempotent.

### HMAC key requirements

- The HMAC key must be a high-entropy secret stored outside the table, workflow JSON, GitHub, ordinary execution data and logs.
- A protected n8n credential or managed secret store must supply the key to the HMAC calculation. The key must not be supplied as a fixed Code-node parameter or stored alongside the hashes.
- Use domain separation, e.g. the input is a versioned, purpose-specific string such as `phase4:sms:unknown-sender:v1|` + normalized E.164 number. The business scope remains a separate database key.
- Do **not** use plain SHA-256, MD5, an unkeyed digest, or an unsalted phone-number hash. Iranian mobile number space is small enough to make offline enumeration plausible.
- HMAC is pseudonymization, not anonymization. Limit read permissions, logs, retention and use strictly to suppression checking.
- Key rotation must be versioned and support lookup against active and prior key versions until existing records are re-keyed or expire under policy.

Because the observed DB role has no pgcrypto/HMAC support and no secure HMAC secret path has been provisioned to n8n, this table and HMAC calculation are **not deployed**. Do not bypass this prerequisite by storing a raw mobile or unkeyed digest.

## Required integration points

1. On an exact `توقف` from a uniquely resolved destination line, compute HMAC and upsert the business/channel suppression. If a customer match exists, also revoke the customer consent and suppress the contact row immediately.
2. On carrier/operator `11`, compute HMAC and upsert the same suppression even when there is no customer mapping. For a mapped customer, also revoke consent immediately.
3. Before every future customer import or send eligibility decision, compute the same HMAC and check active suppression records for the business/channel. An imported or merged customer matching an active key must remain blocked.
4. A later `شروع` or `12` must not clear this record by itself. Reactivation requires provider/operator validation where applicable and a separate verified CRM consent policy.
5. Keep the inbound receipt ledger PII-minimized. It may carry the opaque suppression record ID after successful upsert, but never raw message text or raw mobile.

## Acceptance tests required before release

- Unknown sender sends exact `توقف`: one active HMAC suppression row created, no fabricated customer/contact record.
- Unknown sender sends 11 in Persian and Arabic digits: same suppression intent is created.
- Duplicate STOP/11 with a different ReceiveReturnId: idempotent upsert; no extra active suppression.
- A later import of the same E.164 mobile into the same business resolves to an active suppression and is blocked before any outbound attempt.
- The same mobile in a different business does not cross-suppress unless a separate global policy explicitly requires that.
- `شروع` and `12` alone do not clear the suppression or create customer consent.
- Key-version rotation: lookup with current and retained previous key versions continues to block.
- No raw mobile, raw message text, HMAC secret or HMAC input is retained in workflow execution data, logs or ordinary attempt records.
- Cleanup and readback confirm zero synthetic records after tests.

## Current status

- Resolver command classification for unknown sender STOP: tested **19/19 PASS**, but this proves classification only, not persistence.
- Durable unknown-sender suppression: **NOT IMPLEMENTED — blocked by secure HMAC key provisioning**.
- Database extension and roles: unchanged. No pgcrypto extension installed.
- All Phase 4 workflows remain inactive; inbound destructive GET and all outbound POST nodes remain disabled.
- Customer dispatch remains blocked.
