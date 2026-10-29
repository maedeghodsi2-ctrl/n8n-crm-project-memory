# Product Indexer — Restore Original Apps Script → Webhook Input (2026-10-28)

**Status:** Draft-only structural correction saved and read back. No workflow execution, live webhook call, Google Sheets read/write, Gemini call, or Qdrant write was performed.

## Source of truth supplied by the user

The uploaded product indexer plan defines the intended update path as:

Google Sheet edit (On Edit) → Google Apps Script → Tailscale Funnel → n8n Webhook → generate product text → Gemini embedding → Qdrant upsert.

The Apps Script sends the full changed product row in the JSON request. The Google Sheets read node is redundant for this event-based path. The uploaded code snapshot also preserves the existing webhook UUID path 041989bd-549c-4673-a845-88b9c12f4a87.

## Draft changes applied

- Removed the incorrectly introduced native Google Sheets Trigger. Do not define watched columns or poll the Sheet in this architecture.
- Removed the bulk Sheet reader and manual trigger from the ingestion route.
- Preserved the original POST webhook name/path/ID as the Apps Script input.
- Replaced the temporary legacy-search validator with Validate Product Ingestion Webhook. It accepts the full product row whether n8n presents it at the root or in body, verifies Product_ID and Name, normalizes Persian/Arabic-Indic digits in the numeric product ID, and assigns mode=index, operation=index, domain=product, collection=products server-side. It retains expected product fields and the saved aliases Installment → Brand, Warranty → Car.
- The product path is now Webhook → Validate Product Ingestion Webhook → Default Data Loader1 → HTTP Gemini + Merge → Product Operation Switch → HTTP Qdrant1.
- Product Search and Service Search remain separate webhook routes with their own validators. No search route is connected to the index output by direct bypass.
- Draft was re-read after changes. Current draft version: 9c2e7a59-cdc4-4436-a174-5b5c33d69055, 13 nodes, no dangling connection targets in the inspected graph.
- The published version remains 38f32a65-5c5e-456c-b565-893d197fc7e6; it was not changed or republished. Do not claim the new guard is live until the draft is explicitly published.

## Next step

Before the user's Sheet edit can validate this revised draft, the user must explicitly decide whether to publish this draft. A Sheet edit currently calls the already-published version, not the new draft. Do not run or publish automatically; no live test has been executed.
