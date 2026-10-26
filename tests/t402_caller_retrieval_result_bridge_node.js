// Exact Code node source from T-400 / Execution 3254. Synthetic-only; no external I/O.
const CASE_RESULTS = [];
let assertionCount = 0;

function getOwn(o,k) { return o !== null && typeof o === "object" && Object.prototype.hasOwnProperty.call(o,k); }
function stableKey(row) {
  for (const key of ["Product_ID","Service_ID","id","ID"]) {
    if (getOwn(row,key) && row[key] !== null && String(row[key]).trim() !== "") return key+":"+String(row[key]).trim();
  }
  return "content:"+JSON.stringify(row);
}
function uniqueRows(rows) {
  const seen = new Set(), out = [];
  for (const row of rows) {
    const key = stableKey(row);
    if (!seen.has(key)) { seen.add(key); out.push(row); }
  }
  return out;
}
function normalise(domain, raw) {
  const field = domain === "product" ? "products" : domain === "service" ? "services" : null;
  if (!field) return {status:"invalid_request",error:{code:"UNSUPPORTED_DOMAIN"},rows:[],count:null,warnings:[]};
  if (!raw || typeof raw !== "object" || Array.isArray(raw))
    return {status:"invalid_result_schema",error:{code:"RESULT_NOT_OBJECT"},rows:[],count:null,warnings:[]};

  const executionStatus = String(raw.executionStatus || raw.execution_status || raw.status || "").toLowerCase();
  const failureKind = String(raw.failureKind || raw.failure_kind || raw.errorType || "").toLowerCase();
  const explicitApplicationError = getOwn(raw,"applicationError") && raw.applicationError != null ? raw.applicationError :
    (getOwn(raw,"error") && raw.error != null && typeof raw.error === "object" &&
      (getOwn(raw.error,"code") || raw.error.type === "application") ? raw.error : null);

  if (["transport","timeout","network","connection"].includes(failureKind) || raw.transportError === true ||
      (["error","crashed","timeout","canceled"].includes(executionStatus) && explicitApplicationError === null)) {
    const message = String(raw.message || raw.description || raw.errorMessage || raw.error_message || "Transport or execution failure.");
    return {status:"transport_error",error:{code:"LOOKUP_TRANSPORT_FAILURE",message},rows:[],count:null,warnings:[]};
  }
  if (explicitApplicationError !== null) {
    const error = typeof explicitApplicationError === "string" ?
      {code:"APPLICATION_ERROR",message:explicitApplicationError} :
      {code:String(explicitApplicationError.code || "APPLICATION_ERROR"),
       message:String(explicitApplicationError.message || explicitApplicationError.description || "Application-level lookup error.")};
    return {status:"application_error",error,rows:[],count:null,warnings:[]};
  }
  if (getOwn(raw,"error") && raw.error != null) {
    return {status:"application_error",error:{code:"APPLICATION_ERROR",message:String(raw.error)},rows:[],count:null,warnings:[]};
  }
  if (!getOwn(raw,field)) {
    return {status:"missing_result",error:{code:"REQUIRED_RESULT_ARRAY_MISSING"},rows:[],count:null,warnings:[]};
  }
  if (!Array.isArray(raw[field])) {
    return {status:"invalid_result_schema",error:{code:"REQUIRED_RESULT_FIELD_NOT_ARRAY"},rows:[],count:null,warnings:[]};
  }
  const suppliedRows = raw[field];
  const deduped = uniqueRows(suppliedRows);
  const warnings = [];
  const rawCount = getOwn(raw,"count") && raw.count !== null && Number.isFinite(Number(raw.count)) ? Number(raw.count) : null;
  if (rawCount !== null && rawCount !== suppliedRows.length) warnings.push("COUNT_ARRAY_LENGTH_MISMATCH");
  if (deduped.length !== suppliedRows.length) warnings.push("DUPLICATE_ROWS_REMOVED");
  return {
    status:deduped.length ? "success" : "empty",
    error:null,rows:deduped,count:deduped.length,raw_count:suppliedRows.length,
    supplied_count:rawCount,warnings
  };
}

// T-402: explicit mapping from T-398 mock caller envelope -> T-400 raw retrieval contract.
function bridge(domain,child){
 const field=domain==="product"?"products":domain==="service"?"services":null;
 if(!field)return {raw:{},status:"invalid_request"};
 const status=String(child?.status||"").toLowerCase();
 if(status==="transport_error")return {raw:{failureKind:"transport",message:String(child?.error?.message||"Synthetic transport failure"),originalTransportCode:child?.error?.code||null},status:"transport_error"};
 if(status==="child_error"||status==="application_error")return {raw:{applicationError:child?.error||{code:"APPLICATION_ERROR",message:"Child reported failure"}},status:"application_error"};
 if(status==="success"&&Array.isArray(child?.data))return {raw:{[field]:child.data,count:child.data.length},status:"success_or_empty"};
 if(status==="success"&&Object.prototype.hasOwnProperty.call(child||{},"data"))return {raw:{[field]:child.data},status:"invalid_schema_candidate"};
 return {raw:{},status:"missing_result_candidate"};
}
const tests=[
 {id:"D01_direct_success_shape_gap",layer:"direct",domain:"product",input:{status:"success",data:[{Product_ID:"P1"}]},observed:"missing_result",desired:"success"},
 {id:"D02_direct_empty_shape_gap",layer:"direct",domain:"product",input:{status:"success",data:[]},observed:"missing_result",desired:"empty"},
 {id:"D03_direct_child_error",layer:"direct",domain:"product",input:{status:"child_error",error:{code:"SYNTHETIC_CHILD_ERROR",message:"stub fail"}},observed:"application_error",desired:"application_error"},
 {id:"D04_direct_transport_shape_gap",layer:"direct",domain:"service",input:{status:"transport_error",error:{code:"SYNTHETIC_TRANSPORT_ERROR",message:"stub transport"}},observed:"application_error",desired:"transport_error"},
 {id:"B05_bridge_product_success",layer:"bridge",domain:"product",input:{status:"success",data:[{Product_ID:"P1",name:"synthetic"}]},desired:"success"},
 {id:"B06_bridge_valid_empty",layer:"bridge",domain:"product",input:{status:"success",data:[]},desired:"empty"},
 {id:"B07_bridge_child_error",layer:"bridge",domain:"product",input:{status:"child_error",error:{code:"SYNTHETIC_CHILD_ERROR",message:"stub fail"}},desired:"application_error",code:"SYNTHETIC_CHILD_ERROR"},
 {id:"B08_bridge_transport_error",layer:"bridge",domain:"service",input:{status:"transport_error",error:{code:"SYNTHETIC_TRANSPORT_ERROR",message:"stub transport"}},desired:"transport_error",code:"LOOKUP_TRANSPORT_FAILURE"},
 {id:"B09_bridge_wrong_type_array",layer:"bridge",domain:"product",input:{status:"success",data:"not-an-array"},desired:"invalid_result_schema"},
 {id:"B10_bridge_missing_data",layer:"bridge",domain:"service",input:{status:"success"},desired:"missing_result"},
 {id:"B11_bridge_service_success",layer:"bridge",domain:"service",input:{status:"success",data:[{Service_ID:"S1",name:"inspection"}]},desired:"success"},
 {id:"B12_bridge_unknown_domain",layer:"bridge",domain:"general",input:{status:"success",data:[{id:"G1"}]},desired:"invalid_request"},
 {id:"B13_bridge_duplicates_deduped",layer:"bridge",domain:"product",input:{status:"success",data:[{Product_ID:"P1"},{Product_ID:"P1"}]},desired:"success",uniqueExpected:1,warning:"DUPLICATE_ROWS_REMOVED"}
];
const out=[];let total=0,passed=0;const mismatches=[];
for(const t of tests){
 let raw=t.input, bridgeMeta=null;
 if(t.layer==="bridge"){bridgeMeta=bridge(t.domain,t.input);raw=bridgeMeta.raw;}
 const actual=normalise(t.domain,raw),checks=[];
 if(t.layer==="direct"){
   checks.push({assertion:"expected current unbridged behavior observed",pass:actual.status===t.observed,expected:t.observed,actual:actual.status});
   const wantGap=t.id!=="D03_direct_child_error";checks.push({assertion:"direct compatibility behavior correctly classified",pass:wantGap?(actual.status!==t.desired):(actual.status===t.desired),expected:wantGap?"known shape mismatch":"aligned direct error",actual:actual.status});
   if(actual.status!==t.desired)mismatches.push({case:t.id,domain:t.domain,actual:actual.status,desired:t.desired});
 }else{
   checks.push({assertion:"bridged status matches contract",pass:actual.status===t.desired,expected:t.desired,actual:actual.status});
   if(t.code)checks.push({assertion:"expected error code",pass:actual.error?.code===t.code,expected:t.code,actual:actual.error?.code||null});
   if(t.desired==="success"){const expectedCount=t.uniqueExpected??(t.input.data?.length||0);checks.push({assertion:"normalized row count",pass:Array.isArray(actual.rows)&&actual.rows.length===expectedCount,expected:expectedCount,actual:actual.rows?.length});}
   if(t.desired==="empty")checks.push({assertion:"valid empty array remains empty",pass:Array.isArray(actual.rows)&&actual.rows.length===0&&actual.count===0,expected:0,actual:actual.count});
   if(t.warning)checks.push({assertion:"dedup diagnostic preserved",pass:actual.warnings?.includes(t.warning),expected:t.warning,actual:actual.warnings});
 }
 const failed=checks.filter(c=>!c.pass);total+=checks.length;passed+=checks.length-failed.length;
 out.push({case:t.id,layer:t.layer,domain:t.domain,status:failed.length?"FAIL":"PASS",assertions:checks.length,failed,observedStatus:actual.status,desiredStatus:t.desired,rawStatus:bridgeMeta?.status||null,errorCode:actual.error?.code||null,warnings:actual.warnings||[]});
}
const failed=out.filter(x=>x.status!=="PASS");
return [{json:{suite:"T-402 T-398 Caller Envelope to T-400 Retrieval Contract Bridge",test_id:"T-402",evidence_status:failed.length?"FAIL":"PASS_SCOPED_SYNTHETIC_RESULT_BRIDGE_CONTRACT",run_scope:"in-memory synthetic envelopes; no workflow-to-workflow call or external I/O",runtime_integration_claim:false,cases_total:out.length,cases_passed:out.length-failed.length,cases_failed:failed.length,assertions_total:total,assertions_passed:passed,assertions_failed:total-passed,unbridged_shape_mismatches:mismatches,results:out,findings:["T-398 success/empty envelopes use data[]; T-400 requires products[] or services[]. Without an adapter, valid success and valid empty are reported as missing_result.","T-398 transport_error envelope includes an error code; T-400 sees that error before treating status=transport_error as transport state, unless the bridge sets failureKind=transport or transportError=true.","An explicit bridge can preserve valid rows/empty, application_error, transport_error, schema errors and unknown-domain rejection in this synthetic model."],limitations:["This executes a copied T-400 normalise function with a proposed bridge; it does not run T-398 or T-400 workflows as subworkflows.","No production Product/Service child, original caller, Knowledge Builder, Sheets, CRM, Qdrant, HTTP, sender or Product Indexer was called.","A candidate bridge must still be integrated and tested at an authorized isolated caller boundary before claiming caller/runtime integration."]}}];