// T-403 candidate status mapping: T-400 normalized result -> legacy Knowledge Builder status/diagnostics.
const CASES = [
 {id:"S01_success",normalized:{status:"success",rows:[{Product_ID:"P1"}],count:1,error:null},domain:"product",required:true,taskCount:1,taskCountExpected:1},
 {id:"S02_empty",normalized:{status:"empty",rows:[],count:0,error:null},domain:"product",required:true,taskCount:1},
 {id:"S03_application_error",normalized:{status:"application_error",rows:[],count:null,error:{code:"UPSTREAM_REJECTED",message:"Synthetic application rejection"}},domain:"product",required:true,taskCount:1},
 {id:"S04_transport_error",normalized:{status:"transport_error",rows:[],count:null,error:{code:"LOOKUP_TRANSPORT_FAILURE",message:"Synthetic transport failure"}},domain:"service",required:true,taskCount:1},
 {id:"S05_missing_result",normalized:{status:"missing_result",rows:[],count:null,error:{code:"REQUIRED_RESULT_ARRAY_MISSING",message:"Required result array missing"}},domain:"product",required:true,taskCount:1},
 {id:"S06_invalid_result_schema",normalized:{status:"invalid_result_schema",rows:[],count:null,error:{code:"REQUIRED_RESULT_FIELD_NOT_ARRAY",message:"Result field is not an array"}},domain:"service",required:true,taskCount:1},
 {id:"S07_invalid_request",normalized:{status:"invalid_request",rows:[],count:null,error:{code:"UNSUPPORTED_DOMAIN",message:"Unsupported domain"}},domain:"product",required:true,taskCount:1},
 {id:"S08_unknown_status_fail_closed",normalized:{status:"unexpected_new_state",rows:[{Product_ID:"P1"}],count:1,error:null},domain:"product",required:true,taskCount:1},
 {id:"S09_application_error_with_rows_suppressed",normalized:{status:"application_error",rows:[{Product_ID:"LEAK"}],count:1,error:{code:"GATEWAY_ERROR",message:"Error wins over payload"}},domain:"product",required:true,taskCount:1},
 {id:"S10_required_error_generates_unresolved",normalized:{status:"transport_error",rows:[],count:null,error:{code:"LOOKUP_TRANSPORT_FAILURE",message:"network problem"}},domain:"product",required:true,taskCount:1,message:"What is the price of this product?"},
 {id:"S11_service_error_multiple_parts",normalized:{status:"application_error",rows:[],count:null,error:{code:"SERVICE_REJECTED",message:"service error"}},domain:"service",required:true,taskCount:1,message:"Is the service available and how long does it take?"},
 {id:"S12_partial_success_and_error",multi:[
   {status:"success",rows:[{Product_ID:"P1"}],count:1,error:null},
   {status:"application_error",rows:[],count:null,error:{code:"UPSTREAM_REJECTED",message:"one query failed"}}
 ],domain:"product",required:true,taskCount:2},
 {id:"S13_missing_task_output",multi:[
   {status:"success",rows:[{Product_ID:"P1"}],count:1,error:null}
 ],domain:"product",required:true,taskCount:2},
 {id:"S14_all_required_failures",normalized:{status:"transport_error",rows:[],count:null,error:{code:"LOOKUP_TRANSPORT_FAILURE",message:"network problem"}},domain:"product",required:true,taskCount:1},
 {id:"S15_optional_error_scope",normalized:{status:"application_error",rows:[],count:null,error:{code:"OPTIONAL_FAILURE",message:"optional query failed"}},domain:"service",required:false,taskCount:1},
 {id:"S16_nonrequested_domain",normalized:null,domain:"product",required:false,taskCount:0},
 {id:"S17_empty_requires_valid_array_before_mapping",normalized:{status:"missing_result",rows:[],count:null,error:{code:"REQUIRED_RESULT_ARRAY_MISSING",message:"count=0 is not a valid empty response"}},domain:"product",required:true,taskCount:1}
];
function clone(v){return v===undefined?undefined:JSON.parse(JSON.stringify(v));}
function mapAttempt(result,domain,sourceNode="isolated T-400 candidate"){
 const r=result&&typeof result==="object"?result:{};
 const status=String(r.status||"").toLowerCase();
 const rows=Array.isArray(r.rows)?r.rows:[];
 if(status==="success"||status==="empty"){
   if(status==="success"&&rows.length===0)return {source_node:sourceNode,status:"missing_result",source_status:status,failure_kind:"contract_mismatch",error_code:"SUCCESS_WITHOUT_ROWS",error:"Success result lacked rows.",result_field:domain==="product"?"products":"services",record_ids:[],reported_count:r.count??null,returned_count:null};
   if(status==="empty"&&rows.length!==0)return {source_node:sourceNode,status:"error",source_status:status,failure_kind:"contract_mismatch",error_code:"EMPTY_WITH_ROWS",error:"Empty result carried rows.",result_field:domain==="product"?"products":"services",record_ids:[],reported_count:r.count??null,returned_count:null};
   const ids=rows.map(x=>x?.Product_ID??x?.Service_ID??x?.id??x?.ID).filter(v=>v!==undefined&&v!==null).map(String);
   return {source_node:sourceNode,status,source_status:status,failure_kind:null,error_code:null,error:null,result_field:domain==="product"?"products":"services",record_ids:ids,reported_count:r.count??rows.length,returned_count:rows.length,rows:clone(rows)};
 }
 const allowed=["application_error","transport_error","missing_result","invalid_result_schema","invalid_request"];
 if(!allowed.includes(status))return {source_node:sourceNode,status:"error",source_status:status||"unknown",failure_kind:"unknown_normalized_status",error_code:"UNKNOWN_RETRIEVAL_STATUS",error:"Lookup returned an unsupported normalized status.",result_field:domain==="product"?"products":"services",record_ids:[],reported_count:null,returned_count:null};
 let compatStatus, failureKind=status, fallbackError;
 if(status==="missing_result"){compatStatus="missing_result";fallbackError={code:"REQUIRED_RESULT_ARRAY_MISSING",message:"The required retrieval result array is missing."};}
 else if(status==="application_error"){compatStatus="error";fallbackError={code:"APPLICATION_ERROR",message:"Application-level retrieval failure."};}
 else if(status==="transport_error"){compatStatus="error";fallbackError={code:"LOOKUP_TRANSPORT_FAILURE",message:"Retrieval transport failure."};}
 else if(status==="invalid_result_schema"){compatStatus="error";fallbackError={code:"INVALID_RESULT_SCHEMA",message:"Retrieval result schema is invalid."};}
 else {compatStatus="error";fallbackError={code:"INVALID_REQUEST",message:"Retrieval request or domain is invalid."};}
 const err=r.error&&typeof r.error==="object"?r.error:fallbackError;
 return {source_node:sourceNode,status:compatStatus,source_status:status,failure_kind:failureKind,error_code:String(err.code||fallbackError.code),error:String(err.message||err.description||fallbackError.message),result_field:domain==="product"?"products":"services",record_ids:[],reported_count:null,returned_count:null};
}
function aggregate(domain,tasks,attempts){
 const taskCount=tasks.length,requested=taskCount>0,required=tasks.some(t=>t.task_role==="required");
 const statuses=attempts.map(a=>a.status),success=statuses.includes("success"),empty=statuses.includes("empty"),error=statuses.includes("error"),missing=statuses.includes("missing_result");
 const coverageMissing=requested&&attempts.length<taskCount;let status;
 if(!requested&&attempts.length===0)status="not_requested";
 else if(!requested&&attempts.length>0)status="unexpected_result";
 else if(attempts.length===0)status="missing_result";
 else if((success||empty)&&(error||missing||coverageMissing||(success&&empty)))status="partial";
 else if(success)status="success";
 else if(empty&&!error&&!missing&&!coverageMissing)status="empty";
 else if(error)status="error";
 else status="missing_result";
 const hasFailures=error||missing||coverageMissing||status==="missing_result"||status==="error";
 const coverageComplete=requested&&attempts.length>=taskCount&&!error&&!missing;
 const issues=[];
 for(const a of attempts){
  if(a.status==="error")issues.push({code:"lookup_error",domain,required,source_node:a.source_node,message:a.error||"Lookup failed.",failure_kind:a.failure_kind||null,error_code:a.error_code||null,source_status:a.source_status||null});
  if(a.status==="missing_result")issues.push({code:"missing_lookup_result",domain,required,source_node:a.source_node,message:"The lookup did not return a recognized result array.",failure_kind:a.failure_kind||null,error_code:a.error_code||null,source_status:a.source_status||null});
 }
 if(coverageMissing)issues.push({code:"task_output_missing",domain,required,message:"Fewer outputs than requested tasks."});
 return {status,requested,required,task_count:taskCount,attempt_count:attempts.length,coverage_complete:coverageComplete,has_failures:hasFailures,
  result_count:attempts.reduce((sum,a)=>sum+(a.status==="success"&&Array.isArray(a.rows)?a.rows.length:0),0),searches:attempts,errors:attempts.filter(a=>a.error).map(a=>({source_node:a.source_node,message:a.error,error_code:a.error_code,failure_kind:a.failure_kind,source_status:a.source_status})),issues};
}
function unresolvedFor(meta,domain,message){
 if(!meta.required||!["error","missing_result"].includes(meta.status))return [];
 const parts=[];
 if(domain==="product"){
  if(/(?:موجود|موجودی|انبار|در دسترس|available|availability|stock|inventory)/i.test(message))parts.push("product_availability");
  if(/(?:قیمت|هزینه|بها|price|cost)/i.test(message))parts.push("product_price");
  if(!parts.length)parts.push("product_match");
 }else if(domain==="service"){
  if(/(?:رزرو|نوبت|قابل\s?رزرو|booking|availability|در دسترس|available)/i.test(message))parts.push("service_availability");
  if(/(?:مدت|زمان انجام|چند دقیقه|چند ساعت|duration|how long)/i.test(message))parts.push("service_duration");
  if(/(?:قیمت|هزینه|بها|price|cost)/i.test(message))parts.push("service_cost");
  if(!parts.length)parts.push("service_request");
 }else parts.push(domain+"_request");
 return parts.map(request_part=>({request_part,reason:"Required "+domain+" retrieval returned "+meta.status+"; it cannot be verified from current evidence."}));
}
const report=[],assertions=[];
function add(name,checks){const fails=checks.filter(c=>!c.pass);assertions.push(...checks.map(c=>({...c,case:name})));report.push({case:name,status:fails.length?"FAIL":"PASS",assertions:checks.length,failed:fails});}
for(const c of CASES){
 if(c.id==="S16_nonrequested_domain"){
  const m=aggregate(c.domain,[],[]);
  add(c.id,[
   {assertion:"no task/no attempt remains not_requested",pass:m.status==="not_requested",actual:m.status},
   {assertion:"not_requested isn't marked failure",pass:m.has_failures===false,actual:m.has_failures}
  ]);continue;
 }
 const raws=c.multi||[c.normalized];
 const attempts=raws.map((raw,i)=>mapAttempt(raw,c.domain,"synthetic task "+(i+1)));
 const m=aggregate(c.domain,Array.from({length:c.taskCount},(_,i)=>({task_role:c.required?"required":"optional"})),attempts);
 const check=[];
 if(c.id==="S01_success"){
  check.push({assertion:"success status preserved",pass:attempts[0].status==="success"&&attempts[0].source_status==="success",actual:{status:attempts[0].status,source_status:attempts[0].source_status}});
  check.push({assertion:"no failure flag",pass:m.status==="success"&&!m.has_failures,actual:{status:m.status,has_failures:m.has_failures}});
  check.push({assertion:"record not lost",pass:m.result_count===1,actual:m.result_count});
 }
 if(c.id==="S02_empty")check.push({assertion:"valid empty stays empty not failure",pass:attempts[0].status==="empty"&&m.status==="empty"&&!m.has_failures,actual:{attempt:attempts[0].status,domain:m.status}});
 if(c.id==="S03_application_error")check.push({assertion:"legacy error plus typed application cause",pass:attempts[0].status==="error"&&attempts[0].source_status==="application_error"&&attempts[0].failure_kind==="application_error"&&attempts[0].error_code==="UPSTREAM_REJECTED",actual:attempts[0]});
 if(c.id==="S04_transport_error")check.push({assertion:"legacy error status plus distinct transport cause",pass:attempts[0].status==="error"&&attempts[0].source_status==="transport_error"&&attempts[0].failure_kind==="transport_error"&&attempts[0].error_code==="LOOKUP_TRANSPORT_FAILURE",actual:attempts[0]});
 if(c.id==="S05_missing_result")check.push({assertion:"missing result remains missing_result",pass:attempts[0].status==="missing_result"&&m.status==="missing_result"&&m.has_failures,actual:{attempt:attempts[0].status,domain:m.status,failed:m.has_failures}});
 if(c.id==="S06_invalid_result_schema"||c.id==="S07_invalid_request")check.push({assertion:"invalid result/request fails closed with typed reason",pass:attempts[0].status==="error"&&attempts[0].failure_kind===c.normalized.status&&!!attempts[0].error_code&&m.has_failures,actual:{attempt:attempts[0],domainStatus:m.status}});
 if(c.id==="S08_unknown_status_fail_closed")check.push({assertion:"unknown normalized status fails closed and records source state",pass:attempts[0].status==="error"&&attempts[0].failure_kind==="unknown_normalized_status"&&attempts[0].rows===undefined,actual:attempts[0]});
 if(c.id==="S09_application_error_with_rows_suppressed")check.push({assertion:"error suppresses rows even if malformed candidate carries them",pass:attempts[0].status==="error"&&attempts[0].rows===undefined&&attempts[0].record_ids.length===0,actual:attempts[0]});
 if(c.id==="S10_required_error_generates_unresolved"){
  const u=unresolvedFor(m,c.domain,c.message);
  check.push({assertion:"required transport error generates requested field unresolved",pass:m.status==="error"&&u.some(x=>x.request_part==="product_price"),actual:{status:m.status,unresolved:u}});
 }
 if(c.id==="S11_service_error_multiple_parts"){
  const u=unresolvedFor(m,c.domain,c.message);
  check.push({assertion:"service failure resolves to both availability and duration unresolved parts",pass:u.some(x=>x.request_part==="service_availability")&&u.some(x=>x.request_part==="service_duration"),actual:u});
 }
 if(c.id==="S12_partial_success_and_error")check.push({assertion:"mixed successful and failed tasks yield partial and preserve failure details",pass:m.status==="partial"&&m.has_failures&&m.searches[1]?.failure_kind==="application_error"&&m.result_count===1,actual:{status:m.status,has_failures:m.has_failures,result_count:m.result_count,searches:m.searches}});
 if(c.id==="S13_missing_task_output")check.push({assertion:"fewer outputs than planned tasks flags coverage gap",pass:m.status==="partial"&&!m.coverage_complete&&m.has_failures,actual:{status:m.status,coverage_complete:m.coverage_complete,has_failures:m.has_failures}});
 if(c.id==="S14_all_required_failures")check.push({assertion:"required transport failure does not become usable result",pass:m.status==="error"&&m.result_count===0&&m.has_failures&&m.coverage_complete===false,actual:{status:m.status,result_count:m.result_count,has_failures:m.has_failures,coverage_complete:m.coverage_complete}});
 if(c.id==="S15_optional_error_scope")check.push({assertion:"optional error remains visible without being treated as required task",pass:m.required===false&&m.status==="error"&&m.has_failures,actual:{required:m.required,status:m.status,has_failures:m.has_failures}});
 if(c.id==="S17_empty_requires_valid_array_before_mapping")check.push({assertion:"invalid count-zero-without-array is not empty",pass:attempts[0].status==="missing_result"&&m.status==="missing_result"&&m.has_failures,actual:{status:attempts[0].status,domain:m.status}});
 for(const a of check){a.pass=!!a.pass;}
 add(c.id,check);
}
const failed=report.filter(c=>c.status!=="PASS");
return [{json:{suite:"T-403 Knowledge Builder Compatibility Mapping for T-400 Retrieval Statuses",test_id:"T-403",contract_version:"retrieval-aggregation/1.0.0",evidence_status:failed.length?"FAIL":"PASS_SCOPED_SYNTHETIC_KB_STATUS_MAPPING",run_scope:"synthetic in-memory status mapping only; not the current Knowledge Builder or live callers",runtime_integration_claim:false,cases_total:report.length,cases_passed:report.length-failed.length,cases_failed:failed.length,assertions_total:assertions.length,assertions_passed:assertions.filter(x=>x.pass).length,assertions_failed:assertions.filter(x=>!x.pass).length,results:report,assertions,findings:["Use legacy status categories for downstream compatibility while preserving source_status, failure_kind, and error_code per attempt.","application_error and transport_error both map to legacy status error, but typed cause must survive.","missing_result must remain missing_result; count=0 without the required array is never empty.","invalid_result_schema and invalid_request should fail closed as error while preserving their distinct source_status and code.","Required error/missing_result should retain a deterministic unresolved-request path; it must not be mistaken for a successful or empty retrieval."],known_open_questions:["Current Knowledge Builder overall status considers failed optional domains in anyFailure; this may mark an otherwise sufficient request partial/failed even if all required domains succeed. T-403 exposes but does not decide this policy.","Current Knowledge Builder has no typed failure_kind/error_code fields; downstream Build Answer Context also stringifies search error to text. Any physical change requires a separate authorized candidate and compatibility test."],limitations:["This is a candidate mapping model. No original Knowledge Builder code was invoked or changed.","No Sheets, CRM, Qdrant, HTTP, Product/Service child, real caller or sender ran.","T-400 itself was not called; inputs are synthetic examples representing its normalized status enum."]}}];