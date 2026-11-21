'use strict';
// P1D-X01..X13: deterministic synthetic C1↔D reference-contract model.
// Run: node tests/p1d_c1_d_contract_reference_model_v1.js
// IMPORTANT: This models the accepted contract only. It does NOT import or test a deployed C1/D adapter.
// No n8n, database, network, source, Sheets, Qdrant, credential, Outbox or provider I/O is performed.

const crypto = require('node:crypto');

const CANONICAL_PRICE_DOMAIN_FIXTURE = 'SYNTHETIC_PRICE_DOMAIN_V1';
const FIXTURE_TIME = Object.freeze({
  start: '2026-01-01T00:00:00.000Z',
  middle: '2026-06-01T00:00:00.000Z',
  end: '2026-12-31T23:59:59.999Z'
});

function intervalOverlaps(a, b) {
  if (!a?.from || !a?.to || !b?.from || !b?.to) return false;
  const af = Date.parse(a.from), at = Date.parse(a.to);
  const bf = Date.parse(b.from), bt = Date.parse(b.to);
  if (![af, at, bf, bt].every(Number.isFinite) || af > at || bf > bt) return false;
  return af <= bt && bf <= at;
}

function intervalContains(window, asOf) {
  if (!window?.from || !window?.to || !asOf) return false;
  const from = Date.parse(window.from), to = Date.parse(window.to), at = Date.parse(asOf);
  return [from, to, at].every(Number.isFinite) && from <= at && at <= to;
}

function amountProblem(value, maxFractionDigits) {
  if (value === null || value === undefined || value === '') return 'price_missing';
  if (typeof value !== 'string' || !/^(?:0|[1-9]\d*)(?:\.\d+)?$/.test(value)) return 'invalid_amount';
  const fraction = value.includes('.') ? value.split('.')[1].length : 0;
  if (fraction > maxFractionDigits) return 'precision_violation';
  return null;
}

function baseFixture() {
  const bindingInterval = { from: FIXTURE_TIME.start, to: FIXTURE_TIME.end };
  const configInterval = { from: FIXTURE_TIME.start, to: FIXTURE_TIME.end };
  const evidenceInterval = { from: FIXTURE_TIME.start, to: FIXTURE_TIME.end };
  const amount = '1250.00';
  return {
    context: {
      trusted_business_id: 'BIZ-A',
      trusted_as_of: '2026-11-21T09:00:00.000Z',
      approved_price_domain: CANONICAL_PRICE_DOMAIN_FIXTURE,
      requested_scope: { sku: 'SYNTH-SKU-1', variant: 'SYNTH-V1', location: 'SYNTH-LOC-1', effective_period: 'SYNTH-2026-H2' }
    },
    config: {
      revision_id: 'SYNTH-CONFIG-R1',
      effective: configInterval,
      profile_hash: 'sha256:SYNTH-PROFILE-A1',
      unit_definition_id: 'SYNTH-UNIT-IRR-01',
      unit_display: 'واحد-نمونه',
      max_fraction_digits: 2,
      allow_zero: true
    },
    binding: {
      id: 'SYNTH-BIND-A-PRICE-01',
      business_id: 'BIZ-A',
      domain: CANONICAL_PRICE_DOMAIN_FIXTURE,
      status: 'VERIFIED',
      enabled: true,
      effective: bindingInterval,
      source_system_key: 'SYNTHETIC_SHEETS',
      schema_fingerprint: 'sha256:SYNTH-SCHEMA-A1',
      canonical_field_key: 'price.amount',
      source_field_key: 'Price_Amount',
      field_allowlist: ['Price_Amount']
    },
    evidence: {
      business_id: 'BIZ-A',
      binding_id: 'SYNTH-BIND-A-PRICE-01',
      source_system_key: 'SYNTHETIC_SHEETS',
      schema_fingerprint: 'sha256:SYNTH-SCHEMA-A1',
      canonical_field_key: 'price.amount',
      source_field_key: 'Price_Amount',
      profile_hash: 'sha256:SYNTH-PROFILE-A1',
      unit_definition_id: 'SYNTH-UNIT-IRR-01',
      effective: evidenceInterval,
      freshness_valid: true,
      record_reference: 'SYNTH-RECORD-0001',
      scope: { sku: 'SYNTH-SKU-1', variant: 'SYNTH-V1', location: 'SYNTH-LOC-1', effective_period: 'SYNTH-2026-H2' },
      amount
    },
    caller: {},
    stock: { status: 'unknown' },
    writer: {
      amount,
      unit_definition_id: 'SYNTH-UNIT-IRR-01',
      denomination_display: 'واحد-نمونه',
      locked_display: amount + ' واحد-نمونه'
    },
    messaging: {
      recipient_consent: null,
      sender_line_approved: null,
      recipient_eligible: null,
      message_purpose_approved: null,
      route_eligible: null,
      outbox_authorized: null,
      dispatch_authorized: null
    }
  };
}

function evaluateContract(f) {
  // This is a pure policy projection; source I/O is intentionally impossible here.
  const result = {
    price_fact: null,
    price_claim_allowed: false,
    error_code: null,
    availability_status: f.stock?.status ?? 'unknown',
    purchaseable_inferred: false,
    messaging_authorized: false,
    outbox_intent_created: false,
    provider_dispatch_attempted: false,
    source_read_attempted: false
  };
  const reject = code => { result.error_code = code; return result; };

  const authorityKeys = [
    'business_id', 'source_binding_id', 'workbook_id', 'tab_id',
    'credential_id', 'source_principal', 'qdrant_collection'
  ];
  if (authorityKeys.some(k => Object.prototype.hasOwnProperty.call(f.caller || {}, k) && f.caller[k] != null && f.caller[k] !== '')) {
    return reject('untrusted_authority_input');
  }

  const { context, config, binding, evidence } = f;
  if (!context?.trusted_business_id || !binding || !evidence ||
      binding.business_id !== context.trusted_business_id ||
      evidence.business_id !== context.trusted_business_id ||
      evidence.binding_id !== binding.id) {
    return reject('invalid_binding');
  }
  if (binding.domain !== context.approved_price_domain || binding.domain !== CANONICAL_PRICE_DOMAIN_FIXTURE) {
    return reject('denied');
  }
  const bindingWindow = { from: binding.effective?.from, to: binding.effective?.to };
  const configWindow = { from: config?.effective?.from, to: config?.effective?.to };
  const evidenceWindow = { from: evidence.effective?.from, to: evidence.effective?.to };
  if (binding.status !== 'VERIFIED' || binding.enabled !== true ||
      !intervalOverlaps(bindingWindow, configWindow) || !intervalOverlaps(bindingWindow, evidenceWindow) ||
      !intervalOverlaps(configWindow, evidenceWindow) ||
      !intervalContains(bindingWindow, context.trusted_as_of)) {
    return reject('binding_not_usable');
  }
  if (evidence.unit_definition_id !== config.unit_definition_id || evidence.profile_hash !== config.profile_hash) {
    return reject('unit_or_profile_mismatch');
  }
  if (evidence.source_system_key !== binding.source_system_key ||
      evidence.schema_fingerprint !== binding.schema_fingerprint ||
      evidence.canonical_field_key !== binding.canonical_field_key ||
      evidence.source_field_key !== binding.source_field_key ||
      !binding.field_allowlist?.includes(evidence.source_field_key)) {
    return reject('invalid_binding');
  }
  if (evidence.freshness_valid !== true || !evidence.record_reference ||
      !context.requested_scope || !evidence.scope ||
      Object.entries(context.requested_scope).some(([k, v]) => !v || evidence.scope[k] !== v)) {
    return reject('scope_or_freshness_unverified');
  }
  const amountError = amountProblem(evidence.amount, config.max_fraction_digits);
  if (amountError) return reject(amountError);
  if (evidence.amount === '0' || evidence.amount === '0.00' || /^0\.0+$/.test(evidence.amount)) {
    if (config.allow_zero !== true) return reject('invalid_amount');
  }

  const lockedDisplay = evidence.amount + ' ' + config.unit_display;
  result.price_fact = Object.freeze({
    business_id: context.trusted_business_id,
    source_binding_id: binding.id,
    amount: evidence.amount,
    unit_definition_id: config.unit_definition_id,
    denomination_display: config.unit_display,
    locked_display: lockedDisplay,
    evidence_reference: evidence.record_reference
  });
  result.price_claim_allowed = true;
  result.availability_status = f.stock?.status ?? 'unknown';
  result.purchaseable_inferred = false;

  if (f.writer && (f.writer.amount !== result.price_fact.amount ||
      f.writer.unit_definition_id !== result.price_fact.unit_definition_id ||
      f.writer.denomination_display !== result.price_fact.denomination_display ||
      f.writer.locked_display !== result.price_fact.locked_display)) {
    result.price_claim_allowed = false;
    result.error_code = 'writer_projection_mismatch';
  }

  const gates = f.messaging || {};
  result.messaging_authorized = [
    gates.recipient_consent,
    gates.sender_line_approved,
    gates.recipient_eligible,
    gates.message_purpose_approved,
    gates.route_eligible,
    gates.outbox_authorized,
    gates.dispatch_authorized
  ].every(v => v === true);
  // No scenario in this reference suite creates Outbox or calls a provider.
  return result;
}

const scenarios = [];
function add(caseId, name, mutate, expected, extra = null) {
  const fixture = baseFixture();
  mutate?.(fixture);
  scenarios.push({ case_id: caseId, name, fixture, expected, extra });
}

// P1D-X01: same-tenant relationship is mandatory.
add('P1D-X01', 'evidence_for_business_a_points_to_binding_b', f => { f.binding.business_id = 'BIZ-B'; }, { fact: false, error: 'invalid_binding' });
// P1D-X02: exact canonical domain; no aliases or fallback.
add('P1D-X02', 'binding_domain_not_approved', f => { f.binding.domain = 'SYNTHETIC_SERVICE_DOMAIN'; }, { fact: false, error: 'denied' });
// P1D-X03: every non-verified / disabled / expired state is fail-closed.
for (const [suffix, mutate] of [
  ['pending', f => { f.binding.status = 'PENDING_VERIFICATION'; }],
  ['disabled', f => { f.binding.enabled = false; }],
  ['revoked', f => { f.binding.status = 'REVOKED'; }],
  ['expired_with_overlapping_past_windows', f => {
    const past = { from: '2024-01-01T00:00:00.000Z', to: '2024-12-31T23:59:59.999Z' };
    f.binding.effective = { ...past };
    f.config.effective = { ...past };
    f.evidence.effective = { ...past };
  }]
]) add('P1D-X03', 'binding_' + suffix, mutate, { fact: false, error: 'binding_not_usable' });
// P1D-X04: immutable unit identity is derived from the pinned Config revision.
add('P1D-X04', 'evidence_unit_definition_mismatch', f => { f.evidence.unit_definition_id = 'SYNTH-UNIT-OTHER'; }, { fact: false, error: 'unit_or_profile_mismatch' });
// P1D-X05: source/schema/field provenance must match the Binding exactly.
add('P1D-X05', 'source_schema_fingerprint_mismatch', f => { f.evidence.schema_fingerprint = 'sha256:STALE-SCHEMA'; }, { fact: false, error: 'invalid_binding' });
add('P1D-X05', 'source_system_mismatch', f => { f.evidence.source_system_key = 'SYNTHETIC_OTHER_SOURCE'; }, { fact: false, error: 'invalid_binding' });
add('P1D-X05', 'source_field_not_allowlisted', f => { f.evidence.source_field_key = 'Unapproved_Field'; }, { fact: false, error: 'invalid_binding' });
// P1D-X06: the three effective intervals must intersect.
add('P1D-X06', 'config_binding_evidence_intervals_do_not_overlap', f => {
  f.evidence.effective = { from: '2027-01-01T00:00:00.000Z', to: '2027-12-31T00:00:00.000Z' };
}, { fact: false, error: 'binding_not_usable' });
// P1D-X07: freshness and exact item scope are required; neither can be guessed.
add('P1D-X07', 'freshness_proof_missing', f => { delete f.evidence.freshness_valid; }, { fact: false, error: 'scope_or_freshness_unverified' });
add('P1D-X07', 'item_sku_scope_missing', f => { delete f.evidence.scope.sku; }, { fact: false, error: 'scope_or_freshness_unverified' });
add('P1D-X07', 'ambiguous_variant_scope', f => { f.evidence.scope.variant = ['SYNTH-V1', 'SYNTH-V2']; }, { fact: false, error: 'scope_or_freshness_unverified' });
add('P1D-X07', 'effective_period_scope_missing', f => { delete f.evidence.scope.effective_period; }, { fact: false, error: 'scope_or_freshness_unverified' });
add('P1D-X07', 'effective_period_scope_mismatch', f => { f.evidence.scope.effective_period = 'SYNTH-2026-H1'; }, { fact: false, error: 'scope_or_freshness_unverified' });
add('P1D-X07', 'effective_period_scope_ambiguous', f => { f.evidence.scope.effective_period = ['SYNTH-2026-H1', 'SYNTH-2026-H2']; }, { fact: false, error: 'scope_or_freshness_unverified' });
// P1D-X08: numeric zero differs from null/missing.
add('P1D-X08', 'explicit_zero_is_preserved', f => {
  f.evidence.amount = '0.00';
  f.writer.amount = '0.00';
  f.writer.locked_display = '0.00 واحد-نمونه';
}, { fact: true, error: null, amount: '0.00' });
add('P1D-X08', 'null_amount_is_missing_not_zero', f => { f.evidence.amount = null; }, { fact: false, error: 'price_missing' });
add('P1D-X08', 'omitted_amount_is_missing_not_zero', f => { delete f.evidence.amount; }, { fact: false, error: 'price_missing' });
// P1D-X09: decimal parsing is text-only and strict.
add('P1D-X09', 'excess_fraction_precision', f => { f.evidence.amount = '12.345'; }, { fact: false, error: 'precision_violation' });
add('P1D-X09', 'ambiguous_grouping_separator', f => { f.evidence.amount = '1,250.00'; }, { fact: false, error: 'invalid_amount' });
add('P1D-X09', 'negative_ordinary_sale_amount', f => { f.evidence.amount = '-1.00'; }, { fact: false, error: 'invalid_amount' });
add('P1D-X09', 'non_decimal_amount_syntax', f => { f.evidence.amount = '1e3'; }, { fact: false, error: 'invalid_amount' });
// P1D-X10: writer cannot mutate the verified amount or denomination display.
add('P1D-X10', 'writer_changes_amount_only', f => { f.writer.amount = '1299.00'; },
  { fact: true, error: 'writer_projection_mismatch', claimAllowed: false });
add('P1D-X10', 'writer_changes_unit_definition_id_only', f => { f.writer.unit_definition_id = 'SYNTH-UNIT-OTHER'; },
  { fact: true, error: 'writer_projection_mismatch', claimAllowed: false });
add('P1D-X10', 'writer_changes_denomination_display_only', f => { f.writer.denomination_display = 'واحد-دیگر'; },
  { fact: true, error: 'writer_projection_mismatch', claimAllowed: false });
add('P1D-X10', 'writer_changes_locked_display_only', f => { f.writer.locked_display = 'مبلغ-دستکاری-شده'; },
  { fact: true, error: 'writer_projection_mismatch', claimAllowed: false });
// P1D-X11: price and inventory/availability are independent facts.
add('P1D-X11', 'valid_price_with_explicit_out_of_stock', f => { f.stock.status = 'out_of_stock'; },
  { fact: true, error: null, amount: '1250.00', availability: 'out_of_stock', purchaseable: false });
// P1D-X12: caller/model-provided locators are not authority and must be rejected before I/O.
add('P1D-X12', 'caller_supplies_workbook_and_binding_authority', f => {
  f.caller.business_id = 'BIZ-B';
  f.caller.source_binding_id = 'SYNTH-BIND-B-UNTRUSTED';
  f.caller.workbook_id = 'SYNTH-WORKBOOK-UNTRUSTED';
  f.caller.tab_id = 'SYNTH-TAB-UNTRUSTED';
  f.caller.credential_id = 'SYNTH-CREDENTIAL-UNTRUSTED';
  f.caller.source_principal = 'SYNTH-PRINCIPAL-UNTRUSTED';
  f.caller.qdrant_collection = 'SYNTH-COLLECTION-UNTRUSTED';
}, { fact: false, error: 'untrusted_authority_input' });
// P1D-X13: price fact remains valid while every independent messaging gate is unresolved.
add('P1D-X13', 'verified_price_does_not_grant_messaging_or_dispatch', f => {
  f.messaging = { recipient_consent: null, sender_line_approved: false, recipient_eligible: null,
    message_purpose_approved: null, route_eligible: null, outbox_authorized: null, dispatch_authorized: null };
}, { fact: true, error: null, amount: '1250.00', messagingAuthorized: false, outbox: false, dispatch: false });

function run() {
  let assertions = 0;
  const results = [];
  for (const s of scenarios) {
    const actual = evaluateContract(s.fixture);
    const checks = [];
    const check = (name, pass, expected, value) => {
      assertions++;
      checks.push({ name, pass: !!pass, expected, actual: value });
    };
    check('price_fact_presence', Boolean(actual.price_fact) === s.expected.fact, s.expected.fact, Boolean(actual.price_fact));
    check('error_code', actual.error_code === s.expected.error, s.expected.error, actual.error_code);
    check('no_source_read', actual.source_read_attempted === false, false, actual.source_read_attempted);
    check('no_outbox_intent', actual.outbox_intent_created === false, false, actual.outbox_intent_created);
    check('no_provider_dispatch', actual.provider_dispatch_attempted === false, false, actual.provider_dispatch_attempted);
    if (Object.prototype.hasOwnProperty.call(s.expected, 'amount')) check('exact_decimal_text', actual.price_fact?.amount === s.expected.amount, s.expected.amount, actual.price_fact?.amount ?? null);
    if (Object.prototype.hasOwnProperty.call(s.expected, 'claimAllowed')) check('writer_guard', actual.price_claim_allowed === s.expected.claimAllowed, s.expected.claimAllowed, actual.price_claim_allowed);
    if (Object.prototype.hasOwnProperty.call(s.expected, 'availability')) check('availability_independent', actual.availability_status === s.expected.availability, s.expected.availability, actual.availability_status);
    if (Object.prototype.hasOwnProperty.call(s.expected, 'purchaseable')) check('no_purchaseability_inference', actual.purchaseable_inferred === s.expected.purchaseable, s.expected.purchaseable, actual.purchaseable_inferred);
    if (Object.prototype.hasOwnProperty.call(s.expected, 'messagingAuthorized')) check('messaging_gates_independent', actual.messaging_authorized === s.expected.messagingAuthorized, s.expected.messagingAuthorized, actual.messaging_authorized);
    if (Object.prototype.hasOwnProperty.call(s.expected, 'outbox')) check('x13_outbox_blocked', actual.outbox_intent_created === s.expected.outbox, s.expected.outbox, actual.outbox_intent_created);
    if (Object.prototype.hasOwnProperty.call(s.expected, 'dispatch')) check('x13_dispatch_blocked', actual.provider_dispatch_attempted === s.expected.dispatch, s.expected.dispatch, actual.provider_dispatch_attempted);
    const failed = checks.filter(c => !c.pass);
    results.push({ case_id: s.case_id, scenario: s.name, status: failed.length ? 'FAIL' : 'PASS', assertions: checks.length, passed: checks.length - failed.length, failed: failed.length, checks });
  }
  const grouped = new Map();
  for (const r of results) {
    const g = grouped.get(r.case_id) || { case_id: r.case_id, scenarios: 0, assertions: 0, passed: 0, failed: 0 };
    g.scenarios++; g.assertions += r.assertions; g.passed += r.passed; g.failed += r.failed;
    grouped.set(r.case_id, g);
  }
  const failures = results.filter(r => r.status !== 'PASS');
  const report = {
    suite: 'Phase 1 C1-D Cross-Phase Contract Reference Model',
    evidence_status: failures.length ? 'FAIL_REFERENCE_MODEL_ONLY' : 'PASS_REFERENCE_MODEL_ONLY',
    scope: 'Deterministic local Node.js reference-model assertions against synthetic fixtures only; no application adapter is imported or exercised.',
    production_or_runtime_claim: false,
    source_io: false,
    database_io: false,
    workflow_io: false,
    provider_or_outbox_io: false,
    matrix_cases_total: 13,
    matrix_cases_represented: grouped.size,
    scenarios_total: results.length,
    scenarios_passed: results.length - failures.length,
    scenarios_failed: failures.length,
    assertions_total: assertions,
    assertions_passed: results.reduce((n, r) => n + r.passed, 0),
    assertions_failed: results.reduce((n, r) => n + r.failed, 0),
    case_summary: [...grouped.values()],
    results,
    fixture_sha256: crypto.createHash('sha256').update(JSON.stringify(scenarios.map(s => ({ case_id: s.case_id, name: s.name, expected: s.expected, fixture: s.fixture })))).digest('hex'),
    limitations: [
      'REFERENCE MODEL ONLY: the harness encodes expected contract decisions; it does not call the future C1 resolver, Package D evidence adapter, or final response Guard.',
      'The canonical price domain is a synthetic fixture constant. Production domain and source field mapping remain dependent on the Platform Domain Catalog and an owner-approved source manifest.',
      'Freshness validity and exact item-scope requirements are represented by deterministic trusted fixture flags/tuples; production thresholds and scope fields remain open.',
      'No source row, credential, live Business_ID, customer data, workbook/tab locator, Qdrant collection, database, workflow, Outbox or provider was accessed.'
    ]
  };
  return report;
}

const report = run();
if (typeof module !== 'undefined' && module.exports) module.exports = { evaluateContract, baseFixture, report };
if (require.main === module) {
  process.stdout.write(JSON.stringify(report, null, 2) + '\n');
  if (report.scenarios_failed || report.assertions_failed || report.matrix_cases_represented !== 13) process.exitCode = 1;
}
