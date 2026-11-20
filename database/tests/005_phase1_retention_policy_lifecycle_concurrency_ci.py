#!/usr/bin/env python3
"""Two-session M005 registration idempotency and lifecycle CAS race tests.

Run only against the ephemeral PostgreSQL 17.11 phase1_sandbox CI service.
This test commits synthetic control-plane rows; GitHub Actions disposes the database.
"""
from __future__ import annotations

import os
import threading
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
ADMIN_ROLE = "phase1_platform_admin_test"
TIMEOUT = "30s"


def connect(app: str) -> psycopg.Connection:
    return psycopg.connect(**DB, application_name=app)


def concurrent_admin_call(
    app: str,
    sql: str,
    params: tuple[Any, ...],
    barrier: threading.Barrier,
) -> Any:
    with connect(app) as conn:
        with conn.transaction():
            conn.execute(f"SET LOCAL statement_timeout = '{TIMEOUT}'")
            conn.execute(f"SET LOCAL ROLE {ADMIN_ROLE}")
            barrier.wait(timeout=15)
            row = conn.execute(sql, params).fetchone()
            return row[0] if row else None


def run_pair(
    label: str,
    sql: str,
    params_a: tuple[Any, ...],
    params_b: tuple[Any, ...],
) -> tuple[Any, Any]:
    barrier = threading.Barrier(2)
    with ThreadPoolExecutor(max_workers=2) as pool:
        a = pool.submit(concurrent_admin_call, f"m005-{label}-a", sql, params_a, barrier)
        b = pool.submit(concurrent_admin_call, f"m005-{label}-b", sql, params_b, barrier)
        return a.result(timeout=40), b.result(timeout=40)


def as_dict(value: Any) -> dict[str, Any]:
    if isinstance(value, dict):
        return value
    raise AssertionError(f"expected PostgreSQL jsonb object, got {type(value).__name__}: {value!r}")


def main() -> None:
    with connect("m005-ci-preflight") as conn:
        db = conn.execute("SELECT current_database()").fetchone()[0]
        version = conn.execute("SHOW server_version_num").fetchone()[0]
        if db != "phase1_sandbox" or int(version) < 170000 or int(version) >= 180000:
            raise AssertionError(f"refusing non-disposable/non-PostgreSQL-17 target: {db=} {version=}")

    print("SCENARIO A: identical registration requests race across two sessions", flush=True)
    request_key = "m005-concurrency-register-2026-11-20"
    register_sql = "SELECT crm_control.register_business(%s,%s)"
    results = run_pair(
        "register",
        register_sql,
        (request_key, "synthetic:m005:parallel-registration"),
        (request_key, "synthetic:m005:parallel-registration"),
    )
    payloads = [as_dict(value) for value in results]
    outcomes = sorted(payload["outcome"] for payload in payloads)
    business_ids = {payload.get("business_id") for payload in payloads}
    if outcomes != ["duplicate_noop", "registered"] or len(business_ids) != 1 or None in business_ids:
        raise AssertionError(f"registration race was not idempotent: {payloads!r}")
    business_id = str(next(iter(business_ids)))
    print(f"PASS registration race: outcomes={outcomes}, Business_ID={business_id}", flush=True)

    print("SCENARIO B: two lifecycle transitions compete on one expected version", flush=True)
    with connect("m005-ci-activate") as conn:
        with conn.transaction():
            conn.execute(f"SET LOCAL statement_timeout = '{TIMEOUT}'")
            conn.execute(f"SET LOCAL ROLE {ADMIN_ROLE}")
            activated = conn.execute(
                "SELECT crm_control.transition_business_lifecycle(%s,%s,%s,%s,%s,%s)",
                (
                    business_id,
                    "ACTIVE",
                    1,
                    "m005-concurrency-activate",
                    "synthetic CI activation",
                    "synthetic:evidence:m005:activate",
                ),
            ).fetchone()[0]
    activated_payload = as_dict(activated)
    if activated_payload.get("outcome") != "transitioned":
        raise AssertionError(f"cannot establish ACTIVE race precondition: {activated_payload!r}")

    transition_sql = "SELECT crm_control.transition_business_lifecycle(%s,%s,%s,%s,%s,%s)"
    race_results = run_pair(
        "lifecycle",
        transition_sql,
        (
            business_id,
            "SUSPENDED",
            2,
            "m005-concurrency-suspend",
            "synthetic concurrent suspension",
            "synthetic:evidence:m005:suspend",
        ),
        (
            business_id,
            "OFFBOARDING",
            2,
            "m005-concurrency-offboard",
            "synthetic concurrent offboarding",
            "synthetic:evidence:m005:offboard",
        ),
    )
    race_payloads = [as_dict(value) for value in race_results]
    race_outcomes = sorted(payload["outcome"] for payload in race_payloads)
    if race_outcomes != ["transitioned", "version_conflict"]:
        raise AssertionError(f"lifecycle CAS did not serialize concurrent transitions: {race_payloads!r}")

    with connect("m005-ci-final-check") as conn:
        status, version = conn.execute(
            "SELECT business_status,lifecycle_version FROM crm_control.business_registry WHERE business_id=%s",
            (business_id,),
        ).fetchone()
        event_count = conn.execute(
            "SELECT count(*) FROM crm_control.business_lifecycle_events WHERE business_id=%s",
            (business_id,),
        ).fetchone()[0]
    if status not in ("SUSPENDED", "OFFBOARDING") or int(version) != 3 or event_count != 3:
        raise AssertionError(
            f"concurrent lifecycle final state is inconsistent: {(status, version, event_count)!r}"
        )
    print(
        f"PASS lifecycle race: outcomes={race_outcomes}, final={status}@{version}, events={event_count}",
        flush=True,
    )
    print("PASS M005 two-session concurrency suite", flush=True)


if __name__ == "__main__":
    main()
