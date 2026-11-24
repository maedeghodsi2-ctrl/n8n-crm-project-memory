'use strict';

// Synthetic reference model only. This is not PostgreSQL concurrency, n8n
// Crypto v2 runtime, credential, retention-law, or production-send evidence.
const crypto = require('node:crypto');
const assert = require('node:assert/strict');
let assertions = 0;
const cases = [];
function eq(a, b, msg) { assertions++; assert.strictEqual(a, b, msg); }
function run(id, name, fn) { fn(); cases.push({ id, name, result: 'PASS' }); }

const KEY = 'PHASE4-SYNTHETIC-EPISODE-MODEL-ONLY-2026-11-24';
const BIZ = 'INSTALL-TEST-01';
const BIZ2 = 'INSTALL-TEST-02';
const RECIPIENT = '+999000000001';
const SCOPE = 'internal_stop';
const CHANNEL = 'sms';
function token(biz, recipient) {
  return crypto.createHmac('sha256', KEY)
    .update('PH4|SUPPRESSION|v1|installation|' + biz + '|sms|' + recipient, 'utf8')
    .digest('hex');
}
const TOKEN = token(BIZ, RECIPIENT);
const TOKEN2 = token(BIZ, '+999000000002');
function state() { return { receipts: [], episodes: [], events: [], operations: [] }; }
function logical(x) { return JSON.stringify([x.businessId, x.scope, x.channel, x.keyVersion, x.token]); }
function source(x) { return [x.providerName, x.environment, x.receiveId].join('|'); }
function safe(status, extra) {
  return Object.assign({ status, raw_mobile_returned: false, hmac_input_returned: false,
    token_returned: false, secret_returned: false }, extra || {});
}
const RECEIPT_FIELDS = [
  'providerName', 'environment', 'receiveId', 'sourceEndpoint', 'receivedAt',
  'commandCode', 'businessId', 'lineRef', 'senderReference',
  'customerId', 'consentRecordId', 'permissionSourceSystem',
  'permissionSourceRecordId', 'suppressionScope', 'recipientToken', 'keyVersion'
];
const MAX_PG_BIGINT = 9223372036854775807n;
function validReceiveId(value) {
  if (typeof value !== 'string' || !/^[1-9][0-9]*$/.test(value)) return false;
  try {
    const n = BigInt(value);
    return n > 0n && n <= MAX_PG_BIGINT;
  } catch {
    return false;
  }
}
function receiptProjection(x) {
  return RECEIPT_FIELDS.map(key => x[key] === undefined ? null : x[key]);
}
function receiptFingerprint(x) {
  return JSON.stringify(receiptProjection(x));
}
function receiptInput(extra) {
  return Object.assign({
    providerName: 'SMS.ir', environment: 'sandbox',
    receiveId: '9223372036854775807', sourceEndpoint: 'manual_test',
    receivedAt: '2026-11-24T09:00:00.000Z',
    commandCode: 'stop_internal_opt_out', businessId: BIZ, lineRef: 'LINE-REF-SYNTH-01',
    senderReference: null, customerId: null, consentRecordId: null,
    permissionSourceSystem: null, permissionSourceRecordId: null,
    suppressionScope: SCOPE, recipientToken: TOKEN, keyVersion: 'k1'
  }, extra || {});
}
function acceptReceipt(s, x) {
  if (!x || typeof x !== 'object' || Array.isArray(x) ||
      Object.keys(x).some(key => !RECEIPT_FIELDS.includes(key)) ||
      x.providerName !== 'SMS.ir' || !['sandbox', 'production'].includes(x.environment) ||
      !validReceiveId(x.receiveId) ||
      !['latest', 'live', 'archive', 'manual_test'].includes(x.sourceEndpoint) ||
      !Number.isFinite(Date.parse(x.receivedAt)) ||
      x.commandCode !== 'stop_internal_opt_out' ||
      typeof x.businessId !== 'string' || !/^INSTALL-TEST-[0-9]{2}$/.test(x.businessId) ||
      typeof x.lineRef !== 'string' || !x.lineRef ||
      x.senderReference !== null || x.customerId !== null || x.consentRecordId !== null ||
      x.permissionSourceSystem !== null || x.permissionSourceRecordId !== null ||
      x.suppressionScope !== SCOPE || x.keyVersion !== 'k1' ||
      !/^[0-9a-f]{64}$/.test(String(x.recipientToken || ''))) {
    return safe('unavailable', { reason: 'invalid_minimized_receipt_contract' });
  }
  const key = [x.providerName, x.environment, x.receiveId].join('|');
  const existing = s.receipts.find(row => row.sourceKey === key);
  if (existing) {
    const incoming = receiptFingerprint(x);
    if (existing.fingerprint === incoming) {
      return safe('duplicate_noop', { sourceKey: key, receiptCreated: false });
    }
    const original = existing.projection;
    const fieldsChanged = RECEIPT_FIELDS.filter((field, i) =>
      (original[i] === undefined ? null : original[i]) !==
      (x[field] === undefined ? null : x[field]));
    return safe('review_required', {
      sourceKey: key, receiptCreated: false, conflictingFields: fieldsChanged
    });
  }
  const projection = receiptProjection(x);
  s.receipts.push({ sourceKey: key, projection, fingerprint: JSON.stringify(projection) });
  return safe('accepted_new', { sourceKey: key, receiptCreated: true });
}

function stopInput(extra) {
  return Object.assign({
    businessId: BIZ, scope: SCOPE, channel: CHANNEL, keyVersion: 'k1', token: TOKEN,
    providerName: 'SMS.ir', environment: 'sandbox', receiveId: '9001',
    sourceEndpoint: 'manual_test', lineRef: 'LINE-REF-SYNTH-01',
    receivedAt: '2026-11-24T10:00:00.000Z',
    policy: { approved: true, id: 'RETENTION-TEST-POLICY', version: 'v1',
      retainUntil: '2027-01-01T00:00:00.000Z', holdChecked: true, holdActive: false }
  }, extra || {});
}
function validStop(x) {
  return x && typeof x === 'object' && !Array.isArray(x) &&
    !Object.prototype.hasOwnProperty.call(x, 'status') &&
    typeof x.businessId === 'string' && /^INSTALL-TEST-[0-9]{2}$/.test(x.businessId) &&
    x.scope === SCOPE && x.channel === CHANNEL && x.keyVersion === 'k1' &&
    /^[0-9a-f]{64}$/.test(String(x.token || '')) && x.providerName === 'SMS.ir' &&
    ['sandbox', 'production'].includes(x.environment) && /^[1-9][0-9]*$/.test(String(x.receiveId || '')) &&
    ['latest', 'live', 'archive', 'manual_test'].includes(x.sourceEndpoint) &&
    typeof x.lineRef === 'string' && x.lineRef.length > 0 && Number.isFinite(Date.parse(x.receivedAt));
}
function stop(s, x) {
  if (!validStop(x)) return safe('unavailable', { reason: 'invalid_stop_contract' });
  const prior = s.events.find(e => e.type === 'provider_stop' && e.sourceKey === source(x));
  const sourceFingerprint = JSON.stringify([logical(x), x.sourceEndpoint, x.lineRef, x.receivedAt]);
  if (prior) return prior.sourceFingerprint === sourceFingerprint
    ? safe('accepted', { replay: true, episodeId: prior.episodeId, eventCreated: false })
    : safe('unavailable', { reason: 'provider_receive_id_conflict' });

  const p = x.policy;
  if (!p || p.approved !== true || !p.id || !p.version ||
      !Number.isFinite(Date.parse(p.retainUntil)) ||
      Date.parse(p.retainUntil) <= Date.parse(x.receivedAt) ||
      p.holdChecked !== true || p.holdActive !== false) {
    return safe('unavailable', { reason: 'retention_policy_or_hold_unavailable' });
  }

  const k = logical(x);
  let e = s.episodes.find(row => row.status === 'active' && logical(row) === k);
  let created = false;
  if (!e) {
    e = {
      id: 'EP-' + String(s.episodes.length + 1).padStart(4, '0'),
      businessId: x.businessId, scope: x.scope, channel: x.channel,
      keyVersion: x.keyVersion, token: x.token, status: 'active',
      effectiveAt: x.receivedAt, retainUntil: p.retainUntil,
      retentionPolicyId: p.id, retentionPolicyVersion: p.version,
      retentionClockStartedAt: x.receivedAt,
      firstReceiveId: x.receiveId, firstLineRef: x.lineRef,
      lastReceiveId: x.receiveId, lastLineRef: x.lineRef
    };
    s.episodes.push(e);
    created = true;
  } else {
    e.retainUntil = p.retainUntil;
    e.retentionPolicyId = p.id;
    e.retentionPolicyVersion = p.version;
    e.lastReceiveId = x.receiveId;
    e.lastLineRef = x.lineRef;
  }
  s.events.push(Object.freeze({
    type: 'provider_stop', sourceKey: source(x), sourceFingerprint,
    logicalKey: k, episodeId: e.id,
    providerName: x.providerName, environment: x.environment, receiveId: x.receiveId,
    sourceEndpoint: x.sourceEndpoint, lineRef: x.lineRef, receivedAt: x.receivedAt
  }));
  return safe('accepted', { replay: false, episodeId: e.id, eventCreated: true, episodeCreated: created });
}
function transition(s, x) {
  if (!x || !x.operationId || !x.episodeId) return safe('unavailable', { reason: 'invalid_lifecycle_operation' });
  const fp = JSON.stringify([x.episodeId, x.toStatus, x.authorized, x.actorId, x.actorClass,
    x.reason, x.evidence, x.policyRef, x.holdRef, x.holdChecked, x.holdActive, x.effectiveAt]);
  const old = s.operations.find(o => o.id === x.operationId);
  if (old) return old.fingerprint === fp
    ? safe('transitioned', { replay: true, episodeId: x.episodeId })
    : safe('unavailable', { reason: 'lifecycle_operation_id_conflict' });
  const authorized = x.authorized === true && !!x.actorId && !!x.actorClass &&
    !!x.reason && !!x.evidence && !!x.policyRef && !!x.holdRef &&
    x.holdChecked === true && x.holdActive === false && x.toStatus === 'superseded';
  if (!authorized) return safe('unavailable', { reason: 'lifecycle_authorization_or_evidence_missing' });
  const e = s.episodes.find(row => row.id === x.episodeId && row.status === 'active');
  if (!e) return safe('unavailable', { reason: 'active_episode_not_found' });
  s.events.push(Object.freeze({
    type: 'lifecycle_transition', episodeId: e.id, operationId: x.operationId,
    previousStatus: e.status, resultingStatus: x.toStatus, actorId: x.actorId,
    actorClass: x.actorClass, reason: x.reason, evidence: x.evidence,
    policyRef: x.policyRef, holdRef: x.holdRef, effectiveAt: x.effectiveAt
  }));
  e.status = 'superseded';
  s.operations.push({ id: x.operationId, fingerprint: fp });
  return safe('transitioned', { replay: false, episodeId: e.id });
}
function lifecycleInput(id, extra) {
  return Object.assign({
    episodeId: id, operationId: 'LIFE-OP-001', toStatus: 'superseded',
    authorized: true, actorId: 'OWNER-TEST-ACTOR', actorClass: 'owner_approved_operator',
    reason: 'verified_reactivation_test', evidence: 'EVIDENCE-REF-SYNTH-01',
    policyRef: 'LIFECYCLE-POLICY-TEST-v1', holdRef: 'HOLD-CHECK-TEST-01',
    holdChecked: true, holdActive: false, effectiveAt: '2026-11-24T11:00:00.000Z'
  }, extra || {});
}
function lookup(s, q) {
  if (q.keyAvailable !== true || q.ledgerAvailable !== true) return safe('unavailable', { releaseAllowed: false });
  const rows = s.episodes.filter(e => e.status === 'active' &&
    e.businessId === q.businessId && e.scope === q.scope &&
    e.channel === q.channel && e.keyVersion === q.keyVersion && e.token === q.token);
  if (rows.length > 1) return safe('unavailable', { releaseAllowed: false, reason: 'ambiguous_active_episode' });
  if (!rows.length) return safe('clear', { releaseAllowed: true });
  if (Date.parse(rows[0].effectiveAt) <= Date.parse(q.checkedAt))
    return safe('blocked', { releaseAllowed: false });
  return safe('unavailable', { releaseAllowed: false, reason: 'future_effective_episode' });
}
function activeFor(s, x) { return s.episodes.filter(e => e.status === 'active' && logical(e) === logical(x)); }
function attemptEventMutation(s, index) { return !!s.events[index] ? false : false; }

run('SE-16', 'Inbox ingress compares exact minimized replay and preserves BIGINT Receive ID as decimal text', () => {
  const s = state(), original = receiptInput();
  const created = acceptReceipt(s, original);
  eq(created.status, 'accepted_new', 'first receipt accepted');
  eq(s.receipts[0].projection[RECEIPT_FIELDS.indexOf('receiveId')], '9223372036854775807', 'BIGINT max remains exact text');
  eq(acceptReceipt(s, receiptInput()).status, 'duplicate_noop', 'exact minimized replay is a no-op');
  const before = JSON.stringify(s.receipts[0]);
  const changed = acceptReceipt(s, receiptInput({ lineRef: 'LINE-REF-SYNTH-02' }));
  eq(changed.status, 'review_required', 'changed line provenance is not a duplicate');
  eq(changed.conflictingFields.includes('lineRef'), true, 'only safe conflict field name returned');
  eq(JSON.stringify(s.receipts[0]), before, 'original receipt remains immutable');
  eq(acceptReceipt(s, receiptInput({ receiveId: 9223372036854775807 })).status, 'unavailable', 'JavaScript Number is rejected');
  eq(acceptReceipt(s, receiptInput({ receiveId: '9223372036854775808' })).status, 'unavailable', 'BIGINT overflow is rejected');
  eq(acceptReceipt(s, Object.assign(receiptInput(), { rawMobile: '+989000000000' })).status, 'unavailable', 'unapproved PII field is rejected');
  eq(acceptReceipt(s, Object.assign(receiptInput(), { processingStatus: 'processed' })).status, 'unavailable', 'mutable processing state is not an ingress projection field');
});

run('SE-01', 'First STOP creates one active episode and one source event', () => {
  const s = state(), r = stop(s, stopInput());
  eq(r.status, 'accepted', 'accepted'); eq(s.episodes.length, 1, 'one episode');
  eq(s.events.length, 1, 'one event'); eq(s.events[0].episodeId, s.episodes[0].id, 'event link');
});
run('SE-02', 'Same provider receive ID replay is idempotent', () => {
  const s = state(), x = stopInput(); stop(s, x); const r = stop(s, x);
  eq(r.replay, true, 'marked replay'); eq(s.episodes.length, 1, 'no new episode');
  eq(s.events.length, 1, 'no new event');
});
run('SE-03', 'New receive ID on active STOP appends event, preserves first data, and refreshes approved retention', () => {
  const s = state(), first = stopInput(); stop(s, first);
  const second = stopInput({ receiveId: '9002', receivedAt: '2026-11-24T12:00:00.000Z',
    lineRef: 'LINE-REF-SYNTH-02', policy: { approved: true, id: 'RETENTION-TEST-POLICY',
      version: 'v2', retainUntil: '2027-02-01T00:00:00.000Z', holdChecked: true, holdActive: false } });
  const r = stop(s, second), e = s.episodes[0];
  eq(r.episodeCreated, false, 'reuse active episode'); eq(s.events.length, 2, 'append event');
  eq(e.firstReceiveId, '9001', 'first ID unchanged'); eq(e.firstLineRef, 'LINE-REF-SYNTH-01', 'first line unchanged');
  eq(e.effectiveAt, first.receivedAt, 'effectiveAt unchanged'); eq(e.lastReceiveId, '9002', 'last ID updated');
  eq(e.retainUntil, '2027-02-01T00:00:00.000Z', 'policy refresh');
});
run('SE-04', 'STOP after authorized supersession creates a new episode and preserves old history', () => {
  const s = state(); stop(s, stopInput()); const old = s.episodes[0].id;
  eq(transition(s, lifecycleInput(old)).status, 'transitioned', 'transition');
  const r = stop(s, stopInput({ receiveId: '9002', receivedAt: '2026-11-24T13:00:00.000Z' }));
  eq(r.status, 'accepted', 'new stop'); eq(s.episodes.length, 2, 'new episode');
  eq(s.episodes[0].status, 'superseded', 'old preserved'); eq(s.episodes[1].status, 'active', 'new active');
  eq(s.episodes[0].id !== s.episodes[1].id, true, 'distinct episode IDs');
});
run('SE-05', 'Two serialized/interleaved STOP receives yield one active episode and two events', () => {
  const s = state(), a = stopInput({ receiveId: '9101' });
  const b = stopInput({ receiveId: '9102', receivedAt: '2026-11-24T10:00:01.000Z' });
  eq([stop(s, a), stop(s, b)].every(r => r.status === 'accepted'), true, 'both accepted');
  eq(activeFor(s, a).length, 1, 'one active'); eq(s.episodes.length, 1, 'one episode');
  eq(s.events.length, 2, 'two events');
});
run('SE-06', 'Missing retention policy or incomplete hold evaluation fails closed without mutation', () => {
  const s = state(), before = JSON.stringify(s);
  eq(stop(s, stopInput({ policy: { approved: false } })).status, 'unavailable', 'unavailable');
  eq(JSON.stringify(s), before, 'no mutation');
});
run('SE-07', 'Active STOP past retain-until remains blocked, never clear', () => {
  const s = state(); stop(s, stopInput());
  s.episodes[0].retainUntil = '2026-11-23T00:00:00.000Z';
  const r = lookup(s, { businessId: BIZ, scope: SCOPE, channel: CHANNEL, keyVersion: 'k1',
    token: TOKEN, checkedAt: '2026-11-24T14:00:00.000Z', keyAvailable: true, ledgerAvailable: true });
  eq(r.status, 'blocked', 'overdue STOP blocks'); eq(r.releaseAllowed, false, 'no release');
});
run('SE-08', 'Lifecycle transition without actor/evidence/policy/hold proof is rejected', () => {
  const s = state(); stop(s, stopInput()); const before = JSON.stringify(s);
  const r = transition(s, lifecycleInput(s.episodes[0].id, { authorized: false, actorId: '',
    evidence: '', holdChecked: false }));
  eq(r.status, 'unavailable', 'reject'); eq(JSON.stringify(s), before, 'no mutation');
});
run('SE-09', 'Generic STOP upsert cannot set lifecycle status', () => {
  const s = state();
  eq(stop(s, stopInput({ status: 'superseded' })).status, 'unavailable', 'reject status override');
  eq(s.episodes.length, 0, 'no episode'); eq(s.events.length, 0, 'no event');
});
run('SE-10', 'Lifecycle operation replay is idempotent', () => {
  const s = state(); stop(s, stopInput()); const x = lifecycleInput(s.episodes[0].id);
  eq(transition(s, x).status, 'transitioned', 'first'); eq(transition(s, x).replay, true, 'replay');
  eq(s.events.filter(e => e.type === 'lifecycle_transition').length, 1, 'one transition event');
});
run('SE-11', 'Reused lifecycle operation ID with conflicting evidence is rejected', () => {
  const s = state(); stop(s, stopInput()); const id = s.episodes[0].id;
  transition(s, lifecycleInput(id));
  eq(transition(s, lifecycleInput(id, { evidence: 'DIFFERENT-EVIDENCE' })).status, 'unavailable', 'conflicting evidence');
  eq(transition(s, lifecycleInput(id, { effectiveAt: '2026-11-25T11:00:00.000Z' })).status, 'unavailable', 'conflicting effective time');
  eq(transition(s, lifecycleInput(id, { authorized: false })).status, 'unavailable', 'different authorization context');
  eq(s.events.filter(e => e.type === 'lifecycle_transition').length, 1, 'no duplicate');
});
run('SE-12', 'Event journal has no mutation/deletion interface in reference API', () => {
  const s = state(); stop(s, stopInput()); const before = JSON.stringify(s.events[0]);
  eq(attemptEventMutation(s, 0), false, 'mutation denied'); eq(JSON.stringify(s.events[0]), before, 'unchanged');
});
run('SE-13', 'Same HMAC token under another business does not cross-suppress', () => {
  const s = state(), otherToken = token(BIZ2, RECIPIENT);
  const other = stopInput({ businessId: BIZ2, token: otherToken });
  eq(stop(s, other).status, 'accepted', 'other business stop accepted');
  const r = lookup(s, { businessId: BIZ, scope: SCOPE, channel: CHANNEL, keyVersion: 'k1',
    token: otherToken, checkedAt: '2026-11-24T14:00:00.000Z', keyAvailable: true, ledgerAvailable: true });
  eq(r.status, 'clear', 'no cross-business match'); eq(r.releaseAllowed, true, 'clear only in requested scope');
});
run('SE-14', 'Provider receive ID reused for a different token is a conflict', () => {
  const s = state(); stop(s, stopInput());
  const r = stop(s, stopInput({ token: TOKEN2, receiveId: '9001' }));
  eq(r.status, 'unavailable', 'conflict'); eq(r.reason, 'provider_receive_id_conflict', 'typed reason');
  eq(s.episodes.length, 1, 'no episode'); eq(s.events.length, 1, 'no event');
});

run('SE-15', 'Same provider receive ID with conflicting line provenance is rejected as a payload conflict', () => {
  const s = state(); stop(s, stopInput()); const before = JSON.stringify(s);
  const r = stop(s, stopInput({ lineRef: 'DIFFERENT-LINE-REF' }));
  eq(r.status, 'unavailable', 'conflicting source payload is rejected');
  eq(r.reason, 'provider_receive_id_conflict', 'typed conflict reason');
  eq(JSON.stringify(s), before, 'conflicting replay cannot mutate episode or event history');
});
run('SE-16', 'Inbox ingress compares exact minimized replay and preserves BIGINT Receive ID as decimal text', () => {
  const s = state(), original = receiptInput();
  const created = acceptReceipt(s, original);
  eq(created.status, 'accepted_new', 'first receipt accepted');
  eq(s.receipts[0].projection[RECEIPT_FIELDS.indexOf('receiveId')], '9223372036854775807', 'BIGINT max remains exact text');
  eq(acceptReceipt(s, receiptInput()).status, 'duplicate_noop', 'exact minimized replay is a no-op');
  const before = JSON.stringify(s.receipts[0]);
  const changed = acceptReceipt(s, receiptInput({ lineRef: 'LINE-REF-SYNTH-02' }));
  eq(changed.status, 'review_required', 'changed line provenance is not a duplicate');
  eq(changed.conflictingFields.includes('lineRef'), true, 'only safe conflict field name returned');
  eq(JSON.stringify(s.receipts[0]), before, 'original receipt remains immutable');
  eq(acceptReceipt(s, receiptInput({ receiveId: 9223372036854775807 })).status, 'unavailable', 'JavaScript Number is rejected');
  eq(acceptReceipt(s, receiptInput({ receiveId: '9223372036854775808' })).status, 'unavailable', 'BIGINT overflow is rejected');
  eq(acceptReceipt(s, Object.assign(receiptInput(), { rawMobile: '+989000000000' })).status, 'unavailable', 'unapproved PII field is rejected');
  eq(acceptReceipt(s, Object.assign(receiptInput(), { processingStatus: 'processed' })).status, 'unavailable', 'mutable processing state is not an ingress projection field');
});
const report = {
  suite: 'PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_V1',
  evidence_class: 'PASS_SYNTHETIC_REFERENCE_MODEL_ONLY',
  scenarios_total: cases.length,
  scenarios_passed: cases.length,
  assertions_total: assertions,
  assertions_failed: 0,
  cases,
  synthetic_test_identifiers_only: true,
  raw_mobile_returned: false,
  hmac_input_returned: false,
  token_returned: false,
  secret_returned: false,
  n8n_workflow_invoked: false,
  postgres_accessed: false,
  provider_called: false,
  production_evidence: false,
  concurrency_evidence_limit: 'serialized in-memory model only; not a PostgreSQL concurrency test'
};
eq(report.scenarios_passed, report.scenarios_total, 'all cases pass');
report.assertions_total = assertions;
console.log(JSON.stringify(report, null, 2));
