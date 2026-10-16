## Next test — T-319 Gate 10 service-field complementary case (2026-10-16)

- **Status: PREPARED, NOT EXECUTED — BLOCKED by n8n CRM Server connectivity.**
- Scenario: selected synthetic service has `Availability="موجود"` but no Duration; unrelated service record has `Duration="15 دقیقه"`. Ask for both fields.
- Acceptance: selected availability is correctly answered, unrelated duration is not copied, canonical `service_duration` remains unresolved once, answer_status=partial, Guard=review_required, no booking/sales claims.
- Full fixture and acceptance contract: `backups/product_indexer_t319_gate10_service_availability_present_duration_missing_plan_2026-10-16.json`.
- Resume by re-reading the live existing harness `pQKaLWyvJKUYJ0QJ`, snapshotting its current fixture/version, then running T-319 once and restoring the exact pretest fixture. Do not modify main `bale_crm 2`.
