'use strict';

// P1-023: deterministic, in-memory reference model for the C1 retention
// Business -> policy -> claim -> event lock protocol.
// Run: node tests/p1c1_retention_lock_concurrency_model_v1.js
//
// IMPORTANT: SYNTHETIC_REFERENCE_MODEL_ONLY.
// This is NOT PostgreSQL, SQL-parser, deployed resolver, production, or
// two-session database acceptance. It performs no network/database/source I/O.

const crypto = require('node:crypto');

function assert(condition, message) {
  if (!condition) throw new Error(message);
}

function deferred() {
  let resolve;
  let reject;
  const promise = new Promise((res, rej) => {
    resolve = res;
    reject = rej;
  });
  return { promise, resolve, reject };
}

async function withTimeout(promise, label, ms = 2000) {
  let timer;
  try {
    return await Promise.race([
      promise,
      new Promise((_, reject) => {
        timer = setTimeout(() => reject(new Error('timeout waiting for ' + label)), ms);
      })
    ]);
  } finally {
    clearTimeout(timer);
  }
}

class RowLockManager {
  constructor() {
    this.entries = new Map();
    this.onWait = null;
  }

  async acquire(tx, key) {
    let entry = this.entries.get(key);
    if (!entry) {
      entry = { owner: tx, queue: [] };
      this.entries.set(key, entry);
      tx.heldLocks.add(key);
      tx.trace.push('lock:' + key);
      return;
    }

    if (entry.owner === tx) return;

    if (typeof this.onWait === 'function') {
      this.onWait({ transaction: tx.name, key, owner: entry.owner.name });
    }

    await new Promise(resolve => entry.queue.push({ tx, resolve }));
    // releaseAll transfers ownership and records the held lock before resolving.
    tx.trace.push('lock:' + key);
  }

  releaseAll(tx) {
    for (const key of [...tx.heldLocks]) {
      const entry = this.entries.get(key);
      if (!entry || entry.owner !== tx) continue;

      const next = entry.queue.shift();
      if (next) {
        entry.owner = next.tx;
        next.tx.heldLocks.add(key);
        next.resolve();
      } else {
        this.entries.delete(key);
      }
      tx.heldLocks.delete(key);
    }
  }
}

function makeState() {
  return {
    businesses: new Map([
      ['BIZ-A', { business_id: 'BIZ-A', status: 'ACTIVE' }],
      ['BIZ-B', { business_id: 'BIZ-B', status: 'ACTIVE' }]
    ]),
    policies: new Map([
      ['BIZ-A', { policy_id: 'POL-A-SOURCE-AUDIT', business_id: 'BIZ-A', record_class: 'source_binding_audit', status: 'active' }],
      ['BIZ-B', { policy_id: 'POL-B-SOURCE-AUDIT', business_id: 'BIZ-B', record_class: 'source_binding_audit', status: 'active' }]
    ]),
    holds: new Map(),
    claims: new Map([
      ['CLAIM-X-A', { resource_claim_id: 'CLAIM-X-A', business_id: 'BIZ-A', resource_key: 'SYNTH-RESOURCE-X', status: 'ACTIVE', successor_id: null }],
      ['CLAIM-Y-B', { resource_claim_id: 'CLAIM-Y-B', business_id: 'BIZ-B', resource_key: 'SYNTH-RESOURCE-Y', status: 'ACTIVE', successor_id: null }]
    ]),
    auditEvents: [],
    transferSequence: 0,
    eventSequence: 0,
    operationLog: []
  };
}

function makeHarness() {
  return { state: makeState(), locks: new RowLockManager() };
}

function makeTx(name) {
  return {
    name,
    heldLocks: new Set(),
    lastTier: 0,
    lastOrderKey: '',
    trace: []
  };
}

async function withTransaction(h, name, fn) {
  const tx = makeTx(name);
  try {
    return await fn(tx);
  } finally {
    h.locks.releaseAll(tx);
  }
}

async function lockRows(tx, h, tier, prefix, values) {
  const sorted = [...new Set(values)].sort((a, b) => a.localeCompare(b, 'en'));
  for (const value of sorted) {
    if (tier < tx.lastTier) {
      throw new Error('lock-order inversion: tier ' + tier + ' after ' + tx.lastTier);
    }
    if (tier === tx.lastTier && tx.lastOrderKey && value.localeCompare(tx.lastOrderKey, 'en') < 0) {
      throw new Error('same-tier lock-order inversion: ' + value + ' after ' + tx.lastOrderKey);
    }
    await h.locks.acquire(tx, prefix + value);
    tx.lastTier = tier;
    tx.lastOrderKey = value;
  }
}

function requireBusinessAndPolicy(h, businessId) {
  const business = h.state.businesses.get(businessId);
  const policy = h.state.policies.get(businessId);
  if (!business || !policy ||
      policy.business_id !== businessId ||
      policy.record_class !== 'source_binding_audit' ||
      policy.status !== 'active' ||
      !policy.policy_id) {
    throw new Error('missing_or_ambiguous_business_policy');
  }
  return { business, policy };
}

async function lockBusinessRows(tx, h, businessIds) {
  await lockRows(tx, h, 1, 'BUSINESS:', businessIds);
  for (const id of [...new Set(businessIds)]) {
    if (!h.state.businesses.has(id)) throw new Error('business_parent_missing');
  }
}

async function lockPolicyRows(tx, h, businessIds) {
  await lockRows(tx, h, 2, 'POLICY:', businessIds);
  for (const id of [...new Set(businessIds)]) requireBusinessAndPolicy(h, id);
}

async function lockClaimRows(tx, h, claimIds) {
  await lockRows(tx, h, 3, 'CLAIM:', claimIds);
  for (const id of claimIds) {
    if (!h.state.claims.has(id)) throw new Error('claim_not_found:' + id);
  }
}

async function lockAuditRows(tx, h, eventIds) {
  await lockRows(tx, h, 4, 'AUDIT:', eventIds);
}

function gatePause(gate) {
  if (!gate) return Promise.resolve();
  gate.entered.resolve();
  return gate.resume.promise;
}

async function placeHold(h, businessId, options = {}) {
  // Mirror frozen M005: the generic function performs a non-locking
  // duplicate pre-read BEFORE the C1 BEFORE INSERT trigger can acquire locks.
  // Sequential duplicates return duplicate_noop here. Concurrent calls may
  // both pass this read, then serialize at the trigger and one may receive
  // the active-hold unique-index conflict instead of duplicate_noop.
  if (h.state.holds.get(businessId)?.active) {
    h.state.operationLog.push('hold:duplicate_noop_pre_read:' + businessId);
    return { outcome: 'duplicate_noop', business_id: businessId };
  }
  if (typeof options.pauseAfterPreRead === 'function') {
    await options.pauseAfterPreRead();
  }

  return withTransaction(h, 'hold-' + businessId, async tx => {
    // C1 BEFORE INSERT trigger: Business parent FOR UPDATE, then exact policy FOR UPDATE.
    await lockBusinessRows(tx, h, [businessId]);
    await lockPolicyRows(tx, h, [businessId]);
    const { policy } = requireBusinessAndPolicy(h, businessId);
    await gatePause(options.pauseAfterLocks);

    // The existing active-hold unique index is the final insert-time guard.
    // It may report a bounded conflict for a concurrent loser; it must never
    // create a second active hold row or claim the generic API returned noop.
    if (h.state.holds.get(businessId)?.active) {
      h.state.operationLog.push('hold:unique_conflict:' + businessId);
      return { outcome: 'unique_conflict', business_id: businessId };
    }

    h.state.holds.set(businessId, {
      business_id: businessId,
      record_class: 'source_binding_audit',
      policy_id: policy.policy_id,
      active: true
    });
    h.state.operationLog.push('hold:commit:' + businessId);
    return { outcome: 'hold_placed', business_id: businessId };
  });
}

async function purgeAudit(h, businessId, options = {}) {
  return withTransaction(h, 'purge-' + businessId, async tx => {
    // C1 purge model: Business parent -> policy -> hold -> audit rows.
    await lockBusinessRows(tx, h, [businessId]);
    await lockPolicyRows(tx, h, [businessId]);
    requireBusinessAndPolicy(h, businessId);
    await gatePause(options.pauseAfterLocks);

    if (h.state.holds.get(businessId)?.active) {
      h.state.operationLog.push('purge:blocked_by_hold:' + businessId);
      return { outcome: 'blocked_by_hold', redacted: 0 };
    }

    const due = h.state.auditEvents
      .filter(e => e.business_id === businessId && e.due === true && e.redacted !== true)
      .map(e => e.event_id)
      .sort((a, b) => a.localeCompare(b, 'en'));

    // Mirrors the target-row FOR UPDATE SKIP LOCKED stage after policy/hold checks.
    const selected = [];
    for (const eventId of due) {
      await lockAuditRows(tx, h, [eventId]);
      selected.push(eventId);
    }

    // Commit the bounded redaction only after all required locks and checks.
    for (const eventId of selected) {
      const row = h.state.auditEvents.find(e => e.event_id === eventId);
      if (row && row.redacted !== true) row.redacted = true;
    }
    h.state.operationLog.push('purge:commit:' + businessId + ':' + selected.length);
    return { outcome: 'purged', redacted: selected.length };
  });
}

async function transferClaim(h, predecessorId, successorBusinessId, options = {}) {
  return withTransaction(h, 'transfer-' + predecessorId, async tx => {
    const original = h.state.claims.get(predecessorId);
    if (!original) throw new Error('predecessor_claim_missing');
    const predecessorBusinessId = original.business_id;
    const businesses = [predecessorBusinessId, successorBusinessId];

    // Exact C1 transfer lock order: all Business rows, all policy rows, Claims, events.
    await lockBusinessRows(tx, h, businesses);
    await lockPolicyRows(tx, h, businesses);

    const oldPolicy = requireBusinessAndPolicy(h, predecessorBusinessId).policy;
    const newPolicy = requireBusinessAndPolicy(h, successorBusinessId).policy;

    // Test-only barrier: pause only after BOTH Business and policy locks exist,
    // but before either hold state is inspected. Production/model behavior is
    // otherwise the same and the barrier is absent in ordinary execution.
    await gatePause(options.pauseAfterLocks);

    // Both hold states are checked while BOTH policy locks remain held.
    if (h.state.holds.get(predecessorBusinessId)?.active ||
        h.state.holds.get(successorBusinessId)?.active) {
      h.state.operationLog.push('transfer:blocked_by_hold:' + predecessorId);
      return { outcome: 'blocked_by_hold' };
    }

    await lockClaimRows(tx, h, [predecessorId]);
    const predecessor = h.state.claims.get(predecessorId);
    if (!predecessor || !['ACTIVE', 'REVIEW_REQUIRED'].includes(predecessor.status) ||
        predecessor.successor_id) {
      return { outcome: 'invalid_predecessor' };
    }

    const transferId = 'SYNTH-TRANSFER-' + (++h.state.transferSequence);
    const successorId = predecessorId + '-TO-' + successorBusinessId;
    const duplicateIdentity = [...h.state.claims.values()].some(claim =>
      claim.resource_key === predecessor.resource_key &&
      claim.status !== 'RELEASED' &&
      claim.resource_claim_id !== predecessorId
    );
    if (duplicateIdentity) return { outcome: 'resource_claim_conflict' };

    // Stage every change locally. No shared state changes before the model COMMIT.
    const stagedPredecessor = { ...predecessor, status: 'RELEASED', successor_id: successorId };
    const stagedSuccessor = {
      resource_claim_id: successorId,
      business_id: successorBusinessId,
      resource_key: predecessor.resource_key,
      status: 'PENDING_VERIFICATION',
      successor_id: null,
      predecessor_resource_claim_id: predecessorId
    };
    const stagedEvents = [
      {
        event_id: 'SYNTH-AUDIT-' + (++h.state.eventSequence),
        business_id: predecessorBusinessId,
        policy_id: oldPolicy.policy_id,
        record_class: 'source_binding_audit',
        event_type: 'resource_claim_released',
        transfer_operation_id: transferId,
        predecessor_claim_id: predecessorId,
        successor_claim_id: successorId,
        evidence_reference: 'SYNTH-TRANSFER-EVIDENCE-01',
        redacted: false,
        due: false
      },
      {
        event_id: 'SYNTH-AUDIT-' + (++h.state.eventSequence),
        business_id: successorBusinessId,
        policy_id: newPolicy.policy_id,
        record_class: 'source_binding_audit',
        event_type: 'resource_claim_successor_pending',
        transfer_operation_id: transferId,
        predecessor_claim_id: predecessorId,
        successor_claim_id: successorId,
        evidence_reference: 'SYNTH-TRANSFER-EVIDENCE-01',
        redacted: false,
        due: false
      }
    ];

    // Test-only failure injection proves a transaction cannot leak staged changes.
    if (options.failAfterPredecessorRelease === true) {
      throw new Error('synthetic_failure_after_staged_predecessor_release');
    }

    // Atomic commit point in this in-memory reference model.
    h.state.claims.set(predecessorId, stagedPredecessor);
    h.state.claims.set(successorId, stagedSuccessor);
    h.state.auditEvents.push(...stagedEvents);
    h.state.operationLog.push('transfer:commit:' + transferId);
    return {
      outcome: 'transferred_pending_verification',
      transfer_operation_id: transferId,
      predecessor_claim_id: predecessorId,
      successor_claim_id: successorId
    };
  });
}

function recordResult(results, caseId, name, fn) {
  return Promise.resolve()
    .then(fn)
    .then(checks => {
      const failed = checks.filter(x => !x.pass);
      results.push({
        case_id: caseId,
        scenario: name,
        status: failed.length ? 'FAIL' : 'PASS',
        assertions: checks.length,
        passed: checks.length - failed.length,
        failed: failed.length,
        failures: failed
      });
    })
    .catch(error => {
      results.push({
        case_id: caseId,
        scenario: name,
        status: 'FAIL',
        assertions: 1,
        passed: 0,
        failed: 1,
        failures: [{ message: error.message }]
      });
    });
}

function checksOf(...items) {
  return items.map(([name, condition, expected, actual]) => ({
    name, pass: !!condition, expected, actual
  }));
}

function makeGate() {
  return { entered: deferred(), resume: deferred() };
}

async function run() {
  const results = [];

  await recordResult(results, 'P1C1-L01', 'hold_commits_before_purge_blocks_redaction', async () => {
    const h = makeHarness();
    h.state.auditEvents.push({ event_id: 'SYNTH-AUDIT-DUE-A', business_id: 'BIZ-A', due: true, redacted: false });
    const gate = makeGate();
    const purgeWaiting = deferred();
    h.locks.onWait = e => { if (e.transaction === 'purge-BIZ-A') purgeWaiting.resolve(e); };

    const holdPromise = placeHold(h, 'BIZ-A', { pauseAfterLocks: gate });
    await withTimeout(gate.entered.promise, 'hold policy lock');
    const purgePromise = purgeAudit(h, 'BIZ-A');
    await withTimeout(purgeWaiting.promise, 'purge waiting on Business lock');
    gate.resume.resolve();

    const [hold, purge] = await Promise.all([holdPromise, purgePromise]);
    return checksOf(
      ['hold_committed', hold.outcome === 'hold_placed', 'hold_placed', hold.outcome],
      ['purge_blocked', purge.outcome === 'blocked_by_hold', 'blocked_by_hold', purge.outcome],
      ['audit_not_redacted', h.state.auditEvents[0].redacted === false, false, h.state.auditEvents[0].redacted],
      ['hold_commit_precedes_purge_decision', h.state.operationLog.indexOf('hold:commit:BIZ-A') < h.state.operationLog.indexOf('purge:blocked_by_hold:BIZ-A'), true, h.state.operationLog]
    );
  });

  await recordResult(results, 'P1C1-L02', 'purge_locks_first_and_hold_is_ordered_after_commit', async () => {
    const h = makeHarness();
    h.state.auditEvents.push({ event_id: 'SYNTH-AUDIT-DUE-A', business_id: 'BIZ-A', due: true, redacted: false });
    const gate = makeGate();
    const holdWaiting = deferred();
    h.locks.onWait = e => { if (e.transaction === 'hold-BIZ-A') holdWaiting.resolve(e); };

    const purgePromise = purgeAudit(h, 'BIZ-A', { pauseAfterLocks: gate });
    await withTimeout(gate.entered.promise, 'purge policy lock');
    const holdPromise = placeHold(h, 'BIZ-A');
    await withTimeout(holdWaiting.promise, 'hold waiting on Business lock');
    gate.resume.resolve();

    const [purge, hold] = await Promise.all([purgePromise, holdPromise]);
    return checksOf(
      ['purge_committed', purge.outcome === 'purged' && purge.redacted === 1, 'purged/1', purge],
      ['hold_committed_after', hold.outcome === 'hold_placed', 'hold_placed', hold.outcome],
      ['audit_redacted', h.state.auditEvents[0].redacted === true, true, h.state.auditEvents[0].redacted],
      ['purge_commit_precedes_hold_commit', h.state.operationLog.indexOf('purge:commit:BIZ-A:1') < h.state.operationLog.indexOf('hold:commit:BIZ-A'), true, h.state.operationLog]
    );
  });

  await recordResult(results, 'P1C1-L03', 'hold_commits_first_blocks_entire_cross_business_transfer', async () => {
    const h = makeHarness();
    const gate = makeGate();
    const transferWaiting = deferred();
    h.locks.onWait = e => { if (e.transaction === 'transfer-CLAIM-X-A') transferWaiting.resolve(e); };

    const holdPromise = placeHold(h, 'BIZ-B', { pauseAfterLocks: gate });
    await withTimeout(gate.entered.promise, 'successor Business hold lock');
    const transferPromise = transferClaim(h, 'CLAIM-X-A', 'BIZ-B');
    await withTimeout(transferWaiting.promise, 'transfer waiting on successor Business lock');
    gate.resume.resolve();

    const [hold, transfer] = await Promise.all([holdPromise, transferPromise]);
    return checksOf(
      ['hold_committed', hold.outcome === 'hold_placed', 'hold_placed', hold.outcome],
      ['transfer_blocked', transfer.outcome === 'blocked_by_hold', 'blocked_by_hold', transfer.outcome],
      ['predecessor_remains_active', h.state.claims.get('CLAIM-X-A').status === 'ACTIVE', 'ACTIVE', h.state.claims.get('CLAIM-X-A').status],
      ['no_successor_claim', !h.state.claims.has('CLAIM-X-A-TO-BIZ-B'), false, h.state.claims.has('CLAIM-X-A-TO-BIZ-B')],
      ['no_transfer_audit_rows', h.state.auditEvents.length === 0, 0, h.state.auditEvents.length]
    );
  });

  await recordResult(results, 'P1C1-L04', 'transfer_locks_first_then_hold_is_ordered_after_commit', async () => {
    const h = makeHarness();
    const gate = makeGate();
    const holdWaiting = deferred();
    h.locks.onWait = e => { if (e.transaction === 'hold-BIZ-B') holdWaiting.resolve(e); };

    const transferPromise = transferClaim(h, 'CLAIM-X-A', 'BIZ-B', { pauseAfterLocks: gate });
    await withTimeout(gate.entered.promise, 'transfer holds both Business/policy locks');
    const holdPromise = placeHold(h, 'BIZ-B');
    await withTimeout(holdWaiting.promise, 'hold waiting on transfer Business lock');
    gate.resume.resolve();

    const [transfer, hold] = await Promise.all([transferPromise, holdPromise]);
    const events = h.state.auditEvents;
    return checksOf(
      ['transfer_committed', transfer.outcome === 'transferred_pending_verification', 'transferred_pending_verification', transfer.outcome],
      ['successor_starts_pending', h.state.claims.get('CLAIM-X-A-TO-BIZ-B')?.status === 'PENDING_VERIFICATION', 'PENDING_VERIFICATION', h.state.claims.get('CLAIM-X-A-TO-BIZ-B')?.status],
      ['exactly_two_audit_events', events.length === 2, 2, events.length],
      ['each_event_uses_its_own_business_policy', events.length === 2 && events.every(e => e.policy_id === h.state.policies.get(e.business_id)?.policy_id), true, events.map(e => [e.business_id, e.policy_id])],
      ['each_event_has_one_business_scope', events.length === 2 && events.every(e => e.business_id === 'BIZ-A' || e.business_id === 'BIZ-B'), true, events.map(e => e.business_id)],
      ['paired_transfer_operation', events.length === 2 && events[0].transfer_operation_id === events[1].transfer_operation_id, true, events.map(e => e.transfer_operation_id)],
      ['hold_commits_after_transfer', hold.outcome === 'hold_placed' && h.state.operationLog.indexOf('transfer:commit:' + transfer.transfer_operation_id) < h.state.operationLog.indexOf('hold:commit:BIZ-B'), true, h.state.operationLog]
    );
  });

  await recordResult(results, 'P1C1-L05', 'concurrent_m005_pre_reads_yield_one_hold_and_one_unique_conflict', async () => {
    const h = makeHarness();
    const bothPreReads = deferred();
    const releasePreReads = deferred();
    let preReadCount = 0;
    const pauseAfterPreRead = async () => {
      preReadCount++;
      if (preReadCount === 2) bothPreReads.resolve();
      await releasePreReads.promise;
    };

    // Both calls pass M005's non-locking pre-read before either reaches INSERT.
    const firstPromise = placeHold(h, 'BIZ-A', { pauseAfterPreRead });
    const secondPromise = placeHold(h, 'BIZ-A', { pauseAfterPreRead });
    await withTimeout(bothPreReads.promise, 'both M005 pre-reads');
    releasePreReads.resolve();

    const [first, second] = await Promise.all([firstPromise, secondPromise]);
    const active = [...h.state.holds.values()].filter(x => x.business_id === 'BIZ-A' && x.active);
    const outcomes = [first.outcome, second.outcome];
    const sequentialDuplicate = await placeHold(h, 'BIZ-A');

    return checksOf(
      ['both_nonlocking_pre_reads_passed', preReadCount === 2, 2, preReadCount],
      ['one_hold_inserted', outcomes.filter(x => x === 'hold_placed').length === 1, 1, outcomes],
      ['one_unique_conflict_for_concurrent_loser', outcomes.filter(x => x === 'unique_conflict').length === 1, 1, outcomes],
      ['no_false_duplicate_noop_claim_for_concurrent_loser', outcomes.every(x => x !== 'duplicate_noop'), true, outcomes],
      ['exactly_one_active_hold', active.length === 1, 1, active.length],
      ['policy_scope_exact', active.length === 1 && active[0].policy_id === 'POL-A-SOURCE-AUDIT', 'POL-A-SOURCE-AUDIT', active[0]?.policy_id],
      ['later_sequential_duplicate_is_noop', sequentialDuplicate.outcome === 'duplicate_noop', 'duplicate_noop', sequentialDuplicate.outcome]
    );
  });

  await recordResult(results, 'P1C1-L06', 'reverse_direction_transfers_use_same_ascending_lock_order', async () => {
    const h = makeHarness();
    const [ab, ba] = await Promise.all([
      transferClaim(h, 'CLAIM-X-A', 'BIZ-B'),
      transferClaim(h, 'CLAIM-Y-B', 'BIZ-A')
    ]);
    const aToB = h.state.claims.get('CLAIM-X-A-TO-BIZ-B');
    const bToA = h.state.claims.get('CLAIM-Y-B-TO-BIZ-A');
    return checksOf(
      ['a_to_b_succeeds', ab.outcome === 'transferred_pending_verification', 'transferred_pending_verification', ab.outcome],
      ['b_to_a_succeeds', ba.outcome === 'transferred_pending_verification', 'transferred_pending_verification', ba.outcome],
      ['both_successors_pending', aToB?.status === 'PENDING_VERIFICATION' && bToA?.status === 'PENDING_VERIFICATION', true, [aToB?.status, bToA?.status]],
      ['four_paired_events', h.state.auditEvents.length === 4, 4, h.state.auditEvents.length],
      ['each_transfer_has_two_distinct_business_events', ['SYNTH-TRANSFER-1','SYNTH-TRANSFER-2'].every(id => {
        const group = h.state.auditEvents.filter(e => e.transfer_operation_id === id);
        return group.length === 2 && new Set(group.map(e => e.business_id)).size === 2;
      }), true, h.state.auditEvents.map(e => [e.transfer_operation_id, e.business_id])],
      ['all_policy_ids_match_business', h.state.auditEvents.every(e => e.policy_id === h.state.policies.get(e.business_id)?.policy_id), true, h.state.auditEvents.map(e => e.policy_id)]
    );
  });

  await recordResult(results, 'P1C1-L07', 'failure_after_staged_release_rolls_back_everything', async () => {
    const h = makeHarness();
    let caught = null;
    try {
      await transferClaim(h, 'CLAIM-X-A', 'BIZ-B', { failAfterPredecessorRelease: true });
    } catch (error) {
      caught = error;
    }
    return checksOf(
      ['failure_injected', caught?.message === 'synthetic_failure_after_staged_predecessor_release', 'synthetic_failure_after_staged_predecessor_release', caught?.message ?? null],
      ['predecessor_still_active', h.state.claims.get('CLAIM-X-A')?.status === 'ACTIVE', 'ACTIVE', h.state.claims.get('CLAIM-X-A')?.status],
      ['no_successor_created', !h.state.claims.has('CLAIM-X-A-TO-BIZ-B'), false, h.state.claims.has('CLAIM-X-A-TO-BIZ-B')],
      ['no_audit_event_committed', h.state.auditEvents.length === 0, 0, h.state.auditEvents.length],
      ['no_transfer_commit_logged', !h.state.operationLog.some(x => x.startsWith('transfer:commit:')), false, h.state.operationLog]
    );
  });

  const failures = results.filter(x => x.status !== 'PASS');
  const summary = {
    suite: 'P1-023 C1 Retention Lock and Transfer Concurrency Reference Model',
    evidence_status: failures.length ? 'FAIL_SYNTHETIC_REFERENCE_MODEL_ONLY' : 'PASS_SYNTHETIC_REFERENCE_MODEL_ONLY',
    scope: 'Deterministic in-memory reference model of the documented Business -> policy -> Claim -> audit lock protocol.',
    model_only: true,
    production_or_runtime_claim: false,
    postgresql_used: false,
    sql_executed: false,
    database_io: false,
    source_io: false,
    workflow_io: false,
    outbox_or_provider_io: false,
    cases_total: results.length,
    cases_passed: results.filter(x => x.status === 'PASS').length,
    cases_failed: failures.length,
    assertions_total: results.reduce((n, x) => n + x.assertions, 0),
    assertions_passed: results.reduce((n, x) => n + x.passed, 0),
    assertions_failed: results.reduce((n, x) => n + x.failed, 0),
    results,
    fixture_sha256: crypto.createHash('sha256').update(JSON.stringify({
      synthetic_businesses: ['BIZ-A', 'BIZ-B'],
      synthetic_policy_ids: ['POL-A-SOURCE-AUDIT', 'POL-B-SOURCE-AUDIT'],
      synthetic_claim_ids: ['CLAIM-X-A', 'CLAIM-Y-B'],
      scenarios: results.map(x => [x.case_id, x.scenario])
    })).digest('hex'),
    limitations: [
      'This in-memory model validates only the documented lock/transaction protocol and deterministic schedules.',
      'It is not a PostgreSQL lock manager, parser test, trigger test, two-session database test, or proof of actual SQL transaction behavior.',
      'No M005 or C1 SQL function, role, policy row, hold row, Resource Claim, or audit table was created or accessed.',
      'The canonical source-owner manifest/read permission and source_binding_audit retention policy gates remain open.'
    ]
  };

  process.stdout.write(JSON.stringify(summary, null, 2) + '\n');
  if (summary.cases_failed || summary.assertions_failed) process.exitCode = 1;
  return summary;
}

if (require.main === module) {
  run().catch(error => {
    process.stderr.write(JSON.stringify({ suite: 'P1-023', fatal_error: error.message }) + '\n');
    process.exitCode = 1;
  });
}
