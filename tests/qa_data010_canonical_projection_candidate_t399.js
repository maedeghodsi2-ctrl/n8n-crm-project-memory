// Exact Code node source from T-399 / Execution 3253. Synthetic-only; no external I/O.
const CONTRACT = "crm.customer-context/1.0.0";
const CASES = [];
let assertionTotal = 0;

function own(o,k) { return o != null && Object.prototype.hasOwnProperty.call(o,k); }
function str(v) { return (typeof v === "string" || typeof v === "number") ? String(v).trim() : ""; }
function unique(a) { return [...new Set(a.filter(v => typeof v === "string" && v.trim() !== ""))]; }
function reject(status, code, detail) {
  return { contract_version:CONTRACT, adapter_status:status,
    error:{code,detail:detail || code}, scope:null, Current_Inbound:null,
    Customer_Context:null, Provenance:[], Source_Refs:[], Warnings:[],
    Diagnostics:[code] };
}
function readTyped(present, raw, type) {
  if (!present) return {state:"missing",value:undefined};
  if (raw === null) return {state:"null",value:null};
  if (typeof raw === "string") {
    if (raw === "") return {state:"empty_string",value:""};
    if (/^(none|null|unknown|n\/a|na)$/i.test(raw.trim())) return {state:"literal_sentinel",value:raw};
    if (type === "text") return {state:"value",value:raw};
    if (type === "object" || type === "array") {
      let parsed;
      try { parsed = JSON.parse(raw); } catch { return {state:"parse_error",value:undefined}; }
      const good = type === "array" ? Array.isArray(parsed) :
        parsed !== null && typeof parsed === "object" && !Array.isArray(parsed);
      return good ? {state:type === "array" ? "parsed_array" : "parsed_object",value:parsed} :
        {state:"type_mismatch",value:undefined};
    }
    if (type === "boolean") return {state:"type_mismatch",value:undefined};
    if (type === "number") return {state:"type_mismatch",value:undefined};
  }
  if (type === "object") {
    return raw !== null && typeof raw === "object" && !Array.isArray(raw) ?
      {state:"object",value:raw} : {state:"type_mismatch",value:undefined};
  }
  if (type === "array") return Array.isArray(raw) ? {state:"array",value:raw} : {state:"type_mismatch",value:undefined};
  if (type === "boolean") return typeof raw === "boolean" ? {state:"boolean",value:raw} : {state:"type_mismatch",value:undefined};
  if (type === "number") return typeof raw === "number" && Number.isFinite(raw) ? {state:"number",value:raw} : {state:"type_mismatch",value:undefined};
  return {state:"value",value:raw};
}
function valueFor(row,key,type,fallback,warnings) {
  const parsed = readTyped(own(row,key), row[key], type);
  if (parsed.state === "parse_error" || parsed.state === "type_mismatch") warnings.push("FIELD_CONTRACT_ERROR:"+key+":"+parsed.state);
  const allowed = ["value","object","array","boolean","number","parsed_object","parsed_array"];
  return {value:allowed.includes(parsed.state) ? parsed.value : fallback, state:parsed.state};
}
function identityKeyMatches(binding, scope) {
  return str(binding.Business_ID) === scope.Business_ID &&
    str(binding.Channel).toLowerCase() === scope.Channel.toLowerCase() &&
    str(binding.Channel_Account_ID) === scope.Channel_Account_ID &&
    str(binding.Platform_User_ID) === scope.Platform_User_ID &&
    String(binding.Status || binding.status || "").toLowerCase() === "active";
}
function confirmedReceipt(row) {
  return row && row.Delivery_Receipt_Confirmed === true && str(row.Delivery_Receipt_ID) !== "";
}
function dateKey(row) {
  const raw = row && (row.Created_At || row.Last_Message_At);
  const millis = raw ? Date.parse(String(raw)) : NaN;
  return Number.isFinite(millis) ? millis : null;
}
function adapt(payload) {
  const request = payload && payload.request || {};
  const suppliedScope = request.scope || {};
  const scope = {
    Business_ID:str(suppliedScope.Business_ID),
    Channel:str(suppliedScope.Channel),
    Channel_Account_ID:str(suppliedScope.Channel_Account_ID),
    Platform_User_ID:str(suppliedScope.Platform_User_ID)
  };
  if (!scope.Business_ID) return reject("REJECTED_MISSING_BUSINESS","BUSINESS_ID_REQUIRED");
  if (!scope.Channel || !scope.Channel_Account_ID || !scope.Platform_User_ID)
    return reject("REJECTED_MISSING_CUSTOMER","IDENTITY_SCOPE_INCOMPLETE");
  const inbound = request.Current_Inbound;
  if (!inbound || !str(inbound.Turn_ID) || !str(inbound.Inbound_Message_ID) || !str(inbound.Customer_Message))
    return reject("INVALID_INPUT","CURRENT_INBOUND_INCOMPLETE");
  const bindingRows = Array.isArray(payload.identityBindings) ? payload.identityBindings : [];
  const bindings = bindingRows.filter(b => identityKeyMatches(b,scope));
  if (bindings.length === 0) return reject("REJECTED_MISSING_CUSTOMER","CANONICAL_CUSTOMER_BINDING_NOT_FOUND");
  if (bindings.length > 1) return reject("REJECTED_AMBIGUOUS","CANONICAL_CUSTOMER_BINDING_AMBIGUOUS");
  const binding = bindings[0];
  const customerId = str(binding.Customer_ID);
  if (!customerId) return reject("REJECTED_MISSING_CUSTOMER","CANONICAL_CUSTOMER_ID_MISSING");

  const sourceRows = Array.isArray(payload.sourceRows) ? payload.sourceRows : [];
  const businessVals = sourceRows.map(row => {
    const raw = own(row,"Business_ID") ? row.Business_ID : row.business_id;
    return raw === undefined || raw === null || str(raw) === "" ? null : str(raw);
  });
  const hasBusiness = businessVals.some(v => v !== null);
  const hasMissingBusiness = businessVals.some(v => v === null);
  if (hasBusiness && hasMissingBusiness)
    return reject("REJECTED_SCOPE_MISMATCH","MIXED_BUSINESS_SCOPE_ROWS");
  let scopedRows = [];
  const warnings = [];
  if (hasBusiness) {
    scopedRows = sourceRows.filter((row,i) => businessVals[i] === scope.Business_ID);
  } else {
    const sb = payload.sourceBinding || {};
    if (!(sb.scope === "single_business" && sb.singleBusinessConfirmed === true && str(sb.businessId) === scope.Business_ID))
      return reject("REJECTED_SCOPE_MISMATCH","LEGACY_SOURCE_SCOPE_UNVERIFIABLE");
    scopedRows = sourceRows.slice();
    warnings.push("SOURCE_SCOPE_FROM_CONFIRMED_SINGLE_BUSINESS_BINDING");
  }
  const userRows = scopedRows.filter(row => {
    const nativeId = own(row,"Platform_User_ID") ? row.Platform_User_ID : row.User_ID;
    return str(nativeId) !== "" && str(nativeId) === scope.Platform_User_ID;
  });
  const conflictingCustomerRow = userRows.find(row => own(row,"Customer_ID") && str(row.Customer_ID) !== "" && str(row.Customer_ID) !== customerId);
  if (conflictingCustomerRow) return reject("REJECTED_SCOPE_MISMATCH","SOURCE_CUSTOMER_ID_CONFLICTS_WITH_BINDING");
  const ordered = userRows.slice().sort((a,b) => {
    const ta = dateKey(a), tb = dateKey(b);
    if (ta !== null && tb !== null && ta !== tb) return ta-tb;
    if (ta === null && tb !== null) return -1;
    if (ta !== null && tb === null) return 1;
    return str(a.Turn_ID).localeCompare(str(b.Turn_ID));
  });
  const latest = ordered.length ? ordered[ordered.length-1] : {};
  const sourceType = str(payload.sourceType || "CRM_Final_legacy_flat");
  const isStateSource = sourceType === "Customer_State";
  const duplicateNames = Array.isArray(payload.unresolvedDuplicateHeaders) ? payload.unresolvedDuplicateHeaders : [];
  const mappingFields = ["Conversation_Summary","Memory_Summary","Customer_Insights","Last_Message_At","Last_Response_At","Processing_Status","Response_Status","Memory_Version","Updated_At"];
  if (isStateSource && mappingFields.some(k => duplicateNames.includes(k)))
    return reject("BLOCKED_AMBIGUOUS_HEADER","SOURCE_HAS_UNRESOLVED_DUPLICATE_HEADER");

  const currentTurnId = str(inbound.Turn_ID), currentMessageId = str(inbound.Inbound_Message_ID);
  const eligible = ordered.filter(row => {
    const ids = [str(row.Turn_ID),str(row.Inbound_Message_ID)].filter(Boolean);
    if (ids.includes(currentTurnId) || ids.includes(currentMessageId)) return false;
    if (!str(row.Customer_Message) || !str(row.Assistant_Response)) return false;
    return confirmedReceipt(row);
  });
  const recentRows = eligible.slice(-5);
  const recentItems = recentRows.map(row => ({
    turn_id: row.Turn_ID ?? null,
    inbound_message_id: row.Inbound_Message_ID ?? null,
    customer_message: row.Customer_Message,
    assistant_response: row.Assistant_Response,
    created_at: row.Created_At ?? row.Last_Message_At ?? null,
    delivery_status:"confirmed",
    source_refs: Array.isArray(row.Source_Refs) ? unique(row.Source_Refs) : (str(row.Source_Ref) ? [str(row.Source_Ref)] : [])
  }));
  if (!ordered.length) warnings.push("NO_LEGACY_HISTORY_FOR_RESOLVED_CUSTOMER");
  if (ordered.some(row => str(row.Assistant_Response) && !confirmedReceipt(row)))
    warnings.push("LEGACY_REPLY_WITHOUT_DELIVERY_RECEIPT_EXCLUDED_FROM_RECENT_TURNS");
  if (!own(latest,"Facts")) warnings.push("FACTS_MISSING_NOT_INFERRED_FROM_INSIGHTS");
  if (!own(latest,"Preferences_Evidence_Class") || !str(latest.Preferences_Evidence_Class))
    warnings.push("PREFERENCE_EXPLICITNESS_UNKNOWN");
  if (eligible.length > recentRows.length) warnings.push("RECENT_TURNS_CAPPED_AT_FIVE");

  const profile = {};
  if (own(latest,"User_Profile") && latest.User_Profile !== null && latest.User_Profile !== "") profile.summary = latest.User_Profile;
  for (const k of ["Age","Gender","City"]) {
    if (own(latest,k) && latest[k] !== null && latest[k] !== "") profile[k.toLowerCase()] = latest[k];
  }
  const facts = valueFor(latest,"Facts","object",{},warnings);
  const preferences = valueFor(latest,"Preferences","object",{},warnings);
  const needs = valueFor(latest,"Needs","array",[],warnings);
  const painPoints = valueFor(latest,"Pain_Points","array",[],warnings);
  const complaints = valueFor(latest,"Complaints","object",{},warnings);
  const currentStateRaw = valueFor(latest,"Current_State","object",{},warnings);
  const currentState = Object.keys(currentStateRaw.value).length ? currentStateRaw.value : {
    intent:latest.Intent ?? null, customer_stage:latest.Customer_Stage ?? null,
    interest_level:latest.Interest_Level ?? null, objection:latest.Objection ?? null,
    satisfaction_level:latest.Satisfaction_Level ?? null, complaint_status:latest.Complaint_Status ?? null
  };
  const openQuestions = valueFor(latest,"Open_Questions","array",[],warnings);
  const prioritySignals = valueFor(latest,"Priority_Signals","object",{},warnings);
  const buyingSignals = valueFor(latest,"Buying_Signals","array",[],warnings);
  const riskFlags = valueFor(latest,"Risk_Flags","array",[],warnings);
  const automationState = valueFor(latest,"Automation_State","object",{},warnings);
  const confirmed = confirmedReceipt(latest);
  const deliveryStatus = confirmed ? "confirmed" : (str(latest.Assistant_Response) ? "unknown_legacy" : "not_attempted");
  const optOut = own(latest,"Opt_Out") && typeof latest.Opt_Out === "boolean" ? latest.Opt_Out : null;
  if (own(latest,"Opt_Out") && latest.Opt_Out !== null && typeof latest.Opt_Out !== "boolean")
    warnings.push("OPT_OUT_TYPE_NOT_BOOLEAN_FAIL_SAFE_UNKNOWN");
  const effectiveLastResponseAt = confirmed ? (latest.Delivery_Receipt_At ?? latest.Last_Response_At ?? null) : null;
  const selectedRefs = unique([
    ...(Array.isArray(latest.Source_Refs) ? latest.Source_Refs : []),
    ...(str(latest.Source_Ref) ? [str(latest.Source_Ref)] : []),
    ...recentRows.flatMap(row => [
      ...(Array.isArray(row.Source_Refs) ? row.Source_Refs : []),
      ...(str(row.Source_Ref) ? [str(row.Source_Ref)] : [])
    ])
  ]);
  const sourceRefs = unique([...selectedRefs,...(str(inbound.Source_Ref)?[str(inbound.Source_Ref)]:[])]);
  const provenance = [];
  function addProv(field, parsed, row=latest, evidenceClass="unknown") {
    const validClass = ["explicit","derived","inferred","unknown"].includes(evidenceClass) ? evidenceClass : "unknown";
    const rowRef = str(row.Source_Ref);
    const refs = Array.isArray(row.Source_Refs) ? unique(row.Source_Refs) : (rowRef ? [rowRef] : []);
    provenance.push({
      field_path:"Customer_Context."+field,
      evidence_class:validClass,
      status:["current","stale","superseded","resolved"].includes(str(row[field+"_Status"])) ? str(row[field+"_Status"]) : "current",
      source_refs:refs,
      source_turn_id:row.Turn_ID ?? null,
      observed_at:row.Created_At ?? row.Last_Message_At ?? null,
      confidence:null,
      source_state:parsed.state,
      type_contract:parsed.type || null
    });
  }
  addProv("Facts",{...facts,type:"object"},latest,str(latest.Facts_Evidence_Class));
  addProv("Preferences",{...preferences,type:"object"},latest,str(latest.Preferences_Evidence_Class));
  addProv("Needs",{...needs,type:"array"});
  addProv("Current_State",{state:own(latest,"Current_State")?"present":"derived_from_explicit_columns",type:"object"});
  addProv("Conversation_Summary",readTyped(own(latest,"Conversation_Summary"),latest.Conversation_Summary,"text"),latest,"unknown");
  addProv("Memory_Summary",readTyped(own(latest,"Memory_Summary"),latest.Memory_Summary,"text"),latest,"unknown");
  if (own(inbound,"Source_Ref") && str(inbound.Source_Ref))
    provenance.push({field_path:"Current_Inbound.Customer_Message",evidence_class:"explicit",status:"current",source_refs:[str(inbound.Source_Ref)],source_turn_id:currentTurnId,observed_at:inbound.Received_At ?? null,confidence:null,source_state:"value",type_contract:"text"});

  const context = {
    Profile:profile,
    Facts:facts.value,
    Preferences:preferences.value,
    Needs:needs.value,
    Pain_Points:painPoints.value,
    Complaints:complaints.value,
    Current_State:currentState,
    Purchase_History:{
      source_type:"legacy_snapshot",authoritative:false,
      purchase_count:latest.Purchase_Count ?? null,
      last_purchase_date:latest.Last_Purchase_Date ?? null,
      last_purchase:latest.Last_Purchase ?? null,
      favorite_products:valueFor(latest,"Favorite_Products","array",[],warnings).value,
      favorite_categories:valueFor(latest,"Favorite_Categories","array",[],warnings).value
    },
    Service_History:{
      source_type:"legacy_snapshot",authoritative:false,
      service_count:latest.Service_Count ?? null,
      last_service_date:latest.Last_Service_Date ?? null,
      last_service:latest.Last_Service ?? null,
      frequent_services:valueFor(latest,"Frequent_Services","array",[],warnings).value
    },
    Active_Cases:[],
    Recent_Turns:{max_turns:5,items:recentItems},
    Conversation_Summary:typeof latest.Conversation_Summary==="string"?latest.Conversation_Summary:"",
    Memory_Summary:typeof latest.Memory_Summary==="string"?latest.Memory_Summary:"",
    Customer_Insights:typeof latest.Customer_Insights==="string"?latest.Customer_Insights:"",
    Open_Questions:openQuestions.value,
    Priority_Signals:prioritySignals.value,
    Buying_Signals:buyingSignals.value,
    Risk_Flags:riskFlags.value,
    Automation_State:automationState.value,
    Last_Message_At:latest.Last_Message_At ?? latest.Created_At ?? null,
    Last_Response_At:effectiveLastResponseAt,
    Memory_Version:typeof latest.Memory_Version==="number"?latest.Memory_Version:null,
    Processing_Status:latest.Processing_Status ?? null,
    Response_Status:latest.Response_Status ?? null,
    Legacy_Response_Status:latest.Response_Status ?? null,
    Delivery_Status:deliveryStatus,
    Opt_Out:optOut,
    Contact_Preference:latest.Contact_Preference ?? null
  };
  const envelope = {
    contract_version:CONTRACT,
    adapter_status:warnings.length ? "ACCEPTED_WITH_WARNINGS" : "ACCEPTED",
    error:null,
    scope:{
      Business_ID:scope.Business_ID,Customer_ID:customerId,Channel:scope.Channel,
      Channel_Account_ID:scope.Channel_Account_ID,Platform_User_ID:scope.Platform_User_ID,
      Identity_Binding_ID:binding.Identity_Binding_ID ?? null,
      Binding_Type:binding.Binding_Type ?? "EXPLICIT_ACTIVE_IDENTITY_MAP",
      Binding_Provenance:Array.isArray(binding.Binding_Provenance)?binding.Binding_Provenance:[]
    },
    Current_Inbound:{
      Turn_ID:currentTurnId,Inbound_Message_ID:currentMessageId,
      Conversation_ID:inbound.Conversation_ID ?? null,
      Customer_Message:inbound.Customer_Message,
      Received_At:inbound.Received_At ?? null,
      Source_Ref:inbound.Source_Ref ?? null
    },
    Customer_Context:context,
    Provenance:provenance,
    Source_Refs:sourceRefs,
    Warnings:unique(warnings),
    Diagnostics:unique(warnings.map(w => w.split(":")[0]))
  };
  return envelope;
}
function projectCompatibility(envelope) {
  if (!envelope || !String(envelope.adapter_status).startsWith("ACCEPTED") || !envelope.Customer_Context || !envelope.scope || !envelope.Current_Inbound)
    return null;
  const c = envelope.Customer_Context, s = envelope.scope, i = envelope.Current_Inbound;
  const snakeTurns = (c.Recent_Turns.items || []).map(t => ({
    turn_id:t.turn_id, inbound_message_id:t.inbound_message_id,
    customer_message:t.customer_message, assistant_response:t.assistant_response,
    created_at:t.created_at, delivery_status:t.delivery_status, source_refs:t.source_refs
  }));
  return {
    business_id:s.Business_ID,
    User_ID:s.Platform_User_ID,
    Current_User_ID:s.Platform_User_ID,
    Customer_ID:s.Customer_ID,
    Channel:s.Channel,Channel_Account_ID:s.Channel_Account_ID,
    Current_User_Message:i.Customer_Message,
    User_Message:i.Customer_Message,
    Current_Turn_ID:i.Turn_ID,
    Current_Inbound_Message_ID:i.Inbound_Message_ID,
    Conversation_ID:i.Conversation_ID,
    Current_User_Profile:c.Profile.summary ?? null,
    User_Profile:c.Profile.summary ?? null,
    Profile:c.Profile,Facts:c.Facts,Preferences:c.Preferences,Needs:c.Needs,
    Pain_Points:c.Pain_Points,Complaints:c.Complaints,Current_State:c.Current_State,
    Purchase_History:c.Purchase_History,Service_History:c.Service_History,Active_Cases:c.Active_Cases,
    Recent_Turns:{items:snakeTurns,max_turns:5},
    Conversation_Summary:c.Conversation_Summary,Memory_Summary:c.Memory_Summary,
    Customer_Insights:c.Customer_Insights,Open_Questions:c.Open_Questions,
    Priority_Signals:c.Priority_Signals,Buying_Signals:c.Buying_Signals,Risk_Flags:c.Risk_Flags,
    Automation_State:c.Automation_State,Last_Message_At:c.Last_Message_At,
    Last_Response_At:c.Last_Response_At,Memory_Version:c.Memory_Version,
    Processing_Status:c.Processing_Status,Response_Status:c.Response_Status,
    Delivery_Status:c.Delivery_Status,Legacy_Response_Status:c.Legacy_Response_Status,
    Opt_Out:c.Opt_Out,Contact_Preference:c.Contact_Preference,
    Context_Provenance:envelope.Provenance,Context_Source_Refs:envelope.Source_Refs
  };
}
function fixtureRow(overrides) {
  return {
    User_ID:"1001",Turn_ID:"T001",Inbound_Message_ID:"M001",
    Created_At:"2026-10-01T10:00:00+03:30",Last_Message_At:"2026-10-01T10:00:00+03:30",
    Customer_Message:"کیفیت برایم مهم است",Assistant_Response:"متوجه شدم.",
    Delivery_Receipt_Confirmed:true,Delivery_Receipt_ID:"ACK001",
    Delivery_Receipt_At:"2026-10-01T10:01:00+03:30",
    Source_Ref:"CRM_SYN_ROW_001",User_Profile:"مشتری نمونه",
    Preferences:'{"quality":"high"}',Needs:'["کیفیت بالا"]',
    Pain_Points:'["نگرانی از کیفیت"]',Complaints:"{}",
    Conversation_Summary:"دو گزینهٔ مصنوعی در حال مقایسه‌اند.",
    Memory_Summary:"کیفیت برای مشتری مهم است.",
    Customer_Insights:"احتمالاً به برند X علاقه دارد.",
    Purchase_Count:1,Last_Purchase_Date:"2026-09-01",Last_Purchase:"روغن نمونه",
    Favorite_Products:'["روغن نمونه"]',Favorite_Categories:'["روغن موتور"]',
    Service_Count:2,Last_Service_Date:"2026-09-18",Last_Service:"تعویض روغن",
    Frequent_Services:'["تعویض روغن"]',Memory_Version:2,
    Processing_Status:"complete",Response_Status:"sent",Opt_Out:false,
    ...(overrides || {})
  };
}
function fixtureRowWithout(keys, overrides) {
  const row = fixtureRow(overrides);
  for (const key of keys) delete row[key];
  return row;
}
function binding(overrides) {
  return {
    Business_ID:"A001",Channel:"bale",Channel_Account_ID:"acct-A001",
    Platform_User_ID:"1001",Customer_ID:"CUST_A001",Identity_Binding_ID:"BIND_SYN_A001",
    Binding_Type:"EXPLICIT_ACTIVE_IDENTITY_MAP",Binding_Provenance:["SYNTHETIC_FIXTURE"],
    Status:"active",...(overrides || {})
  };
}
function inbound(overrides) {
  return {Turn_ID:"T_CURRENT",Inbound_Message_ID:"MSG_CURRENT",Conversation_ID:"CONV_SYN_1",
    Customer_Message:"قیمت گزینهٔ دوم چقدر است؟",Received_At:"2026-10-01T10:05:00+03:30",
    Source_Ref:"INBOUND_SYN_1",...(overrides || {})};
}
function payload(opts) {
  opts = opts || {};
  return {
    sourceType:opts.sourceType || "CRM_Final_legacy_flat",
    request:{scope:opts.scope || {Business_ID:"A001",Channel:"bale",Channel_Account_ID:"acct-A001",Platform_User_ID:"1001"},Current_Inbound:opts.inbound || inbound()},
    identityBindings:opts.identityBindings === undefined ? [binding()] : opts.identityBindings,
    sourceRows:opts.sourceRows === undefined ? [fixtureRow()] : opts.sourceRows,
    sourceBinding:opts.sourceBinding === undefined ? {scope:"single_business",businessId:"A001",singleBusinessConfirmed:true} : opts.sourceBinding,
    unresolvedDuplicateHeaders:opts.unresolvedDuplicateHeaders || []
  };
}
function addCase(name, opts, checkFns) {
  const env = adapt(payload(opts));
  const projection = projectCompatibility(env);
  const failed = [], checks = [];
  for (const check of checkFns) {
    const passed = Boolean(check.test(env,projection));
    checks.push({name:check.name,status:passed?"PASS":"FAIL"});
    if (!passed) failed.push(check.name);
  }
  assertionTotal += checks.length;
  CASES.push({case:name,status:failed.length?"FAIL":"PASS",assertions:checks.length,failed_checks:failed,
    adapter_status:env.adapter_status,error_code:env.error && env.error.code,
    canonical_context_present:env.Customer_Context !== null,
    projected_context_present:projection !== null,
    warnings:env.Warnings || []});
}

addCase("01_valid_legacy_row_to_canonical_envelope",{},[
 {name:"versioned accepted envelope",test:e=>e.contract_version===CONTRACT&&String(e.adapter_status).startsWith("ACCEPTED")},
 {name:"scope keeps canonical and platform IDs separate",test:e=>e.scope.Customer_ID==="CUST_A001"&&e.scope.Platform_User_ID==="1001"&&e.scope.Customer_ID!=="1001"},
 {name:"legacy fields parsed by declared type",test:e=>e.Customer_Context.Preferences.quality==="high"&&e.Customer_Context.Needs[0]==="کیفیت بالا"},
 {name:"legacy snapshots explicitly non-authoritative",test:e=>e.Customer_Context.Purchase_History.authoritative===false&&e.Customer_Context.Service_History.authoritative===false},
 {name:"receipt required for confirmed delivery",test:e=>e.Customer_Context.Delivery_Status==="confirmed"&&e.Customer_Context.Last_Response_At===fixtureRow().Delivery_Receipt_At}
]);
addCase("02_missing_business_rejected_without_context",{scope:{Business_ID:"",Channel:"bale",Channel_Account_ID:"acct-A001",Platform_User_ID:"1001"}},[
 {name:"missing business status",test:e=>e.adapter_status==="REJECTED_MISSING_BUSINESS"},
 {name:"reject envelope is non-consumable",test:e=>e.scope===null&&e.Current_Inbound===null&&e.Customer_Context===null}
]);
addCase("03_identity_binding_missing_never_aliases_User_ID_to_Customer_ID",{identityBindings:[]},[
 {name:"missing binding rejects",test:e=>e.adapter_status==="REJECTED_MISSING_CUSTOMER"},
 {name:"missing binding returns no context",test:e=>e.Customer_Context===null&&e.scope===null}
]);
addCase("04_ambiguous_identity_binding_fails_closed",{identityBindings:[binding(),binding({Identity_Binding_ID:"BIND_DUP"})]},[
 {name:"duplicate active bindings reject",test:e=>e.adapter_status==="REJECTED_AMBIGUOUS"},
 {name:"ambiguous mapping has no context",test:e=>e.Customer_Context===null}
]);
addCase("05_same_platform_ID_in_two_businesses_stays_isolated",{
 scope:{Business_ID:"B002",Channel:"bale",Channel_Account_ID:"acct-B002",Platform_User_ID:"1001"},
 identityBindings:[binding(),binding({Business_ID:"B002",Channel_Account_ID:"acct-B002",Customer_ID:"CUST_B002",Identity_Binding_ID:"BIND_B",Binding_Provenance:["SYNTHETIC_FIXTURE"]})],
 sourceRows:[
   fixtureRow({Business_ID:"A001",Memory_Summary:"MEMORY_A",Source_Ref:"CRM_A"}),
   fixtureRow({Business_ID:"B002",Memory_Summary:"MEMORY_B",Source_Ref:"CRM_B"})
 ]},[
 {name:"business B resolved",test:e=>e.scope?.Business_ID==="B002"&&e.scope?.Customer_ID==="CUST_B002"},
 {name:"business A state not leaked",test:e=>e.Customer_Context?.Memory_Summary==="MEMORY_B"&&!e.Source_Refs.includes("CRM_A")},
 {name:"platform ID is not global identity",test:e=>e.scope?.Customer_ID!=="1001"}
]);
addCase("06_mixed_business_scoped_and_unscoped_rows_rejected",{
 sourceRows:[fixtureRow({Business_ID:"A001"}),fixtureRow({Business_ID:undefined,Turn_ID:"T002",Source_Ref:"CRM_UNSCOPED"})]
},[
 {name:"mixed source scope rejected",test:e=>e.adapter_status==="REJECTED_SCOPE_MISMATCH"&&e.error?.code==="MIXED_BUSINESS_SCOPE_ROWS"},
 {name:"no context returned after scope rejection",test:e=>e.Customer_Context===null}
]);
addCase("07_current_inbound_excluded_by_either_stable_ID",{
 sourceRows:[
   fixtureRow({Turn_ID:"T_CURRENT",Inbound_Message_ID:"OLD_MSG",Source_Ref:"OLD_BY_TURN"}),
   fixtureRow({Turn_ID:"T_OLD",Inbound_Message_ID:"MSG_CURRENT",Source_Ref:"OLD_BY_MESSAGE"}),
   fixtureRow({Turn_ID:"T_PRIOR",Inbound_Message_ID:"MSG_PRIOR",Source_Ref:"PRIOR",Created_At:"2026-09-29T10:00:00Z"})
 ]
},[
 {name:"matching turn and message rows excluded",test:e=>e.Customer_Context?.Recent_Turns.items.length===1&&e.Customer_Context.Recent_Turns.items[0].turn_id==="T_PRIOR"},
 {name:"current inbound preserved in its own slot",test:e=>e.Current_Inbound.Turn_ID==="T_CURRENT"&&e.Current_Inbound.Inbound_Message_ID==="MSG_CURRENT"},
 {name:"recent IDs retained",test:e=>e.Customer_Context?.Recent_Turns.items[0].inbound_message_id==="MSG_PRIOR"}
]);
const historyRows=[];
for(let i=1;i<=7;i++){
 const day=String(i).padStart(2,"0");
 historyRows.push(fixtureRow({Turn_ID:"T"+day,Inbound_Message_ID:"M"+day,Source_Ref:"ROW_"+day,
   Created_At:"2026-10-"+day+"T10:00:00Z",Last_Message_At:"2026-10-"+day+"T10:00:00Z",
   Customer_Message:"پرسش "+i,Assistant_Response:"پاسخ "+i,Delivery_Receipt_Confirmed:true,
   Delivery_Receipt_ID:"ACK_"+day,Delivery_Receipt_At:"2026-10-"+day+"T10:01:00Z"}));
}
historyRows.push(fixtureRow({Turn_ID:"T08",Inbound_Message_ID:"M08",Created_At:"2026-10-08T10:00:00Z",
  Customer_Message:"بدون پاسخ",Assistant_Response:"",Delivery_Receipt_Confirmed:false,Delivery_Receipt_ID:"",Source_Ref:"INCOMPLETE"}));
historyRows.push(fixtureRow({Turn_ID:"T09",Inbound_Message_ID:"M09",Created_At:"2026-10-09T10:00:00Z",
  Customer_Message:"پاسخ بدون تأیید تحویل",Assistant_Response:"متن پاسخ",Delivery_Receipt_Confirmed:false,Delivery_Receipt_ID:"",Source_Ref:"NO_ACK"}));
addCase("08_five_real_completed_receipt_confirmed_turns",{
 sourceRows:historyRows,inbound:inbound({Turn_ID:"T_CURRENT_99",Inbound_Message_ID:"M_CURRENT_99"})
},[
 {name:"recent window capped at five",test:e=>e.Customer_Context?.Recent_Turns.max_turns===5&&e.Customer_Context.Recent_Turns.items.length===5},
 {name:"latest five confirmed exchanges only",test:e=>e.Customer_Context?.Recent_Turns.items.map(t=>t.turn_id).join(",")==="T03,T04,T05,T06,T07"},
 {name:"no incomplete or unconfirmed reply in recent turns",test:e=>e.Customer_Context?.Recent_Turns.items.every(t=>t.turn_id!=="T08"&&t.turn_id!=="T09"&&t.delivery_status==="confirmed")},
 {name:"source references trace to rows",test:e=>e.Source_Refs.includes("ROW_03")&&e.Source_Refs.includes("ROW_07")&&!e.Source_Refs.includes("INCOMPLETE")}
]);
addCase("09_incomplete_turn_has_no_recent_history",{
 sourceRows:[fixtureRow({Customer_Message:"پیام بدون پاسخ",Assistant_Response:"",Delivery_Receipt_Confirmed:false,Delivery_Receipt_ID:"",Turn_ID:"ONLY",Inbound_Message_ID:"ONLY_MSG"})]
},[
 {name:"recent window empty",test:e=>e.Customer_Context?.Recent_Turns.items.length===0},
 {name:"no delivery inferred",test:e=>e.Customer_Context?.Delivery_Status==="not_attempted"&&e.Customer_Context.Last_Response_At===null}
]);
addCase("10_facts_are_not_inferred_from_customer_insights",{
 sourceRows:[fixtureRowWithout(["Facts"],{Customer_Insights:"احتمالاً خودرو مدل X دارد"})]
},[
 {name:"missing Facts stays empty",test:e=>Object.keys(e.Customer_Context?.Facts||{}).length===0},
 {name:"insight stays separate",test:e=>e.Customer_Context?.Customer_Insights==="احتمالاً خودرو مدل X دارد"},
 {name:"diagnostic notes missing Facts",test:e=>e.Warnings.includes("FACTS_MISSING_NOT_INFERRED_FROM_INSIGHTS")}
]);
addCase("11_preference_explicitness_unknown_without_provenance",{},[
 {name:"preference data preserved",test:e=>e.Customer_Context?.Preferences.quality==="high"},
 {name:"preference provenance explicitly unknown",test:e=>e.Provenance.some(p=>p.field_path==="Customer_Context.Preferences"&&p.evidence_class==="unknown")},
 {name:"no false explicit claim",test:e=>e.Warnings.includes("PREFERENCE_EXPLICITNESS_UNKNOWN")}
]);
addCase("12_purchase_and_service_snapshots_not_event_truth",{},[
 {name:"purchase snapshot not authoritative",test:e=>e.Customer_Context?.Purchase_History.source_type==="legacy_snapshot"&&e.Customer_Context.Purchase_History.authoritative===false},
 {name:"service snapshot not authoritative",test:e=>e.Customer_Context?.Service_History.source_type==="legacy_snapshot"&&e.Customer_Context.Service_History.authoritative===false}
]);
addCase("13_field_states_missing_null_empty_sentinel_zero_false_separate",{
 sourceRows:[fixtureRowWithout(["Facts"],{Preferences:null,Needs:"",Pain_Points:"unknown",Memory_Version:0,Opt_Out:false})]
},[
 {name:"missing Facts state recorded",test:e=>e.Provenance.some(p=>p.field_path==="Customer_Context.Facts"&&p.source_state==="missing")},
 {name:"null preference state recorded",test:e=>e.Provenance.some(p=>p.field_path==="Customer_Context.Preferences"&&p.source_state==="null")},
 {name:"empty and sentinel states do not collapse",test:e=>readTyped(true,"","array").state==="empty_string"&&readTyped(true,"unknown","array").state==="literal_sentinel"},
 {name:"numeric zero preserved",test:e=>e.Customer_Context?.Memory_Version===0},
 {name:"boolean false Opt_Out preserved",test:e=>e.Customer_Context?.Opt_Out===false}
]);
addCase("14_declared_JSON_type_vs_ordinary_text",{
 sourceRows:[fixtureRow({Facts:"not-json",Customer_Insights:"Ordinary report text containing the word JSON"})]
},[
 {name:"malformed declared object is not silently accepted",test:e=>e.Warnings.includes("FIELD_CONTRACT_ERROR:Facts:parse_error")},
 {name:"malformed field does not fabricate Facts",test:e=>Object.keys(e.Customer_Context?.Facts||{}).length===0},
 {name:"ordinary text stays ordinary text",test:e=>e.Customer_Context?.Customer_Insights==="Ordinary report text containing the word JSON"},
 {name:"source parse state survives in provenance",test:e=>e.Provenance.some(p=>p.field_path==="Customer_Context.Facts"&&p.source_state==="parse_error")}
]);
addCase("15_compatibility_projection_preserves_identity_and_inbound",{},[
 {name:"legacy platform User_ID remains separate",test:(e,p)=>p.User_ID==="1001"&&p.Customer_ID==="CUST_A001"&&p.User_ID!==p.Customer_ID},
 {name:"scope and current IDs passed to builder projection",test:(e,p)=>p.business_id==="A001"&&p.Current_User_ID==="1001"&&p.Current_Turn_ID==="T_CURRENT"&&p.Current_Inbound_Message_ID==="MSG_CURRENT"},
 {name:"expected recent turns wrapper and five cap",test:(e,p)=>p.Recent_Turns.max_turns===5&&Array.isArray(p.Recent_Turns.items)},
 {name:"provenance survives projection boundary",test:(e,p)=>Array.isArray(p.Context_Provenance)&&p.Context_Provenance.length>0}
]);
addCase("16_customer_ID_is_not_a_platform_ID_alias",{
 sourceRows:[fixtureRow({User_ID:"different-platform-user",Customer_ID:"1001",Source_Ref:"SHOULD_NOT_MATCH"})]
},[
 {name:"canonical ID value does not match platform identity",test:e=>e.Customer_Context?.Memory_Summary===""&&e.Warnings.includes("NO_LEGACY_HISTORY_FOR_RESOLVED_CUSTOMER")},
 {name:"mismatched row not included as source evidence",test:e=>!e.Source_Refs.includes("SHOULD_NOT_MATCH")}
]);
addCase("17_no_history_is_accepted_with_explicit_warning",{
 sourceRows:[]
},[
 {name:"identity-valid new/no-history context remains consumable",test:e=>String(e.adapter_status).startsWith("ACCEPTED")&&e.Customer_Context!==null},
 {name:"empty history is explicit",test:e=>e.Warnings.includes("NO_LEGACY_HISTORY_FOR_RESOLVED_CUSTOMER")&&e.Customer_Context.Recent_Turns.items.length===0}
]);
addCase("18_duplicate_Customer_State_aliases_block_by_source_kind",{
 sourceType:"Customer_State",unresolvedDuplicateHeaders:["Conversation_Summary","Memory_Version"]
},[
 {name:"ambiguous physical source blocked",test:e=>e.adapter_status==="BLOCKED_AMBIGUOUS_HEADER"&&e.error?.code==="SOURCE_HAS_UNRESOLVED_DUPLICATE_HEADER"},
 {name:"blocked source has no context",test:e=>e.Customer_Context===null&&e.scope===null}
]);
addCase("19_source_customer_ID_conflict_with_resolved_binding_rejected",{
 sourceRows:[fixtureRow({Customer_ID:"CUST_OTHER",Source_Ref:"CONFLICT_ROW"})]
},[
 {name:"conflicting canonical customer on matched platform row rejects",test:e=>e.adapter_status==="REJECTED_SCOPE_MISMATCH"&&e.error?.code==="SOURCE_CUSTOMER_ID_CONFLICTS_WITH_BINDING"},
 {name:"no context leaks after source conflict",test:e=>e.Customer_Context===null}
]);
addCase("20_delivery_status_is_not_inferred_from_legacy_sent_text",{
 sourceRows:[fixtureRow({Response_Status:"sent",Delivery_Receipt_Confirmed:false,Delivery_Receipt_ID:"",Delivery_Receipt_At:undefined})]
},[
 {name:"legacy Response_Status retained separately",test:e=>e.Customer_Context?.Legacy_Response_Status==="sent"},
 {name:"delivery remains unknown",test:e=>e.Customer_Context?.Delivery_Status==="unknown_legacy"},
 {name:"Last_Response_At remains null without receipt",test:e=>e.Customer_Context?.Last_Response_At===null},
 {name:"unconfirmed assistant reply excluded from recent turns",test:e=>e.Customer_Context?.Recent_Turns.items.length===0}
]);
addCase("21_source_reference_and_inbound_ref_deduplicated",{
 sourceRows:[fixtureRow({Source_Refs:["CRM_REF_1","CRM_REF_2"],Source_Ref:"CRM_REF_1"})],
 inbound:inbound({Source_Ref:"INBOUND_REF"})
},[
 {name:"source refs deduplicated",test:e=>e.Source_Refs.filter(r=>r==="CRM_REF_1").length===1},
 {name:"input source refs included only when supplied",test:e=>e.Source_Refs.includes("CRM_REF_2")&&e.Source_Refs.includes("INBOUND_REF")}
]);
addCase("22_unresolved_physical_duplicate_not_guessed_for_other_source_fields",{
 sourceType:"Customer_State",unresolvedDuplicateHeaders:["Updated_At"]
},[
 {name:"Updated_At ambiguity blocks instead of guessing",test:e=>e.adapter_status==="BLOCKED_AMBIGUOUS_HEADER"},
 {name:"no partial context available downstream",test:e=>e.Customer_Context===null}
]);

const failures = CASES.filter(c=>c.status!=="PASS");
return [{json:{
  suite:"T-399 DATA-010 Canonical Context Projection Candidate",
  contract_version:CONTRACT,
  evidence_status:failures.length ? "FAIL" : "PASS_SCOPED_N8N_SYNTHETIC_PROJECTION_QA",
  run_scope:"synthetic fixtures only; no external I/O",
  runtime_integration_claim:false,
  cases_total:CASES.length,
  cases_passed:CASES.length-failures.length,
  cases_failed:failures.length,
  assertions_total:assertionTotal,
  results:CASES,
  limitations:[
    "This candidate maps synthetic legacy rows; it does not read the physical CRM_Final or Customer_State tabs.",
    "Identity binding uses explicitly injected synthetic bindings; no operational identity-map source is approved.",
    "Single-business legacy source binding is a test contract, not proof of live-source isolation.",
    "Delivery-confirmed recent turns require a synthetic receipt field; the operational legacy source lacks verified receipt semantics.",
    "Duplicate Customer_State header positions and serialization remain unresolved; the candidate fails closed when such source fields are used.",
    "This does not modify or prove the existing Build Customer Context node or main workflow integration."
  ]
}}];
