const CONTRACT = "crm.customer-context/1.0.0";
const OBJECT_FIELDS = ["Profile","Facts","Preferences","Complaints","Current_State","Purchase_History","Service_History","Priority_Signals","Automation_State"];
const ARRAY_FIELDS = ["Needs","Pain_Points","Customer_Insights","Active_Cases","Open_Questions","Buying_Signals","Risk_Flags"];
function isObject(v){return v!==null&&typeof v==="object"&&!Array.isArray(v);}
function clone(v){return v===undefined?undefined:JSON.parse(JSON.stringify(v));}
function classify(present,value){
  if(!present)return "MISSING";
  if(value===null)return "NULL";
  if(value==="")return "EMPTY_STRING";
  if(Array.isArray(value)&&value.length===0)return "EMPTY_ARRAY";
  if(isObject(value)&&Object.keys(value).length===0)return "EMPTY_OBJECT";
  if(value===0)return "ZERO";
  if(value===false)return "FALSE";
  if(typeof value==="string"&&value.trim().toLowerCase()==="unknown")return "UNKNOWN_LITERAL";
  return "VALUE";
}
function fail(status,code,detail){
  return {projection_status:status,contract_version:CONTRACT,error:{code,detail:detail||null},scope:null,Current_Inbound:null,Customer_Context:null,Compatibility_Input:null,Provenance:[],Source_Refs:[],Warnings:[],Diagnostics:[code],Field_States:{}};
}
function project(envelope){
  if(!isObject(envelope)||envelope.contract_version!==CONTRACT)return fail("INVALID_INPUT","CONTRACT_VERSION_MISMATCH");
  if(!["ACCEPTED","ACCEPTED_WITH_WARNINGS"].includes(envelope.adapter_status))return fail(envelope.adapter_status||"INVALID_INPUT",envelope.error?.code||"UPSTREAM_NOT_ACCEPTED");
  if(!isObject(envelope.scope))return fail("REJECTED_MISSING_BUSINESS","SCOPE_MISSING");
  const scope=envelope.scope;
  const requiredScope=["Business_ID","Customer_ID","Channel","Channel_Account_ID","Platform_User_ID"];
  if(requiredScope.some(k=>typeof scope[k]!=="string"||!scope[k].trim()))return fail(!scope.Business_ID?"REJECTED_MISSING_BUSINESS":"REJECTED_MISSING_CUSTOMER","REQUIRED_SCOPE_KEY_MISSING");
  const inbound=envelope.Current_Inbound;
  if(!isObject(inbound)||typeof inbound.Turn_ID!=="string"||!inbound.Turn_ID||typeof inbound.Inbound_Message_ID!=="string"||!inbound.Inbound_Message_ID||typeof inbound.Customer_Message!=="string"||!inbound.Customer_Message.trim())return fail("INVALID_INPUT","CURRENT_INBOUND_INVALID");
  const src=envelope.Customer_Context;
  if(!isObject(src))return fail("INVALID_INPUT","CUSTOMER_CONTEXT_INVALID");
  for(const k of OBJECT_FIELDS)if(Object.prototype.hasOwnProperty.call(src,k)&&src[k]!==null&&!isObject(src[k]))return fail("INVALID_INPUT","CONTEXT_FIELD_TYPE_MISMATCH",k);
  for(const k of ARRAY_FIELDS)if(Object.prototype.hasOwnProperty.call(src,k)&&src[k]!==null&&!Array.isArray(src[k]))return fail("INVALID_INPUT","CONTEXT_FIELD_TYPE_MISMATCH",k);
  if(Object.prototype.hasOwnProperty.call(src,"Opt_Out")&&src.Opt_Out!==null&&typeof src.Opt_Out!=="boolean")return fail("INVALID_INPUT","CONTEXT_FIELD_TYPE_MISMATCH","Opt_Out");
  if(Object.prototype.hasOwnProperty.call(src,"Recent_Turns")&&src.Recent_Turns!==null&&(!isObject(src.Recent_Turns)||!Array.isArray(src.Recent_Turns.items)))return fail("INVALID_INPUT","RECENT_TURNS_SHAPE_INVALID");
  if(envelope.Provenance!==undefined&&!Array.isArray(envelope.Provenance))return fail("INVALID_INPUT","PROVENANCE_TYPE_MISMATCH");
  if(envelope.Source_Refs!==undefined&&!Array.isArray(envelope.Source_Refs))return fail("INVALID_INPUT","SOURCE_REFS_TYPE_MISMATCH");
  const ctx={},fieldStates={};
  for(const k of OBJECT_FIELDS){const present=Object.prototype.hasOwnProperty.call(src,k);fieldStates[k]=classify(present,src[k]);ctx[k]=!present||src[k]===null?{}:clone(src[k]);}
  for(const k of ARRAY_FIELDS){const present=Object.prototype.hasOwnProperty.call(src,k);fieldStates[k]=classify(present,src[k]);ctx[k]=!present||src[k]===null?[]:clone(src[k]);}
  const optPresent=Object.prototype.hasOwnProperty.call(src,"Opt_Out");fieldStates.Opt_Out=classify(optPresent,src.Opt_Out);ctx.Opt_Out=optPresent?src.Opt_Out:null;
  const scalarFields=["Conversation_Summary","Memory_Summary","Last_Message_At","Last_Response_At","Memory_Version","Processing_Status","Response_Status","Delivery_Status","Contact_Preference","Followup_State","Next_Followup_At","Last_Followup_At"];
  for(const k of scalarFields){const present=Object.prototype.hasOwnProperty.call(src,k);fieldStates[k]=classify(present,src[k]);ctx[k]=present?clone(src[k]):null;}
  for(const [k,v] of Object.entries(ctx.Profile||{}))fieldStates["Profile."+k]=classify(Object.prototype.hasOwnProperty.call(ctx.Profile,k),v);
  const recentData=src.Recent_Turns;fieldStates.Recent_Turns=classify(Object.prototype.hasOwnProperty.call(src,"Recent_Turns"),recentData);
  const rawTurns=recentData===undefined||recentData===null?[]:recentData.items;
  const currentIds=new Set([inbound.Turn_ID,inbound.Inbound_Message_ID].filter(Boolean));
  const usable=[];
  for(let i=0;i<rawTurns.length;i++){
    const t=rawTurns[i];if(!isObject(t))continue;
    const turnId=t.turn_id??t.Turn_ID??null,inboundId=t.inbound_message_id??t.Inbound_Message_ID??null;
    if(currentIds.has(turnId)||currentIds.has(inboundId))continue;
    const customerMessage=t.customer_message??t.Customer_Message??"",assistantResponse=t.assistant_response??t.Assistant_Response??"";
    if(typeof customerMessage!=="string"||!customerMessage.trim()||typeof assistantResponse!=="string"||!assistantResponse.trim())continue;
    if(t.exchange_complete!==true||t.delivery_status!=="confirmed")continue;
    if(!Array.isArray(t.source_refs)||t.source_refs.length===0)continue;
    const createdAt=t.created_at??t.Created_At??null,timestamp=createdAt?Date.parse(createdAt):NaN;
    if(!Number.isFinite(timestamp))continue;
    usable.push({turn_id:turnId,inbound_message_id:inboundId,customer_message:customerMessage,assistant_response:assistantResponse,created_at:createdAt,delivery_status:"confirmed",source_refs:[...new Set(t.source_refs)],_timestamp:timestamp,_inputIndex:i});
  }
  usable.sort((a,b)=>a._timestamp-b._timestamp||a._inputIndex-b._inputIndex);
  let maxTurns=5;if(isObject(recentData)&&Number.isInteger(recentData.max_turns))maxTurns=Math.max(0,Math.min(recentData.max_turns,5));
  const projectedTurns=(maxTurns===0?[]:usable.slice(-maxTurns)).map(({_timestamp,_inputIndex,...t})=>t);
  ctx.Recent_Turns={max_turns:maxTurns,items:projectedTurns};
  fieldStates.Recent_Turns_max_turns=isObject(recentData)&&Number.isInteger(recentData.max_turns)?"VALUE":"MISSING_OR_DEFAULTED";
  const warnings=Array.isArray(envelope.Warnings)?[...envelope.Warnings]:[],diagnostics=Array.isArray(envelope.Diagnostics)?[...envelope.Diagnostics]:[];
  const provenance=Array.isArray(envelope.Provenance)?clone(envelope.Provenance):[];
  const sourceRefs=[...new Set([...(Array.isArray(envelope.Source_Refs)?envelope.Source_Refs:[]),inbound.Source_Ref,...projectedTurns.flatMap(t=>Array.isArray(t.source_refs)?t.source_refs:[])].filter(v=>typeof v==="string"&&v))];
  const confirmed=ctx.Delivery_Status==="confirmed",normalizedLastResponseAt=confirmed?(ctx.Last_Response_At??null):null;
  if(!confirmed&&ctx.Last_Response_At!=null)warnings.push("LAST_RESPONSE_AT_CLEARED_WITHOUT_CONFIRMED_DELIVERY");
  const legacyInput={
    User_ID:scope.Platform_User_ID,Current_User_ID:scope.Platform_User_ID,User_Profile:clone(ctx.Profile),Current_User_Profile:clone(ctx.Profile),
    User_Message:inbound.Customer_Message,Current_User_Message:inbound.Customer_Message,business_id:scope.Business_ID,Business_ID:scope.Business_ID,
    Customer_ID:scope.Customer_ID,Channel:scope.Channel,Channel_Account_ID:scope.Channel_Account_ID,Platform_User_ID:scope.Platform_User_ID,
    Identity_Binding_ID:scope.Identity_Binding_ID??null,Current_Turn_ID:inbound.Turn_ID,Current_Inbound_Message_ID:inbound.Inbound_Message_ID,
    Conversation_ID:inbound.Conversation_ID??null,Profile:ctx.Profile,Facts:ctx.Facts,Preferences:ctx.Preferences,Needs:ctx.Needs,
    Pain_Points:ctx.Pain_Points,Complaints:ctx.Complaints,Current_State:ctx.Current_State,Purchase_History:ctx.Purchase_History,Service_History:ctx.Service_History,
    Active_Cases:ctx.Active_Cases,Recent_Turns:{max_turns:maxTurns,items:projectedTurns},Conversation_Summary:ctx.Conversation_Summary??"",
    Memory_Summary:ctx.Memory_Summary??"",Customer_Insights:ctx.Customer_Insights,Open_Questions:ctx.Open_Questions,Priority_Signals:ctx.Priority_Signals,
    Buying_Signals:ctx.Buying_Signals,Risk_Flags:ctx.Risk_Flags,Automation_State:ctx.Automation_State,Last_Message_At:ctx.Last_Message_At??null,
    Last_Response_At:normalizedLastResponseAt,Processing_Status:ctx.Processing_Status??null,Response_Status:ctx.Response_Status??null,
    Delivery_Status:confirmed?"confirmed":(ctx.Delivery_Status??(ctx.Response_Status==="sent"?"unknown_legacy":"unknown")),Memory_Version:ctx.Memory_Version??null,
    Contact_Preference:ctx.Contact_Preference??null,Opt_Out:ctx.Opt_Out,Provenance:clone(provenance),Source_Refs:sourceRefs,Field_States:fieldStates
  };
  return {projection_status:warnings.length?"ACCEPTED_WITH_WARNINGS":"ACCEPTED",contract_version:CONTRACT,error:null,scope:clone(scope),Current_Inbound:clone(inbound),
    Customer_Context:ctx,Compatibility_Input:legacyInput,Provenance:provenance,Source_Refs:sourceRefs,Warnings:[...new Set(warnings)],Diagnostics:diagnostics,Field_States:fieldStates};
}
function baseEnvelope(){
  const turns=[];for(let i=1;i<=7;i++)turns.push({turn_id:"T"+i,inbound_message_id:"M"+i,customer_message:"customer "+i,assistant_response:"assistant "+i,created_at:"2026-10-"+String(i).padStart(2,"0")+"T10:00:00+03:30",delivery_status:"confirmed",exchange_complete:true,source_refs:["REF-"+i]});
  turns.push({turn_id:"T_CURRENT",inbound_message_id:"M-OLD",customer_message:"duplicate current turn",assistant_response:"reply",created_at:"2026-10-20T10:00:00+03:30",delivery_status:"confirmed",exchange_complete:true,source_refs:["REF-CUR1"]});
  turns.push({turn_id:"T-OLD",inbound_message_id:"M_CURRENT",customer_message:"duplicate current inbound ID",assistant_response:"reply",created_at:"2026-10-21T10:00:00+03:30",delivery_status:"confirmed",exchange_complete:true,source_refs:["REF-CUR2"]});
  turns.push({turn_id:"T_INCOMPLETE",inbound_message_id:"M-INCOMPLETE",customer_message:"no reply",assistant_response:"",created_at:"2026-10-22T10:00:00+03:30",delivery_status:"confirmed",exchange_complete:true,source_refs:["REF-I"]});
  turns.push({turn_id:"T_UNCONFIRMED",inbound_message_id:"M-UNCONFIRMED",customer_message:"pending answer",assistant_response:"unconfirmed",created_at:"2026-10-23T10:00:00+03:30",delivery_status:"unknown_legacy",exchange_complete:true,source_refs:["REF-U"]});
  turns.push({turn_id:"T_NO_SOURCE",inbound_message_id:"M-NOSOURCE",customer_message:"no ref",assistant_response:"answer",created_at:"2026-10-24T10:00:00+03:30",delivery_status:"confirmed",exchange_complete:true,source_refs:[]});
  return {contract_version:CONTRACT,adapter_status:"ACCEPTED",error:null,
    scope:{Business_ID:"BIZ_A",Customer_ID:"CUST_A",Channel:"bale",Channel_Account_ID:"ACCT_A",Platform_User_ID:"9001",Identity_Binding_ID:"MAP_A"},
    Current_Inbound:{Turn_ID:"T_CURRENT",Inbound_Message_ID:"M_CURRENT",Conversation_ID:"CONV_A",Customer_Message:"current question",Received_At:"2026-10-23T10:00:00+03:30",Source_Ref:"REF-CURRENT"},
    Customer_Context:{Profile:{vehicle:"none",tone:"friendly"},Facts:{},Preferences:{tone:"friendly"},Needs:["current request"],Pain_Points:[],Complaints:{},Current_State:{intent:"product_question"},
      Purchase_History:{source_type:"legacy_snapshot",authoritative:false,Purchase_Count:3},Service_History:{source_type:"legacy_snapshot",authoritative:false,Service_Count:2},
      Active_Cases:[],Recent_Turns:{max_turns:5,items:turns},Conversation_Summary:"Compare two options",Memory_Summary:"Prefers clear explanations",
      Customer_Insights:["Possible interest in maintenance; not a confirmed fact"],Open_Questions:[],Priority_Signals:{},Buying_Signals:[],Risk_Flags:[],Automation_State:{},
      Last_Message_At:"2026-10-23T10:00:00+03:30",Last_Response_At:"2026-10-23T09:00:00+03:30",Processing_Status:"ready",Response_Status:"sent",
      Delivery_Status:"unknown_legacy",Memory_Version:2,Opt_Out:null},
    Provenance:[{field_path:"Customer_Context.Preferences.tone",evidence_class:"unknown",status:"current",source_refs:["PREF-UNKNOWN"],source_turn_id:null,observed_at:null,confidence:null}],
    Source_Refs:["REF-CURRENT","REF-1","REF-CURRENT"],Warnings:[],Diagnostics:[]};
}
const assertions=[],caseResults=[];
function test(name,checks){
  const failed=checks.filter(x=>!x.pass);assertions.push(...checks.map(c=>({...c,case:name})));
  caseResults.push({case:name,status:failed.length?"FAIL":"PASS",assertions:checks.length,failed:failed.length});
}
const e=baseEnvelope(),p=project(e);
test("P01_accepted_envelope_and_scope_identity",[
 {assertion:"projection accepted",pass:["ACCEPTED","ACCEPTED_WITH_WARNINGS"].includes(p.projection_status),actual:p.projection_status},
 {assertion:"legacy User_ID maps platform ID",pass:p.Compatibility_Input?.User_ID==="9001",actual:p.Compatibility_Input?.User_ID},
 {assertion:"canonical Customer_ID retained separately",pass:p.Compatibility_Input?.Customer_ID==="CUST_A"&&p.scope.Customer_ID!=="9001",actual:p.Compatibility_Input?.Customer_ID},
 {assertion:"Business_ID preserved as stable and compatibility key",pass:p.Compatibility_Input?.Business_ID==="BIZ_A"&&p.Compatibility_Input?.business_id==="BIZ_A",actual:{Business_ID:p.Compatibility_Input?.Business_ID,business_id:p.Compatibility_Input?.business_id}}
]);
test("P02_current_inbound_ids_and_message_preserved",[
 {assertion:"Turn_ID preserved",pass:p.Compatibility_Input?.Current_Turn_ID==="T_CURRENT",actual:p.Compatibility_Input?.Current_Turn_ID},
 {assertion:"Inbound_Message_ID not conflated",pass:p.Compatibility_Input?.Current_Inbound_Message_ID==="M_CURRENT"&&p.Compatibility_Input?.Current_Turn_ID!=="M_CURRENT",actual:{turn:p.Compatibility_Input?.Current_Turn_ID,message:p.Compatibility_Input?.Current_Inbound_Message_ID}},
 {assertion:"current message mapped to compatible fields",pass:p.Compatibility_Input?.User_Message==="current question"&&p.Compatibility_Input?.Current_User_Message==="current question",actual:{user:p.Compatibility_Input?.User_Message,current:p.Compatibility_Input?.Current_User_Message}}
]);
test("P03_five_completed_turns_current_excluded",[
 {assertion:"only five turns retained",pass:p.Compatibility_Input?.Recent_Turns?.items?.length===5,actual:p.Compatibility_Input?.Recent_Turns?.items?.length},
 {assertion:"chronological oldest to newest",pass:p.Compatibility_Input?.Recent_Turns?.items?.map(t=>t.turn_id).join(",")==="T3,T4,T5,T6,T7",actual:p.Compatibility_Input?.Recent_Turns?.items?.map(t=>t.turn_id)},
 {assertion:"current turn and message ID excluded",pass:p.Compatibility_Input?.Recent_Turns?.items?.every(t=>t.turn_id!=="T_CURRENT"&&t.inbound_message_id!=="M_CURRENT"),actual:p.Compatibility_Input?.Recent_Turns?.items?.map(t=>({turn:t.turn_id,message:t.inbound_message_id}))},
 {assertion:"incomplete/unconfirmed/no-source turns excluded",pass:p.Compatibility_Input?.Recent_Turns?.items?.every(t=>!["T_INCOMPLETE","T_UNCONFIRMED","T_NO_SOURCE"].includes(t.turn_id)),actual:p.Compatibility_Input?.Recent_Turns?.items?.map(t=>t.turn_id)}
]);
const rejected=baseEnvelope();rejected.adapter_status="BLOCKED_AMBIGUOUS_HEADER";rejected.error={code:"DUPLICATE_HEADER"};const r=project(rejected);
test("P04_rejected_envelope_has_no_consumable_context",[
 {assertion:"status preserved as block",pass:r.projection_status==="BLOCKED_AMBIGUOUS_HEADER",actual:r.projection_status},
 {assertion:"canonical context null",pass:r.Customer_Context===null,actual:r.Customer_Context},
 {assertion:"compatibility payload null",pass:r.Compatibility_Input===null,actual:r.Compatibility_Input}
]);
const missBusiness=baseEnvelope();missBusiness.scope.Business_ID="";const mb=project(missBusiness);
test("P05_missing_business_fail_closed",[
 {assertion:"missing business rejected",pass:mb.projection_status==="REJECTED_MISSING_BUSINESS",actual:mb.projection_status},
 {assertion:"no legacy input leaks",pass:mb.Compatibility_Input===null,actual:mb.Compatibility_Input}
]);
const badFacts=baseEnvelope();badFacts.Customer_Context.Facts=[];const bf=project(badFacts);
test("P06_type_mismatch_fails_closed",[
 {assertion:"Facts array rejected",pass:bf.projection_status==="INVALID_INPUT"&&bf.error?.code==="CONTEXT_FIELD_TYPE_MISMATCH",actual:{status:bf.projection_status,error:bf.error}},
 {assertion:"bad context non-consumable",pass:bf.Compatibility_Input===null&&bf.Customer_Context===null,actual:{compat:bf.Compatibility_Input,context:bf.Customer_Context}}
]);
const badTurns=baseEnvelope();badTurns.Customer_Context.Recent_Turns={max_turns:5,items:"not-an-array"};const bt=project(badTurns);
test("P07_invalid_recent_turn_shape_rejected",[
 {assertion:"wrong shape rejected",pass:bt.error?.code==="RECENT_TURNS_SHAPE_INVALID",actual:bt.error?.code},
 {assertion:"no partial context leaks",pass:bt.Customer_Context===null,actual:bt.Customer_Context}
]);
const noInbound=baseEnvelope();noInbound.Current_Inbound=null;const ni=project(noInbound);
test("P08_missing_current_inbound_rejected",[
 {assertion:"missing inbound rejected",pass:ni.error?.code==="CURRENT_INBOUND_INVALID",actual:ni.error?.code},
 {assertion:"compatibility input null",pass:ni.Compatibility_Input===null,actual:ni.Compatibility_Input}
]);
const wrongVersion=baseEnvelope();wrongVersion.contract_version="crm.customer-context/0.9.0";const wv=project(wrongVersion);
test("P09_contract_version_enforced",[
 {assertion:"wrong version rejected",pass:wv.error?.code==="CONTRACT_VERSION_MISMATCH",actual:wv.error?.code},
 {assertion:"no compatibility payload",pass:wv.Compatibility_Input===null,actual:wv.Compatibility_Input}
]);
test("P10_delivery_status_controls_last_response_time",[
 {assertion:"legacy sent retained",pass:p.Compatibility_Input?.Response_Status==="sent",actual:p.Compatibility_Input?.Response_Status},
 {assertion:"legacy delivery remains unconfirmed",pass:p.Compatibility_Input?.Delivery_Status==="unknown_legacy",actual:p.Compatibility_Input?.Delivery_Status},
 {assertion:"last response time cleared without confirmed delivery",pass:p.Compatibility_Input?.Last_Response_At===null,actual:p.Compatibility_Input?.Last_Response_At}
]);
const confirmed=baseEnvelope();confirmed.Customer_Context.Delivery_Status="confirmed";const cp=project(confirmed);
test("P11_confirmed_delivery_positive_control",[
 {assertion:"confirmed status preserved",pass:cp.Compatibility_Input?.Delivery_Status==="confirmed",actual:cp.Compatibility_Input?.Delivery_Status},
 {assertion:"confirmed timestamp retained",pass:cp.Compatibility_Input?.Last_Response_At==="2026-10-23T09:00:00+03:30",actual:cp.Compatibility_Input?.Last_Response_At}
]);
test("P12_facts_and_insights_stay_separate",[
 {assertion:"Facts stays empty",pass:Object.keys(p.Compatibility_Input?.Facts||{}).length===0,actual:p.Compatibility_Input?.Facts},
 {assertion:"insight preserved separately",pass:Array.isArray(p.Compatibility_Input?.Customer_Insights)&&p.Compatibility_Input?.Customer_Insights[0].includes("Possible interest"),actual:p.Compatibility_Input?.Customer_Insights},
 {assertion:"purchase snapshot non-authoritative",pass:p.Compatibility_Input?.Purchase_History?.authoritative===false&&p.Compatibility_Input?.Purchase_History?.source_type==="legacy_snapshot",actual:p.Compatibility_Input?.Purchase_History},
 {assertion:"service snapshot non-authoritative",pass:p.Compatibility_Input?.Service_History?.authoritative===false&&p.Compatibility_Input?.Service_History?.source_type==="legacy_snapshot",actual:p.Compatibility_Input?.Service_History}
]);
test("P13_provenance_unknown_not_inferred_explicit",[
 {assertion:"provenance copied",pass:p.Provenance?.[0]?.field_path==="Customer_Context.Preferences.tone",actual:p.Provenance?.[0]?.field_path},
 {assertion:"unknown evidence retained",pass:p.Compatibility_Input?.Provenance?.[0]?.evidence_class==="unknown",actual:p.Compatibility_Input?.Provenance?.[0]?.evidence_class},
 {assertion:"source turn not invented",pass:p.Compatibility_Input?.Provenance?.[0]?.source_turn_id===null,actual:p.Compatibility_Input?.Provenance?.[0]?.source_turn_id}
]);
const stateEnvelope=baseEnvelope();stateEnvelope.Customer_Context.Profile={nullValue:null,emptyString:"",emptyArray:[],emptyObject:{},zero:0,falseValue:false,unknownLiteral:"unknown"};const sp=project(stateEnvelope);
test("P14_missing_null_empty_zero_false_unknown_preserved",[
 {assertion:"missing nested key not fabricated",pass:!Object.prototype.hasOwnProperty.call(sp.Compatibility_Input.Profile,"missingValue"),actual:Object.prototype.hasOwnProperty.call(sp.Compatibility_Input.Profile,"missingValue")},
 {assertion:"null state",pass:sp.Field_States["Profile.nullValue"]==="NULL",actual:sp.Field_States["Profile.nullValue"]},
 {assertion:"empty string state",pass:sp.Field_States["Profile.emptyString"]==="EMPTY_STRING",actual:sp.Field_States["Profile.emptyString"]},
 {assertion:"empty array state",pass:sp.Field_States["Profile.emptyArray"]==="EMPTY_ARRAY",actual:sp.Field_States["Profile.emptyArray"]},
 {assertion:"empty object state",pass:sp.Field_States["Profile.emptyObject"]==="EMPTY_OBJECT",actual:sp.Field_States["Profile.emptyObject"]},
 {assertion:"zero and false states",pass:sp.Field_States["Profile.zero"]==="ZERO"&&sp.Field_States["Profile.falseValue"]==="FALSE",actual:{zero:sp.Field_States["Profile.zero"],falseValue:sp.Field_States["Profile.falseValue"]}},
 {assertion:"literal unknown distinct",pass:sp.Field_States["Profile.unknownLiteral"]==="UNKNOWN_LITERAL",actual:sp.Field_States["Profile.unknownLiteral"]},
 {assertion:"original scalar values preserved",pass:sp.Compatibility_Input.Profile.nullValue===null&&sp.Compatibility_Input.Profile.emptyString===""&&sp.Compatibility_Input.Profile.zero===0&&sp.Compatibility_Input.Profile.falseValue===false,actual:sp.Compatibility_Input.Profile}
]);
const missingFacts=baseEnvelope();delete missingFacts.Customer_Context.Facts;const mf=project(missingFacts);
test("P15_missing_object_default_is_auditable",[
 {assertion:"missing Facts recorded",pass:mf.Field_States.Facts==="MISSING",actual:mf.Field_States.Facts},
 {assertion:"consumer receives safe empty object",pass:isObject(mf.Compatibility_Input.Facts)&&Object.keys(mf.Compatibility_Input.Facts).length===0,actual:mf.Compatibility_Input.Facts}
]);
test("P16_opt_out_unknown_remains_unknown",[
 {assertion:"Opt_Out null not defaulted false",pass:p.Compatibility_Input?.Opt_Out===null,actual:p.Compatibility_Input?.Opt_Out},
 {assertion:"field state remembers null",pass:p.Field_States?.Opt_Out==="NULL",actual:p.Field_States?.Opt_Out}
]);
const zeroWindow=baseEnvelope();zeroWindow.Customer_Context.Recent_Turns.max_turns=0;const zw=project(zeroWindow);
test("P17_explicit_zero_turn_window_not_defaulted",[
 {assertion:"zero stays zero",pass:zw.Compatibility_Input?.Recent_Turns?.max_turns===0,actual:zw.Compatibility_Input?.Recent_Turns?.max_turns},
 {assertion:"zero window empty",pass:zw.Compatibility_Input?.Recent_Turns?.items?.length===0,actual:zw.Compatibility_Input?.Recent_Turns?.items?.length}
]);
const largeWindow=baseEnvelope();largeWindow.Customer_Context.Recent_Turns.max_turns=10;const lw=project(largeWindow);
test("P18_recent_window_capped_at_five",[
 {assertion:"10 capped to 5",pass:lw.Compatibility_Input?.Recent_Turns?.max_turns===5,actual:lw.Compatibility_Input?.Recent_Turns?.max_turns},
 {assertion:"no more than five exchanges",pass:lw.Compatibility_Input?.Recent_Turns?.items?.length===5,actual:lw.Compatibility_Input?.Recent_Turns?.items?.length}
]);
test("P19_source_refs_deduplicated_and_used_refs_retained",[
 {assertion:"duplicate refs deduplicated",pass:p.Source_Refs.filter(x=>x==="REF-CURRENT").length===1,actual:p.Source_Refs},
 {assertion:"current inbound source ref retained",pass:p.Source_Refs.includes("REF-CURRENT"),actual:p.Source_Refs},
 {assertion:"selected recent turn source refs retained in envelope",pass:["REF-3","REF-4","REF-5","REF-6","REF-7"].every(x=>p.Source_Refs.includes(x)),actual:p.Source_Refs}
]);
const withWarnings=baseEnvelope();withWarnings.adapter_status="ACCEPTED_WITH_WARNINGS";withWarnings.Warnings=["SOURCE_DATA_STALE"];const ww=project(withWarnings);
test("P20_accepted_with_warnings_preserved",[
 {assertion:"accepted-with-warnings remains projectable",pass:ww.projection_status==="ACCEPTED_WITH_WARNINGS"&&!!ww.Compatibility_Input,actual:ww.projection_status},
 {assertion:"warning preserved",pass:ww.Warnings.includes("SOURCE_DATA_STALE"),actual:ww.Warnings}
]);
const wrongStatus=baseEnvelope();wrongStatus.adapter_status="REJECTED_AMBIGUOUS";wrongStatus.error={code:"IDENTITY_AMBIGUOUS"};const ws=project(wrongStatus);
test("P21_upstream_rejection_not_overridden",[
 {assertion:"upstream rejection preserved",pass:ws.projection_status==="REJECTED_AMBIGUOUS",actual:ws.projection_status},
 {assertion:"upstream error preserved",pass:ws.error?.code==="IDENTITY_AMBIGUOUS",actual:ws.error?.code},
 {assertion:"no compatibility object",pass:ws.Compatibility_Input===null,actual:ws.Compatibility_Input}
]);
const failed=caseResults.filter(c=>c.status!=="PASS");
return [{json:{suite:"DATA-010 Canonical-to-Legacy Compatibility Projection",test_id:"T-399",contract_version:CONTRACT,run_scope:"synthetic-only; in-memory; zero external I/O",adapter_runtime_claim:false,cases_total:caseResults.length,cases_passed:caseResults.length-failed.length,cases_failed:failed.length,assertions_total:assertions.length,assertions_passed:assertions.filter(a=>a.pass).length,assertions_failed:assertions.filter(a=>!a.pass).length,results:caseResults,assertions,limitations:["Candidate projection only; not production adapter runtime or the current Build Customer Context node.","Recent history uses a conservative proposed gate: both customer/assistant text, exchange_complete=true, delivery_status=confirmed, valid timestamp and non-empty source_refs.","Physical Customer_State duplicate-column semantics and approved source mappings remain unresolved.","No token/latency usage measured; no live workflow, Sheet, CRM, Qdrant, HTTP, caller or sender touched."]}}];
