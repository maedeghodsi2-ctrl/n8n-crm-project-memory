#!/usr/bin/env python3
"""Disposable PostgreSQL two-session tests for Migration 003 provider ordering."""
from __future__ import annotations

import json
import os
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from typing import Any

import psycopg

DB = {
    "host": os.environ.get("PGHOST", "127.0.0.1"),
    "port": int(os.environ.get("PGPORT", "5432")),
    "dbname": os.environ.get("PGDATABASE", "phase1_sandbox"),
    "user": os.environ.get("PGUSER", "postgres"),
    "password": os.environ.get("PGPASSWORD", ""),
    "connect_timeout": 5,
}
BUSINESS = "SYNTHETIC_PROVIDER_CI"
CHANNEL = "bale"
ACCOUNT = "bale-provider-ci-001"
TIMEOUT = "30s"
EVENT_AT = "2026-11-10T15:00:00+00:00"


def connect(app: str = "phase1-provider-ci") -> psycopg.Connection:
    return psycopg.connect(**DB, application_name=app)


def one(
    sql: str,
    params: tuple[Any, ...] = (),
    role: str | None = None,
    app: str = "phase1-provider-ci-query",
) -> Any:
    with connect(app) as conn:
        with conn.transaction():
            conn.execute(f"SET LOCAL statement_timeout = '{TIMEOUT}'")
            if role:
                conn.execute(f"SET LOCAL ROLE {role}")
            row = conn.execute(sql, params).fetchone()
            return row[0] if row else None


def held_call(
    app: str,
    role: str,
    sql: str,
    params: tuple[Any, ...],
    entered: threading.Event,
    hold_seconds: float = 4.0,
) -> Any:
    with connect(app) as conn:
        with conn.transaction():
            conn.execute(f"SET LOCAL statement_timeout = '{TIMEOUT}'")
            conn.execute(f"SET LOCAL ROLE {role}")
            row = conn.execute(sql, params).fetchone()
            result = row[0] if row else None
            entered.set()
            time.sleep(hold_seconds)
            return result


def one_with_app(app: str, role: str, sql: str, params: tuple[Any, ...]) -> Any:
    return one(sql, params, role, app)


def wait_for_lock(app: str, timeout: float = 12.0) -> str:
    deadline = time.monotonic() + timeout
    last_event = ""
    while time.monotonic() < deadline:
        row = one(
            """
            SELECT coalesce(wait_event_type,'') || '|' || coalesce(wait_event,'')
            FROM pg_stat_activity
            WHERE application_name=%s AND state='active'
            """,
            (app,),
        )
        if row:
            last_event = str(row)
            if last_event.startswith("Lock|"):
                return last_event
        time.sleep(0.1)
    raise AssertionError(f"{app} never entered a PostgreSQL lock wait; last={last_event!r}")


def run_pair(
    label: str,
    app_a: str,
    role_a: str,
    sql_a: str,
    params_a: tuple[Any, ...],
    app_b: str,
    role_b: str,
    sql_b: str,
    params_b: tuple[Any, ...],
) -> tuple[Any, Any]:
    entered = threading.Event()
    with ThreadPoolExecutor(max_workers=2) as pool:
        future_a = pool.submit(held_call, app_a, role_a, sql_a, params_a, entered)
        if not entered.wait(10):
            raise AssertionError(f"{label}: first session did not reach transaction hold")
        future_b = pool.submit(one_with_app, app_b, role_b, sql_b, params_b)
        wait = wait_for_lock(app_b)
        print(f"OBSERVED {label}: {app_b} waited on {wait}", flush=True)
        first = future_a.result(timeout=35)
        second = future_b.result(timeout=35)
    return first, second


def setup_account() -> None:
    with connect("phase1-provider-ci-setup") as conn:
        with conn.transaction():
            conn.execute(f"SET LOCAL statement_timeout = '{TIMEOUT}'")
            conn.execute("SET LOCAL ROLE crm_owner")
            conn.execute(
                "INSERT INTO crm_control.business_registry(business_id,business_status,creation_reference) VALUES (%s,%s,%s)",
                (BUSINESS, "ACTIVE", "synthetic:ci:004a"),
            )
            conn.execute(
                """
                INSERT INTO crm_control.channel_accounts(
                    business_id,channel,channel_account_id,provider_account_id,
                    credential_reference,enabled,verification_status,verified_at,
                    debounce_quiet_ms,debounce_max_wait_ms,max_processing_attempts,max_lease_reclaims
                ) VALUES (%s,%s,%s,%s,%s,true,'verified',clock_timestamp(),0,0,3,3)
                """,
                (BUSINESS, CHANNEL, ACCOUNT, "synthetic-provider-order-ci", "synthetic:no-secret"),
            )


def initialize_cursor() -> None:
    outcome = one(
        """
        SELECT crm_runtime.initialize_provider_update_cursor(
            %s,%s,%s,-1,%s
        )->>'outcome'
        """,
        (BUSINESS, CHANNEL, ACCOUNT, "approved-ephemeral-ci-baseline"),
        "crm_migrator",
    )
    assert outcome == "ready", f"cursor initialization failed: {outcome}"


RECORD_SQL = """
SELECT crm_runtime.record_provider_update(
    %s,%s,%s,%s,%s,%s,%s::jsonb,%s,%s,%s,%s::timestamptz
)->>'outcome'
"""

def record_params(update_id: str, payload_hash: str, payload: str, chat: str, message: str) -> tuple[Any, ...]:
    return (
        BUSINESS, CHANNEL, ACCOUNT, update_id, "group_message", payload_hash,
        payload, chat, None, message, EVENT_AT,
    )


CLAIM_SQL = """
SELECT crm_runtime.claim_provider_update_batch(
    %s,%s,%s,%s,120,10,1
)::text
"""


def decode_json(value: Any) -> dict[str, Any]:
    if isinstance(value, dict):
        return value
    if isinstance(value, str):
        return json.loads(value)
    raise AssertionError(f"expected JSON object, got {type(value).__name__}: {value!r}")


def scenario_a_duplicate_delivery() -> None:
    print("SCENARIO A: same provider Update ID delivered concurrently", flush=True)
    params = record_params(
        "0", "a" * 64,
        '{"message":{"chat":{"id":"group-zero","type":"group"},"text":"synthetic"}}',
        "group-zero", "msg-zero",
    )
    first, second = run_pair(
        "A duplicate delivery",
        "phase1-provider-a-first", "crm_runtime", RECORD_SQL, params,
        "phase1-provider-a-replay", "crm_runtime", RECORD_SQL, params,
    )
    assert first == "accepted_new", f"A first delivery: {first}"
    assert second == "duplicate_noop", f"A duplicate delivery: {second}"
    count = one(
        """
        SELECT count(*) FROM crm_runtime.provider_update_journal
        WHERE business_id=%s AND channel=%s AND channel_account_id=%s
          AND provider_update_id_numeric=0
        """,
        (BUSINESS, CHANNEL, ACCOUNT),
    )
    assert count == 1, f"A duplicate created {count} journal rows"
    print("PASS: A one journal row and duplicate_noop", flush=True)


def scenario_b_two_worker_claims() -> tuple[str, int]:
    print("SCENARIO B: two workers race for the same provider cursor/batch", flush=True)
    first, second = run_pair(
        "B two worker claims",
        "phase1-provider-b-worker-a", "crm_runtime", CLAIM_SQL,
        (BUSINESS, CHANNEL, ACCOUNT, "provider-worker-A"),
        "phase1-provider-b-worker-b", "crm_runtime", CLAIM_SQL,
        (BUSINESS, CHANNEL, ACCOUNT, "provider-worker-B"),
    )
    claim = decode_json(first)
    replay = decode_json(second)
    assert claim.get("outcome") == "claimed", f"B first claim: {claim}"
    assert replay.get("outcome") == "busy", f"B second claim must be busy: {replay}"
    assert claim.get("provider_update_batch_id"), f"B no batch UUID: {claim}"
    assert claim.get("lease_generation"), f"B no lease generation: {claim}"
    print("PASS: B exactly one claim; second worker busy", flush=True)
    return str(claim["provider_update_batch_id"]), int(claim["lease_generation"])


def scenario_c_conflict_fences_old_worker(batch_id: str, old_generation: int) -> tuple[str, int]:
    print("SCENARIO C: changed payload holds cursor and fences the in-flight worker", flush=True)
    conflict = one(
        RECORD_SQL,
        record_params(
            "0", "b" * 64,
            '{"message":{"chat":{"id":"group-zero","type":"group"},"text":"changed synthetic"}}',
            "group-zero", "msg-zero",
        ),
        "crm_runtime",
    )
    assert conflict == "review_required", f"C conflicting replay: {conflict}"

    stale = one(
        """
        SELECT crm_runtime.finalize_provider_update(
            %s,%s,%s,%s::uuid,0,'provider-worker-A',%s,
            'ignored',NULL,'stale-worker-concurrency-probe'
        )->>'outcome'
        """,
        (BUSINESS, CHANNEL, ACCOUNT, batch_id, old_generation),
        "crm_runtime",
    )
    assert stale == "stale_lease", f"C old worker was not fenced: {stale}"

    cursor_state = one(
        """
        SELECT c.cursor_status || '|' || b.batch_status || '|' ||
               c.lease_generation::text
        FROM crm_runtime.provider_update_cursors c
        JOIN crm_runtime.provider_update_batches b
          ON b.provider_update_batch_id=c.active_batch_id
        WHERE c.business_id=%s AND c.channel=%s AND c.channel_account_id=%s
        """,
        (BUSINESS, CHANNEL, ACCOUNT),
    )
    parts = str(cursor_state).split("|")
    assert parts[0] == "review_hold" and parts[1] == "retry_scheduled", cursor_state
    assert int(parts[2]) > old_generation, f"C cursor fence did not advance: {cursor_state}"
    print("PASS: C conflict review_hold and stale_lease fence", flush=True)
    return batch_id, old_generation


def scenario_d_resolve_and_reclaim(batch_id: str, old_generation: int) -> int:
    print("SCENARIO D: audited resolution reclaims the same frozen batch under a new generation", flush=True)
    resolved = one(
        """
        SELECT crm_runtime.resolve_provider_update_hold(
            %s,%s,%s,'accept_original_conflict',0,NULL,%s,%s
        )->>'outcome'
        """,
        (
            BUSINESS, CHANNEL, ACCOUNT,
            "Accept original immutable synthetic payload for provider concurrency CI",
            "synthetic-approval-provider-conflict-ci",
        ),
        "crm_migrator",
    )
    assert resolved == "resolved", f"D conflict resolution: {resolved}"

    reclaimed_json = one(
        CLAIM_SQL,
        (BUSINESS, CHANNEL, ACCOUNT, "provider-worker-C"),
        "crm_runtime",
    )
    reclaimed = decode_json(reclaimed_json)
    assert reclaimed.get("outcome") == "reclaimed", f"D same-batch reclaim: {reclaimed}"
    assert reclaimed.get("provider_update_batch_id") == batch_id, f"D changed batch UUID: {reclaimed}"
    new_generation = int(reclaimed["lease_generation"])
    assert new_generation > old_generation, f"D lease generation did not advance: {reclaimed}"

    final = one(
        """
        SELECT crm_runtime.finalize_provider_update(
            %s,%s,%s,%s::uuid,0,'provider-worker-C',%s,
            'ignored',NULL,'known_group_event_out_of_scope'
        )->>'outcome'
        """,
        (BUSINESS, CHANNEL, ACCOUNT, batch_id, new_generation),
        "crm_runtime",
    )
    assert final == "ignored", f"D finalization: {final}"
    complete = one(
        """
        SELECT crm_runtime.complete_provider_update_batch(
            %s,%s,%s,%s::uuid,'provider-worker-C',%s
        )->>'outcome'
        """,
        (BUSINESS, CHANNEL, ACCOUNT, batch_id, new_generation),
        "crm_runtime",
    )
    assert complete == "completed", f"D complete batch: {complete}"
    watermark = one(
        """
        SELECT last_contiguous_update_id
        FROM crm_runtime.provider_update_cursors
        WHERE business_id=%s AND channel=%s AND channel_account_id=%s
        """,
        (BUSINESS, CHANNEL, ACCOUNT),
    )
    assert int(watermark) == 0, f"D cursor watermark: {watermark}"
    print("PASS: D same batch, new generation, cursor advanced to 0", flush=True)
    return new_generation


def scenario_e_account_wide_numeric_order() -> None:
    print("SCENARIO E: interleaved updates from two chats are drained numerically", flush=True)
    for update_id, payload_hash, chat, message in [
        ("2", "2" * 64, "chat-B", "msg-2"),
        ("1", "1" * 64, "chat-A", "msg-1"),
    ]:
        outcome = one(
            RECORD_SQL,
            record_params(
                update_id, payload_hash,
                json.dumps({"message": {"chat": {"id": chat, "type": "group"}, "text": f"synthetic-{update_id}"}}),
                chat, message,
            ),
            "crm_runtime",
        )
        assert outcome == "accepted_new", f"E record {update_id}: {outcome}"

    batch_json = one(
        CLAIM_SQL,
        (BUSINESS, CHANNEL, ACCOUNT, "provider-worker-D"),
        "crm_runtime",
    )
    batch = decode_json(batch_json)
    assert batch.get("outcome") == "claimed", f"E batch claim: {batch}"
    assert str(batch.get("first_update_id")) == "1" and str(batch.get("last_update_id")) == "2", batch
    batch_id = str(batch["provider_update_batch_id"])
    generation = int(batch["lease_generation"])

    ids = one(
        """
        SELECT array_agg(provider_update_id_text ORDER BY provider_update_id_numeric)
        FROM crm_runtime.read_claimed_provider_updates(%s,%s,%s,%s::uuid,%s,%s)
        """,
        (BUSINESS, CHANNEL, ACCOUNT, batch_id, "provider-worker-D", generation),
        "crm_runtime",
    )
    assert ids == ["1", "2"], f"E journal read order: {ids}"

    for update_id in (1, 2):
        outcome = one(
            """
            SELECT crm_runtime.finalize_provider_update(
                %s,%s,%s,%s::uuid,%s,'provider-worker-D',%s,
                'ignored',NULL,'known_group_event_out_of_scope'
            )->>'outcome'
            """,
            (BUSINESS, CHANNEL, ACCOUNT, batch_id, update_id, generation),
            "crm_runtime",
        )
        assert outcome == "ignored", f"E finalize {update_id}: {outcome}"

    complete = one(
        """
        SELECT crm_runtime.complete_provider_update_batch(
            %s,%s,%s,%s::uuid,'provider-worker-D',%s
        )->>'outcome'
        """,
        (BUSINESS, CHANNEL, ACCOUNT, batch_id, generation),
        "crm_runtime",
    )
    assert complete == "completed", f"E complete: {complete}"
    watermark = one(
        """
        SELECT last_contiguous_update_id
        FROM crm_runtime.provider_update_cursors
        WHERE business_id=%s AND channel=%s AND channel_account_id=%s
        """,
        (BUSINESS, CHANNEL, ACCOUNT),
    )
    assert int(watermark) == 2, f"E final watermark: {watermark}"
    print("PASS: E account-wide range 1..2, ordered read and contiguous watermark 2", flush=True)


def main() -> None:
    target = one("SELECT current_database() || '|' || split_part(current_setting('server_version'),'.',1)")
    assert target == "phase1_sandbox|17", f"wrong target: {target}"
    setup_account()
    initialize_cursor()
    scenario_a_duplicate_delivery()
    batch_id, old_generation = scenario_b_two_worker_claims()
    scenario_c_conflict_fences_old_worker(batch_id, old_generation)
    scenario_d_resolve_and_reclaim(batch_id, old_generation)
    scenario_e_account_wide_numeric_order()

    status = one(
        """
        SELECT last_contiguous_update_id::text || '|' || cursor_status || '|' ||
               coalesce(active_batch_id::text,'')
        FROM crm_runtime.provider_update_cursors
        WHERE business_id=%s AND channel=%s AND channel_account_id=%s
        """,
        (BUSINESS, CHANNEL, ACCOUNT),
    )
    assert status == "2|ready|", f"final provider cursor state: {status}"
    journal_rows = one(
        """
        SELECT count(*) FROM crm_runtime.provider_update_journal
        WHERE business_id=%s AND channel=%s AND channel_account_id=%s
        """,
        (BUSINESS, CHANNEL, ACCOUNT),
    )
    assert int(journal_rows) == 3, f"expected journal updates 0,1,2 only: {journal_rows}"
    print(
        "PASS: Migration 003 provider-ordering two-session scenarios A/B/C/D/E. "
        "Synthetic operation/audit rows remain only in this disposable CI database, "
        "which is destroyed after the job.",
        flush=True,
    )


if __name__ == "__main__":
    main()
