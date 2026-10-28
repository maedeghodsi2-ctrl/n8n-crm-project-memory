'use strict';
// T-420: structural integrity only for planned T-419 prompt/output fixtures.
const fs = require('fs');
const path = require('path');
const matrixPath = path.join(__dirname, '..', 'backups', 't419_request_part_prompt_output_fixtures_2026-10-28.json');
const matrix = JSON.parse(fs.readFileSync(matrixPath, 'utf8'));
const tests = [];
function add(name, pass, detail = null) { tests.push({ name, pass: !!pass, detail }); }
const ids = matrix.cases.map(c => c.id);
const byId = id => matrix.cases.find(c => c.id === id);
add('case_count_is_14', matrix.cases.length === 14, { actual: matrix.cases.length });
add('fixture_ids_unique', new Set(ids).size === ids.length, { unique: new Set(ids).size, total: ids.length });
add('all_cases_have_nonempty_persian_message', matrix.cases.every(c => typeof c.message === 'string' && c.message.trim() && /[آ-ی]/.test(c.message)), { missing: matrix.cases.filter(c => !c.message || !/[آ-ی]/.test(c.message)).map(c => c.id) });
add('all_cases_have_expected_contract', matrix.cases.every(c => c.expected && typeof c.expected === 'object'), { missing: matrix.cases.filter(c => !c.expected || typeof c.expected !== 'object').map(c => c.id) });
add('one_entity_price_and_inventory', /قیمت/.test(byId('FX419-01')?.message || '') && /موجودی/.test(byId('FX419-01')?.message || ''));
add('two_entities_same_domain', /فیلتر روغن/.test(byId('FX419-02')?.message || ''));
add('mixed_product_and_service', /قیمت/.test(byId('FX419-03')?.message || '') && /زمان/.test(byId('FX419-03')?.message || ''));
add('unsupported_fact_explicitly_unresolved', byId('FX419-05')?.expected?.request_part?.mapping_status === 'unresolved');
add('ambiguous_followup_blocks_retrieval', byId('FX419-06')?.expected?.retrieval_allowed === false);
add('greeting_only_bypasses_retrieval', byId('FX419-10')?.expected?.retrieval_allowed === false);
add('greeting_plus_question_keeps_assignment', byId('FX419-11')?.expected?.assignment_count === 1);
add('valid_empty_not_out_of_stock', String(byId('FX419-12')?.expected?.coverage_if_valid_empty || '').includes('not_out_of_stock'));
add('retrieval_error_requires_error_code', byId('FX419-13')?.expected?.coverage_if_error?.requires?.includes('error_code'));
add('comparison_links_required', byId('FX419-14')?.expected?.comparison_links_required === true);
add('matrix_remains_planned_not_pass', matrix.status === 'PLANNED_NOT_EXECUTED', { status: matrix.status });
const failed = tests.filter(t => !t.pass);
const report = {
  test_id: 'T-420',
  title: 'T-419 request-part prompt/output fixture matrix integrity audit',
  status: failed.length ? 'FAIL' : 'PASS_SCOPED_FIXTURE_MATRIX_INTEGRITY',
  fixture_cases: matrix.cases.length,
  checks_total: tests.length,
  checks_passed: tests.length - failed.length,
  checks_failed: failed.length,
  tests,
  limitations: [
    'Checks fixture structure and presence only; it does not test LLM semantic extraction or correctness.',
    'No n8n workflow, live source, network, Sheets, CRM, Qdrant or sender was executed.',
    'T-419 remains planned and unexecuted.'
  ]
};
if (typeof module !== 'undefined' && module.exports) module.exports = report;
if (require.main === module) {
  process.stdout.write(JSON.stringify(report, null, 2) + '\n');
  if (report.checks_failed) process.exitCode = 1;
}
