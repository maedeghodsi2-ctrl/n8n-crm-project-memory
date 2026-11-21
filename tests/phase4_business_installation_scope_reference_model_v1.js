'use strict';

// Phase 4 synthetic reference model: one trusted Business scope per installation.
// Run: node tests/phase4_business_installation_scope_reference_model_v1.js
//
// Evidence class: SYNTHETIC_REFERENCE_MODEL_ONLY.
// This file performs no n8n, HMAC/Crypto, Google Sheets, PostgreSQL, SMS.ir,
// or other network I/O. All identifiers and line references are synthetic.

const assert = require('node:assert/strict');

let assertionCount = 0;
const results = [];

function same(actual, expected, label) {
  assertionCount += 1;
  assert.strictEqual(actual, expected, label);
}

function lacksOwn(object, key, label) {
  assertionCount += 1;
  assert.equal(Object.prototype.hasOwnProperty.call(object, key), false, label);
}

function recordCase(id, name, fn) {
  fn();
  results.push({ id, name, result: 'PASS' });
}

function trustedBusinessId(value) {
  if (typeof value !== 'string' || value.length === 0 || value.trim() !== value) {
    return null;
  }
  return value;
}

// The fixed installation Business_ID is authoritative. Untrusted values are
// intentionally not inputs to tenant selection. The exact registered line row
// is provenance and must independently match the installation identity.
function resolveInboundLine(input) {
  const businessId = trustedBusinessId(input.Configured_Business_ID);
  if (!businessId) {
    return { status: 'unavailable', reason: 'configured_business_id_missing_or_ambiguous' };
  }

  const matches = (Array.isArray(input.lineRows) ? input.lineRows : []).filter((row) =>
    row.Provider_Name === input.Provider_Name &&
    row.Environment === input.Environment &&
    row.Destination_Line_Reference === input.Destination_Line_Reference
  );

  if (matches.length !== 1) {
    return {
      status: 'blocked',
      reason: matches.length === 0 ? 'verified_line_not_found' : 'verified_line_ambiguous'
    };
  }

  const row = matches[0];
  if (row.Enabled !== true || row.Verified !== true || row.Status !== 'active') {
    return { status: 'blocked', reason: 'line_not_enabled_verified_and_active' };
  }

  if (row.Business_ID !== businessId) {
    return { status: 'blocked', reason: 'installation_business_mismatch' };
  }

  return {
    status: 'unique',
    Business_ID: businessId,
    Destination_Line_Reference: row.Destination_Line_Reference
  };
}

// Policy-only model for the sender-side suppression proof. It never returns
// the raw destination; the real JIT adapter owns that release boundary.
function evaluateSuppressionGate(input) {
  const businessId = trustedBusinessId(input.Configured_Business_ID);
  if (!businessId) {
    return { status: 'unavailable', release_allowed: false, reason: 'configured_business_id_unavailable' };
  }

  const check = input.suppression_check;
  if (!check || check.Business_ID !== businessId) {
    return { status: 'blocked', release_allowed: false, reason: 'suppression_business_mismatch_or_missing' };
  }

  if (check.status !== 'clear') {
    return { status: 'blocked', release_allowed: false, reason: 'suppression_not_clear' };
  }

  return { status: 'clear', release_allowed: true, Business_ID: businessId };
}

// Inbox/Ledger scope is checked before persistence. The line row and any
// caller-provided scope must match the immutable installation identity.
function validateInboxLedgerScope(input) {
  const businessId = trustedBusinessId(input.Configured_Business_ID);
  if (!businessId) {
    return { allowed: false, reason: 'configured_business_id_unavailable' };
  }
  if (input.lineRowBusiness_ID !== businessId) {
    return { allowed: false, reason: 'line_row_business_mismatch' };
  }
  if (input.requestBusiness_ID !== businessId) {
    return { allowed: false, reason: 'request_business_mismatch' };
  }
  return { allowed: true, Business_ID: businessId };
}

function makeLine(reference, businessId) {
  return {
    Provider_Name: 'SMS.ir',
    Environment: 'sandbox',
    Destination_Line_Reference: reference,
    Business_ID: businessId,
    Enabled: true,
    Verified: true,
    Status: 'active'
  };
}

const lines = [
  makeLine('LINE-REF-A1', 'BIZ-A'),
  makeLine('LINE-REF-A2', 'BIZ-A'),
  makeLine('LINE-REF-B1', 'BIZ-B')
];

recordCase('BS-01', 'Matching verified line resolves only under fixed installation Business_ID', () => {
  const result = resolveInboundLine({
    Configured_Business_ID: 'BIZ-A',
    lineRows: lines,
    Provider_Name: 'SMS.ir',
    Environment: 'sandbox',
    Destination_Line_Reference: 'LINE-REF-A1'
  });
  same(result.status, 'unique', 'matching line must resolve');
  same(result.Business_ID, 'BIZ-A', 'scope must come from installation config');
  same(result.Destination_Line_Reference, 'LINE-REF-A1', 'opaque line reference is preserved');
  lacksOwn(result, 'recipient_token', 'resolver must not create a token');
  lacksOwn(result, 'hmac_input', 'resolver must not expose HMAC input');
});

recordCase('BS-02', 'A line belonging to another Business is blocked before Inbox actionability', () => {
  const result = resolveInboundLine({
    Configured_Business_ID: 'BIZ-A',
    lineRows: lines,
    Provider_Name: 'SMS.ir',
    Environment: 'sandbox',
    Destination_Line_Reference: 'LINE-REF-B1'
  });
  same(result.status, 'blocked', 'cross-Business line must block');
  same(result.reason, 'installation_business_mismatch', 'mismatch reason must be explicit');
  lacksOwn(result, 'Business_ID', 'blocked resolver must not expose actionable Business scope');
  lacksOwn(result, 'recipient_token', 'no token on mismatch');
});

recordCase('BS-03', 'Missing, blank, padded or ambiguous installation ID is unavailable', () => {
  for (const value of [undefined, null, '', ' BIZ-A ', ['BIZ-A', 'BIZ-B']]) {
    const result = resolveInboundLine({
      Configured_Business_ID: value,
      lineRows: lines,
      Provider_Name: 'SMS.ir',
      Environment: 'sandbox',
      Destination_Line_Reference: 'LINE-REF-A1'
    });
    same(result.status, 'unavailable', 'invalid installation identity must fail closed');
    lacksOwn(result, 'recipient_token', 'invalid identity must not produce a token');
  }
});

recordCase('BS-04', 'Two different verified lines in one installation share one Business scope', () => {
  const a1 = resolveInboundLine({
    Configured_Business_ID: 'BIZ-A', lineRows: lines,
    Provider_Name: 'SMS.ir', Environment: 'sandbox',
    Destination_Line_Reference: 'LINE-REF-A1'
  });
  const a2 = resolveInboundLine({
    Configured_Business_ID: 'BIZ-A', lineRows: lines,
    Provider_Name: 'SMS.ir', Environment: 'sandbox',
    Destination_Line_Reference: 'LINE-REF-A2'
  });
  same(a1.status, 'unique', 'first line should resolve');
  same(a2.status, 'unique', 'second line should resolve');
  same(a1.Business_ID, a2.Business_ID, 'both lines must share installation scope');
  same(a1.Business_ID, 'BIZ-A', 'scope must remain fixed');
  same(a1.Destination_Line_Reference === a2.Destination_Line_Reference, false, 'line provenance remains distinct');
});

recordCase('BS-05', 'Untrusted Business_ID values cannot override installation scope', () => {
  const result = resolveInboundLine({
    Configured_Business_ID: 'BIZ-A',
    lineRows: lines,
    Provider_Name: 'SMS.ir',
    Environment: 'sandbox',
    Destination_Line_Reference: 'LINE-REF-A1',
    callerBusiness_ID: 'BIZ-B',
    providerBusiness_ID: 'BIZ-B',
    customerBusiness_ID: 'BIZ-B',
    llmBusiness_ID: 'BIZ-B'
  });
  same(result.status, 'unique', 'trusted line and fixed identity remain valid');
  same(result.Business_ID, 'BIZ-A', 'untrusted overrides are ignored');
  lacksOwn(result, 'callerBusiness_ID', 'caller ID is not propagated');
  lacksOwn(result, 'providerBusiness_ID', 'provider ID is not propagated');
});

recordCase('BS-06', 'Primary/JIT suppression evidence with wrong Business_ID never releases destination', () => {
  const wrong = evaluateSuppressionGate({
    Configured_Business_ID: 'BIZ-A',
    suppression_check: { status: 'clear', Business_ID: 'BIZ-B' },
    recipient_destination: 'SYNTHETIC-DESTINATION-DO-NOT-RETURN'
  });
  same(wrong.status, 'blocked', 'wrong tenant suppression proof must block');
  same(wrong.release_allowed, false, 'destination release must remain false');
  lacksOwn(wrong, 'recipient_destination', 'gate result never returns raw destination');

  const unavailable = evaluateSuppressionGate({
    Configured_Business_ID: 'BIZ-A',
    suppression_check: { status: 'unavailable', Business_ID: 'BIZ-A' }
  });
  same(unavailable.status, 'blocked', 'unavailable suppression proof must block');

  const valid = evaluateSuppressionGate({
    Configured_Business_ID: 'BIZ-A',
    suppression_check: { status: 'clear', Business_ID: 'BIZ-A' }
  });
  same(valid.release_allowed, true, 'only exact clear proof with same tenant may pass');
  lacksOwn(valid, 'recipient_destination', 'clear proof contains no raw destination');
});

recordCase('BS-07', 'Inbox/Ledger rejects line-row or caller Business_ID instead of installation ID', () => {
  const wrongLine = validateInboxLedgerScope({
    Configured_Business_ID: 'BIZ-A',
    lineRowBusiness_ID: 'BIZ-B',
    requestBusiness_ID: 'BIZ-A'
  });
  same(wrongLine.allowed, false, 'line-row mismatch must reject before persistence');

  const wrongRequest = validateInboxLedgerScope({
    Configured_Business_ID: 'BIZ-A',
    lineRowBusiness_ID: 'BIZ-A',
    requestBusiness_ID: 'BIZ-B'
  });
  same(wrongRequest.allowed, false, 'caller/request scope mismatch must reject before persistence');

  const valid = validateInboxLedgerScope({
    Configured_Business_ID: 'BIZ-A',
    lineRowBusiness_ID: 'BIZ-A',
    requestBusiness_ID: 'BIZ-A'
  });
  same(valid.allowed, true, 'only fixed same-Business scope may persist');
  same(valid.Business_ID, 'BIZ-A', 'persisted scope derives from installation identity');
});

recordCase('BS-DEF-01', 'Duplicate exact line references are ambiguous, not unique', () => {
  const duplicateLines = [
    makeLine('LINE-DUP', 'BIZ-A'),
    makeLine('LINE-DUP', 'BIZ-A')
  ];
  const result = resolveInboundLine({
    Configured_Business_ID: 'BIZ-A',
    lineRows: duplicateLines,
    Provider_Name: 'SMS.ir',
    Environment: 'sandbox',
    Destination_Line_Reference: 'LINE-DUP'
  });
  same(result.status, 'blocked', 'duplicate line reference must block');
  same(result.reason, 'verified_line_ambiguous', 'ambiguity reason must be explicit');
  lacksOwn(result, 'Business_ID', 'ambiguous row must not expose tenant scope');
});

const report = {
  suite: 'PHASE4_BUSINESS_INSTALLATION_SCOPE_REFERENCE_MODEL_V1',
  evidence_class: 'PASS_SYNTHETIC_REFERENCE_MODEL_ONLY',
  runtime_contract: 'one fixed Configured_Business_ID per workflow installation',
  scenarios_total: results.length,
  scenarios_passed: results.filter((x) => x.result === 'PASS').length,
  assertions_total: assertionCount,
  assertions_failed: 0,
  cases: results,
  io_performed: false,
  hmac_performed: false,
  n8n_workflow_invoked: false,
  database_accessed: false,
  provider_called: false,
  raw_phone_or_secret_used: false,
  production_evidence: false
};

same(report.scenarios_passed, report.scenarios_total, 'all scenarios must pass');
report.assertions_total = assertionCount;
console.log(JSON.stringify(report, null, 2));
