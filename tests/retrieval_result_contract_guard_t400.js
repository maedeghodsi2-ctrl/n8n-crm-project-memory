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
function runCase(name, domain, raw, checks) {
  const actual = normalise(domain,raw);
  const assertions = checks.map(c => ({name:c.name,status:c.test(actual)?"PASS":"FAIL"}));
  assertionCount += assertions.length;
  CASE_RESULTS.push({
    case:name,
    status:assertions.every(a=>a.status==="PASS")?"PASS":"FAIL",
    expected:checks[0].expectedStatus || null,
    actual:actual.status,
    assertions:assertions.length,
    failed_checks:assertions.filter(a=>a.status==="FAIL").map(a=>a.name),
    output_summary:{count:actual.count,raw_count:actual.raw_count,error_code:actual.error?.code||null,warnings:actual.warnings||[]}
  });
}
runCase("01_product_records_success","product",{query:"synthetic",count:1,products:[{Product_ID:"P1",name:"filter"}]},[
 {name:"status success",expectedStatus:"success",test:r=>r.status==="success"},
 {name:"record preserved",test:r=>r.rows.length===1&&r.rows[0].Product_ID==="P1"}
]);
runCase("02_valid_empty_product_array","product",{query:"none",count:0,products:[]},[
 {name:"valid empty requires actual array",expectedStatus:"empty",test:r=>r.status==="empty"},
 {name:"empty array retained",test:r=>Array.isArray(r.rows)&&r.rows.length===0&&r.count===0}
]);
runCase("03_service_records_success","service",{query:"synthetic service",count:1,services:[{Service_ID:"S1",name:"inspection"}]},[
 {name:"service array success",expectedStatus:"success",test:r=>r.status==="success"},
 {name:"service row preserved",test:r=>r.rows[0]?.Service_ID==="S1"}
]);
runCase("04_structured_application_error","product",{error:{code:"UPSTREAM_REJECTED",message:"synthetic app rejection"}},[
 {name:"application error distinct",expectedStatus:"application_error",test:r=>r.status==="application_error"},
 {name:"application error code retained",test:r=>r.error?.code==="UPSTREAM_REJECTED"},
 {name:"no rows leak with error",test:r=>r.rows.length===0&&r.count===null}
]);
runCase("05_transport_execution_error","service",{executionStatus:"error",message:"synthetic timeout"},[
 {name:"transport error distinct",expectedStatus:"transport_error",test:r=>r.status==="transport_error"},
 {name:"transport code stable",test:r=>r.error?.code==="LOOKUP_TRANSPORT_FAILURE"},
 {name:"application and transport enums differ",test:r=>r.status!=="application_error"}
]);
runCase("06_zero_count_without_required_array_is_missing_result","product",{count:0},[
 {name:"zero count is not valid empty",expectedStatus:"missing_result",test:r=>r.status==="missing_result"},
 {name:"missing-array diagnostic",test:r=>r.error?.code==="REQUIRED_RESULT_ARRAY_MISSING"},
 {name:"no inferred empty payload",test:r=>r.rows.length===0&&r.count===null}
]);
runCase("07_absent_count_and_result_array","service",{query:"synthetic missing"},[
 {name:"missing result identified",expectedStatus:"missing_result",test:r=>r.status==="missing_result"},
 {name:"not empty",test:r=>r.status!=="empty"}
]);
runCase("08_error_precedes_rows","product",{error:{code:"GATEWAY_ERROR",message:"synthetic failure"},count:1,products:[{Product_ID:"P2"}]},[
 {name:"error takes precedence",expectedStatus:"application_error",test:r=>r.status==="application_error"},
 {name:"rows not exposed on failed result",test:r=>r.rows.length===0&&r.count===null},
 {name:"specific error preserved",test:r=>r.error?.code==="GATEWAY_ERROR"}
]);
runCase("09_duplicate_records_deduplicated","product",{count:2,products:[{Product_ID:"P3",name:"oil"},{Product_ID:"P3",name:"oil"}]},[
 {name:"deduped outcome still success",expectedStatus:"success",test:r=>r.status==="success"},
 {name:"one unique row returned",test:r=>r.rows.length===1&&r.count===1&&r.raw_count===2},
 {name:"duplicate warning emitted",test:r=>r.warnings.includes("DUPLICATE_ROWS_REMOVED")}
]);
runCase("10_wrong_domain_array_is_not_accepted","service",{count:0,products:[]},[
 {name:"service field missing",expectedStatus:"missing_result",test:r=>r.status==="missing_result"},
 {name:"product payload not accepted as service",test:r=>r.error?.code==="REQUIRED_RESULT_ARRAY_MISSING"}
]);
runCase("11_result_field_present_but_not_an_array","product",{count:0,products:"[]"},[
 {name:"invalid schema, not empty",expectedStatus:"invalid_result_schema",test:r=>r.status==="invalid_result_schema"},
 {name:"type diagnostic emitted",test:r=>r.error?.code==="REQUIRED_RESULT_FIELD_NOT_ARRAY"}
]);
runCase("12_unknown_domain_rejected","technical_specs",{count:0,products:[]},[
 {name:"unknown domain rejected",expectedStatus:"invalid_request",test:r=>r.status==="invalid_request"},
 {name:"no retrieval rows exposed",test:r=>r.rows.length===0}
]);
runCase("13_count_mismatch_does_not_override_valid_array","product",{count:0,products:[{Product_ID:"P4"}]},[
 {name:"valid array determines result",expectedStatus:"success",test:r=>r.status==="success"},
 {name:"mismatch is observable",test:r=>r.warnings.includes("COUNT_ARRAY_LENGTH_MISMATCH")},
 {name:"actual deduped count is used",test:r=>r.count===1&&r.rows.length===1}
]);
runCase("14_empty_array_with_absent_count_is_still_valid_empty","service",{services:[]},[
 {name:"valid empty based on required array",expectedStatus:"empty",test:r=>r.status==="empty"},
 {name:"count derived from valid array",test:r=>r.count===0&&r.supplied_count===null}
]);
runCase("15_transport_failure_precedes_partial_payload","product",{failureKind:"transport",message:"connection lost",products:[{Product_ID:"SHOULD_NOT_LEAK"}],count:1},[
 {name:"transport failure dominates",expectedStatus:"transport_error",test:r=>r.status==="transport_error"},
 {name:"partial payload suppressed",test:r=>r.rows.length===0&&r.count===null}
]);
runCase("16_application_error_envelope_not_confused_by_message_text","product",{applicationError:{code:"NO_PERMISSION",message:"Timeout text in app message"}},[
 {name:"explicit application envelope classified as app error",expectedStatus:"application_error",test:r=>r.status==="application_error"},
 {name:"stable code preserved",test:r=>r.error?.code==="NO_PERMISSION"}
]);
runCase("17_string_application_error_without_execution_failure","service",{error:"synthetic validation rejected request"},[
 {name:"string application error recognized",expectedStatus:"application_error",test:r=>r.status==="application_error"},
 {name:"string converted to safe diagnostic",test:r=>r.error?.code==="APPLICATION_ERROR"}
]);
runCase("18_count_as_numeric_string_with_empty_array","product",{count:"0",products:[]},[
 {name:"numeric string does not invalidate a real empty array",expectedStatus:"empty",test:r=>r.status==="empty"},
 {name:"count retained numerically",test:r=>r.supplied_count===0}
]);
const failed=CASE_RESULTS.filter(c=>c.status!=="PASS");
return [{json:{
 suite:"T-400 Retrieval Result Contract Guard (Synthetic, No I/O)",
 evidence_status:failed.length?"FAIL":"PASS_SCOPED_N8N_RETRIEVAL_CONTRACT_GUARD",
 run_scope:"in-memory synthetic results only; no child workflow, HTTP, Sheets, CRM, Qdrant or caller execution",
 runtime_integration_claim:false,
 cases_total:CASE_RESULTS.length,cases_passed:CASE_RESULTS.length-failed.length,cases_failed:failed.length,
 assertions_total:assertionCount,results:CASE_RESULTS,
 confirmed_gaps_addressed:[
   "Transport/execution failure now has a separate transport_error state from application_error.",
   "count=0 is not sufficient for empty; a valid products[] / services[] array is required.",
   "Errors suppress accompanying data; wrong-domain/missing/wrong-type arrays fail closed.",
   "Deduplication is explicit and carries a diagnostic."
 ],
 limitations:[
   "This tests a proposed result-normalization contract only; it does not execute Knowledge Builder or a real Execute Workflow node.",
   "Actual execution failure propagation through Execute Workflow and original child parsers remains NOT TESTED because the separate stub-boundary run was blocked by tool safety.",
   "No current Product/Service child, HTTP gateway, caller, Sheets, CRM, Qdrant, sender or Product Indexer was run."
 ]
}}];
