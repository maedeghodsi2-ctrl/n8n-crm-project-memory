#!/usr/bin/env python3
"""Two-session Package B Config revision idempotency and activation CAS tests.

Runs only on the ephemeral PostgreSQL 17.11 GitHub Actions database.
All Business IDs, source evidence and money-unit profiles are synthetic.
"""
from __future__ import annotations

import os
import threading
import uuid
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta, timezone
from typing import Any, Callable

import psycopg
from psycopg.types.json import Jsonb

DB = {
    "host": os.environ.get("PGHOST", "127.0.0.1"),
    "port": int(os.environ.get("PGPORT", "5432")),
    "dbname": os.environ.get("PGDATABASE", "phase1_sandbox"),
    "user": os.environ.get("PGUSER", "postgres"),
    "password": os.environ.get("PGPASSWORD", ""),
    "connect_timeout": 5,
}
TIMEOUT = "30s"
EDITOR = "phase1_config_editor_test"
APPROVER = "phase1_config_approver_test"
VERIFIER = "phase1_source_verifier_test"
ACTIVATOR = "phase1_config_activator_test"

PROFILE = (
    '{"schema":"money-unit/v1","profile_version":1,"currency_code":"EUR",'
    '"unit_definition_id":"EUR_CENT_V1","source_denomination":"EUR_CENT",'
    '"base_unit":"EUR_CENT","factor_to_base":"1","amount_precision":2}'
)


def connect(app: str) -> psycopg.Connection:
    return psycopg.connect(**DB, application_name=app)


def run_as(role: str, sql: str, params: tuple[Any, ...] = ()) -> Any:
    with connect(f"m008-setup-{role}") as conn:
        conn.execute(f"SET SESSION AUTHORIZATION {role}")
        try:
            result = conn.execute(sql, params).fetchone()[0]
            conn.commit()
            return result
        finally:
            conn.execute("RESET SESSION AUTHORIZATION")
            conn.commit()


def two_session_race(
    label: str,
    role: str,
    sql: str,
    params_a: tuple[Any, ...],
    params_b: tuple[Any, ...],
) -> tuple[Any, Any]:
    barrier = threading.Barrier(2)

    def worker(suffix: str, params: tuple[Any, ...]) -> Any:
        with connect(f"m008-{label}-{suffix}") as conn:
            conn.execute(f"SET SESSION AUTHORIZATION {role}")
            try:
                conn.execute(f"SET statement_timeout = '{TIMEOUT}'")
                barrier.wait(timeout=15)
                value = conn.execute(sql, params).fetchone()[0]
                conn.commit()
                return value
            finally:
                conn.execute("RESET SESSION AUTHORIZATION")
                conn.commit()

    with ThreadPoolExecutor(max_workers=2) as pool:
        a = pool.submit(worker, "a", params_a)
        b = pool.submit(worker, "b", params_b)
        return a.result(timeout=45), b.result(timeout=45)


def as_dict(value: Any) -> dict[str, Any]:
    if isinstance(value, dict):
        return value
    raise AssertionError(f"expected jsonb object, got {type(value).__name__}: {value!r}")


def make_snapshot(emoji: bool) -> dict[str, Any]:
    return {
        "schema_version": "business-config/v1",
        "response_style_json": {
            "schema_version": "1.0",
            "greeting_enabled": True,
            "emoji_enabled": emoji,
            "offer_help": True,
        },
        "price_currency_unit": PROFILE,
    }


def create_draft(business_id: str, snapshot: dict[str, Any], key: str, reason: str) -> dict[str, Any]:
    effective = datetime.now(timezone.utc)
    raw = run_as(
        EDITOR,
        "SELECT crm_control.create_business_config_draft(%s,%s,%s,%s,%s,%s,%s)",
        (business_id, None, Jsonb(snapshot), reason, key, effective, None),
    )
    return as_dict(raw)


def main() -> None:
    with connect("m008-preflight") as conn:
        db, version = conn.execute(
            "SELECT current_database(), current_setting('server_version_num')::int"
        ).fetchone()
        if db != "phase1_sandbox" or not (170000 <= version < 180000):
            raise AssertionError(f"refusing non-disposable/non-PG17 DB: {db=} {version=}")
        expected = {
            "006_phase1_business_config_revision_engine",
            "007_phase1_business_config_guarded_evidence_and_pinning",
            "008_phase1_config_evidence_reverification",
        }
        installed = {
            row[0]
            for row in conn.execute(
                "SELECT migration_id FROM crm_control.schema_migrations "
                "WHERE migration_id LIKE '00%_phase1_%'"
            ).fetchall()
        }
        missing = expected - installed
        if missing:
            raise AssertionError(f"Package B migrations missing from CI DB: {sorted(missing)}")

    print("SCENARIO A: identical Config draft requests race across two sessions", flush=True)
    registration = as_dict(
        run_as(
            EDITOR,
            "SELECT crm_control.register_business(%s,%s)",
            ("m008-config-race-register-001", "synthetic:m008:config-race"),
        )
    )
    if registration.get("outcome") != "registered":
        raise AssertionError(f"synthetic Business registration failed: {registration!r}")
    business_id = str(registration["business_id"])

    activated = as_dict(
        run_as(
            EDITOR,
            "SELECT crm_control.transition_business_lifecycle(%s,%s,%s,%s,%s,%s)",
            (
                business_id,
                "ACTIVE",
                1,
                "m008-config-race-business-active",
                "synthetic M008 concurrency setup",
                "synthetic:m008:business-active",
            ),
        )
    )
    if activated.get("outcome") != "transitioned":
        raise AssertionError(f"could not establish ACTIVE Business: {activated!r}")

    idem_snapshot = make_snapshot(False)
    idem_effective = datetime.now(timezone.utc)
    idem_sql = (
        "SELECT crm_control.create_business_config_draft(%s,%s,%s,%s,%s,%s,%s)"
    )
    idem_key = "m008-same-config-draft-request"
    idem_args = (
        business_id,
        None,
        Jsonb(idem_snapshot),
        "synthetic identical Config draft race",
        idem_key,
        idem_effective,
        None,
    )
    idem_values = two_session_race(
        "draft-idempotency", EDITOR, idem_sql, idem_args, idem_args
    )
    idem_payloads = [as_dict(v) for v in idem_values]
    idem_outcomes = sorted(x["outcome"] for x in idem_payloads)
    idem_revision_ids = {x.get("revision_id") for x in idem_payloads}
    idem_hashes = {x.get("snapshot_hash") for x in idem_payloads}
    if idem_outcomes != ["draft_created", "draft_created"] or len(idem_revision_ids) != 1 or len(idem_hashes) != 1:
        raise AssertionError(f"Config draft idempotency race failed: {idem_payloads!r}")
    with connect("m008-idempotency-audit-check") as conn:
        audit_count = conn.execute(
            "SELECT count(*) FROM crm_control.business_config_revision_audit "
            "WHERE business_id=%s AND idempotency_key=%s AND event_type='CONFIG_DRAFT_CREATED'",
            (business_id, idem_key),
        ).fetchone()[0]
    if audit_count != 1:
        raise AssertionError(f"Config draft idempotency wrote {audit_count} create audit events, expected exactly one")
    print(
        f"PASS Config draft idempotency race: {idem_outcomes}; one revision={next(iter(idem_revision_ids))}; one audit event",
        flush=True,
    )

    print("SCENARIO B: concurrent Config activations compete on the same NULL current pointer", flush=True)
    drafts = []
    for index, emoji in enumerate((False, True), start=1):
        created = create_draft(
            business_id,
            make_snapshot(emoji),
            f"m008-activation-draft-{index}",
            f"synthetic competing activation draft {index}",
        )
        if created.get("outcome") != "draft_created":
            raise AssertionError(f"draft {index} creation failed: {created!r}")
        revision_id = created["revision_id"]
        snapshot_hash = created["snapshot_hash"]
        validated = as_dict(
            run_as(
                EDITOR,
                "SELECT crm_control.validate_business_config_draft(%s,%s,%s,%s)",
                (business_id, revision_id, f"m008-validate-{index}", f"validate draft {index}"),
            )
        )
        if validated.get("outcome") != "validated" or validated.get("snapshot_hash") != snapshot_hash:
            raise AssertionError(f"draft {index} validation failed: {validated!r}")
        approved = as_dict(
            run_as(
                APPROVER,
                "SELECT crm_control.approve_business_config_revision(%s,%s,%s,%s,%s,%s)",
                (
                    business_id,
                    revision_id,
                    snapshot_hash,
                    f"synthetic:m008:approval:{index}",
                    f"m008-approve-{index}",
                    f"approve draft {index}",
                ),
            )
        )
        if approved.get("outcome") != "approved":
            raise AssertionError(f"draft {index} approval failed: {approved!r}")

        with connect(f"m008-money-hash-{index}") as conn:
            money_hash = conn.execute(
                "SELECT crm_control.business_config_text_hash(%s)",
                (PROFILE,),
            ).fetchone()[0]
        evidence = as_dict(
            run_as(
                VERIFIER,
                "SELECT crm_control.create_business_config_activation_evidence("
                "%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)",
                (
                    business_id,
                    revision_id,
                    snapshot_hash,
                    str(uuid.uuid4()),
                    "synthetic_m008_source",
                    "synthetic-schema-v1",
                    "sale_price",
                    money_hash,
                    "EUR_CENT_V1",
                    f"synthetic:m008:evidence:{index}",
                    datetime.now(timezone.utc) + timedelta(days=90),
                    f"m008-evidence-{index}",
                    f"record synthetic evidence {index}",
                ),
            )
        )
        if evidence.get("outcome") != "evidence_recorded":
            raise AssertionError(f"draft {index} evidence creation failed: {evidence!r}")
        drafts.append((revision_id, snapshot_hash))

    activation_sql = (
        "SELECT crm_control.activate_business_config_revision(%s,%s,%s,%s,%s,%s)"
    )
    activation_args = [
        (
            business_id,
            revision_id,
            None,  # both sessions intentionally expect the exact same pre-activation pointer
            snapshot_hash,
            f"m008-activate-{index}",
            f"race to activate synthetic draft {index}",
        )
        for index, (revision_id, snapshot_hash) in enumerate(drafts, start=1)
    ]
    raced = two_session_race(
        "activation-cas", ACTIVATOR, activation_sql, activation_args[0], activation_args[1]
    )
    payloads = [as_dict(v) for v in raced]
    outcomes = sorted(p["outcome"] for p in payloads)
    if outcomes != ["activated", "version_conflict"]:
        raise AssertionError(f"Config activation CAS race did not select one winner: {payloads!r}")

    with connect("m008-config-race-verification") as conn:
        pointer, active_count, approved_count, revision_count = conn.execute(
            """
            SELECT s.current_revision_id,
                   (SELECT count(*) FROM crm_control.business_config_revisions r
                     WHERE r.business_id=s.business_id AND r.revision_status='ACTIVE'),
                   (SELECT count(*) FROM crm_control.business_config_revisions r
                     WHERE r.business_id=s.business_id AND r.revision_status='APPROVED'),
                   (SELECT count(*) FROM crm_control.business_config_revisions r
                     WHERE r.business_id=s.business_id)
            FROM crm_control.business_config_stream s
            WHERE s.business_id=%s
            """,
            (business_id,),
        ).fetchone()
    if pointer is None or active_count != 1 or approved_count != 1 or revision_count != 3:
        raise AssertionError(
            f"Config CAS left an inconsistent stream: "
            f"{(pointer, active_count, approved_count, revision_count)!r}"
        )
    print(
        f"PASS Config activation race: {outcomes}; pointer={pointer}; active={active_count}; approved={approved_count}",
        flush=True,
    )
    print("PASS M008 two-session Config idempotency and activation CAS suite", flush=True)


if __name__ == "__main__":
    main()
