'use strict';

// Phase 4 Resolver -> HMAC -> Intake decision reference model.
// Synthetic contract tests only. No phone, message, secret, credential,
// n8n workflow, PostgreSQL service, provider endpoint or customer data is used.

const assert = require('node:assert/strict');

let assertions = 0;
const cases = [];
function eq(actual, expected, label) {
  assertions += 1;
  assert.strictEqual(actual, expected, label);
}
function truthy(value, label) {
  assertions += 1;
  assert.ok(value, label);
}
function runCase(id, name, fn) {
  fn();
  cases.push({ id, name, result: 'PASS' });
}

const MAX_BIGINT = 9223372036854775807n;
const TEST_BUSINESS = 'BIZ-ROUTE-SYNTH-01';
const TEST_LINE = 'LINE-REF-ROUTE-SYNTH-01';
const TEST_TOKEN = 'a'.repeat(64);
const TEST_KEY_VERSION = 'k1';
const TEST_CALLERS = Object.freeze([
  'JCFoBa08yPxjsoOF',
  'ISWeJFRH6QF63oHG'
]);
const INTAKE_PARENT = 'pTxJ40js8cVlNUTb';
const APPROVED_KEY_VERSIONS = Object.freeze(['k1']);
const SOURCE_ENDPOINTS = Object.freeze(['latest', 'live', 'archive', 'manual_test']);

function isNonBlank(value) {
  return typeof value === 'string' && value.trim().length > 0;
}

function validReceiveId(value) {
  if (typeof value !== 'string' || !/^[1-9][0-9]*$/.test(value)) return false;
  try {
    const numeric = BigInt(value);
    return numeric > 0n && numeric <= MAX_BIGINT;
  } catch {
    return false;
  }
}

function validTimestamp(value) {
  return typeof value === 'string' &&
    value.length >= 20 &&
    Number.isFinite(Date.parse(value));
}

function validProviderEvent(provider) {
  return provider &&
    provider.name === 'SMS.ir' &&
    ['sandbox', 'production'].includes(provider.environment) &&
    validReceiveId(provider.receiveId) &&
    SOURCE_ENDPOINTS.includes(provider.sourceEndpoint) &&
    validTimestamp(provider.receivedAt);
}

function validLine(input) {
  const line = input.line;
  return !!line &&
    line.status === 'verified' &&
    line.matchCount === 1 &&
    line.enabled === true &&
    line.current === true &&
    line.purpose === 'sms' &&
    line.environment === input.provider.environment &&
    isNonBlank(line.businessId) &&
    isNonBlank(line.opaqueReference);
}

function safeOutcome(status, reasonCode, extra) {
  return Object.assign({
    status,
    reason_code: reasonCode || null,
    crm_mutation_allowed: false,
    suppression_ledger_allowed: false,
    hmac_used: false
  }, extra || {});
}

function defaultInput(overrides) {
  const base = {
    command: 'stop_internal_opt_out',
    provider: {
      name: 'SMS.ir',
      environment: 'sandbox',
      receiveId: '9001',
      sourceEndpoint: 'latest',
      receivedAt: '2026-11-24T10:00:00.000Z'
    },
    mobile: { valid: true },
    line: {
      status: 'verified',
      matchCount: 1,
      enabled: true,
      current: true,
      purpose: 'sms',
      environment: 'sandbox',
      businessId: TEST_BUSINESS,
      opaqueReference: TEST_LINE
    },
    sender: {
      status: 'not_found',
      permissionVerified: false,
      businessId: null,
      customerId: null,
      recipientReference: null
    },
    binding: {
      available: true,
      businessId: TEST_BUSINESS,
      version: 'binding-test-v1'
    },
    hmac: {
      available: true,
      credentialAvailable: true,
      keyVersion: TEST_KEY_VERSION,
      token: TEST_TOKEN
    }
  };
  return Object.assign(base, overrides || {});
}

function resolveDecision(input) {
  if (!validProviderEvent(input.provider)) {
    const receiveValid = validReceiveId(input.provider && input.provider.receiveId);
    return safeOutcome('rejected', receiveValid ? 'invalid_provider_event' : 'invalid_receive_id', {
      inbox_insert_allowed: false,
      sanitized_drop_metric: receiveValid ? 'invalid_provider_event_count' : 'invalid_receive_id_count'
    });
  }

  if (input.command === 'carrier_stop_11' || input.command === 'carrier_resubscribe_12') {
    if (!validLine(input)) {
      return safeOutcome('blocked', 'provider_command_line_unverified', {
        route: 'provider_operator_review',
        inbox_insert_allowed: false,
        suppression_ledger_allowed: false,
        hmac_used: false
      });
    }
    return safeOutcome('review_required', input.command === 'carrier_stop_11'
      ? 'provider_11_contract_unverified'
      : 'provider_12_resubscription_requires_verification', {
      route: 'provider_operator_review',
      inbox_insert_allowed: false,
      suppression_ledger_allowed: false,
      hmac_used: false
    });
  }

  if (input.command === 'unrecognized' || input.command === 'not_classified') {
    return safeOutcome('safe_record', 'unrecognized_command', {
      route: 'safe_record_only',
      inbox_insert_allowed: true,
      suppression_ledger_allowed: false,
      hmac_used: false
    });
  }

  if (input.command === 'start_opt_in') {
    return safeOutcome('separate_start_path', 'start_requires_separate_consent_contract', {
      route: 'start_opt_in_separate',
      inbox_insert_allowed: true,
      suppression_ledger_allowed: false,
      hmac_used: false
    });
  }

  if (input.command !== 'stop_internal_opt_out') {
    return safeOutcome('blocked', 'unsupported_command', { inbox_insert_allowed: false });
  }

  if (!input.mobile || input.mobile.valid !== true) {
    return safeOutcome('blocked', 'invalid_iranian_mobile', { inbox_insert_allowed: false });
  }

  if (!validLine(input)) {
    return safeOutcome('blocked', 'destination_line_not_unique_verified_current', {
      route: 'review',
      inbox_insert_allowed: false
    });
  }

  if (!input.binding || input.binding.available !== true ||
      !isNonBlank(input.binding.businessId) ||
      input.binding.businessId !== input.line.businessId) {
    return safeOutcome('unavailable', 'immutable_installation_binding_missing_or_mismatch', {
      route: 'review',
      inbox_insert_allowed: false
    });
  }

  const sender = input.sender || {};
  if (sender.status === 'ambiguous') {
    return safeOutcome('review_required', 'sender_identity_ambiguous', {
      route: 'sender_review',
      inbox_insert_allowed: false
    });
  }

  if (sender.status === 'unique') {
    if (sender.permissionVerified !== true ||
        sender.businessId !== input.binding.businessId ||
        !isNonBlank(sender.customerId) ||
        !isNonBlank(sender.recipientReference)) {
      return safeOutcome('review_required', 'unique_sender_not_permission_verified', {
        route: 'sender_review',
        inbox_insert_allowed: false
      });
    }
    return safeOutcome('known_customer_stop_candidate', 'verified_known_sender', {
      route: 'known_customer_stop',
      inbox_insert_allowed: true,
      customer_id: sender.customerId,
      recipient_reference: sender.recipientReference,
      permission_verified: true,
      suppression_ledger_allowed: false,
      hmac_used: false
    });
  }

  if (sender.status !== 'not_found') {
    return safeOutcome('review_required', 'sender_state_not_proven_not_found', {
      route: 'sender_review',
      inbox_insert_allowed: false
    });
  }

  const hmac = input.hmac || {};
  if (hmac.available !== true ||
      hmac.credentialAvailable !== true ||
      !APPROVED_KEY_VERSIONS.includes(hmac.keyVersion) ||
      typeof hmac.token !== 'string' ||
      !/^[0-9a-f]{64}$/.test(hmac.token)) {
    return safeOutcome('unavailable', 'hmac_credential_key_or_token_unavailable', {
      route: 'unmatched_stop_blocked',
      inbox_insert_allowed: false,
      hmac_used: false
    });
  }

  // This is the only branch allowed to return a synthetic pseudonymous token.
  // No mobile, raw message, line number, HMAC input or key material is present.
  return safeOutcome('stop_unmatched_sender_suppression', null, {
    route: 'unmatched_internal_stop',
    inbox_insert_allowed: false,
    provider_name: input.provider.name,
    provider_environment: input.provider.environment,
    provider_receive_id: input.provider.receiveId,
    source_endpoint: input.provider.sourceEndpoint,
    received_at: input.provider.receivedAt,
    command_code: 'stop_internal_opt_out',
    business_id: input.binding.businessId,
    destination_line_reference: input.line.opaqueReference,
    suppression_scope: 'internal_stop',
    recipient_token: hmac.token,
    key_version: hmac.keyVersion,
    customer_id: null,
    sender_reference: null,
    consent_record_id: null,
    permission_source_system: null,
    permission_source_record_id: null,
    suppression_ledger_allowed: true,
    hmac_used: true
  });
}

const ROUTE_HANDOFF_FIELDS = Object.freeze([
  'status', 'reason_code', 'crm_mutation_allowed', 'suppression_ledger_allowed',
  'hmac_used', 'route', 'inbox_insert_allowed', 'provider_name',
  'provider_environment', 'provider_receive_id', 'source_endpoint', 'received_at',
  'command_code', 'business_id', 'destination_line_reference', 'suppression_scope',
  'recipient_token', 'key_version', 'customer_id', 'sender_reference',
  'consent_record_id', 'permission_source_system', 'permission_source_record_id'
]);

const IMMUTABLE_RECEIPT_FIELDS = Object.freeze([
  'provider_name', 'provider_environment', 'provider_receive_id', 'source_endpoint',
  'received_at', 'command_code', 'business_id', 'destination_line_reference',
  'suppression_scope', 'recipient_token', 'key_version', 'customer_id',
  'sender_reference', 'consent_record_id', 'permission_source_system',
  'permission_source_record_id'
]);

function projectReceipt(route) {
  return {
    provider_name: route.provider_name,
    provider_environment: route.provider_environment,
    provider_receive_id: route.provider_receive_id,
    source_endpoint: route.source_endpoint,
    received_at: route.received_at,
    command_code: route.command_code,
    business_id: route.business_id,
    destination_line_reference: route.destination_line_reference,
    suppression_scope: route.suppression_scope,
    recipient_token: route.recipient_token,
    key_version: route.key_version,
    customer_id: route.customer_id,
    sender_reference: route.sender_reference,
    consent_record_id: route.consent_record_id,
    permission_source_system: route.permission_source_system,
    permission_source_record_id: route.permission_source_record_id
  };
}

function acceptUnmatchedReceipt(store, route, binding) {
  const ownKeys = Object.keys(route || {});
  if (ownKeys.some(key => !ROUTE_HANDOFF_FIELDS.includes(key))) {
    return { disposition: 'blocked', reason_code: 'unexpected_handoff_field' };
  }

  if (!route ||
      route.status !== 'stop_unmatched_sender_suppression' ||
      route.command_code !== 'stop_internal_opt_out' ||
      route.suppression_scope !== 'internal_stop' ||
      route.hmac_used !== true ||
      route.suppression_ledger_allowed !== true ||
      route.inbox_insert_allowed !== false ||
      !validReceiveId(route.provider_receive_id) ||
      !validTimestamp(route.received_at) ||
      !SOURCE_ENDPOINTS.includes(route.source_endpoint) ||
      route.provider_name !== 'SMS.ir' ||
      !['sandbox', 'production'].includes(route.provider_environment) ||
      !isNonBlank(route.destination_line_reference) ||
      !/^[0-9a-f]{64}$/.test(String(route.recipient_token || '')) ||
      !APPROVED_KEY_VERSIONS.includes(route.key_version) ||
      !binding || binding.available !== true ||
      route.business_id !== binding.businessId ||
      !isNonBlank(binding.version)) {
    return { disposition: 'blocked', reason_code: 'unmatched_route_guard_failed' };
  }

  for (const key of ['customer_id', 'sender_reference', 'consent_record_id',
    'permission_source_system', 'permission_source_record_id']) {
    if (route[key] !== null) return { disposition: 'blocked', reason_code: 'unmatched_identity_field_not_null' };
  }

  const projection = projectReceipt(route);
  const key = [
    projection.provider_name,
    projection.provider_environment,
    projection.provider_receive_id
  ].join('|');
  const previous = store.receipts.find(row => row.key === key);

  if (previous) {
    const changed = IMMUTABLE_RECEIPT_FIELDS.filter(field =>
      previous.projection[field] !== projection[field]
    );
    if (changed.length) {
      return { disposition: 'review_required', conflicting_fields: changed };
    }
    return { disposition: 'duplicate_noop', claimable: false };
  }

  store.receipts.push({
    key,
    projection,
    mutable: {
      processing_status: 'received',
      processing_attempt_count: 0,
      claim_token: null,
      claimed_by: null,
      claim_expires_at: null,
      processed_at: null,
      last_updated_at: '2026-11-24T10:00:01.000Z'
    }
  });
  return { disposition: 'accepted_new', claimable: true };
}

function callerAllowed(policy, callerId) {
  return !!policy &&
    policy.callerPolicy === 'workflowsFromAList' &&
    Array.isArray(policy.callerIds) &&
    policy.callerIds.length > 0 &&
    !policy.callerIds.includes('*') &&
    policy.callerIds.includes(callerId);
}

function containsForbiddenOutputKey(value) {
  const forbidden = /(raw.?mobile|canonical.?mobile|phone|mobile|message.?text|raw.?message|actual.?line.?number|hmac.?input|hmac.?secret|secret.?key)/i;
  if (Array.isArray(value)) return value.some(containsForbiddenOutputKey);
  if (!value || typeof value !== 'object') return false;
  return Object.entries(value).some(([key, child]) =>
    forbidden.test(key) || containsForbiddenOutputKey(child)
  );
}

function clone(value) {
  return JSON.parse(JSON.stringify(value));
}

runCase('R-01', 'Known customer STOP requires exact unique permission-verified identity and avoids unmatched HMAC', () => {
  const input = defaultInput({
    sender: {
      status: 'unique', permissionVerified: true, businessId: TEST_BUSINESS,
      customerId: 'CUSTOMER-SYNTH-01', recipientReference: 'RECIPIENT-REF-SYNTH-01'
    }
  });
  const result = resolveDecision(input);
  eq(result.status, 'known_customer_stop_candidate', 'known route');
  eq(result.suppression_ledger_allowed, false, 'no unmatched ledger');
  eq(result.hmac_used, false, 'no HMAC');
  eq(result.permission_verified, true, 'verified mapping');
});

runCase('R-02', 'Genuine not-found sender enters the narrow unmatched STOP route and guarded Intake accepts it', () => {
  const result = resolveDecision(defaultInput());
  eq(result.status, 'stop_unmatched_sender_suppression', 'unmatched route');
  eq(result.customer_id, null, 'customer null');
  eq(result.consent_record_id, null, 'consent null');
  eq(result.permission_source_system, null, 'permission source null');
  eq(result.hmac_used, true, 'HMAC handoff exists');
  const store = { receipts: [] };
  const accepted = acceptUnmatchedReceipt(store, result, { available: true, businessId: TEST_BUSINESS, version: 'binding-test-v1' });
  eq(accepted.disposition, 'accepted_new', 'claimable receipt accepted');
  eq(accepted.claimable, true, 'claimable only after guarded insert');
});

runCase('R-03', 'Ambiguous sender is review-only and cannot become unmatched', () => {
  const result = resolveDecision(defaultInput({ sender: { status: 'ambiguous' } }));
  eq(result.status, 'review_required', 'ambiguous review');
  eq(result.hmac_used, false, 'no HMAC');
  eq(result.suppression_ledger_allowed, false, 'no ledger');
});

runCase('R-04', 'Unique but permission-unverified sender is review-only, not known or not-found', () => {
  const result = resolveDecision(defaultInput({
    sender: { status: 'unique', permissionVerified: false, businessId: TEST_BUSINESS,
      customerId: 'CUSTOMER-SYNTH-02', recipientReference: 'RECIPIENT-REF-SYNTH-02' }
  }));
  eq(result.status, 'review_required', 'unverified mapping review');
  eq(result.crm_mutation_allowed, false, 'no CRM mutation');
  eq(result.suppression_ledger_allowed, false, 'no unknown suppression');
  eq(result.hmac_used, false, 'no HMAC');
});

runCase('R-05', 'Invalid Iranian mobile fails closed before HMAC', () => {
  const result = resolveDecision(defaultInput({ mobile: { valid: false } }));
  eq(result.status, 'blocked', 'invalid mobile blocked');
  eq(result.reason_code, 'invalid_iranian_mobile', 'safe reason');
  eq(result.hmac_used, false, 'no HMAC');
});

runCase('R-06', 'Missing, ambiguous, unverified or expired destination line fails closed', () => {
  for (const line of [
    { status: 'not_found', matchCount: 0 },
    { status: 'ambiguous', matchCount: 2 },
    { status: 'unverified', matchCount: 1 },
    { status: 'expired', matchCount: 1 }
  ]) {
    const result = resolveDecision(defaultInput({ line }));
    eq(result.status, 'blocked', 'invalid line blocked');
    eq(result.hmac_used, false, 'no HMAC');
  }
});

runCase('R-07', 'Missing Crypto credential, key or HMAC operation fails unavailable', () => {
  const result = resolveDecision(defaultInput({
    hmac: { available: false, credentialAvailable: false, keyVersion: null, token: null }
  }));
  eq(result.status, 'unavailable', 'HMAC unavailable');
  eq(result.hmac_used, false, 'no successful HMAC handoff');
  eq(result.suppression_ledger_allowed, false, 'no ledger');
});

runCase('R-08', 'Missing or malformed HMAC token/key-version blocks the parent branch', () => {
  const missing = resolveDecision(defaultInput({ hmac: { available: true, credentialAvailable: true, keyVersion: 'k1', token: null } }));
  const malformed = resolveDecision(defaultInput({ hmac: { available: true, credentialAvailable: true, keyVersion: 'k1', token: 'ABC' } }));
  const unknownVersion = resolveDecision(defaultInput({ hmac: { available: true, credentialAvailable: true, keyVersion: 'k9', token: TEST_TOKEN } }));
  for (const result of [missing, malformed, unknownVersion]) {
    eq(result.status, 'unavailable', 'invalid token handoff unavailable');
    eq(result.suppression_ledger_allowed, false, 'no ledger');
  }
});

runCase('R-09', 'Unexpected customer or consent fields on unmatched route are rejected by Intake guard', () => {
  const route = resolveDecision(defaultInput());
  route.customer_id = 'CUSTOMER-SHOULD-NOT-BE-HERE';
  const store = { receipts: [] };
  const result = acceptUnmatchedReceipt(store, route, { available: true, businessId: TEST_BUSINESS, version: 'binding-test-v1' });
  eq(result.disposition, 'blocked', 'unexpected identity blocked');
  eq(store.receipts.length, 0, 'no Inbox projection created');
});

runCase('R-10', 'Immutable installation Business_ID mismatch blocks Resolver and Intake', () => {
  const route = resolveDecision(defaultInput({
    binding: { available: true, businessId: 'BIZ-OTHER-SYNTH', version: 'binding-test-v1' }
  }));
  eq(route.status, 'unavailable', 'resolver binding mismatch');
  const accepted = acceptUnmatchedReceipt({ receipts: [] }, Object.assign({}, route, {
    status: 'stop_unmatched_sender_suppression',
    command_code: 'stop_internal_opt_out',
    suppression_scope: 'internal_stop',
    hmac_used: true,
    suppression_ledger_allowed: true,
    inbox_insert_allowed: false,
    provider_name: 'SMS.ir',
    provider_environment: 'sandbox',
    provider_receive_id: '9001',
    source_endpoint: 'latest',
    received_at: '2026-11-24T10:00:00.000Z',
    business_id: TEST_BUSINESS,
    destination_line_reference: TEST_LINE,
    recipient_token: TEST_TOKEN,
    key_version: 'k1',
    customer_id: null, sender_reference: null, consent_record_id: null,
    permission_source_system: null, permission_source_record_id: null
  }), { available: true, businessId: 'BIZ-OTHER-SYNTH', version: 'binding-test-v1' });
  eq(accepted.disposition, 'blocked', 'Intake binding mismatch');
});

runCase('R-11', 'Exact Provider tuple and immutable projection replay is duplicate_noop even after processing state changes', () => {
  const route = resolveDecision(defaultInput());
  const store = { receipts: [] };
  eq(acceptUnmatchedReceipt(store, route, { available: true, businessId: TEST_BUSINESS, version: 'binding-test-v1' }).disposition,
    'accepted_new', 'first insert');
  store.receipts[0].mutable.processing_status = 'processed';
  store.receipts[0].mutable.processing_attempt_count = 4;
  store.receipts[0].mutable.claim_token = 'MUTABLE-CLAIM-SYNTH';
  const replay = acceptUnmatchedReceipt(store, route, { available: true, businessId: TEST_BUSINESS, version: 'binding-test-v1' });
  eq(replay.disposition, 'duplicate_noop', 'exact immutable replay remains duplicate');
  eq(store.receipts.length, 1, 'only one receipt');
  eq(store.receipts[0].mutable.processing_status, 'processed', 'no mutation');
});

runCase('R-12', 'Same Provider tuple with changed immutable source projection is review_required and preserves original', () => {
  const first = resolveDecision(defaultInput());
  const store = { receipts: [] };
  acceptUnmatchedReceipt(store, first, { available: true, businessId: TEST_BUSINESS, version: 'binding-test-v1' });
  const before = JSON.stringify(store.receipts[0].projection);
  const changed = clone(first);
  changed.destination_line_reference = 'LINE-REF-CHANGED-SYNTH';
  const result = acceptUnmatchedReceipt(store, changed, { available: true, businessId: TEST_BUSINESS, version: 'binding-test-v1' });
  eq(result.disposition, 'review_required', 'changed source projection review');
  truthy(result.conflicting_fields.includes('destination_line_reference'), 'safe changed field name');
  eq(JSON.stringify(store.receipts[0].projection), before, 'original immutable projection preserved');
  eq(store.receipts.length, 1, 'no second receipt');
});

runCase('R-13', 'Mapped carrier 11 never enters generic Contact consent mutation or internal ledger', () => {
  const result = resolveDecision(defaultInput({
    command: 'carrier_stop_11',
    sender: { status: 'unique', permissionVerified: true, businessId: TEST_BUSINESS,
      customerId: 'CUSTOMER-SYNTH-03', recipientReference: 'RECIPIENT-REF-SYNTH-03' }
  }));
  eq(result.status, 'review_required', 'provider 11 review');
  eq(result.route, 'provider_operator_review', 'separate provider route');
  eq(result.crm_mutation_allowed, false, 'no generic Consent mutation');
  eq(result.suppression_ledger_allowed, false, 'not internal ledger');
});

runCase('R-14', 'Unmapped carrier 11 also remains a separate review outcome', () => {
  const result = resolveDecision(defaultInput({
    command: 'carrier_stop_11',
    sender: { status: 'not_found' }
  }));
  eq(result.status, 'review_required', 'unmapped provider 11 review');
  eq(result.hmac_used, false, 'no internal HMAC');
  eq(result.suppression_ledger_allowed, false, 'no internal ledger');
});

runCase('R-15', 'Carrier 12 remains verification-required and never auto-releases suppression', () => {
  const result = resolveDecision(defaultInput({ command: 'carrier_resubscribe_12' }));
  eq(result.status, 'review_required', 'provider 12 review');
  eq(result.suppression_ledger_allowed, false, 'no episode release');
  eq(result.crm_mutation_allowed, false, 'no consent grant');
});

runCase('R-16', 'Unrecognized command receives safe record only and no automatic mutation/HMAC', () => {
  const result = resolveDecision(defaultInput({ command: 'unrecognized' }));
  eq(result.status, 'safe_record', 'safe record');
  eq(result.hmac_used, false, 'no HMAC');
  eq(result.crm_mutation_allowed, false, 'no CRM mutation');
  eq(result.suppression_ledger_allowed, false, 'no suppression ledger');
});

runCase('R-17', 'Invalid Provider Receive ID is rejected before Inbox with a sanitized metric', () => {
  for (const receiveId of ['0', '-1', 'not-an-id', '9e3', 9001]) {
    const result = resolveDecision(defaultInput({
      provider: Object.assign({}, defaultInput().provider, { receiveId })
    }));
    eq(result.status, 'rejected', 'invalid Receive ID rejected');
    eq(result.reason_code, 'invalid_receive_id', 'safe reason');
    eq(result.sanitized_drop_metric, 'invalid_receive_id_count', 'aggregate metric only');
  }
});

runCase('R-18', 'Invalid or missing received_at is rejected before Inbox with a sanitized metric', () => {
  for (const receivedAt of [null, '', 'not-a-timestamp']) {
    const provider = Object.assign({}, defaultInput().provider, { receivedAt });
    const result = resolveDecision(defaultInput({ provider }));
    eq(result.status, 'rejected', 'invalid timestamp rejected');
    eq(result.sanitized_drop_metric, 'invalid_provider_event_count', 'aggregate metric only');
  }
});

runCase('R-19', 'Maximum signed BIGINT Receive ID remains exact decimal text through Resolver and Intake', () => {
  const route = resolveDecision(defaultInput({
    provider: Object.assign({}, defaultInput().provider, { receiveId: '9223372036854775807' })
  }));
  eq(route.status, 'stop_unmatched_sender_suppression', 'max BIGINT route accepted');
  eq(route.provider_receive_id, '9223372036854775807', 'exact max string preserved');
  const store = { receipts: [] };
  const accepted = acceptUnmatchedReceipt(store, route, { available: true, businessId: TEST_BUSINESS, version: 'binding-test-v1' });
  eq(accepted.disposition, 'accepted_new', 'max BIGINT ingress accepted');
  eq(store.receipts[0].projection.provider_receive_id, '9223372036854775807', 'projection preserved exact decimal');
});

runCase('R-20', 'One above signed BIGINT maximum is rejected without scientific notation', () => {
  const route = resolveDecision(defaultInput({
    provider: Object.assign({}, defaultInput().provider, { receiveId: '9223372036854775808' })
  }));
  eq(route.status, 'rejected', 'overflow rejected');
  eq(route.reason_code, 'invalid_receive_id', 'safe reason');
  truthy(!JSON.stringify(route).includes('9.223'), 'no scientific notation');
});

runCase('R-21', 'Resolver caller absent from explicit allowlist is denied', () => {
  const policy = { callerPolicy: 'workflowsFromAList', callerIds: TEST_CALLERS.slice() };
  eq(callerAllowed(policy, INTAKE_PARENT), false, 'unlisted Intake parent denied');
  eq(callerAllowed({ callerPolicy: 'all', callerIds: [] }, INTAKE_PARENT), false, 'wildcard policy rejected');
});

runCase('R-22', 'Only explicitly adding the Intake parent to the three-item allowlist permits it', () => {
  const policy = {
    callerPolicy: 'workflowsFromAList',
    callerIds: [...TEST_CALLERS, INTAKE_PARENT]
  };
  eq(policy.callerIds.length, 3, 'exact three callers only');
  eq(policy.callerIds.includes('*'), false, 'no wildcard');
  eq(callerAllowed(policy, INTAKE_PARENT), true, 'explicit parent allowed');
  eq(callerAllowed(policy, 'UNLISTED-SYNTH-WORKFLOW'), false, 'other workflow still denied');
});

runCase('R-23', 'Resolver output contains no mobile, message, actual line number, HMAC input or secret fields', () => {
  const result = resolveDecision(defaultInput());
  eq(containsForbiddenOutputKey(result), false, 'no forbidden output key');
  truthy(!Object.keys(result).some(key => /mobile|message|phone|hmac_input|secret/i.test(key)), 'no PII/secret key names');
});

runCase('R-24', 'Parent Intake handoff contains only approved minimized fields and NULL customer/consent references', () => {
  const result = resolveDecision(defaultInput());
  eq(Object.keys(result).every(key => ROUTE_HANDOFF_FIELDS.includes(key)), true, 'allowlisted resolver output keys only');
  eq(result.customer_id, null, 'customer null');
  eq(result.sender_reference, null, 'sender ref null');
  eq(result.consent_record_id, null, 'consent null');
  eq(result.permission_source_system, null, 'permission source null');
  eq(result.permission_source_record_id, null, 'permission source record null');
  eq(containsForbiddenOutputKey(result), false, 'sanitized parent contract');
});

runCase('R-25', 'Carrier 11/12 with missing or ambiguous line remains blocked provider review', () => {
  for (const command of ['carrier_stop_11', 'carrier_resubscribe_12']) {
    for (const line of [
      { status: 'not_found', matchCount: 0 },
      { status: 'ambiguous', matchCount: 2 },
      { status: 'unverified', matchCount: 1 }
    ]) {
      const result = resolveDecision(defaultInput({ command, line }));
      eq(result.status, 'blocked', 'unverified provider line blocks');
      eq(result.hmac_used, false, 'no HMAC');
      eq(result.suppression_ledger_allowed, false, 'no internal ledger');
    }
  }
});

const report = {
  suite: 'PHASE4_RESOLVER_INTAKE_DECISION_REFERENCE_MODEL_V1',
  evidence_class: 'PASS_SYNTHETIC_REFERENCE_MODEL_ONLY',
  scenarios_total: cases.length,
  scenarios_passed: cases.length,
  assertions_total: assertions,
  assertions_failed: 0,
  cases,
  non_routable_synthetic_identifiers_only: true,
  raw_mobile_used: false,
  raw_message_used: false,
  actual_line_number_used: false,
  hmac_secret_used: false,
  hmac_operation_invoked: false,
  production_key_used: false,
  n8n_workflow_invoked: false,
  database_accessed: false,
  provider_called: false,
  customer_data_accessed: false,
  production_evidence: false
};
eq(report.scenarios_passed, report.scenarios_total, 'all scenarios pass');
report.assertions_total = assertions;
console.log(JSON.stringify(report, null, 2));
