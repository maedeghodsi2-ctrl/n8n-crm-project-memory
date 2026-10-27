'use strict';

// Replays the exact saved Product Indexer loader bodies from a sanitized snapshot.
// This is a pure transformation test: it does not execute n8n, HTTP, Gemini, or Qdrant.
const fs = require('fs');
const path = require('path');

const snapshotPath = path.join(__dirname, '..', 'backups', 'product_indexer_active_draft_t413_selected_snapshot_2026-10-27.json');
const snapshot = JSON.parse(fs.readFileSync(snapshotPath, 'utf8'));
const activeNode = snapshot.active_version.selected_nodes.find(n => n.name === 'Default Data Loader1');
const draftNode = snapshot.draft_version.selected_nodes.find(n => n.name === 'Default Data Loader1');

if (!activeNode?.parameters?.jsCode || !draftNode?.parameters?.jsCode) {
  throw new Error('Snapshot is missing active/draft Default Data Loader1 JavaScript');
}

function invoke(source, input) {
  try {
    const fn = new Function('$input', source);
    const result = fn({ all: () => [{ json: input }] });
    const item = Array.isArray(result) ? result[0] : result;
    return { ok: true, output: item?.json ?? item };
  } catch (error) {
    return { ok: false, error: String(error?.message || error) };
  }
}

const base = {
  Product_ID: 9201,
  Name: 'Synthetic Item',
  Category: 'fixture',
  Price: 123,
  Inventory: 2,
  Brand: 'FixtureBrand',
  Car: 'FixtureCar',
  Description: 'Synthetic-only loader regression',
  text: 'synthetic'
};

const cases = [
  {
    id: 'IX01_missing_mode_defaults_to_index',
    input: { ...base },
    activePass: r => r.ok && r.output.operation === 'index',
    draftPass: r => !r.ok && /Missing or invalid mode/.test(r.error || '')
  },
  {
    id: 'IX02_unknown_mode_falls_through_to_index',
    input: { ...base, mode: 'lookup', query: 'synthetic query' },
    activePass: r => r.ok && r.output.operation === 'index',
    draftPass: r => !r.ok && /Unsupported mode/.test(r.error || '')
  },
  {
    id: 'IX03_persian_id_digits',
    input: { mode: 'search', domain: 'product', query: 'synthetic', filters: { Product_ID: '۱۲۳' } },
    activePass: r => r.ok && r.output.qdrant_filter?.must?.some(f => f.key === 'metadata.Product_ID' && f.match?.value === '۱۲۳'),
    draftPass: r => r.ok && r.output.qdrant_filter?.must?.some(f => f.key === 'metadata.Product_ID' && f.match?.value === 123)
  },
  {
    id: 'IX04_arabic_indic_id_digits',
    input: { mode: 'search', domain: 'product', query: 'synthetic', filters: { Product_ID: '١٢٣' } },
    activePass: r => r.ok && r.output.qdrant_filter?.must?.some(f => f.key === 'metadata.Product_ID' && f.match?.value === '١٢٣'),
    draftPass: r => r.ok && r.output.qdrant_filter?.must?.some(f => f.key === 'metadata.Product_ID' && f.match?.value === 123)
  },
  {
    id: 'IX05_conflicting_mode_operation',
    input: { ...base, mode: 'search', operation: 'index', query: 'synthetic' },
    activePass: r => r.ok && r.output.operation === 'search',
    draftPass: r => !r.ok && /Conflicting mode and operation/.test(r.error || '')
  },
  {
    id: 'IX06_valid_explicit_product_search',
    input: { mode: 'search', domain: 'product', query: 'synthetic', filters: { brand: 'FixtureBrand', car: 'FixtureCar' } },
    activePass: r => r.ok && r.output.operation === 'search' && r.output.collection === 'products',
    draftPass: r => r.ok && r.output.operation === 'search' && r.output.collection === 'products'
  },
  {
    id: 'IX07_empty_query_rejected',
    input: { mode: 'search', domain: 'product', query: ' ', filters: {} },
    activePass: r => !r.ok && /non-empty query/.test(r.error || ''),
    draftPass: r => !r.ok && /non-empty query/.test(r.error || '')
  },
  {
    id: 'IX08_array_filter_shape',
    input: { mode: 'search', domain: 'product', query: 'synthetic', filters: ['bad'] },
    activePass: r => r.ok && r.output.operation === 'search',
    draftPass: r => !r.ok && /filters must be a non-array object/.test(r.error || '')
  }
];

const results = cases.map(test => {
  const active = invoke(activeNode.parameters.jsCode, test.input);
  const draft = invoke(draftNode.parameters.jsCode, test.input);
  const activePass = !!test.activePass(active);
  const draftPass = !!test.draftPass(draft);
  return {
    caseId: test.id,
    pass: activePass && draftPass,
    active: {
      pass: activePass,
      ok: active.ok,
      operation: active.output?.operation ?? null,
      error: active.error ?? null,
      productIdFilter: active.output?.qdrant_filter?.must?.find(f => f.key === 'metadata.Product_ID')?.match?.value ?? null
    },
    draft: {
      pass: draftPass,
      ok: draft.ok,
      operation: draft.output?.operation ?? null,
      error: draft.error ?? null,
      productIdFilter: draft.output?.qdrant_filter?.must?.find(f => f.key === 'metadata.Product_ID')?.match?.value ?? null
    }
  };
});

const failures = results.filter(r => !r.pass);
const report = {
  test_id: 'T-413',
  status: failures.length === 0 ? 'PASS_SCOPED_EXACT_SAVED_LOADER_CONTRACT' : 'FAIL',
  snapshot_path: 'backups/product_indexer_active_draft_t413_selected_snapshot_2026-10-27.json',
  active_version_id: snapshot.workflow.active_version_id,
  draft_version_id: snapshot.workflow.draft_version_id,
  cases_total: results.length,
  cases_passed: results.length - failures.length,
  cases_failed: failures.length,
  assertions_total: results.length * 2,
  assertions_passed: results.filter(r => r.active.pass).length + results.filter(r => r.draft.pass).length,
  assertions_failed: results.filter(r => !r.active.pass).length + results.filter(r => !r.draft.pass).length,
  results,
  safety: {
    local_source_transform_only: true,
    external_io: false,
    workflow_execution: false,
    real_http: false,
    qdrant_write: false,
    production_data_used: false
  }
};

process.stdout.write(JSON.stringify(report, null, 2) + '\n');
if (failures.length) process.exitCode = 1;
