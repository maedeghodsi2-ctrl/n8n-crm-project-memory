'use strict';

// Phase 4 inbound/outbound Iranian mobile canonicalization parity model.
// Run: node tests/phase4_mobile_canonicalization_parity_reference_model_v1.js
//
// Evidence class: SYNTHETIC_REFERENCE_MODEL_ONLY.
// No phone numbers, keys, credentials, workflows, databases or provider APIs
// are accessed. The strings below are deterministic synthetic test fixtures.

const assert = require('node:assert/strict');

let assertionCount = 0;
const results = [];

function same(actual, expected, label) {
  assertionCount += 1;
  assert.strictEqual(actual, expected, label);
}

function isNull(value, label) {
  assertionCount += 1;
  assert.equal(value, null, label);
}

function recordCase(id, name, fn) {
  fn();
  results.push({ id, name, result: 'PASS' });
}

function normalizeIranMobile(raw) {
  if (typeof raw !== 'string') return null;
  const asciiDigits = (value) => String(value ?? '')
    .normalize('NFKC')
    .replace(/[۰-۹]/g, (c) => String(c.charCodeAt(0) - 0x06F0))
    .replace(/[٠-٩]/g, (c) => String(c.charCodeAt(0) - 0x0660));

  let value = asciiDigits(raw).trim();
  if (!value || /[^0-9+()\s-]/.test(value)) return null;

  const plusCount = (value.match(/\+/g) || []).length;
  if (plusCount > 1 || (value.includes('+') && !value.startsWith('+'))) return null;

  const openCount = (value.match(/\(/g) || []).length;
  const closeCount = (value.match(/\)/g) || []).length;
  if (openCount !== closeCount || openCount > 1) return null;

  const compact = value.replace(/[()\s-]/g, '');
  let national = null;

  if (/^\+989\d{9}$/.test(compact)) national = compact.slice(3);
  else if (/^00989\d{9}$/.test(compact)) national = compact.slice(4);
  else if (/^989\d{9}$/.test(compact)) national = compact.slice(2);
  else if (/^09\d{9}$/.test(compact)) national = compact.slice(1);
  else if (/^9\d{9}$/.test(compact)) national = compact;

  return national ? '+98' + national : null;
}

// Both sides are intentionally wired to the exact same canonicalizer in this
// reference model. The live inbound/Primary/JIT code is not modified here.
function inboundCanonicalize(value) {
  return normalizeIranMobile(value);
}

function outboundCanonicalize(value) {
  return normalizeIranMobile(value);
}

function buildTokenInput(canonicalMobile) {
  if (!/^\+989\d{9}$/.test(String(canonicalMobile || ''))) return null;
  return 'PH4|SUPPRESSION|v1|installation|INSTALL-TEST-01|sms|' + canonicalMobile;
}

const canonical = '+989000000000';
const equivalentForms = [
  '09000000000',
  '+989000000000',
  '00989000000000',
  '989000000000',
  '9000000000',
  '۰۹۰۰۰۰۰۰۰۰۰',
  '٠٩٠٠٠٠٠٠٠٠٠',
  '+۹۸۹۰۰۰۰۰۰۰۰۰',
  '+98 (900) 000-0000',
  ' 09 000 000 000 '
];

recordCase('NORM-01', 'All accepted national and international representations yield one canonical +98 value', () => {
  for (const form of equivalentForms) {
    same(normalizeIranMobile(form), canonical, 'accepted form must canonicalize identically');
  }
});

recordCase('NORM-02', 'Inbound and outbound use byte-identical canonical values for every accepted form', () => {
  for (const form of equivalentForms) {
    same(inboundCanonicalize(form), outboundCanonicalize(form), 'inbound/outbound canonicalization drift');
  }
});

recordCase('NORM-03', 'Canonical HMAC input is identical across all equivalent recipient forms', () => {
  const inputs = equivalentForms.map((form) => buildTokenInput(normalizeIranMobile(form)));
  for (const value of inputs) same(value, inputs[0], 'equivalent form produced a different token input');
});

recordCase('NORM-04', 'Canonical value is idempotent', () => {
  same(normalizeIranMobile(canonical), canonical, 'canonical input must remain unchanged');
  same(normalizeIranMobile(normalizeIranMobile('09000000000')), canonical, 'second normalization must be stable');
});

recordCase('NORM-05', 'NFKC full-width digits normalize using the same path', () => {
  same(normalizeIranMobile('０９０００００００００'), canonical, 'full-width digits must be normalized by NFKC');
});

recordCase('NORM-06', 'Foreign E.164 is rejected by the Iran-specific SMS.ir canonicalizer', () => {
  isNull(normalizeIranMobile('+14155552671'), 'foreign E.164 must not be accepted as Iranian mobile');
  isNull(normalizeIranMobile('+971501234567'), 'foreign E.164 must not be accepted as Iranian mobile');
});

recordCase('NORM-07', 'Malformed plus sign positions and duplicates fail closed', () => {
  for (const value of ['++989000000000', '09+000000000', '00+989000000000', '+09 000 000 000']) {
    isNull(normalizeIranMobile(value), 'malformed plus placement must fail');
  }
});

recordCase('NORM-08', 'Malformed parentheses and unsupported punctuation fail closed', () => {
  for (const value of ['(09000000000', '09000000000)', '((09000000000))', '09.000.000.000', '09/000/000/000']) {
    isNull(normalizeIranMobile(value), 'malformed decoration must fail');
  }
});

recordCase('NORM-09', 'Invalid length and unsupported prefixes fail closed', () => {
  for (const value of ['', '9', '0900000000', '090000000000', '98900000000', '0098900000000', '12345678901']) {
    isNull(normalizeIranMobile(value), 'invalid mobile length/prefix must fail');
  }
});

recordCase('NORM-10', 'The canonicalizer rejects non-string object input instead of coercing it to a plausible mobile', () => {
  isNull(normalizeIranMobile({ number: '09000000000' }), 'object-shaped input must fail');
  isNull(normalizeIranMobile(['09000000000']), 'array-shaped input must fail');
});

const report = {
  suite: 'PHASE4_MOBILE_CANONICALIZATION_PARITY_REFERENCE_MODEL_V1',
  evidence_class: 'PASS_SYNTHETIC_REFERENCE_MODEL_ONLY',
  scenarios_total: results.length,
  scenarios_passed: results.filter((x) => x.result === 'PASS').length,
  assertions_total: assertionCount,
  assertions_failed: 0,
  cases: results,
  canonical_format: '+98 plus 10-digit Iranian national mobile beginning with 9',
  output_contains_raw_input: false,
  output_contains_hmac_secret: false,
  output_contains_hmac_token: false,
  n8n_workflow_invoked: false,
  database_accessed: false,
  provider_called: false,
  production_evidence: false
};

same(report.scenarios_passed, report.scenarios_total, 'all scenarios must pass');
report.assertions_total = assertionCount;
console.log(JSON.stringify(report, null, 2));
