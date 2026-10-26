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

// T-401: an explicit legacy-flat -> DATA-010 envelope -> T-399 compatibility chain.
// Synthetic inputs only. No external I/O and no workflow-to-workflow calls.
function obj(v){return v!==null&&typeof v==="object"&&!Array.isArray(v)}
function S(v){return typeof v==="string"||typeof v==="number"?String(v).trim():""}
function uniq(a){return [...new Set(a.filter(v=>typeof v==="string"&&v.trim()))]}
function own(o,k){return o!=null&&Object.prototype.hasOwnProperty.call(o,k)}
function bad(st,code){return {contract_version:CONTRACT,adapter_status:st,error:{code},scope:null,Current_Inbound:null,Customer_Context:null,Provenance:[],Source_Refs:[],Warnings:[],Diagnostics:[code]}}
function makeRow(i,b="BIZ_A",extra={}){let d=String(i).padStart(2,"0");return {Business_ID:b,User_ID:"9001",Customer_ID:b==="BIZ_A"?"CUST_A":"CUST_B",Turn_ID:"T"+i,Inbound_Message_ID:"M"+i,Created_At:"2026-10-"+d+"T10:00:00+03:30",Customer_Message:"question "+i,Assistant_Response:"answer "+i,Response_Status:"sent",Last_Response_At:"2026-10-"+d+"T10:05:00+03:30",Delivery_Receipt_Confirmed:true,Delivery_Receipt_ID:"ACK-"+i,Source_Refs:["REF-"+b+"-"+i],...extra}}
const rows=[makeRow(1),makeRow(2),makeRow(3),makeRow(4),makeRow(5),makeRow(6,"BIZ_A",{Username:"synthetic",Age:0,Profile_Verified:false,City:"Synthetic City",Preferences:'{"tone":"friendly"}',Needs:'["compare products"]',Pain_Points:"[]",Complaints:"{}",Current_State:'{"intent":"product_question"}',Customer_Insights:"Potential interest; not a confirmed fact",Opt_Out:false,Memory_Version:0,Purchase_Count:2,Last_Purchase:"oil",Service_Count:1,Last_Service:"inspection",Conversation_Summary:"Compare two options",Memory_Summary:"Likes clear explanations"})];
const scope={Business_ID:"BIZ_A",Channel:"bale",Channel_Account_ID:"ACCT_A",Platform_User_ID:"9001"};
const binding={...scope,Customer_ID:"CUST_A",Status:"active",Identity_Binding_ID:"MAP-A"};
const inbound={Turn_ID:"T_CURRENT",Inbound_Message_ID:"M_CURRENT",Conversation_ID:"CONV-A",Customer_Message:"current synthetic question",Received_At:"2026-10-23T11:00:00+03:30",Source_Ref:"REF-CURRENT"};
const unscoped=rows.map(r=>{let x={...r};delete x.Business_ID;return x});
const cases=[
 {id:"E01_full_chain",rows,scope,bindings:[binding],inbound,type:"CRM_Final",expect:"ACCEPTED"},
 {id:"E02_tenant_collision",rows:[...rows,makeRow(7,"BIZ_B",{Source_Refs:["REF-B-LEAK"]})],scope,bindings:[binding],inbound,type:"CRM_Final",expect:"ACCEPTED"},
 {id:"E03_missing_business",rows,scope:{...scope,Business_ID:""},bindings:[binding],inbound,type:"CRM_Final",expect:"REJECTED_MISSING_BUSINESS"},
 {id:"E04_ambiguous_binding",rows,scope,bindings:[binding,{...binding,Customer_ID:"CUST-ALT"}],inbound,type:"CRM_Final",expect:"REJECTED_AMBIGUOUS"},
 {id:"E05_mixed_scope",rows:[rows[0],{...rows[1],Business_ID:undefined}],scope,bindings:[binding],inbound,type:"CRM_Final",expect:"REJECTED_SCOPE_MISMATCH"},
 {id:"E06_unscoped_no_binding",rows:unscoped,scope,bindings:[binding],inbound,type:"CRM_Final",expect:"REJECTED_SCOPE_MISMATCH"},
 {id:"E07_unscoped_confirmed_binding",rows:unscoped,scope,bindings:[binding],inbound,sourceBinding:{scope:"single_business",singleBusinessConfirmed:true,businessId:"BIZ_A"},type:"CRM_Final",expect:"ACCEPTED_WITH_WARNINGS"},
 {id:"E08_duplicate_state_header",rows,scope,bindings:[binding],inbound,type:"Customer_State",duplicates:["Conversation_Summary"],expect:"BLOCKED_AMBIGUOUS_HEADER"},
 {id:"E09_malformed_json_array",rows:[makeRow(1,"BIZ_A",{Needs:"not-json"})],scope,bindings:[binding],inbound,type:"CRM_Final",expect:"INVALID_INPUT"},
 {id:"E10_empty_history",rows:[],scope,bindings:[binding],inbound,sourceBinding:{scope:"single_business",singleBusinessConfirmed:true,businessId:"BIZ_A"},type:"CRM_Final",expect:"ACCEPTED_WITH_WARNINGS"},
 {id:"E11_no_receipt",rows:[makeRow(1,"BIZ_A",{Delivery_Receipt_Confirmed:false,Delivery_Receipt_ID:"",Response_Status:"sent",Last_Response_At:"2026-10-01T09:00:00+03:30"})],scope,bindings:[binding],inbound,type:"CRM_Final",expect:"ACCEPTED"},
 {id:"E12_type_mismatch",rows:[makeRow(1,"BIZ_A",{Profile:[]})],scope,bindings:[binding],inbound,type:"CRM_Final",expect:"INVALID_INPUT"},
 {id:"E13_missing_binding",rows,scope,bindings:[],inbound,type:"CRM_Final",expect:"REJECTED_MISSING_CUSTOMER"},
 {id:"E14_current_id_dedup",rows:[...rows,makeRow(7,"BIZ_A",{Turn_ID:"T_CURRENT",Inbound_Message_ID:"M-OLD"}),makeRow(8,"BIZ_A",{Turn_ID:"T-OLD",Inbound_Message_ID:"M_CURRENT"})],scope,bindings:[binding],inbound,type:"CRM_Final",expect:"ACCEPTED"}
];
function receipt(r){return r?.Delivery_Receipt_Confirmed===true&&!!S(r?.Delivery_Receipt_ID)}
function refs(r){return Array.isArray(r?.Source_Refs)?uniq(r.Source_Refs):S(r?.Source_Ref)?[S(r.Source_Ref)]:[]}
function time(r){const t=r?.Created_At||r?.Last_Message_At,n=t?Date.parse(String(t)):NaN;return Number.isFinite(n)?n:null}
function typed(r,k,t,def){if(!own(r,k)||r[k]===null||r[k]==="")return JSON.parse(JSON.stringify(def));let v=r[k];if(typeof v==="string"){try{v=JSON.parse(v)}catch(e){throw {code:"LEGACY_FIELD_CONTRACT_ERROR",field:k}}}if(t==="object"?!obj(v):!Array.isArray(v))throw {code:"LEGACY_FIELD_CONTRACT_ERROR",field:k};return JSON.parse(JSON.stringify(v))}
function legacyToCanonical(f){
 try{
  const ss=f.scope||{},sc={Business_ID:S(ss.Business_ID),Channel:S(ss.Channel),Channel_Account_ID:S(ss.Channel_Account_ID),Platform_User_ID:S(ss.Platform_User_ID)};
  if(!sc.Business_ID)return bad("REJECTED_MISSING_BUSINESS","BUSINESS_ID_REQUIRED");
  if(!sc.Channel||!sc.Channel_Account_ID||!sc.Platform_User_ID)return bad("REJECTED_MISSING_CUSTOMER","IDENTITY_SCOPE_INCOMPLETE");
  const ib=f.inbound;if(!obj(ib)||!S(ib.Turn_ID)||!S(ib.Inbound_Message_ID)||!S(ib.Customer_Message))return bad("INVALID_INPUT","CURRENT_INBOUND_INCOMPLETE");
  const bs=(f.bindings||[]).filter(b=>S(b.Business_ID)===sc.Business_ID&&S(b.Channel).toLowerCase()===sc.Channel.toLowerCase()&&S(b.Channel_Account_ID)===sc.Channel_Account_ID&&S(b.Platform_User_ID)===sc.Platform_User_ID&&S(b.Status||b.status).toLowerCase()==="active");
  if(!bs.length)return bad("REJECTED_MISSING_CUSTOMER","CANONICAL_CUSTOMER_BINDING_NOT_FOUND");
  if(bs.length>1)return bad("REJECTED_AMBIGUOUS","CANONICAL_CUSTOMER_BINDING_AMBIGUOUS");
  const cid=S(bs[0].Customer_ID);if(!cid)return bad("REJECTED_MISSING_CUSTOMER","CANONICAL_CUSTOMER_ID_MISSING");
  const all=f.rows||[],bv=all.map(r=>{let v=own(r,"Business_ID")?r.Business_ID:r.business_id;return v==null||S(v)===""?null:S(v)}),has=bv.some(v=>v!==null),missing=bv.some(v=>v===null);
  if(has&&missing)return bad("REJECTED_SCOPE_MISMATCH","MIXED_BUSINESS_SCOPE_ROWS");
  let scoped=[],warnings=[];
  if(has)scoped=all.filter((r,i)=>bv[i]===sc.Business_ID);
  else {const sb=f.sourceBinding||{};if(!(sb.scope==="single_business"&&sb.singleBusinessConfirmed===true&&S(sb.businessId)===sc.Business_ID))return bad("REJECTED_SCOPE_MISMATCH","LEGACY_SOURCE_SCOPE_UNVERIFIABLE");scoped=all.slice();warnings.push("SOURCE_SCOPE_FROM_CONFIRMED_SINGLE_BUSINESS_BINDING")}
  const userRows=scoped.filter(r=>S(own(r,"Platform_User_ID")?r.Platform_User_ID:r.User_ID)===sc.Platform_User_ID);
  if(userRows.some(r=>own(r,"Customer_ID")&&S(r.Customer_ID)&&S(r.Customer_ID)!==cid))return bad("REJECTED_SCOPE_MISMATCH","SOURCE_CUSTOMER_ID_CONFLICTS_WITH_BINDING");
  if(f.type==="Customer_State"&&["Conversation_Summary","Memory_Summary","Customer_Insights","Last_Message_At","Last_Response_At","Processing_Status","Response_Status","Memory_Version","Updated_At"].some(k=>(f.duplicates||[]).includes(k)))return bad("BLOCKED_AMBIGUOUS_HEADER","SOURCE_HAS_UNRESOLVED_DUPLICATE_HEADER");
  const ids=new Set([ib.Turn_ID,ib.Inbound_Message_ID]),past=userRows.filter(r=>![S(r.Turn_ID),S(r.Inbound_Message_ID)].some(v=>v&&ids.has(v)));
  past.sort((a,b)=>(time(a)??-Infinity)-(time(b)??-Infinity)||S(a.Turn_ID).localeCompare(S(b.Turn_ID)));
  const latest=past.length?past[past.length-1]:{};
  let profile={};if(own(latest,"Profile")){if(!obj(latest.Profile))throw {code:"LEGACY_FIELD_CONTRACT_ERROR",field:"Profile"};profile=latest.Profile}else{
    for(const [from,to,type] of [["Username","username","text"],["Age","age","number"],["City","city","text"],["Profile_Verified","verified","boolean"]])if(own(latest,from)){const v=latest[from];if(type==="text"&&typeof v!=="string"||type==="number"&&typeof v!=="number"||type==="boolean"&&typeof v!=="boolean")throw {code:"LEGACY_FIELD_CONTRACT_ERROR",field:from};profile[to]=v}
  }
  const facts=typed(latest,"Facts","object",{}),prefs=typed(latest,"Preferences","object",{}),needs=typed(latest,"Needs","array",[]),pain=typed(latest,"Pain_Points","array",[]),complaints=typed(latest,"Complaints","object",{}),state=typed(latest,"Current_State","object",{}),active=typed(latest,"Active_Cases","array",[]),open=typed(latest,"Open_Questions","array",[]),priority=typed(latest,"Priority_Signals","object",{}),buying=typed(latest,"Buying_Signals","array",[]),risk=typed(latest,"Risk_Flags","array",[]),automation=typed(latest,"Automation_State","object",{});
  let insights=Array.isArray(latest.Customer_Insights)?latest.Customer_Insights.slice():typeof latest.Customer_Insights==="string"&&latest.Customer_Insights.trim()?[latest.Customer_Insights]:[];
  if(latest.Customer_Insights!=null&&latest.Customer_Insights!==""&&!Array.isArray(latest.Customer_Insights)&&typeof latest.Customer_Insights!=="string")throw {code:"LEGACY_FIELD_CONTRACT_ERROR",field:"Customer_Insights"};
  const eligible=past.filter(r=>S(r.Customer_Message)&&S(r.Assistant_Response)&&receipt(r)&&time(r)!==null&&refs(r).length).map(r=>({...r,source_refs:refs(r)})).slice(-5);
  const recent=eligible.map(r=>({turn_id:r.Turn_ID??null,inbound_message_id:r.Inbound_Message_ID??null,customer_message:r.Customer_Message,assistant_response:r.Assistant_Response,created_at:r.Created_At||r.Last_Message_At,delivery_status:"confirmed",exchange_complete:true,source_refs:r.source_refs}));
  const confirmed=receipt(latest),delivery=confirmed?"confirmed":(S(latest.Response_Status).toLowerCase()==="sent"||S(latest.Assistant_Response)?"unknown_legacy":"not_attempted");
  if(own(latest,"Opt_Out")&&typeof latest.Opt_Out!=="boolean"&&latest.Opt_Out!==null)throw {code:"LEGACY_FIELD_CONTRACT_ERROR",field:"Opt_Out"};
  const turn=S(latest.Preference_Source_Turn_ID)||null,provenance=[{field_path:"Customer_Context.Preferences",evidence_class:turn?"explicit":"unknown",status:"current",source_refs:turn?refs(latest):[],source_turn_id:turn,observed_at:latest.Preference_Observed_At??null,confidence:turn?"high":null}];
  const ctx={Profile:profile,Facts:facts,Preferences:prefs,Needs:needs,Pain_Points:pain,Complaints:complaints,Current_State:state,
   Purchase_History:{source_type:"legacy_snapshot",authoritative:false,Purchase_Count:latest.Purchase_Count??null,Last_Purchase:latest.Last_Purchase??null},
   Service_History:{source_type:"legacy_snapshot",authoritative:false,Service_Count:latest.Service_Count??null,Last_Service:latest.Last_Service??null},
   Active_Cases:active,Recent_Turns:{max_turns:5,items:recent},Conversation_Summary:typeof latest.Conversation_Summary==="string"?latest.Conversation_Summary:"",
   Memory_Summary:typeof latest.Memory_Summary==="string"?latest.Memory_Summary:"",Customer_Insights:insights,Open_Questions:open,Priority_Signals:priority,
   Buying_Signals:buying,Risk_Flags:risk,Automation_State:automation,Last_Message_At:latest.Last_Message_At??latest.Created_At??null,
   Last_Response_At:confirmed?(latest.Last_Response_At??null):null,Processing_Status:latest.Processing_Status??null,Response_Status:latest.Response_Status??null,
   Delivery_Status:delivery,Memory_Version:latest.Memory_Version??null,Opt_Out:own(latest,"Opt_Out")?latest.Opt_Out:null};
  return {contract_version:CONTRACT,adapter_status:warnings.length?"ACCEPTED_WITH_WARNINGS":"ACCEPTED",error:null,scope:{...sc,Customer_ID:cid,Identity_Binding_ID:bs[0].Identity_Binding_ID??null},
   Current_Inbound:{...ib},Customer_Context:ctx,Provenance:provenance,Source_Refs:uniq([ib.Source_Ref,...refs(latest),...recent.flatMap(t=>t.source_refs)]),Warnings:warnings,Diagnostics:[]};
 }catch(e){return bad("INVALID_INPUT",e?.code||"LEGACY_ADAPTER_EXCEPTION")}
}
const out=[];let total=0,passed=0;
function test(name,checks){const fails=checks.filter(x=>!x.pass);total+=checks.length;passed+=checks.length-fails.length;out.push({case:name,status:fails.length?"FAIL":"PASS",assertions:checks.length,failed:fails})}
for(const c of cases){
 const e=legacyToCanonical({scope:c.scope,inbound:c.inbound,bindings:c.bindings,rows:c.rows,sourceBinding:c.sourceBinding,type:c.type,duplicates:c.duplicates}),p=project(e),ok=["ACCEPTED","ACCEPTED_WITH_WARNINGS"].includes(e.adapter_status),pok=["ACCEPTED","ACCEPTED_WITH_WARNINGS"].includes(p.projection_status);
 const a=[{pass:e.adapter_status===c.expect,assertion:"expected canonical status "+c.expect,actual:e.adapter_status},{pass:ok?pok:p.Compatibility_Input===null,assertion:"projection accepts valid envelope or rejects without payload",actual:{projection:p.projection_status,compatNull:p.Compatibility_Input===null}}];
 if(c.id==="E01_full_chain"){
  a.push({pass:p.Compatibility_Input?.Recent_Turns?.items?.map(t=>t.turn_id).join(",")==="T2,T3,T4,T5,T6",assertion:"five recent turns survive end-to-end",actual:p.Compatibility_Input?.Recent_Turns?.items?.map(t=>t.turn_id)});
  a.push({pass:p.Compatibility_Input?.Business_ID==="BIZ_A"&&p.Compatibility_Input?.Customer_ID==="CUST_A"&&p.Compatibility_Input?.User_ID==="9001",assertion:"business/customer/platform IDs remain distinct",actual:{business:p.Compatibility_Input?.Business_ID,customer:p.Compatibility_Input?.Customer_ID,user:p.Compatibility_Input?.User_ID}});
  a.push({pass:Object.keys(p.Compatibility_Input?.Facts||{}).length===0&&p.Compatibility_Input?.Customer_Insights?.[0]?.includes("not a confirmed fact"),assertion:"insights do not become Facts",actual:{facts:p.Compatibility_Input?.Facts,insights:p.Compatibility_Input?.Customer_Insights}});
  a.push({pass:p.Compatibility_Input?.Opt_Out===false&&p.Compatibility_Input?.Profile?.age===0&&p.Compatibility_Input?.Profile?.verified===false&&p.Compatibility_Input?.Memory_Version===0,assertion:"zero/false values persist",actual:{optOut:p.Compatibility_Input?.Opt_Out,profile:p.Compatibility_Input?.Profile,version:p.Compatibility_Input?.Memory_Version}});
  a.push({pass:p.Compatibility_Input?.Purchase_History?.authoritative===false&&p.Compatibility_Input?.Service_History?.authoritative===false,assertion:"legacy snapshots remain non-authoritative",actual:{purchase:p.Compatibility_Input?.Purchase_History,service:p.Compatibility_Input?.Service_History}});
 }
 if(c.id==="E02_tenant_collision")a.push({pass:!JSON.stringify(e).includes("REF-B-LEAK")&&!JSON.stringify(p).includes("REF-B-LEAK"),assertion:"cross-tenant row does not leak",actual:e.Source_Refs});
 if(c.id==="E07_unscoped_confirmed_binding")a.push({pass:e.Warnings?.includes("SOURCE_SCOPE_FROM_CONFIRMED_SINGLE_BUSINESS_BINDING"),assertion:"single-business binding is explicit",actual:e.Warnings});
 if(c.id==="E10_empty_history")a.push({pass:p.Compatibility_Input?.Recent_Turns?.items?.length===0,assertion:"empty history remains empty",actual:p.Compatibility_Input?.Recent_Turns?.items?.length});
 if(c.id==="E11_no_receipt")a.push({pass:e.Customer_Context?.Delivery_Status==="unknown_legacy"&&e.Customer_Context?.Last_Response_At===null&&p.Compatibility_Input?.Last_Response_At===null,assertion:"legacy sent without receipt is unconfirmed",actual:{delivery:e.Customer_Context?.Delivery_Status,last:p.Compatibility_Input?.Last_Response_At}});
 if(c.id==="E14_current_id_dedup")a.push({pass:p.Compatibility_Input?.Recent_Turns?.items?.every(t=>t.turn_id!=="T_CURRENT"&&t.inbound_message_id!=="M_CURRENT"),assertion:"either current inbound ID removes duplicate history",actual:p.Compatibility_Input?.Recent_Turns?.items?.map(t=>({turn:t.turn_id,msg:t.inbound_message_id}))});
 test(c.id,a);
}
const failed=out.filter(x=>x.status!=="PASS");
return [{json:{suite:"T-401 Legacy → Canonical → Compatibility End-to-End Contract",test_id:"T-401",contract_version:CONTRACT,evidence_status:failed.length?"FAIL":"PASS_SCOPED_SYNTHETIC_END_TO_END_CONTRACT",run_scope:"synthetic-only; in-memory; zero external I/O",runtime_integration_claim:false,cases_total:out.length,cases_passed:out.length-failed.length,cases_failed:failed.length,assertions_total:total,assertions_passed:passed,assertions_failed:total-passed,results:out,limitations:["Explicit subset mapper based on T-396 contract documentation plus exact T-399 projection helper; not a physical 49-column mapping.","Synthetic rows/identity bindings only; no Sheet, CRM, Qdrant, HTTP, caller/sender, or Product Indexer access.","Duplicate Customer_State headers remain unresolved and cause fail-closed block.","Recent-turn completion and delivery evidence requirements remain proposed until source/receipt contract is approved."]}}];
