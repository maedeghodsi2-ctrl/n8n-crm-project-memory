/**
 * Phase 4 — Business_Profile live index synchronization.
 *
 * Sends only Business_ID plus the four approved semantic fields.
 * Requires an INSTALLABLE onEdit trigger and a separate Header Auth secret.
 * Never paste the webhook secret into this source file or commit it to GitHub.
 */

const PHASE4_SYNC = Object.freeze({
  spreadsheetId: "1yP0RIszbpC1poyGEsdLu-POoGC3Hw4wesEA_W0Ej4PY",
  sheetName: "Business_Profile",
  webhookUrl: "https://desktop-60tp8ff.tail10f800.ts.net/webhook/phase4-business-profile-sync-9c3bdb77-472d-4c9f-94d0-3a8aeab1e0d1",
  secretProperty: "PHASE4_WEBHOOK_KEY",
  authHeaderName: "X-Phase4-Webhook-Key",
  businessIdField: "Business_ID",
  allowedFields: [
    "Public_Business_Name",
    "Business_Category",
    "Brand_Tone",
    "Approved_Facts_JSON"
  ]
});

/**
 * Run once manually from Apps Script after setting the Script Property
 * PHASE4_WEBHOOK_KEY. This creates one installable edit trigger.
 */
function phase4InstallEditTrigger() {
  const secret = PropertiesService.getScriptProperties()
    .getProperty(PHASE4_SYNC.secretProperty);
  if (!secret || secret.trim().length < 32) {
    throw new Error(
      "Set Script Property PHASE4_WEBHOOK_KEY to the independently generated secret first."
    );
  }

  const ss = SpreadsheetApp.openById(PHASE4_SYNC.spreadsheetId);
  const existing = ScriptApp.getProjectTriggers().filter(function (trigger) {
    return trigger.getHandlerFunction() === "phase4BusinessProfileOnEdit" &&
      trigger.getEventType() === ScriptApp.EventType.ON_EDIT &&
      trigger.getTriggerSourceId() === PHASE4_SYNC.spreadsheetId;
  });

  if (existing.length === 0) {
    ScriptApp.newTrigger("phase4BusinessProfileOnEdit")
      .forSpreadsheet(ss)
      .onEdit()
      .create();
  } else if (existing.length > 1) {
    existing.slice(1).forEach(function (trigger) {
      ScriptApp.deleteTrigger(trigger);
    });
  }

  return {
    status: "READY",
    spreadsheetId: PHASE4_SYNC.spreadsheetId,
    sheetName: PHASE4_SYNC.sheetName,
    triggerCount: 1
  };
}

/**
 * Installable edit-trigger handler. Do not rename this function without
 * recreating the trigger with phase4InstallEditTrigger().
 */
/**
 * Installable edit-trigger entry point.
 *
 * A script-wide lock serializes concurrent trigger executions. Each execution
 * reads the latest row state only after acquiring the lock, so a delayed older
 * trigger cannot overwrite a newer row state after it has already been read.
 */
function phase4BusinessProfileOnEdit(e) {
  const lock = LockService.getScriptLock();
  if (!lock.tryLock(30000)) {
    throw new Error("Could not acquire the Phase 4 sync lock within 30 seconds.");
  }

  try {
    phase4HandleBusinessProfileOnEdit_(e);
  } finally {
    lock.releaseLock();
  }
}

/**
 * The serialized edit handler. Keep all sheet reads and webhook sends inside
 * the lock; do not call this function directly from other entry points.
 */
function phase4HandleBusinessProfileOnEdit_(e) {
  if (!e || !e.range || !e.source) {
    throw new Error("Missing Google Sheets edit event.");
  }

  const sheet = e.range.getSheet();
  if (sheet.getName() !== PHASE4_SYNC.sheetName) return;
  if (e.source.getId() !== PHASE4_SYNC.spreadsheetId) {
    throw new Error("Unexpected spreadsheet source.");
  }

  const firstEditedRow = e.range.getRow();
  const lastEditedRow = e.range.getLastRow();
  if (lastEditedRow < 2) return;

  const lastColumn = sheet.getLastColumn();
  if (lastColumn < 1) throw new Error("Business_Profile has no header row.");

  const headers = sheet.getRange(1, 1, 1, lastColumn).getDisplayValues()[0];
  const columnIndex = function (fieldName) {
    const matches = [];
    headers.forEach(function (header, index) {
      if (String(header).trim() === fieldName) matches.push(index);
    });
    if (matches.length !== 1) {
      throw new Error(
        "Expected exactly one Business_Profile header named " + fieldName +
        "; found " + matches.length
      );
    }
    return matches[0];
  };

  const businessIdIndex = columnIndex(PHASE4_SYNC.businessIdField);
  const allowedIndexes = {};
  PHASE4_SYNC.allowedFields.forEach(function (field) {
    allowedIndexes[field] = columnIndex(field);
  });

  const editedFirstColumn = e.range.getColumn() - 1;
  const editedLastColumn = e.range.getLastColumn() - 1;
  const relevantIndexes = [businessIdIndex].concat(
    PHASE4_SYNC.allowedFields.map(function (field) {
      return allowedIndexes[field];
    })
  );
  const relevantEdit = relevantIndexes.some(function (index) {
    return index >= editedFirstColumn && index <= editedLastColumn;
  });
  if (!relevantEdit) return;

  const secret = PropertiesService.getScriptProperties()
    .getProperty(PHASE4_SYNC.secretProperty);
  if (!secret || secret.trim().length < 32) {
    throw new Error("Webhook secret is missing or too short in Script Properties.");
  }

  const startRow = Math.max(2, firstEditedRow);
  const rowCount = lastEditedRow - startRow + 1;
  if (rowCount <= 0) return;

  // A multi-cell paste that includes Business_ID cannot provide reliable
  // previous IDs to delete. Populate the row first, then set Business_ID
  // in its own single-cell edit.
  const touchesBusinessId = businessIdIndex >= editedFirstColumn &&
    businessIdIndex <= editedLastColumn;
  const isSingleBusinessIdEdit = e.range.getNumRows() === 1 &&
    e.range.getNumColumns() === 1 &&
    e.range.getColumn() - 1 === businessIdIndex;
  if (touchesBusinessId && !isSingleBusinessIdEdit &&
      (e.range.getNumRows() > 1 || e.range.getNumColumns() > 1)) {
    throw new Error(
      "Do not bulk-paste Business_ID values. Paste the other row fields first, then set Business_ID in a single-cell edit."
    );
  }

  const rows = sheet.getRange(startRow, 1, rowCount, lastColumn)
    .getDisplayValues();
  const lastDataRow = sheet.getLastRow();
  const allIds = lastDataRow >= 2
    ? sheet.getRange(2, businessIdIndex + 1, lastDataRow - 1, 1)
        .getDisplayValues().map(function (row) { return String(row[0]).trim(); })
    : [];

  const events = [];
  rows.forEach(function (values, offset) {
    const rowNumber = startRow + offset;
    const businessId = String(values[businessIdIndex] || "").trim();

    // When a single Business_ID cell is renamed, remove the old deterministic
    // point first. The new ID is then indexed below if approved content exists.
    if (isSingleBusinessIdEdit && e.oldValue) {
      const oldBusinessId = String(e.oldValue).trim();
      if (oldBusinessId && oldBusinessId !== businessId) {
        events.push({
          source_tab: PHASE4_SYNC.sheetName,
          operation: "delete",
          record: { Business_ID: oldBusinessId },
          event_id: Utilities.getUuid(),
          source_row: rowNumber
        });
      }
    }

    if (!businessId) {
      if (isSingleBusinessIdEdit && e.oldValue) return;
      throw new Error("Business_ID is required in edited row " + rowNumber + ".");
    }

    const duplicateCount = allIds.filter(function (value) {
      return value === businessId;
    }).length;
    if (duplicateCount !== 1) {
      throw new Error(
        "Business_ID must be unique. Row " + rowNumber +
        " has " + duplicateCount + " matching rows for " + businessId + "."
      );
    }

    const record = { Business_ID: businessId };
    PHASE4_SYNC.allowedFields.forEach(function (field) {
      record[field] = String(values[allowedIndexes[field]] || "").trim();
    });

    const hasApprovedContent = PHASE4_SYNC.allowedFields.some(function (field) {
      return record[field] !== "";
    });

    events.push({
      source_tab: PHASE4_SYNC.sheetName,
      operation: hasApprovedContent ? "upsert" : "delete",
      record: record,
      event_id: Utilities.getUuid(),
      source_row: rowNumber
    });
  });

  // Sequential requests preserve event order for multi-row pastes.
  events.forEach(function (event) {
    phase4SendBusinessProfileEvent(event, secret);
  });
}

/**
 * Sends one filtered event to n8n. Other spreadsheet columns are never sent.
 */
function phase4SendBusinessProfileEvent(event, secret) {
  const maxAttempts = 3;
  let lastFailure = "";

  for (let attempt = 1; attempt <= maxAttempts; attempt++) {
    let nonRetryableHttpResponse = false;

    try {
      const response = UrlFetchApp.fetch(PHASE4_SYNC.webhookUrl, {
        method: "post",
        contentType: "application/json",
        headers: (function () {
          const headers = {};
          headers[PHASE4_SYNC.authHeaderName] = secret;
          return headers;
        })(),
        payload: JSON.stringify(event),
        muteHttpExceptions: true,
        followRedirects: false
      });

      const code = response.getResponseCode();
      if (code >= 200 && code < 300) return;

      lastFailure = "HTTP " + code;
      const retryable = code === 408 || code === 429 || code >= 500;
      if (!retryable || attempt === maxAttempts) {
        nonRetryableHttpResponse = !retryable;
        throw new Error(
          "Phase 4 webhook returned " + lastFailure +
          ". Check the n8n execution and Webhook credential binding."
        );
      }
    } catch (error) {
      lastFailure = String(error && error.message ? error.message : error);

      // Authentication, validation and other ordinary 4xx responses are not
      // transient. They must fail immediately rather than retrying bad data.
      if (nonRetryableHttpResponse || attempt === maxAttempts) {
        throw new Error(
          "Phase 4 webhook delivery failed after " + attempt +
          " attempt(s): " + lastFailure
        );
      }
    }

    // Bounded exponential backoff: 500 ms, then 1,000 ms.
    Utilities.sleep(500 * Math.pow(2, attempt - 1));
  }

  throw new Error("Phase 4 webhook delivery failed: " + lastFailure);
}
