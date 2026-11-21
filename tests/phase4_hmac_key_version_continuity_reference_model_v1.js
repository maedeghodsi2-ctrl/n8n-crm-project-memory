'use strict';

// Phase 4 HMAC key-version continuity reference model.
// Run: node tests/phase4_hmac_key_version_continuity_reference_model_v1.js
//
// Evidence class: SYNTHETIC_REFERENCE_MODEL_ONLY.
// Public deterministic test keys and non-routable test strings only.
// This is not the deployed n8n Crypto v2 runtime or a production key test.

const crypto = require('node:crypto');

let assertionCount = 0;
const results = [];

function same(actual, expected, label) {
  assertionCount += 1;
  if (actual !== expected) throw new Error(label);
}

function secretMatches(actual, expected, label) {
  assertionCount += 1;
  if (actual !== expected) throw new Error(label);
}

function lacksOwn(object, key, label) {
  assertionCount += 1;
  if (Object.prototype.hasOwnProperty.call(object, key)) throw new Error(label);
}

function recordCase(id, name, fn) {
  fn();
  results.push({ id, name, result: 'PASS' });
}

const SYNTHETIC_KEYS = Object.freeze({
  k1: 'PHASE4-SYNTHETIC-HMAC-TEST-ONLY-KEY-2026-11-21',
  k2: 'PHASE4-SYNTHETIC-HMAC-TEST-ONLY-KEY-K2-2026-11-21'
});

const TEST_BUSINESS = 'INSTALL-TEST-01';
const TEST_RECIPIENT_A = '+999000000001';
const TEST_RECIPIENT_B = '+999000000002';
const TEST_SCOPE = 'internal_stop';
const TEST_CHANNEL = 'sms';
const CHECKED_AT = '2026-11-21T00:00:00.000Z';

function buildCanonicalInput(businessId, canonicalRecipient) {
  return 'PH4|SUPPRESSION|v1|installation|' +
    businessId + '|' + TEST_CHANNEL + '|' + canonicalRecipient;
}

function hmacHex(secret, value) {
  return crypto.createHmac('sha256', Buffer.from(secret, 'utf8'))
    .update(value, 'utf8')
    .digest('hex');
}

function candidateToken(keyStore, keyVersion, businessId, canonicalRecipient) {
  const secret = keyStore[keyVersion];
  if (typeof secret !== 'string' || secret.length === 0) return null;
  return hmacHex(secret, buildCanonicalInput(businessId, canonicalRecipient));
}

function makeLedgerRow(input) {
  return {
    business_id: input.business_id,
    suppression_scope: input.suppression_scope || TEST_SCOPE,
    channel: input.channel || TEST_CHANNEL,
    key_version: input.key_version,
    recipient_token: input.recipient_token,
    status: input.status || 'active',
    effective_at: input.effective_at || '2026-11-01T00:00:00.000Z',
    retain_until: input.retain_until
  };
}

// The lookup iterates all retained versions. It returns only safe status data;
// candidate tokens and key material never escape this function.
function evaluateOutbound(input) {
  if (!Array.isArray(input.retainedKeyVersions) || input.retainedKeyVersions.length === 0) {
    return { status: 'unavailable', release_allowed: false, reason: 'retained_key_versions_missing' };
  }

  const uniqueVersions = [...new Set(input.retainedKeyVersions)];
  if (uniqueVersions.length !== input.retainedKeyVersions.length) {
    return { status: 'unavailable', release_allowed: false, reason: 'retained_key_versions_ambiguous' };
  }

  for (const version of uniqueVersions) {
    const token = candidateToken(input.keyStore, version, input.business_id, input.canonical_recipient);
    if (!token) {
      return { status: 'unavailable', release_allowed: false, reason: 'retained_key_unavailable' };
    }

    if (Array.isArray(input.readFailureVersions) && input.readFailureVersions.includes(version)) {
      return { status: 'unavailable', release_allowed: false, reason: 'ledger_read_unavailable' };
    }

    const row = (input.ledgerRows || []).find((candidate) =>
      candidate.business_id === input.business_id &&
      candidate.suppression_scope === TEST_SCOPE &&
      candidate.channel === TEST_CHANNEL &&
      candidate.key_version === version &&
      candidate.recipient_token === token
    );

    if (row && row.status === 'active') {
      const effectiveAt = Date.parse(row.effective_at);
      const checkedAt = Date.parse(input.checked_at || CHECKED_AT);
      if (!Number.isFinite(effectiveAt) || !Number.isFinite(checkedAt)) {
        return { status: 'unavailable', release_allowed: false, reason: 'suppression_time_unavailable' };
      }
      if (effectiveAt <= checkedAt) {
        // retain_until is deliberately not used to clear an active STOP.
        return { status: 'blocked', release_allowed: false, reason: 'active_stop_match' };
      }
    }
  }

  return { status: 'clear', release_allowed: true };
}

function canRetireKey(input) {
  if (input.retentionPolicyApproved !== true || input.purgeAuditReadback !== true) {
    return false;
  }
  return !(input.ledgerRows || []).some((row) => row.key_version === input.keyVersion);
}

const expectedA = 'e591c5b93dd8d78ddf86479246e2c19995c15f51833e3200e626a93a9a1fb4e4';
const expectedB = 'acdb589f136d02609b62c1f875bae67cf83c5e29ae46113ed519d70a0f09b167';
const tokenK1A = candidateToken(SYNTHETIC_KEYS, 'k1', TEST_BUSINESS, TEST_RECIPIENT_A);
const tokenK1B = candidateToken(SYNTHETIC_KEYS, 'k1', TEST_BUSINESS, TEST_RECIPIENT_B);
const tokenK2A = candidateToken(SYNTHETIC_KEYS, 'k2', TEST_BUSINESS, TEST_RECIPIENT_A);

recordCase('KV-01', 'Existing two synthetic HMAC-SHA256 known-answer vectors remain exact', () => {
  secretMatches(tokenK1A, expectedA, 'synthetic vector A digest mismatch');
  secretMatches(tokenK1B, expectedB, 'synthetic vector B digest mismatch');
  same(/^[0-9a-f]{64}$/.test(tokenK1A), true, 'vector A must be lowercase 64-hex');
  same(/^[0-9a-f]{64}$/.test(tokenK1B), true, 'vector B must be lowercase 64-hex');
});

recordCase('KV-02', 'Input/domain format version v1 is distinct from key version metadata k1', () => {
  const input = buildCanonicalInput(TEST_BUSINESS, TEST_RECIPIENT_A);
  same(input, 'PH4|SUPPRESSION|v1|installation|INSTALL-TEST-01|sms|+999000000001', 'canonical HMAC input changed');
  same(input.includes('|k1|'), false, 'key version must not be silently mixed into the domain input');
  const row = makeLedgerRow({
    business_id: TEST_BUSINESS,
    key_version: 'k1',
    recipient_token: tokenK1A
  });
  same(row.key_version, 'k1', 'key version remains separate ledger metadata');
});

recordCase('KV-03', 'Inbound token written under k1 is found by the same k1 outbound candidate', () => {
  const row = makeLedgerRow({
    business_id: TEST_BUSINESS,
    key_version: 'k1',
    recipient_token: tokenK1A
  });
  const result = evaluateOutbound({
    business_id: TEST_BUSINESS,
    canonical_recipient: TEST_RECIPIENT_A,
    retainedKeyVersions: ['k1'],
    keyStore: SYNTHETIC_KEYS,
    ledgerRows: [row]
  });
  same(result.status, 'blocked', 'same key version must find STOP');
  same(result.release_allowed, false, 'matched STOP cannot release destination');
  lacksOwn(result, 'recipient_token', 'safe result must not expose token');
});

recordCase('KV-04', 'An old active k1 STOP blocks when k2 is current and both versions are retained', () => {
  const oldRow = makeLedgerRow({
    business_id: TEST_BUSINESS,
    key_version: 'k1',
    recipient_token: tokenK1A
  });
  const result = evaluateOutbound({
    business_id: TEST_BUSINESS,
    canonical_recipient: TEST_RECIPIENT_A,
    currentWriteKeyVersion: 'k2',
    retainedKeyVersions: ['k1', 'k2'],
    keyStore: SYNTHETIC_KEYS,
    ledgerRows: [oldRow]
  });
  same(result.status, 'blocked', 'old k1 suppression must remain effective during k2 overlap');
  same(result.release_allowed, false, 'old key match must block release');
});

recordCase('KV-05', 'A current k2 STOP is found in the k2 ledger namespace', () => {
  const currentRow = makeLedgerRow({
    business_id: TEST_BUSINESS,
    key_version: 'k2',
    recipient_token: tokenK2A
  });
  const result = evaluateOutbound({
    business_id: TEST_BUSINESS,
    canonical_recipient: TEST_RECIPIENT_A,
    retainedKeyVersions: ['k1', 'k2'],
    keyStore: SYNTHETIC_KEYS,
    ledgerRows: [currentRow]
  });
  same(result.status, 'blocked', 'current k2 suppression must match');
});

recordCase('KV-06', 'Clear is returned only when all retained keys and ledger reads succeed with no match', () => {
  const result = evaluateOutbound({
    business_id: TEST_BUSINESS,
    canonical_recipient: TEST_RECIPIENT_B,
    retainedKeyVersions: ['k1', 'k2'],
    keyStore: SYNTHETIC_KEYS,
    ledgerRows: []
  });
  same(result.status, 'clear', 'complete all-version no-match may clear');
  same(result.release_allowed, true, 'release proof must be positive only after all versions pass');
  lacksOwn(result, 'recipient_token', 'clear proof must not expose token');
});

recordCase('KV-07', 'Missing retained k1 credential is unavailable and cannot fall back to k2', () => {
  const result = evaluateOutbound({
    business_id: TEST_BUSINESS,
    canonical_recipient: TEST_RECIPIENT_B,
    retainedKeyVersions: ['k1', 'k2'],
    keyStore: { k2: SYNTHETIC_KEYS.k2 },
    ledgerRows: []
  });
  same(result.status, 'unavailable', 'missing retained key must fail closed');
  same(result.release_allowed, false, 'no fallback release');
});

recordCase('KV-08', 'Any versioned ledger read failure is unavailable', () => {
  const result = evaluateOutbound({
    business_id: TEST_BUSINESS,
    canonical_recipient: TEST_RECIPIENT_B,
    retainedKeyVersions: ['k1', 'k2'],
    keyStore: SYNTHETIC_KEYS,
    ledgerRows: [],
    readFailureVersions: ['k1']
  });
  same(result.status, 'unavailable', 'ledger read error must fail closed');
  same(result.release_allowed, false, 'ledger read error cannot release');
});

recordCase('KV-09', 'An active STOP past retain_until still blocks and is never filtered out', () => {
  const overdueRow = makeLedgerRow({
    business_id: TEST_BUSINESS,
    key_version: 'k1',
    recipient_token: tokenK1A,
    status: 'active',
    effective_at: '2026-11-01T00:00:00.000Z',
    retain_until: '2026-11-02T00:00:00.000Z'
  });
  const result = evaluateOutbound({
    business_id: TEST_BUSINESS,
    canonical_recipient: TEST_RECIPIENT_A,
    retainedKeyVersions: ['k1'],
    keyStore: SYNTHETIC_KEYS,
    ledgerRows: [overdueRow],
    checked_at: CHECKED_AT
  });
  same(result.status, 'blocked', 'retain_until must not clear active STOP');
});

recordCase('KV-10', 'A key cannot retire while any ledger row still depends on it, even after retain_until', () => {
  const overdueActiveRow = makeLedgerRow({
    business_id: TEST_BUSINESS,
    key_version: 'k1',
    recipient_token: tokenK1A,
    status: 'active',
    retain_until: '2026-11-02T00:00:00.000Z'
  });
  same(canRetireKey({
    keyVersion: 'k1',
    ledgerRows: [overdueActiveRow],
    retentionPolicyApproved: true,
    purgeAuditReadback: true
  }), false, 'active row prevents key retirement regardless of retain_until');
});

recordCase('KV-11', 'Key retirement requires owner-approved retention, purge audit and no dependent rows', () => {
  same(canRetireKey({
    keyVersion: 'k1',
    ledgerRows: [],
    retentionPolicyApproved: false,
    purgeAuditReadback: true
  }), false, 'missing approved retention policy prevents retirement');
  same(canRetireKey({
    keyVersion: 'k1',
    ledgerRows: [],
    retentionPolicyApproved: true,
    purgeAuditReadback: false
  }), false, 'missing purge audit readback prevents retirement');
  same(canRetireKey({
    keyVersion: 'k1',
    ledgerRows: [],
    retentionPolicyApproved: true,
    purgeAuditReadback: true
  }), true, 'fully approved empty namespace may retire');
});

const report = {
  suite: 'PHASE4_HMAC_KEY_VERSION_CONTINUITY_REFERENCE_MODEL_V1',
  evidence_class: 'PASS_SYNTHETIC_REFERENCE_MODEL_ONLY',
  scenarios_total: results.length,
  scenarios_passed: results.filter((x) => x.result === 'PASS').length,
  assertions_total: assertionCount,
  assertions_failed: 0,
  cases: results,
  synthetic_keys_only: true,
  synthetic_recipient_strings_only: true,
  key_material_returned: false,
  hmac_inputs_returned: false,
  tokens_returned: false,
  n8n_crypto_runtime_invoked: false,
  n8n_workflow_invoked: false,
  database_accessed: false,
  provider_called: false,
  production_evidence: false
};

same(report.scenarios_passed, report.scenarios_total, 'all scenarios must pass');
report.assertions_total = assertionCount;
console.log(JSON.stringify(report, null, 2));
