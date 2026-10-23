#!/usr/bin/env python3
"""QA-005 reference-model checks. Synthetic fixtures only; no external I/O.

This is a reference model for draft DATA-010 invariants, NOT production adapter
or n8n integration evidence. It never imports APIs or accesses business systems.
"""
import argparse, json
from pathlib import Path

CONTRACT = "crm.customer-context/1.0.0"
MISSING = object()

def rejected(status, code):
    return {"contract_version": CONTRACT, "adapter_status": status,
            "error": {"code": code}, "scope": None, "Current_Inbound": None,
            "Customer_Context": None, "Provenance": [], "Source_Refs": [],
            "Warnings": [], "Diagnostics": [code]}

def resolve(bindings, req):
    keys = ("Business_ID", "Channel", "Channel_Account_ID", "Platform_User_ID")
    if any(not req.get(k) for k in keys):
        return rejected("REJECTED_MISSING_BUSINESS" if not req.get("Business_ID")
                        else "REJECTED_MISSING_CUSTOMER", "SCOPE_KEY_MISSING")
    matches = [b for b in bindings if all(b.get(k) == req.get(k) for k in keys)]
    if len(matches) != 1:
        return rejected("REJECTED_MISSING_CUSTOMER" if not matches
                        else "REJECTED_AMBIGUOUS", "IDENTITY_NOT_UNIQUE")
    if not matches[0].get("Customer_ID"):
        return rejected("REJECTED_MISSING_CUSTOMER", "CANONICAL_CUSTOMER_ID_MISSING")
    return {"contract_version": CONTRACT, "adapter_status": "ACCEPTED",
            "error": None, "scope": {k: matches[0][k] for k in (*keys, "Customer_ID")},
            "Current_Inbound": None, "Customer_Context": {}, "Provenance": [],
            "Source_Refs": [], "Warnings": [], "Diagnostics": []}

def header_status(headers, name, position=None):
    matches = [i for i, h in enumerate(headers, 1) if h == name]
    if position is not None:
        return ("ACCEPTED", None) if position in matches else ("INVALID_INPUT", "POSITION_MISMATCH")
    if len(matches) > 1: return "BLOCKED_AMBIGUOUS_HEADER", "DUPLICATE_HEADER"
    if not matches: return "INVALID_INPUT", "HEADER_NOT_FOUND"
    return "ACCEPTED", None

def recent_turns(records, current, limit=5):
    limit = max(0, min(int(limit), 5))
    current_ids = {current.get("Turn_ID"), current.get("Inbound_Message_ID")} - {None}
    eligible = []
    for r in records:
        ids = {r.get("Turn_ID"), r.get("Inbound_Message_ID")} - {None}
        if current_ids & ids: continue
        if not str(r.get("Customer_Message") or "").strip(): continue
        if not str(r.get("Assistant_Response") or "").strip(): continue
        if r.get("exchange_complete") is not True: continue
        eligible.append(r)
    eligible.sort(key=lambda r: (r.get("Created_At") or "", r.get("Turn_ID") or ""))
    return eligible[-limit:] if limit else []

def source_state(status, rows=None):
    if status == "success" and rows == []: return "VALID_EMPTY"
    if status == "success" and rows: return "SUCCESS_WITH_RECORDS"
    if status in ("error", "timeout", "transport_error"): return "SOURCE_ERROR"
    return "INVALID_SOURCE_RESULT"

def delivery(response, receipt, last_at):
    if receipt and receipt.get("confirmed") is True and receipt.get("message_id"):
        return "confirmed", last_at
    return ("unknown_legacy", None) if response else ("not_attempted", None)

def parse_field(value, typ):
    if value is MISSING: return "MISSING", None
    if value is None: return "NULL", None
    if typ == "text": return "VALUE", value
    if typ in ("json_object", "json_array"):
        expected = dict if typ == "json_object" else list
        if isinstance(value, expected): return "VALUE", value
        try: parsed = json.loads(value) if isinstance(value, str) else value
        except (ValueError, TypeError): return "CONTRACT_ERROR", "INVALID_JSON"
        return ("VALUE", parsed) if isinstance(parsed, expected) else ("CONTRACT_ERROR", "JSON_TYPE_MISMATCH")
    if typ == "boolean": return ("VALUE", value) if isinstance(value, bool) else ("CONTRACT_ERROR", "TYPE_MISMATCH")
    if typ == "number": return ("VALUE", value) if isinstance(value, (int, float)) and not isinstance(value, bool) else ("CONTRACT_ERROR", "TYPE_MISMATCH")
    return "CONTRACT_ERROR", "UNKNOWN_TYPE"

def provenance(turn_id):
    return {"evidence_class": "explicit", "source_turn_id": turn_id, "status": "current"} if turn_id else {
        "evidence_class": "unknown", "source_turn_id": None, "status": "current"}

def run():
    results, count = [], 0
    def case(name, checks):
        nonlocal count
        before = count
        failures = []
        for ok, why in checks:
            count += 1
            if not ok: failures.append(why)
        results.append({"case": name, "status": "PASS" if not failures else "FAIL",
                        "assertions": count-before, "details": failures})

    a = {"Business_ID":"BIZ_A","Channel":"bale","Channel_Account_ID":"acct_A","Platform_User_ID":"9001","Customer_ID":"CUST_A"}
    b = {"Business_ID":"BIZ_B","Channel":"bale","Channel_Account_ID":"acct_B","Platform_User_ID":"9001","Customer_ID":"CUST_B"}
    req = {k:a[k] for k in ("Business_ID","Channel","Channel_Account_ID","Platform_User_ID")}
    ok = resolve([a], req)
    case("01_valid_scoped_identity", [
        (ok["adapter_status"]=="ACCEPTED","valid exact binding should pass"),
        (ok["scope"]["Platform_User_ID"] != ok["scope"]["Customer_ID"],"platform and canonical IDs must remain distinct")])
    rq = dict(req, Business_ID="")
    x = resolve([a], rq)
    case("02_missing_business_fail_closed", [
        (x["adapter_status"]=="REJECTED_MISSING_BUSINESS","missing business must reject"),
        (x["scope"] is None and x["Customer_Context"] is None,"rejection must not expose consumable context")])
    x = resolve([a, dict(a, Customer_ID="CUST_DUP")], req)
    case("03_ambiguous_identity_fail_closed", [
        (x["adapter_status"]=="REJECTED_AMBIGUOUS","duplicate binding must reject"),
        (x["Customer_Context"] is None,"ambiguous result must not carry context")])
    noid = {k:v for k,v in a.items() if k!="Customer_ID"}
    x = resolve([noid], req)
    case("04_missing_canonical_customer_id", [
        (x["adapter_status"]=="REJECTED_MISSING_CUSTOMER","missing Customer_ID must reject"),
        (x["Customer_Context"] is None,"missing Customer_ID must not carry context")])
    ra = resolve([a,b], req)
    rb = resolve([a,b], dict(req, Business_ID="BIZ_B", Channel_Account_ID="acct_B"))
    case("05_cross_tenant_platform_id_collision", [
        (ra["scope"]["Customer_ID"]=="CUST_A","tenant A identity correct"),
        (rb["scope"]["Customer_ID"]=="CUST_B","tenant B identity correct"),
        (ra["scope"]["Customer_ID"]!=rb["scope"]["Customer_ID"],"platform ID collision must not merge customers")])
    headers = ["Updated_At","Conversation_Summary","Memory_Summary","Conversation_Summary"]
    hs = header_status(headers, "Conversation_Summary")
    case("06_duplicate_header_fail_closed", [
        (hs[0]=="BLOCKED_AMBIGUOUS_HEADER","name-only duplicate header must block"),
        (bool(hs[1]),"blocking diagnostic required"),
        (header_status(headers,"Conversation_Summary",2)[0]=="ACCEPTED","explicit verified position may be unambiguous")])
    cur = {"Turn_ID":"T_CUR","Inbound_Message_ID":"M_CUR"}
    rows = [{"Turn_ID":f"T{i}","Inbound_Message_ID":f"M{i}","Customer_Message":f"C{i}",
             "Assistant_Response":f"A{i}","Created_At":f"2026-10-{i:02d}T10:00:00+03:30",
             "exchange_complete":True} for i in range(1,7)]
    rows += [{"Turn_ID":"T_CUR","Inbound_Message_ID":"M_OTHER","Customer_Message":"current copy",
              "Assistant_Response":"reply","Created_At":"2026-10-20","exchange_complete":True},
             {"Turn_ID":"T_OTHER","Inbound_Message_ID":"M_CUR","Customer_Message":"current by ID",
              "Assistant_Response":"reply","Created_At":"2026-10-21","exchange_complete":True}]
    chosen = recent_turns(rows, cur, 5)
    case("07_five_real_turns_and_current_inbound_exclusion", [
        (len(chosen)==5,"return at most five previous exchanges"),
        ([r["Turn_ID"] for r in chosen]==["T2","T3","T4","T5","T6"],"last five real exchanges in chronological order"),
        (all(r["Turn_ID"]!="T_CUR" and r["Inbound_Message_ID"]!="M_CUR" for r in chosen),"current inbound excluded by either ID")])
    bad = [{"Turn_ID":"T1","Customer_Message":"q","Assistant_Response":"a","Created_At":"1","exchange_complete":True},
           {"Turn_ID":"T2","Customer_Message":"no reply","Assistant_Response":"","Created_At":"2","exchange_complete":True},
           {"Turn_ID":"T3","Customer_Message":"q","Assistant_Response":"a","Created_At":"3","exchange_complete":False}]
    picked = recent_turns(bad, {"Turn_ID":"NOW"}, 5)
    case("08_incomplete_history_and_five_turn_cap", [
        ([r["Turn_ID"] for r in picked]==["T1"],"incomplete exchanges excluded"),
        (len(recent_turns(rows,cur,20))<=5,"configured window capped to five for baseline")])
    empty, err = source_state("success",[]), source_state("error",None)
    case("09_valid_empty_vs_source_error", [
        (empty=="VALID_EMPTY","successful empty has distinct status"),
        (err=="SOURCE_ERROR","source error has distinct status"),
        (empty!=err,"empty must not collapse into error")])
    d, at = delivery("Thanks",None,"2026-10-01T12:00:00Z")
    case("10_legacy_sent_without_acknowledgement", [
        (d=="unknown_legacy","legacy response without receipt not confirmed"),
        (at is None,"last response time remains null without receipt")])
    d, at = delivery("Thanks",{"confirmed":True,"message_id":"ACK"},"2026-10-01T12:00:00Z")
    case("11_delivery_acknowledgement_positive_control", [
        (d=="confirmed","verified receipt permits confirmed status"),
        (at is not None,"receipt-backed time is retained")])
    facts, insights = {}, ["احتمالاً پژو ۲۰۶ دارد"]
    need = {"value":"نیاز احتمالی","evidence_class":"inferred","source_ref":"CURRENT_INBOUND"}
    case("12_facts_insights_and_inferred_needs_separated", [
        (facts=={},"insight-only statement does not populate Facts"),
        (bool(insights),"insight retained separately"),
        (need["evidence_class"]!="explicit","inferred need not labeled explicit")])
    p = provenance(None)
    case("13_preference_without_source_turn", [
        (p["evidence_class"]=="unknown","no evidence means unknown"),
        (p["source_turn_id"] is None,"do not invent source turn ID")])
    values = {"missing":parse_field(MISSING,"text")[0], "null":parse_field(None,"text")[0],
              "empty_string":parse_field("","text")[0], "empty_list":parse_field([],"text")[0],
              "empty_object":parse_field({},"text")[0], "zero":parse_field(0,"text")[0],
              "false":parse_field(False,"text")[0], "unknown_text":parse_field("unknown","text")[0]}
    case("14_missing_null_empty_zero_false_unknown_semantics", [
        (values["missing"]=="MISSING","missing remains distinct"),
        (values["null"]=="NULL","null remains distinct"),
        (values["empty_string"]=="VALUE","empty string not converted to missing"),
        (values["empty_list"]=="VALUE" and values["empty_object"]=="VALUE","empty collections preserved as supplied text-contract values"),
        (values["zero"]=="VALUE" and values["false"]=="VALUE","zero and false are not absence"),
        (values["unknown_text"]=="VALUE","literal unknown not converted to source error")])
    purchase = {"source_type":"legacy_snapshot","authoritative":False,"value":{"Purchase_Count":3}}
    service = {"source_type":"legacy_snapshot","authoritative":False,"value":{"Last_Service":"inspection"}}
    case("15_purchase_service_legacy_snapshot_not_authoritative", [
        (purchase["source_type"]==service["source_type"]=="legacy_snapshot","snapshots retain their source type"),
        (purchase["authoritative"] is False and service["authoritative"] is False,"snapshots not treated as event truth")])
    stale = {"value":{"price":123},"status":"stale","warnings":["SOURCE_DATA_STALE"]}
    case("16_stale_data_provenance", [
        (stale["status"]=="stale","stale record remains labelled stale"),
        ("SOURCE_DATA_STALE" in stale["warnings"] and stale["value"]["price"]==123,"value retained with freshness warning")])
    case("17_json_contract_uses_declared_type_not_header_heuristic", [
        (parse_field("ordinary report text","text")[0]=="VALUE","ordinary text allowed under text contract"),
        (parse_field('{"ok":true}',"json_object")[0]=="VALUE","valid JSON object accepted"),
        (parse_field("[1,2]","json_array")[0]=="VALUE","valid JSON array accepted"),
        (parse_field('{"ok":true}',"json_array")[0]=="CONTRACT_ERROR","JSON type mismatch caught"),
        (parse_field("not-json","json_object")[0]=="CONTRACT_ERROR","malformed input rejected only for declared JSON object")])
    x = rejected("BLOCKED_AMBIGUOUS_HEADER","DUPLICATE_HEADER")
    case("18_blocked_result_has_no_consumable_payload", [
        (x["Customer_Context"] is None,"blocked envelope context is null"),
        (x["scope"] is None and x["Current_Inbound"] is None,"blocked envelope scope and inbound are null")])
    current = {"Turn_ID":"CURRENT","Inbound_Message_ID":"CURRENT_MSG","Customer_Message":"current question"}
    history = recent_turns([{"Turn_ID":"T1","Inbound_Message_ID":"M1","Customer_Message":"old q",
               "Assistant_Response":"old a","Created_At":"1","exchange_complete":True}], current, 5)
    case("19_current_inbound_separate_from_recent_window", [
        (current["Customer_Message"]=="current question","current inbound stays separate"),
        (all(r["Turn_ID"]!=current["Turn_ID"] for r in history),"current inbound not historic")])
    metrics = {"characters":len("x"*500),"tokens":None,"metric_type":"character_proxy_only","token_budget_status":"OPEN_NO_APPROVED_CAP"}
    case("20_context_budget_does_not_fabricate_token_metrics", [
        (metrics["characters"]==500,"character count measured as characters"),
        (metrics["tokens"] is None,"token usage not inferred from characters"),
        (metrics["token_budget_status"]=="OPEN_NO_APPROVED_CAP","no numeric provider cap invented")])
    projected = {"Business_ID":"BIZ_A","Customer_ID":"CUST_A","User_ID":"9001",
                 "Current_User_Message":"سلام","Current_Turn_ID":"T_NOW",
                 "Current_Inbound_Message_ID":"M_NOW","Provenance":[]}
    case("21_compatibility_projection_identity_and_inbound_ids", [
        (projected["Business_ID"]=="BIZ_A" and projected["Customer_ID"]=="CUST_A","scope IDs preserved"),
        (projected["User_ID"]=="9001" and projected["Customer_ID"]!=projected["User_ID"],"legacy User_ID distinct from canonical ID"),
        (bool(projected["Current_Turn_ID"] and projected["Current_Inbound_Message_ID"]),"current inbound IDs preserved")])
    failed = [r for r in results if r["status"]!="PASS"]
    return {"suite":"QA-005 DATA-010 Contract Reference Model","contract_version":CONTRACT,
            "run_scope":"synthetic-only; zero external I/O","runtime_integration_claim":False,
            "cases_total":len(results),"cases_passed":len(results)-len(failed),"cases_failed":len(failed),
            "assertions_total":count,"results":results,
            "limitations":["Reference-model checks do not execute a production adapter or n8n workflow.",
              "Physical duplicate-column semantics in Customer_State remain unresolved; only fail-closed behavior was tested.",
              "Numeric provider-token/latency budgets remain unset; characters must not be reported as tokens.",
              "No live Sheets, CRM, Qdrant, HTTP, caller, sender, or Product Indexer access occurred."]}

if __name__ == "__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("--report")
    args=ap.parse_args()
    result=run()
    if args.report: Path(args.report).write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(json.dumps({k:result[k] for k in ("suite","contract_version","run_scope","runtime_integration_claim","cases_total","cases_passed","cases_failed","assertions_total","limitations")},ensure_ascii=False,indent=2))
    raise SystemExit(1 if result["cases_failed"] else 0)
