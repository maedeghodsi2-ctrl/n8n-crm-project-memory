#!/usr/bin/env python3
"""Disposable PostgreSQL two-session tests for Migration 004 lock ordering.

This script intentionally commits synthetic audit/lifecycle rows. Run only in the
ephemeral phase1_sandbox database created for GitHub Actions; do not SQL-rollback
this database. GitHub Actions disposes the entire PostgreSQL service afterward.
"""
from __future__ import annotations

import os
import threading
import time
import uuid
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
BUSINESS = "SYNTHETIC_IDENTITY_CI"
CHANNEL = "test_channel"
ACCOUNT = "test_account_ci"
STATEMENT_TIMEOUT = "30s"


def connect(application_name: str = "phase1-ci-check") -> psycopg.Connection:
    return psycopg.connect(**DB, application_name=application_name)


def one(sql: str, params: tuple[Any, ...] = (), role: str | None = None) -> Any:
    with connect() as conn:
        with conn.transaction():
            conn.execute(f"SET LOCAL statement_timeout = '{STATEMENT_TIMEOUT}'")
            if role:
                conn.execute(f"SET LOCAL ROLE {role}")
            row = conn.execute(sql, params).fetchone()
            return row[0] if row else None


def held_call(
    app: str,
    role: str,
    sql: str,
    params: tuple[Any, ...],
    entered_hold: threading.Event,
    hold_seconds: float = 4.0,
) -> Any:
    with connect(app) as conn:
        with conn.transaction():
            conn.execute(f"SET LOCAL statement_timeout = '{STATEMENT_TIMEOUT}'")
            conn.execute(f"SET LOCAL ROLE {role}")
            row = conn.execute(sql, params).fetchone()
            result = row[0] if row else None
            entered_hold.set()
            time.sleep(hold_seconds)
            return result


def wait_for_lock(app: str, expected_event: str | None = None, timeout: float = 12.0) -> str:
    deadline = time.monotonic() + timeout
    last_event = ""
    while time.monotonic() < deadline:
        with connect() as conn:
            row = conn.execute(
                """
                SELECT coalesce(wait_event_type,'') || '|' || coalesce(wait_event,'')
                FROM pg_stat_activity
                WHERE application_name=%s AND state='active'
                """,
                (app,),
            ).fetchone()
        if row:
            last_event = row[0]
            if last_event.startswith("Lock|"):
                if expected_event is None or last_event == f"Lock|{expected_event}":
                    return last_event
        time.sleep(0.1)
    raise AssertionError(
        f"{app} never entered the expected PostgreSQL lock wait "
        f"(expected={expected_event!r}, last={last_event!r})"
    )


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
    expected_wait: str | None = None,
) -> tuple[Any, Any]:
    entered = threading.Event()
    with ThreadPoolExecutor(max_workers=2) as pool:
        future_a = pool.submit(held_call, app_a, role_a, sql_a, params_a, entered)
        if not entered.wait(10):
            raise AssertionError(f"{label}: first session did not reach its transaction hold")
        future_b = pool.submit(one_with_app, app_b, role_b, sql_b, params_b)
        wait = wait_for_lock(app_b, expected_wait)
        print(f"OBSERVED {label}: {app_b} waited on {wait}", flush=True)
        result_a = future_a.result(timeout=35)
        result_b = future_b.result(timeout=35)
    return result_a, result_b


def one_with_app(
    app: str,
    role: str,
    sql: str,
    params: tuple[Any, ...],
) -> Any:
    with connect(app) as conn:
        with conn.transaction():
            conn.execute(f"SET LOCAL statement_timeout = '{STATEMENT_TIMEOUT}'")
            conn.execute(f"SET LOCAL ROLE {role}")
            row = conn.execute(sql, params).fetchone()
            return row[0] if row else None


def provision(participant: str, customer: str, key: str) -> str:
    identity_id = one(
        """
        SELECT crm_runtime.provision_customer_identity(
            %s,%s,%s,%s,%s,%s,%s,%s,%s,%s
        )->>'identity_id'
        """,
        (
            BUSINESS, CHANNEL, ACCOUNT, participant, customer,
            f"synthetic:source:{participant}", "CI concurrency fixture",
            f"synthetic:evidence:{participant}",
            f"synthetic:approval:{participant}", key,
        ),
        "crm_migrator",
    )
    if not identity_id:
        raise AssertionError(f"provision returned no identity_id for {participant}")
    return str(identity_id)


def verify(identity_id: str, key: str) -> None:
    outcome = one(
        """
        SELECT crm_runtime.verify_customer_identity(
            %s::uuid,%s,%s,%s,%s
        )->>'outcome'
        """,
        (
            identity_id, "CI verify", f"synthetic:evidence:{key}",
            f"synthetic:approval:{key}", key,
        ),
        "crm_migrator",
    )
    assert outcome == "verified", f"verify {identity_id}: {outcome}"


ACCEPT_SQL = """
SELECT crm_runtime.accept_inbound_message(
    %s,%s,%s,%s,%s,%s,%s,NULL,clock_timestamp(),%s,%s,%s,%s::jsonb,NULL
)->>'outcome'
"""


def accept(
    idem: str,
    event: str,
    update: str,
    message: str,
    conversation: str,
    participant: str,
    payload_char: str,
) -> str:
    outcome = one(
        ACCEPT_SQL,
        (
            BUSINESS, CHANNEL, ACCOUNT, idem, event, update, message,
            conversation, participant, payload_char * 64,
            '{"text":"synthetic CI concurrency message"}',
        ),
        "crm_runtime",
    )
    return str(outcome)


def setup_account() -> None:
    with connect("phase1-ci-setup-account") as conn:
        with conn.transaction():
            conn.execute(f"SET LOCAL statement_timeout = '{STATEMENT_TIMEOUT}'")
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
                (BUSINESS, CHANNEL, ACCOUNT, "phase1-identity-ci-provider", "synthetic:no-secret"),
            )


def read_inbound_binding(idem: str) -> tuple[str, str, str]:
    with connect() as conn:
        row = conn.execute(
            """
            SELECT ci.customer_id,ci.verification_status,im.customer_id
            FROM crm_runtime.inbound_messages im
            JOIN crm_identity.customer_channel_identities ci
              ON ci.identity_id=im.identity_id
            WHERE im.business_id=%s AND im.idempotency_key=%s
              AND ci.verification_status='verified'
            """,
            (BUSINESS, idem),
        ).fetchone()
    if not row:
        raise AssertionError(f"no current identity/inbound join for {idem}")
    return tuple(row)  # type: ignore[return-value]


def scenario_a(identity_a: str) -> None:
    print("SCENARIO A: inbound wins participant lock; rebind must see pending work", flush=True)
    outcome_a, outcome_b = run_pair(
        "A inbound-first",
        "phase1-ci-a-inbound", "crm_runtime",
        ACCEPT_SQL,
        (
            BUSINESS, CHANNEL, ACCOUNT, "ci-a-inbound", "ci-a-event",
            "ci-a-update", "ci-a-message", "ci-a-conversation",
            "race-user-a", "a" * 64, '{"text":"scenario A"}',
        ),
        "phase1-ci-a-rebind", "crm_migrator",
        """
        SELECT crm_runtime.rebind_customer_identity(
            %s::uuid,%s,%s,%s,%s,%s
        )->>'outcome'
        """,
        (
            identity_a, "ci-customer-a2", "CI scenario A rebind",
            "synthetic:evidence:a-rebind", "synthetic:approval:a-rebind",
            "ci-a-rebind",
        ),
        expected_wait="advisory",
    )
    assert outcome_a == "accepted_new", f"A inbound result: {outcome_a}"
    assert outcome_b == "pending_work", f"A rebind result: {outcome_b}"
    binding = read_inbound_binding("ci-a-inbound")
    assert binding == ("ci-customer-a1", "verified", "ci-customer-a1"), binding
    print("PASS: A inbound-first ordering", flush=True)


def scenario_b(identity_b: str) -> None:
    print("SCENARIO B: rebind wins participant lock; inbound must use replacement mapping", flush=True)
    outcome_a, outcome_b = run_pair(
        "B rebind-first",
        "phase1-ci-b-rebind", "crm_migrator",
        """
        SELECT crm_runtime.rebind_customer_identity(
            %s::uuid,%s,%s,%s,%s,%s
        )->>'outcome'
        """,
        (
            identity_b, "ci-customer-b2", "CI scenario B rebind first",
            "synthetic:evidence:b-rebind", "synthetic:approval:b-rebind",
            "ci-b-rebind",
        ),
        "phase1-ci-b-inbound", "crm_runtime",
        ACCEPT_SQL,
        (
            BUSINESS, CHANNEL, ACCOUNT, "ci-b-inbound", "ci-b-event",
            "ci-b-update", "ci-b-message", "ci-b-conversation",
            "race-user-b", "b" * 64, '{"text":"scenario B"}',
        ),
        expected_wait="advisory",
    )
    assert outcome_a == "rebound", f"B rebind result: {outcome_a}"
    assert outcome_b == "accepted_new", f"B inbound result: {outcome_b}"
    binding = read_inbound_binding("ci-b-inbound")
    assert binding == ("ci-customer-b2", "verified", "ci-customer-b2"), binding
    print("PASS: B rebind-first ordering", flush=True)


def scenario_c() -> None:
    print("SCENARIO C: exact concurrent provision replay and changed-request conflict", flush=True)
    provision_sql = """
    SELECT crm_runtime.provision_customer_identity(
      %s,%s,%s,%s,%s,%s,%s,%s,%s,%s
    )->>'outcome'
    """
    params = (
        BUSINESS, CHANNEL, ACCOUNT, "race-user-c", "ci-customer-c",
        "synthetic:source:race-user-c", "CI provision replay",
        "synthetic:evidence:race-user-c", "synthetic:approval:race-user-c",
        "ci-c-provision",
    )
    first, replay = run_pair(
        "C provision replay",
        "phase1-ci-c-provision-a", "crm_migrator",
        provision_sql,
        params,
        "phase1-ci-c-provision-b", "crm_migrator",
        provision_sql,
        params,
        expected_wait="advisory",
    )
    assert first == "provisioned", f"C first provision: {first}"
    assert replay == "duplicate_noop", f"C exact replay: {replay}"
    changed = list(params)
    changed[4] = "ci-customer-c-changed"
    conflict = one(provision_sql, tuple(changed), "crm_migrator")
    assert conflict == "idempotency_conflict", f"C changed request: {conflict}"
    counts = one(
        """
        SELECT
          (SELECT count(*) FROM crm_identity.customer_channel_identities
            WHERE business_id=%s AND platform_user_id='race-user-c'
              AND verification_status='unverified')
          || '|' ||
          (SELECT count(*) FROM crm_identity.identity_operations
            WHERE business_id=%s AND idempotency_key='ci-c-provision')
        """,
        (BUSINESS, BUSINESS),
    )
    assert counts == "1|1", f"C candidate/audit counts: {counts}"
    print("PASS: C exact replay and changed-request conflict", flush=True)


def create_sender_fixture(
    participant: str,
    idem: str,
    event: str,
    update: str,
    message: str,
    conversation: str,
    payload_char: str,
    send_key: str,
) -> None:
    outcome = accept(idem, event, update, message, conversation, participant, payload_char)
    assert outcome == "accepted_new", f"outbound fixture inbound {participant}: {outcome}"

    batch_id = str(uuid.uuid4())
    result_id = str(uuid.uuid4())
    with connect() as conn:
        with conn.transaction():
            conn.execute("SET LOCAL ROLE crm_owner")
            conn.execute(
                """
                UPDATE crm_runtime.inbound_messages
                SET processing_status='completed'
                WHERE business_id=%s AND idempotency_key=%s
                """,
                (BUSINESS, idem),
            )
            conn.execute(
                """
                UPDATE crm_runtime.conversation_state
                SET processed_sequence=received_sequence,pending_count=0,
                    first_pending_at=NULL,last_pending_at=NULL,next_attempt_at=NULL,
                    updated_at=clock_timestamp()
                WHERE business_id=%s AND channel=%s AND channel_account_id=%s
                  AND conversation_id=%s
                """,
                (BUSINESS, CHANNEL, ACCOUNT, conversation),
            )
            conn.execute(
                """
                INSERT INTO crm_runtime.response_batches(
                    response_batch_id,business_id,channel,channel_account_id,conversation_id,
                    first_sequence,last_sequence,batch_status,worker_id,lease_generation,claimed_at
                ) VALUES (%s,%s,%s,%s,%s,1,1,'processing',%s,1,clock_timestamp())
                """,
                (batch_id, BUSINESS, CHANNEL, ACCOUNT, conversation, f"ci-worker-{participant}"),
            )
            conn.execute(
                """
                UPDATE crm_runtime.conversation_state
                SET active_batch_id=%s,lease_owner=%s,
                    lease_expires_at=clock_timestamp()+interval '60 seconds',
                    lease_heartbeat_at=clock_timestamp(),lease_generation=1,
                    updated_at=clock_timestamp()
                WHERE business_id=%s AND channel=%s AND channel_account_id=%s
                  AND conversation_id=%s
                """,
                (batch_id, f"ci-worker-{participant}", BUSINESS, CHANNEL, ACCOUNT, conversation),
            )
            conn.execute(
                """
                INSERT INTO crm_runtime.response_results(
                    response_result_id,response_batch_id,business_id,channel,channel_account_id,
                    conversation_id,result_status,response_text
                ) VALUES (%s,%s,%s,%s,%s,%s,'guard_approved',%s)
                """,
                (result_id, batch_id, BUSINESS, CHANNEL, ACCOUNT, conversation,
                 f"synthetic response for {participant}"),
            )
            created = conn.execute(
                "SELECT crm_runtime.create_outbound_intent(%s::uuid,%s)->>'outcome'",
                (result_id, send_key),
            ).fetchone()[0]
            assert created == "created", f"create_outbound_intent {participant}: {created}"
            conn.execute(
                """
                UPDATE crm_runtime.response_batches
                SET batch_status='completed',completed_at=clock_timestamp(),
                    worker_id=NULL,lease_generation=NULL,claimed_at=NULL
                WHERE response_batch_id=%s
                """,
                (batch_id,),
            )
            conn.execute(
                """
                UPDATE crm_runtime.conversation_state
                SET active_batch_id=NULL,lease_owner=NULL,lease_expires_at=NULL,
                    lease_heartbeat_at=NULL,processed_sequence=received_sequence,
                    updated_at=clock_timestamp()
                WHERE business_id=%s AND channel=%s AND channel_account_id=%s
                  AND conversation_id=%s
                """,
                (BUSINESS, CHANNEL, ACCOUNT, conversation),
            )


def outbox_state(send_key: str) -> str:
    return str(one(
        """
        SELECT oo.send_status || '|' || oo.attempt_count || '|' || ci.verification_status
        FROM crm_runtime.outbound_outbox oo
        JOIN crm_runtime.response_results rr ON rr.response_result_id=oo.response_result_id
        JOIN crm_runtime.response_batches rb ON rb.response_batch_id=rr.response_batch_id
        JOIN crm_runtime.inbound_messages im
          ON im.business_id=rb.business_id AND im.channel=rb.channel
         AND im.channel_account_id=rb.channel_account_id
         AND im.conversation_id=rb.conversation_id
         AND im.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
        JOIN crm_identity.customer_channel_identities ci ON ci.identity_id=im.identity_id
        WHERE oo.business_id=%s AND oo.send_idempotency_key=%s
        """,
        (BUSINESS, send_key),
    ))


def scenario_d(identity_d1: str, identity_d2: str) -> None:
    print("SETUP D: create real pending outbox rows through create_outbound_intent", flush=True)
    create_sender_fixture(
        "race-user-d1", "ci-d1-inbound", "ci-d1-event", "ci-d1-update",
        "ci-d1-message", "ci-d1-conversation", "d", "ci-send-d1",
    )
    create_sender_fixture(
        "race-user-d2", "ci-d2-inbound", "ci-d2-event", "ci-d2-update",
        "ci-d2-message", "ci-d2-conversation", "e", "ci-send-d2",
    )
    pending = one(
        "SELECT count(*) FROM crm_runtime.outbound_outbox WHERE business_id=%s AND send_status='pending'",
        (BUSINESS,),
    )
    assert pending == 2, f"D pending outbox preflight: {pending}"

    print("SCENARIO D1: outbound claim wins; rebind waits and observes attempting", flush=True)
    claim_sql = """
    SELECT crm_runtime.claim_outbound_intent(%s,%s,%s,%s)->>'outcome'
    """
    rebind_sql = """
    SELECT crm_runtime.rebind_customer_identity(
      %s::uuid,%s,%s,%s,%s,%s
    )->>'outcome'
    """
    claim, rebind = run_pair(
        "D1 claim-first",
        "phase1-ci-d1-claim", "crm_runtime",
        claim_sql,
        (BUSINESS, CHANNEL, ACCOUNT, "ci-sender-d1"),
        "phase1-ci-d1-rebind", "crm_migrator",
        rebind_sql,
        (
            identity_d1, "ci-customer-d1-rebound", "CI D1 claim-first rebind",
            "synthetic:evidence:d1-rebind", "synthetic:approval:d1-rebind",
            "ci-d1-rebind",
        ),
    )
    assert claim == "attempting", f"D1 claim result: {claim}"
    assert rebind == "pending_work", f"D1 rebind result: {rebind}"
    assert outbox_state("ci-send-d1") == "attempting|1|verified", outbox_state("ci-send-d1")
    print("PASS: D1 claim-first ordering", flush=True)

    print("SCENARIO D2: rebind wins; claim must not start a send under superseded identity", flush=True)
    rebind, claim = run_pair(
        "D2 operator-first",
        "phase1-ci-d2-rebind", "crm_migrator",
        rebind_sql,
        (
            identity_d2, "ci-customer-d2-rebound", "CI D2 operator-first rebind",
            "synthetic:evidence:d2-rebind", "synthetic:approval:d2-rebind",
            "ci-d2-rebind",
        ),
        "phase1-ci-d2-claim", "crm_runtime",
        claim_sql,
        (BUSINESS, CHANNEL, ACCOUNT, "ci-sender-d2"),
    )
    assert rebind == "rebound", f"D2 rebind result: {rebind}"
    assert claim in ("identity_not_currently_verified", "no_pending_intent"), f"D2 claim did not fail closed: {claim}"
    assert outbox_state("ci-send-d2") == "cancelled|0|superseded", outbox_state("ci-send-d2")
    current = one(
        """
        SELECT customer_id || '|' || verification_status
        FROM crm_identity.customer_channel_identities
        WHERE business_id=%s AND platform_user_id='race-user-d2'
          AND verification_status='verified'
        """,
        (BUSINESS,),
    )
    assert current == "ci-customer-d2-rebound|verified", f"D2 replacement mapping: {current}"
    print("PASS: D2 operator-first ordering", flush=True)


def main() -> None:
    database = one("SELECT current_database() || '|' || split_part(current_setting('server_version'),'.',1)")
    assert database == "phase1_sandbox|17", f"wrong target database/version: {database}"

    setup_account()
    identity_a = provision("race-user-a", "ci-customer-a1", "ci-provision-a")
    verify(identity_a, "ci-verify-a")
    identity_b = provision("race-user-b", "ci-customer-b1", "ci-provision-b")
    verify(identity_b, "ci-verify-b")
    identity_d1 = provision("race-user-d1", "ci-customer-d1", "ci-provision-d1")
    verify(identity_d1, "ci-verify-d1")
    identity_d2 = provision("race-user-d2", "ci-customer-d2", "ci-provision-d2")
    verify(identity_d2, "ci-verify-d2")

    scenario_a(identity_a)
    scenario_b(identity_b)
    scenario_c()
    scenario_d(identity_d1, identity_d2)

    print(
        "PASS: Migration 004 two-session concurrency scenarios A, B, C, D1 and D2. "
        "This disposable database is intentionally not SQL-rolled-back because the "
        "tests commit audit and lifecycle history; the CI service is destroyed after the job.",
        flush=True,
    )


if __name__ == "__main__":
    main()
