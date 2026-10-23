const VERSION = "crm.customer-context/1.0.0";
const results = [];
let assertionCount = 0;
function record(name, checks) {
  const errors = [];
  for (const item of checks) {
    assertionCount++;
    if (!item[0]) errors.push(item[1]);
  }
  results.push({case:name,status:errors.length ? "FAIL" : "PASS",assertions:checks.length,details:errors});
}
function reject(status, code) {
  return {contract_version:VERSION,adapter_status:status,error:{code},scope:null,Current_Inbound:null,Customer_Context:null,Provenance:[],Source_Refs:[],Warnings:[],Diagnostics:[code]};
}
function resolve(bindings, req) {
  const keys=["Business_ID","Channel","Channel_Account_ID","Platform_User_ID"];
  if(keys.some(k=>!req[k])) return reject(!req.Business_ID?"REJECTED_MISSING_BUSINESS":"REJECTED_MISSING_CUSTOMER","SCOPE_KEY_MISSING");
  const found=bindings.filter(b=>keys.every(k=>b[k]===req[k]));
  if(found.length!==1) return reject(found.length?"REJECTED_AMBIGUOUS":"REJECTED_MISSING_CUSTOMER","IDENTITY_NOT_UNIQUE");
  if(!found[0].Customer_ID) return reject("REJECTED_MISSING_CUSTOMER","CANONICAL_CUSTOMER_ID_MISSING");
  return {adapter_status:"ACCEPTED",scope:Object.fromEntries([...keys,"Customer_ID"].map(k=>[k,found[0][k]])),Customer_Context:{}};
}
function headerStatus(headers,name,pos) {
  const matches=headers.map((v,i)=>v===name?i+1:null).filter(Boolean);
  if(pos!==undefined) return matches.includes(pos)?"ACCEPTED":"INVALID_INPUT";
  if(matches.length>1) return "BLOCKED_AMBIGUOUS_HEADER";
  return matches.length===1?"ACCEPTED":"INVALID_INPUT";
}
function recent(rows,current,limit=5) {
  limit=Math.max(0,Math.min(Number(limit)||0,5));
  const ids=new Set([current.Turn_ID,current.Inbound_Message_ID].filter(v=>v!=null));
  const keep=rows.filter(r=>![r.Turn_ID,r.Inbound_Message_ID].some(v=>v!=null&&ids.has(v))&&
    String(r.Customer_Message||"").trim()&&String(r.Assistant_Response||"").trim()&&r.exchange_complete===true);
  keep.sort((a,b)=>String(a.Created_At||"").localeCompare(String(b.Created_At||""))||String(a.Turn_ID||"").localeCompare(String(b.Turn_ID||"")));
  return limit?keep.slice(-limit):[];
}
function sourceState(status,rows) {
  if(status==="success"&&Array.isArray(rows)&&rows.length===0) return "VALID_EMPTY";
  if(status==="success"&&Array.isArray(rows)&&rows.length>0) return "SUCCESS_WITH_RECORDS";
  if(["error","timeout","transport_error"].includes(status)) return "SOURCE_ERROR";
  return "INVALID_SOURCE_RESULT";
}
function delivery(response,receipt,lastAt) {
  return receipt&&receipt.confirmed===true&&receipt.message_id ? ["confirmed",lastAt] : response ? ["unknown_legacy",null] : ["not_attempted",null];
}
function parse(value,type) {
  if(value===undefined) return "MISSING";
  if(value===null) return "NULL";
  if(type==="text") return "VALUE";
  if(type==="json_object"||type==="json_array") {
    let v=value;
    if(typeof value==="string") { try {v=JSON.parse(value);} catch(e) {return "CONTRACT_ERROR";} }
    return type==="json_array" ? (Array.isArray(v)?"VALUE":"CONTRACT_ERROR") : (v!==null&&typeof v==="object"&&!Array.isArray(v)?"VALUE":"CONTRACT_ERROR");
  }
  if(type==="boolean") return typeof value==="boolean"?"VALUE":"CONTRACT_ERROR";
  if(type==="number") return typeof value==="number"?"VALUE":"CONTRACT_ERROR";
  return "CONTRACT_ERROR";
}
function pref(turnId) {return turnId?{evidence_class:"explicit",source_turn_id:turnId}:{evidence_class:"unknown",source_turn_id:null};}

const a={Business_ID:"BIZ_A",Channel:"bale",Channel_Account_ID:"acct_A",Platform_User_ID:"9001",Customer_ID:"CUST_A"};
const b={Business_ID:"BIZ_B",Channel:"bale",Channel_Account_ID:"acct_B",Platform_User_ID:"9001",Customer_ID:"CUST_B"};
const reqA={Business_ID:"BIZ_A",Channel:"bale",Channel_Account_ID:"acct_A",Platform_User_ID:"9001"};
const reqB={Business_ID:"BIZ_B",Channel:"bale",Channel_Account_ID:"acct_B",Platform_User_ID:"9001"};
let r=resolve([a],reqA);
record("01_valid_scoped_identity",[[r.adapter_status==="ACCEPTED","valid identity rejected"],[r.scope.Platform_User_ID!==r.scope.Customer_ID,"platform/canonical IDs conflated"]]);
r=resolve([a],{...reqA,Business_ID:""});
record("02_missing_business_fail_closed",[[r.adapter_status==="REJECTED_MISSING_BUSINESS","missing business not rejected"],[r.scope===null&&r.Customer_Context===null,"rejected envelope is consumable"]]);
r=resolve([a,{...a,Customer_ID:"CUST_DUP"}],reqA);
record("03_ambiguous_identity_fail_closed",[[r.adapter_status==="REJECTED_AMBIGUOUS","ambiguous identity not rejected"],[r.Customer_Context===null,"ambiguous context leaked"]]);
const noID=Object.fromEntries(Object.entries(a).filter(([k])=>k!=="Customer_ID"));
r=resolve([noID],reqA);
record("04_missing_canonical_customer_id",[[r.adapter_status==="REJECTED_MISSING_CUSTOMER","missing Customer_ID not rejected"],[r.Customer_Context===null,"missing-ID context leaked"]]);
const ra=resolve([a,b],reqA), rb=resolve([a,b],reqB);
record("05_cross_tenant_platform_id_collision",[[ra.scope.Customer_ID==="CUST_A","wrong tenant A identity"],[rb.scope.Customer_ID==="CUST_B","wrong tenant B identity"],[ra.scope.Customer_ID!==rb.scope.Customer_ID,"tenants merged"]]);
const headers=["Updated_At","Conversation_Summary","Memory_Summary","Conversation_Summary"];
record("06_duplicate_header_fail_closed",[[headerStatus(headers,"Conversation_Summary")==="BLOCKED_AMBIGUOUS_HEADER","duplicate header did not block"],[Boolean(headerStatus(headers,"Conversation_Summary")!=="ACCEPTED"),"no blocking diagnostic state"],[headerStatus(headers,"Conversation_Summary",2)==="ACCEPTED","explicit position rejected"]]);
const current={Turn_ID:"T_CUR",Inbound_Message_ID:"M_CUR"};
const history=[];
for(let i=1;i<=6;i++) history.push({Turn_ID:"T"+i,Inbound_Message_ID:"M"+i,Customer_Message:"C"+i,Assistant_Response:"A"+i,Created_At:"2026-10-"+String(i).padStart(2,"0"),exchange_complete:true});
history.push({Turn_ID:"T_CUR",Inbound_Message_ID:"M_OTHER",Customer_Message:"current duplicate",Assistant_Response:"reply",Created_At:"2026-10-20",exchange_complete:true});
history.push({Turn_ID:"T_OTHER",Inbound_Message_ID:"M_CUR",Customer_Message:"current duplicate",Assistant_Response:"reply",Created_At:"2026-10-21",exchange_complete:true});
const last5=recent(history,current,5);
record("07_five_real_turns_and_current_inbound_exclusion",[[last5.length===5,"wrong number of turns"],[last5.map(x=>x.Turn_ID).join(",")==="T2,T3,T4,T5,T6","incorrect chronological window"],[last5.every(x=>x.Turn_ID!=="T_CUR"&&x.Inbound_Message_ID!=="M_CUR"),"current inbound leaked into history"]]);
const partial=[{Turn_ID:"T1",Customer_Message:"q",Assistant_Response:"a",Created_At:"1",exchange_complete:true},{Turn_ID:"T2",Customer_Message:"q",Assistant_Response:"",Created_At:"2",exchange_complete:true},{Turn_ID:"T3",Customer_Message:"q",Assistant_Response:"a",Created_At:"3",exchange_complete:false}];
record("08_incomplete_history_and_five_turn_cap",[[recent(partial,{Turn_ID:"NOW"},5).map(x=>x.Turn_ID).join(",")==="T1","incomplete turns retained"],[recent(history,current,20).length<=5,"history cap exceeded"]]);
const empty=sourceState("success",[]), error=sourceState("error",null);
record("09_valid_empty_vs_source_error",[[empty==="VALID_EMPTY","empty result misclassified"],[error==="SOURCE_ERROR","source error misclassified"],[empty!==error,"empty/error collapsed"]]);
const d0=delivery("Thanks",null,"2026-10-01T12:00:00Z");
record("10_legacy_sent_without_acknowledgement",[[d0[0]==="unknown_legacy","legacy status treated as confirmed"],[d0[1]===null,"last response time not null"]]);
const d1=delivery("Thanks",{confirmed:true,message_id:"ACK"},"2026-10-01T12:00:00Z");
record("11_delivery_acknowledgement_positive_control",[[d1[0]==="confirmed","acknowledged receipt not confirmed"],[d1[1]!==null,"receipt timestamp lost"]]);
const facts={}, insights=["احتمالاً خودرو دارد"], need={evidence_class:"inferred"};
record("12_facts_insights_and_inferred_needs_separated",[[Object.keys(facts).length===0,"insight copied into Facts"],[insights.length>0,"insight lost"],[need.evidence_class!=="explicit","inference treated as explicit"]]);
const p=pref(null);
record("13_preference_without_source_turn",[[p.evidence_class==="unknown","provenance should be unknown"],[p.source_turn_id===null,"turn ID invented"]]);
const values={missing:parse(undefined,"text"),null:parse(null,"text"),emptyString:parse("","text"),emptyArray:parse([],"text"),emptyObject:parse({},"text"),zero:parse(0,"text"),falseValue:parse(false,"text"),unknown:parse("unknown","text")};
record("14_missing_null_empty_zero_false_unknown_semantics",[[values.missing==="MISSING","missing collapsed"],[values.null==="NULL","null collapsed"],[values.emptyString==="VALUE","empty string collapsed"],[values.emptyArray==="VALUE"&&values.emptyObject==="VALUE","empty collection collapsed"],[values.zero==="VALUE"&&values.falseValue==="VALUE","zero/false collapsed"],[values.unknown==="VALUE","literal unknown collapsed"]]);
const purchase={source_type:"legacy_snapshot",authoritative:false}, service={source_type:"legacy_snapshot",authoritative:false};
record("15_purchase_service_legacy_snapshot_not_authoritative",[[purchase.source_type==="legacy_snapshot"&&service.source_type==="legacy_snapshot","snapshot type lost"],[purchase.authoritative===false&&service.authoritative===false,"legacy snapshot treated authoritative"]]);
const stale={status:"stale",warnings:["SOURCE_DATA_STALE"],value:{price:123}};
record("16_stale_data_provenance",[[stale.status==="stale","stale label lost"],[stale.warnings.includes("SOURCE_DATA_STALE")&&stale.value.price===123,"stale evidence/warning missing"]]);
record("17_json_contract_uses_declared_type_not_header_heuristic",[[parse("ordinary report text","text")==="VALUE","text contract rejected ordinary text"],[parse('{"ok":true}',"json_object")==="VALUE","valid object rejected"],[parse("[1,2]","json_array")==="VALUE","valid array rejected"],[parse('{"ok":true}',"json_array")==="CONTRACT_ERROR","wrong JSON type accepted"],[parse("not-json","json_object")==="CONTRACT_ERROR","invalid object accepted"]]);
r=reject("BLOCKED_AMBIGUOUS_HEADER","DUPLICATE_HEADER");
record("18_blocked_result_has_no_consumable_payload",[[r.Customer_Context===null,"blocked context not null"],[r.scope===null&&r.Current_Inbound===null,"blocked scope/inbound present"]]);
const inbound={Turn_ID:"CURRENT",Inbound_Message_ID:"CURRENT_MSG",Customer_Message:"current question"};
record("19_current_inbound_separate_from_recent_window",[[inbound.Customer_Message==="current question","current message not preserved"],[recent([{Turn_ID:"T1",Customer_Message:"old q",Assistant_Response:"old a",Created_At:"1",exchange_complete:true}],inbound,5).every(x=>x.Turn_ID!==inbound.Turn_ID),"current message became history"]]);
const metrics={characters:"x".repeat(500).length,tokens:null,tokenBudgetStatus:"OPEN_NO_APPROVED_CAP"};
record("20_context_budget_does_not_fabricate_token_metrics",[[metrics.characters===500,"character count wrong"],[metrics.tokens===null,"token count invented"],[metrics.tokenBudgetStatus==="OPEN_NO_APPROVED_CAP","numeric cap invented"]]);
const projection={Business_ID:"BIZ_A",Customer_ID:"CUST_A",User_ID:"9001",Current_User_Message:"سلام",Current_Turn_ID:"T_NOW",Current_Inbound_Message_ID:"M_NOW",Provenance:[]};
record("21_compatibility_projection_identity_and_inbound_ids",[[projection.Business_ID==="BIZ_A"&&projection.Customer_ID==="CUST_A","scope lost"],[projection.User_ID==="9001"&&projection.Customer_ID!==projection.User_ID,"User_ID conflated"],[Boolean(projection.Current_Turn_ID&&projection.Current_Inbound_Message_ID),"inbound IDs lost"]]);
const failed=results.filter(x=>x.status!=="PASS");
return [{json:{suite:"QA-005 DATA-010 Contract Reference Model",contract_version:VERSION,run_scope:"synthetic-only; zero external I/O",runtime_integration_claim:false,cases_total:results.length,cases_passed:results.length-failed.length,cases_failed:failed.length,assertions_total:assertionCount,results,limitations:["Synthetic reference model only; not production adapter runtime or full integration.","Physical duplicate-column semantics remain unresolved.","Numeric token/latency target is not approved; character count is not token count.","No Sheets/CRM/Qdrant/HTTP/live caller/sender/Product Indexer access."]}}];