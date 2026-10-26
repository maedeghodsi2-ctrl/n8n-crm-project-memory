// T-404 keeps operational retrieval status separate from required-answer readiness.
// Pure synthetic aggregation; these are assertions about contract semantics, not the live Knowledge Builder.
const cases=[
 {id:"O01_required_success_optional_error",tasks:[{domain:"product",task_role:"required"},{domain:"service",task_role:"optional"}],attempts:{product:[{status:"success",rows:[{Product_ID:"P1"}]}],service:[{status:"error",source_status:"transport_error",failure_kind:"transport_error",error_code:"LOOKUP_TRANSPORT_FAILURE",error:"network"}]}},
 {id:"O02_required_empty_optional_transport_error",tasks:[{domain:"product",task_role:"required"},{domain:"service",task_role:"optional"}],attempts:{product:[{status:"empty",rows:[]}],service:[{status:"error",source_status:"transport_error",failure_kind:"transport_error",error_code:"LOOKUP_TRANSPORT_FAILURE",error:"network"}]}},
 {id:"O03_required_success_optional_missing_result",tasks:[{domain:"product",task_role:"required"},{domain:"service",task_role:"optional"}],attempts:{product:[{status:"success",rows:[{Product_ID:"P1"}]}],service:[{status:"missing_result",failure_kind:"missing_result",error_code:"REQUIRED_RESULT_ARRAY_MISSING",error:"array missing"}]}},
 {id:"O04_required_error_optional_success",tasks:[{domain:"product",task_role:"required"},{domain:"service",task_role:"optional"}],attempts:{product:[{status:"error",source_status:"application_error",failure_kind:"application_error",error_code:"UPSTREAM_REJECTED",error:"app error"}],service:[{status:"success",rows:[{Service_ID:"S1"}]}]}},
 {id:"O05_required_error_only",tasks:[{domain:"product",task_role:"required"}],attempts:{product:[{status:"error",failure_kind:"transport_error",error_code:"LOOKUP_TRANSPORT_FAILURE",error:"timeout"}]}},
 {id:"O06_same_required_domain_success_and_error",tasks:[{domain:"product",task_role:"required"},{domain:"product",task_role:"required"}],attempts:{product:[{status:"success",rows:[{Product_ID:"P1"}]},{status:"error",failure_kind:"application_error",error_code:"UPSTREAM_REJECTED",error:"one lookup failed"}]}},
 {id:"O07_missing_one_required_task_output",tasks:[{domain:"product",task_role:"required"},{domain:"product",task_role:"required"}],attempts:{product:[{status:"success",rows:[{Product_ID:"P1"}]}]}},
 {id:"O08_all_required_success",tasks:[{domain:"product",task_role:"required"},{domain:"service",task_role:"required"}],attempts:{product:[{status:"success",rows:[{Product_ID:"P1"}]}],service:[{status:"empty",rows:[]}]}},
 {id:"O09_optional_only_error_no_required_tasks",tasks:[{domain:"service",task_role:"optional"}],attempts:{service:[{status:"error",failure_kind:"application_error",error_code:"OPTIONAL_FAILURE",error:"not required"}]}},
 {id:"O10_required_mixed_success_and_empty",tasks:[{domain:"product",task_role:"required"},{domain:"product",task_role:"required"}],attempts:{product:[{status:"success",rows:[{Product_ID:"P1"}]},{status:"empty",rows:[]}]}},
 {id:"O11_optional_error_not_unresolved_by_required_guard",tasks:[{domain:"product",task_role:"required"},{domain:"service",task_role:"optional"}],attempts:{product:[{status:"success",rows:[{Product_ID:"P1"}]}],service:[{status:"error",failure_kind:"transport_error",error_code:"LOOKUP_TRANSPORT_FAILURE",error:"no service"}]},message:"What is this product price?"}
];
function aggregate(tasks,attemptsByDomain){
 const normalized=tasks.map(t=>({domain:String(t.domain).toLowerCase(),task_role:t.task_role||"required"}));
 const names=[...new Set(normalized.map(t=>t.domain))];
 const requiredNames=[...new Set(normalized.filter(t=>t.task_role==="required").map(t=>t.domain))];
 const domains={},issues=[];let anyFailure=false,anyUsable=false;
 for(const d of names){
  const ts=normalized.filter(t=>t.domain===d),attempts=attemptsByDomain[d]||[];
  const statuses=attempts.map(a=>a.status),success=statuses.includes("success"),empty=statuses.includes("empty"),error=statuses.includes("error"),missing=statuses.includes("missing_result");
  const coverageMissing=attempts.length<ts.length;let status;
  if(!ts.length&&attempts.length===0)status="not_requested";
  else if(!ts.length&&attempts.length>0)status="unexpected_result";
  else if(attempts.length===0)status="missing_result";
  else if((success||empty)&&(error||missing||coverageMissing||(success&&empty)))status="partial";
  else if(success)status="success";
  else if(empty&&!error&&!missing&&!coverageMissing)status="empty";
  else if(error)status="error";
  else status="missing_result";
  const hasFailures=error||missing||coverageMissing||status==="missing_result"||status==="error";
  const required=ts.some(t=>t.task_role==="required");
  const resultCount=attempts.reduce((n,a)=>n+(a.status==="success"&&Array.isArray(a.rows)?a.rows.length:0),0);
  const coverageComplete=attempts.length>=ts.length&&ts.length>0&&!error&&!missing;
  domains[d]={status,requested:ts.length>0,required,task_count:ts.length,attempt_count:attempts.length,coverage_complete:coverageComplete,has_failures:hasFailures,result_count:resultCount,searches:attempts};
  if(hasFailures)anyFailure=true;
  if(resultCount>0||["success","empty","partial"].includes(status))anyUsable=true;
  for(const a of attempts){if(a.status==="error")issues.push({code:"lookup_error",domain:d,required,message:a.error||"Lookup failed.",failure_kind:a.failure_kind||null,error_code:a.error_code||null});else if(a.status==="missing_result")issues.push({code:"missing_lookup_result",domain:d,required,message:"No recognized result array."});}
  if(coverageMissing)issues.push({code:"task_output_missing",domain:d,required});
 }
 const requiredComplete=requiredNames.every(d=>domains[d]&&domains[d].coverage_complete&&!domains[d].has_failures&&["success","empty","partial"].includes(domains[d].status));
 const requested=names;
 let overallStatus;
 if(requested.length===0)overallStatus="not_requested";
 else if(anyFailure)overallStatus=anyUsable?"partial":"failed";
 else overallStatus="complete";
 const requiredReadiness=requiredNames.length===0?"no_required_domains":requiredComplete?"ready":requiredNames.some(d=>(domains[d]?.result_count||0)>0||["success","empty","partial"].includes(domains[d]?.status))?"partial":"blocked";
 const unresolved=[];
 for(const d of requiredNames){
  const m=domains[d];if(!m||!["error","missing_result"].includes(m.status))continue;
  unresolved.push({domain:d,status:m.status,required:true});
 }
 return {status:overallStatus,required_retrieval_complete:requiredComplete,required_readiness:requiredReadiness,domains,issues,required_unresolved:unresolved};
}
const results=[],assertions=[];
function add(id,checks){const fail=checks.filter(c=>!c.pass);results.push({case:id,status:fail.length?"FAIL":"PASS",assertions:checks.length,failed:fail});assertions.push(...checks.map(c=>({...c,case:id})));}
for(const c of cases){
 const r=aggregate(c.tasks,c.attempts),p=r.domains.product,s=r.domains.service;let checks=[];
 switch(c.id){
 case "O01_required_success_optional_error":
  checks=[{assertion:"overall retrieval reflects optional retrieval failure",pass:r.status==="partial",actual:r.status},{assertion:"required retrieval remains complete",pass:r.required_retrieval_complete&&r.required_readiness==="ready",actual:{requiredComplete:r.required_retrieval_complete,readiness:r.required_readiness}},{assertion:"typed optional cause remains diagnostic",pass:s.searches[0].failure_kind==="transport_error"&&s.searches[0].error_code==="LOOKUP_TRANSPORT_FAILURE",actual:s.searches[0]},{assertion:"optional error does not generate required unresolved",pass:r.required_unresolved.length===0,actual:r.required_unresolved}];break;
 case "O02_required_empty_optional_transport_error":
  checks=[{assertion:"valid required empty stays a valid resolution",pass:p.status==="empty"&&!p.has_failures,actual:{status:p.status,failures:p.has_failures}},{assertion:"optional failure remains visible globally",pass:r.status==="partial"&&s.status==="error",actual:{overall:r.status,service:s.status}},{assertion:"required readiness still ready",pass:r.required_readiness==="ready"&&r.required_retrieval_complete,actual:r.required_readiness}];break;
 case "O03_required_success_optional_missing_result":
  checks=[{assertion:"optional missing result affects aggregate status",pass:r.status==="partial"&&s.status==="missing_result",actual:{overall:r.status,service:s.status}},{assertion:"required retrieval completeness stays true",pass:r.required_retrieval_complete,actual:r.required_retrieval_complete}];break;
 case "O04_required_error_optional_success":
  checks=[{assertion:"overall partial because one usable optional result exists",pass:r.status==="partial",actual:r.status},{assertion:"required retrieval fails",pass:!r.required_retrieval_complete&&r.required_readiness==="blocked",actual:{complete:r.required_retrieval_complete,readiness:r.required_readiness}},{assertion:"unresolved tied only to required failed domain",pass:r.required_unresolved.length===1&&r.required_unresolved[0].domain==="product",actual:r.required_unresolved}];break;
 case "O05_required_error_only":
  checks=[{assertion:"all required failure makes global retrieval failed",pass:r.status==="failed",actual:r.status},{assertion:"required readiness blocked",pass:!r.required_retrieval_complete&&r.required_readiness==="blocked",actual:{complete:r.required_retrieval_complete,readiness:r.required_readiness}},{assertion:"typed failure visible",pass:p.searches[0].failure_kind==="transport_error"&&p.searches[0].error_code==="LOOKUP_TRANSPORT_FAILURE",actual:p.searches[0]}];break;
 case "O06_same_required_domain_success_and_error":
  checks=[{assertion:"mixed outcomes remain partial",pass:p.status==="partial"&&p.has_failures,actual:{status:p.status,failures:p.has_failures}},{assertion:"coverage not promoted to complete",pass:!p.coverage_complete&&!r.required_retrieval_complete,actual:{coverage:p.coverage_complete,requiredComplete:r.required_retrieval_complete}},{assertion:"error metadata retained",pass:p.searches[1].failure_kind==="application_error"&&p.searches[1].error_code==="UPSTREAM_REJECTED",actual:p.searches[1]}];break;
 case "O07_missing_one_required_task_output":
  checks=[{assertion:"missing output marks coverage gap",pass:p.status==="partial"&&p.has_failures&&!p.coverage_complete,actual:{status:p.status,hasFailures:p.has_failures,coverage:p.coverage_complete}},{assertion:"required completeness false",pass:!r.required_retrieval_complete,actual:r.required_retrieval_complete}];break;
 case "O08_all_required_success":
  checks=[{assertion:"all required tasks complete",pass:r.status==="complete"&&r.required_retrieval_complete&&r.required_readiness==="ready",actual:{overall:r.status,complete:r.required_retrieval_complete,readiness:r.required_readiness}},{assertion:"valid empty is included as successful resolution",pass:s.status==="empty"&&!s.has_failures,actual:{status:s.status,failures:s.has_failures}}];break;
 case "O09_optional_only_error_no_required_tasks":
  checks=[{assertion:"current top-level status is failed for only optional failure",pass:r.status==="failed",actual:r.status},{assertion:"vacuous required-complete flag is separated from readiness",pass:r.required_retrieval_complete&&r.required_readiness==="no_required_domains",actual:{complete:r.required_retrieval_complete,readiness:r.required_readiness}},{assertion:"no required unresolved part is emitted",pass:r.required_unresolved.length===0,actual:r.required_unresolved}];break;
 case "O10_required_mixed_success_and_empty":
  checks=[{assertion:"domain status can be partial without failure flag",pass:p.status==="partial"&&!p.has_failures&&p.coverage_complete,actual:{status:p.status,failures:p.has_failures,coverage:p.coverage_complete}},{assertion:"required readiness remains ready",pass:r.required_retrieval_complete&&r.required_readiness==="ready",actual:{complete:r.required_retrieval_complete,readiness:r.required_readiness}}];break;
 case "O11_optional_error_not_unresolved_by_required_guard":
  checks=[{assertion:"retrieval diagnostic may be partial",pass:r.status==="partial",actual:r.status},{assertion:"required answer remains ready",pass:r.required_retrieval_complete&&r.required_readiness==="ready",actual:{complete:r.required_retrieval_complete,readiness:r.required_readiness}},{assertion:"no optional-only unresolved request is generated",pass:r.required_unresolved.length===0,actual:r.required_unresolved}];break;
 }
 add(c.id,checks);
}
const failed=results.filter(r=>r.status!=="PASS");
return [{json:{suite:"T-404 Required Retrieval Readiness vs Overall Retrieval Status Matrix",test_id:"T-404",evidence_status:failed.length?"FAIL":"PASS_SCOPED_SYNTHETIC_RETRIEVAL_POLICY_MATRIX",run_scope:"synthetic-only in-memory aggregation, no external I/O",runtime_integration_claim:false,cases_total:results.length,cases_passed:results.length-failed.length,cases_failed:failed.length,assertions_total:assertions.length,assertions_passed:assertions.filter(a=>a.pass).length,assertions_failed:assertions.filter(a=>!a.pass).length,results,assertions,observations:["The global retrieval status is an aggregate of all requested domains; optional error can make it partial or failed.","required_retrieval_complete can stay true despite an optional-domain failure; downstream Guard logic appears to consult each domain's required flag and error/missing_result status rather than relying only on top-level status.","When there are zero required domains, every([]) makes required_retrieval_complete true. A separate readiness label 'no_required_domains' avoids interpreting that vacuous truth as proof of required retrieval work.","A domain can be status=partial with has_failures=false and coverage_complete=true when planned attempts include both success and valid-empty outcomes; status label alone is not equivalent to failure."],limitations:["This is an executable semantic model of the saved Knowledge Builder aggregation logic, not execution of the live Knowledge Builder.","required_readiness is a test-only interpretation, not an existing production field.","No main workflow, caller/child, Sheet, CRM, Qdrant, HTTP, Product Indexer or sender ran."]}}];