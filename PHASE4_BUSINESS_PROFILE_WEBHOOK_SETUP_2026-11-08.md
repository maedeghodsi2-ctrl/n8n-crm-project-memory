> **Owner decision update (2026-11-08):** Header Auth setup is deliberately deferred during development at the owner's request. Do not create the key or run the installable trigger based on this guide now. Revisit this setup only for final productization. The unauthenticated Main Webhook is a temporary development limitation and must not be used for live business/customer data or public production release.



## Additional source/permission gate — Schema_Crosswalk execution 4530 (2026-11-08)

- Read-only metadata summary 4530 found 276 Data_Dictionary rows and 148 Schema_Crosswalk rows.
- All 148 Crosswalk rows have Read_Allowed=False and Write_Allowed=False: 110 OPEN + 38 MAPPED. MAPPED is not read permission.
- Nine mappings target canonical Business_Profile fields; all nine still have Read_Allowed=False/Write_Allowed=False. High-confidence MAPPED examples include Business_Config_Master.business_name → Public_Business_Name, business_category → Business_Category, business_summary → Business_Description, business_areas → Service_Area and response_tone → Brand_Tone. None is currently authorized for reading.
- Do not use Business_Config_Master or the legacy Business Profile Key/Value tab as an alternate index source before permission flags are approved.
- Data Dictionary privacy also remains: Public_Business_Name and Business_Category are PUBLIC; Brand_Tone and Approved_Facts_JSON are INTERNAL. No explicit Index_Allowed column exists. Owner authorization or a narrower public-only allowlist is required before sending real INTERNAL data to Gemini.
- Detailed row-level audit: [PHASE4_SCHEMA_CROSSWALK_READ_PERMISSION_AUDIT_2026-11-08.md](PHASE4_SCHEMA_CROSSWALK_READ_PERMISSION_AUDIT_2026-11-08.md).
# Phase 4 — Business_Profile live sync setup

Status: implementation prepared; do not activate the main indexer yet.

## What has already been proven

- Main indexer synthetic webhook Upsert: n8n execution 4518 succeeded.
- Its real Gemini embedding response was 3072 dimensions.
- Qdrant read-back execution 4521 found exactly one point with the expected Business_ID / Document_ID, 3072 finite vector, correct metadata indexes and only the four allowlisted fields.
- Main webhook Delete execution 4522 completed.
- Qdrant read-back execution 4523 confirmed no matching point and points_count=0.
- Final original read-only collection verifier execution 4524 passed; the collection is healthy, has the expected 3072/Cosine schema and both keyword indexes, and is empty.
- The separate isolated V1/V2/delete candidate execution 4514 passed 12/12 assertions with real Gemini embeddings and cleaned its temporary collection.
- Main workflow is still inactive. The production webhook currently has authentication set to none, so it must not be activated.

## Required owner setup — one-time

The n8n connector available to the agent can list and assign existing credentials, but cannot create a new credential. The only existing Header Auth credential belongs to SMS.ir and must not be reused.

### 1. Create a separate random secret on Windows PowerShell

Run locally:

```powershell
$bytes = New-Object byte[] 32
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$rng.GetBytes($bytes)
$secret = [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+','-').Replace('/','_')
$secret
```

Copy the generated value locally. Do not paste it into this chat, GitHub, or the Apps Script source.

### 2. Create the n8n Header Auth credential

In n8n, open **Credentials → Create New → Header Auth** and create:

- Credential name: `Phase4 Business Profile Webhook Auth`
- Header Name: `X-Phase4-Webhook-Key`
- Header Value: the locally generated secret.

Save it in the Eren work project. Do not reuse `sms.ir api sandbox`.

Once created, tell the agent only that the credential has been created; do not share the secret. The agent can discover its credential ID, bind it to the Phase 4 Webhook node, and keep the main workflow inactive while preparing an isolated authentication check.

### 3. Add the Apps Script source to the canonical spreadsheet

Open the canonical spreadsheet:

https://docs.google.com/spreadsheets/d/1yP0RIszbpC1poyGEsdLu-POoGC3Hw4wesEA_W0Ej4PY/edit

Choose **Extensions → Apps Script**. Add the current contents of [PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs](PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs) to the project and save. The current repository revision serializes concurrent edit-handler executions with `LockService` and retries only transient delivery failures (maximum three attempts).

In **Project Settings → Script Properties**, add:

- Property: `PHASE4_WEBHOOK_KEY`
- Value: the same secret saved in the n8n Header Auth credential.

Do not put the secret in the source code.

**Do not run `phase4InstallEditTrigger()` yet.** First, the agent must bind the credential to the n8n Webhook and verify the authentication boundary. The workflow is currently inactive, so the production Webhook URL is not yet listening.

After the agent confirms the n8n side is ready, run `phase4InstallEditTrigger()` once in Apps Script and authorize the requested Spreadsheet / external request permissions. It creates one installable edit trigger for this spreadsheet.

## Sync behavior

- Every installable edit execution acquires a script-wide `LockService` lock before reading the edited rows and holds it through ordered webhook delivery. This serializes concurrent edits from the same Apps Script project and ensures each trigger reads the latest row state after acquiring the lock.
- Each event is delivered sequentially. Transient transport errors and HTTP 408/429/5xx receive at most three attempts with 500 ms then 1,000 ms backoff. Ordinary 4xx responses (including 401/403) fail immediately. Upsert/delete use the deterministic Business_ID point identity, so retrying the same event is idempotent at the Qdrant point level.

The script sends only:
- `Business_ID`
- `Public_Business_Name`
- `Business_Category`
- `Brand_Tone`
- `Approved_Facts_JSON`

A relevant edit creates an `upsert` event. If all four approved content fields are cleared while Business_ID remains, the script sends an exact `delete` event. Editing a single Business_ID cell sends a delete for the old ID followed by an upsert (or delete) for the current row. Business_ID must remain unique.

The script ignores edits to other columns, so customer phone numbers, contact details, purchase history, permissions and other non-allowlisted data are never sent to this indexer.

**Do not physically delete a Business_Profile row** if its point must be removed from Qdrant. First clear the four approved content fields while retaining Business_ID; that produces the explicit delete event. Then the row may be archived or removed under the business's retention rules.

The trigger is an installable edit trigger. Google Apps Script installable triggers can call authorized services such as URL Fetch; simple triggers have stricter authorization limits. Script/API edits to the spreadsheet do not fire edit triggers, so changes made programmatically must use a separate explicit sync call. See Google's documentation:
- https://developers.google.com/apps-script/guides/triggers/installable
- https://developers.google.com/apps-script/reference/url-fetch/url-fetch-app

## Release gates still open

1. Header Auth credential created by owner, bound to the n8n Webhook, and rejected/accepted requests verified.
2. Apps Script source saved, Script Property set, and installable trigger created after the agent confirms the n8n side is ready.
3. One synthetic edit in Business_Profile passes through Apps Script → authenticated Webhook → Gemini → Qdrant, is read back, then is removed and absence is verified.
4. Owner-approved real Business_Profile rows exist. Only then run the one-time initial load.
5. After the initial load is accepted, remove the Manual Trigger and Google Sheets initial-read path; retain the authenticated Webhook-only live path.
6. Keep all production messaging workflows inactive; this indexer does not send SMS.


## Delivery hardening update — 2026-11-08

The canonical Apps Script source now wraps its installable edit handler in a script-wide lock:
- It acquires `LockService.getScriptLock()` (30-second acquisition limit) before reading changed rows.
- It holds the lock through filtering and sequential webhook delivery, then releases it in `finally`.
- This serializes overlapping Apps Script trigger executions from this script project. Every execution reads the current spreadsheet row after obtaining the lock.
- Delivery retries at most three times for transport exceptions and HTTP 408, 429 or 5xx responses, with 500 ms and 1,000 ms backoff.
- Ordinary 4xx responses, including 401/403, fail immediately; the script does not retry invalid authentication or validation errors.
- Repeated upsert/delete delivery remains safe at the Qdrant point layer because the point ID is deterministic per Business_ID and PUT/DELETE target that exact ID.

This is a repository source update only. It has **not** been pasted into the live Apps Script editor or installed in the spreadsheet project. The installable trigger is still not verified/installed. The n8n Header Auth credential is still missing; do not run `phase4InstallEditTrigger()` yet.


## Latest project evidence — 2026-11-08 (authoritative continuation)

- Main Webhook manual synthetic Upsert 4518 → Qdrant read-back 4521 → Main Webhook manual synthetic Delete 4522 → read-back 4523 → final verifier 4524 all passed.
- These executions inject synthetic input at the n8n trigger node. They do not prove an external HTTP request passed Header Auth or that Apps Script is installed.
- Source audit 4529 confirms zero actual Business_Profile and zero Pilot_Business_Config data rows. The updated audit removes fully empty placeholders before counting.
- Data Dictionary classifies Public_Business_Name and Business_Category as PUBLIC; Brand_Tone and Approved_Facts_JSON as INTERNAL. There is currently no explicit Index_Allowed field. Obtain owner approval for sending the INTERNAL fields to Gemini or narrow the actual indexing allowlist before using real values.
- The current Main workflow still has Webhook authentication=none. The only available Header Auth credential belongs to SMS.ir and must not be reused.
- Apps Script repository source has been hardened with LockService serialization and bounded retries, but it is not yet copied into the live Apps Script editor. The installable edit trigger is not installed.
- Source has no durable outbox. If all three delivery attempts fail, the handler throws; the affected relevant cell must be retriggered or explicitly re-synced. A future durable outbox/reconciliation mechanism can be considered before scaling high-frequency update volume.
- The real initial load must remain blocked until real owner-approved Business_Profile rows and the INTERNAL-field permission decision exist.
