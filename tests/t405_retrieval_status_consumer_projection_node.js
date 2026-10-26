// T-405: retrieval metadata projection and request-part completeness contract.
// This is a synthetic candidate model; it does not call current main nodes or any LLM.
function clone(v){return v===undefined?undefined:JSON.parse(JSON.stringify(v));}
function searchProjection(s,preserveTyped){
 const x={status:s.status||"",query:s.query||"",result_count:s.result_count??0,returned_count:s.returned_count??(Array.isArray(s.record_ids)?s.record_ids.length:0),omitted_count:s.omitted_count??0,truncated:!!s.truncated,record_ids:Array.isArray(s.record_ids)?s.record_ids.slice(0,20):[],error:String(s.error||"").slice(0,150)};
 if(preserveTyped){
  x.source_status=s.source_status??null;
  x.failure_kind=s.failure_kind??null;
  x.error_code=s.error_code??null;
 }
 return x;
}
function domainProjection(m,preserveTyped){
 const out={status:m?.status||"missing_result",requested:!!m?.requested,required:!!m?.required,
  coverage_complete:!!m?.coverage_complete,has_failures:!!m?.has_failures,
  result_count:Number(m?.result_count||0),included_count:Number(m?.included_count??m?.result_count??0),
  omitted_count:Number(m?.omitted_count||0),truncated:!!m?.truncated,
  searches:(Array.isArray(m?.searches)?m.searches:[]).slice(0,10).map(s=>searchProjection(s,preserveTyped))};
 if(preserveTyped) {
  out.failure_kinds=[...new Set(out.searches.map(s=>s.failure_kind).filter(Boolean))];
  out.error_codes=[...new Set(out.searches.map(s=>s.error_code).filter(Boolean))];
 }
 return out;
}
function projectContext(input,preserveTyped){
 const ret=input?.retrieval||{},domains={};
 for(const [domain,m] of Object.entries(ret.domains||{}))domains[domain]=domainProjection(m,preserveTyped);
 const retrieval={status:ret.status||"missing_result",required_retrieval_complete:!!ret.required_retrieval_complete,
  requested_domains:Array.isArray(ret.requested_domains)?ret.requested_domains.slice():[],
  required_domains:Array.isArray(ret.required_domains)?ret.required_domains.slice():[],domains,
  issues:(Array.isArray(ret.issues)?ret.issues:[]).slice(0,8).map(i=>{
   const item={code:i?.code||"unknown_issue",domain:i?.domain||null,required:!!i?.required};
   if(preserveTyped){item.source_status=i?.source_status??null;item.failure_kind=i?.failure_kind??null;item.error_code=i?.error_code??null;item.message=String(i?.message||"").slice(0,180);}
   return item;
  })};
 const sourceDomains={};
 for(const [domain,m] of Object.entries(domains))sourceDomains[domain]={domain,retrieval:clone(m)};
 return {retrieval,source_data:{contract_version:"generic-source-data/1.0.0",requested_domains:retrieval.requested_domains.slice(),domains:sourceDomains},request:clone(input?.request||{}),answer_parts:clone(input?.answer_parts||[])};
}
function evaluateRequiredReadiness(retrieval){
 const req=Object.entries(retrieval.domains||{}).filter(([,m])=>m.requested&&m.required);
 if(req.length===0)return "no_required_domains";
 const incomplete=req.filter(([,m])=>!m.coverage_complete||m.has_failures||["error","missing_result","invalid_result_schema","invalid_request"].includes(m.status));
 if(incomplete.length===0)return "ready";
 const hasUsable=req.some(([,m])=>m.result_count>0||["success","empty","partial"].includes(m.status));
 return hasUsable?"partial":"blocked";
}
function evaluateAnswerParts(parts){
 const covered=[],unresolved=[],diagnostics=[];
 let mappingBlocked=false;
 for(const p of parts){
  const status=String(p.retrieval_status||"").toLowerCase();
  if(p.user_requested!==true){
   if(p.task_role==="optional"&&["error","missing_result","invalid_result_schema"].includes(status))diagnostics.push({code:"NON_REQUESTED_OPTIONAL_FAILURE",domain:p.domain||null,task_id:p.task_id||null});
   continue;
  }
  if(!String(p.request_part_id||"").trim()){
   mappingBlocked=true;
   diagnostics.push({code:"REQUEST_PART_MAPPING_REQUIRED",domain:p.domain||null,task_id:p.task_id||null});
   continue;
  }
  if(status==="success"&&p.evidence_supported===true){
   covered.push({request_part:p.request_part_id,domain:p.domain,task_id:p.task_id||null});
  }else{
   let reason=status==="empty"?"no_matching_record_found":["error","transport_error","application_error","invalid_result_schema","invalid_request","missing_result"].includes(status)?"retrieval_"+status:"requested_field_not_supported";
   unresolved.push({request_part:p.request_part_id,domain:p.domain,reason});
  }
 }
 let answerStatus;
 if(mappingBlocked)answerStatus=null;
 else if(unresolved.length===0)answerStatus="complete";
 else if(covered.length>0)answerStatus="partial";
 else answerStatus="unable_to_verify";
 return {answer_status:answerStatus,covered_requests:covered,unresolved_requests:unresolved,diagnostics,request_part_mapping_status:mappingBlocked?"BLOCKED_MISSING_REQUEST_PART_ID":"MAPPED"};
}
function makeDomain(status,required,extra={}){
 const result_count=extra.result_count??(status==="success"?1:0);
 return {status,requested:true,required,coverage_complete:extra.coverage_complete??!["error","missing_result"].includes(status),has_failures:extra.has_failures??["error","missing_result"].includes(status),result_count,included_count:result_count,omitted_count:0,truncated:false,searches:extra.searches||[]};
}
const tests=[
 {id:"P01_required_success_optional_requested_transport_error",retrieval:{status:"partial",required_retrieval_complete:true,requested_domains:["product","service"],required_domains:["product"],domains:{product:makeDomain("success",true,{searches:[{status:"success",query:"price",result_count:1,returned_count:1,record_ids:["P1"],error:""}]}),service:makeDomain("error",false,{searches:[{status:"error",source_status:"transport_error",failure_kind:"transport_error",error_code:"LOOKUP_TRANSPORT_FAILURE",error:"network failure"}]})}},answer_parts:[{task_id:"P_TASK",domain:"product",task_role:"required",request_part_id:"product_price",user_requested:true,retrieval_status:"success",evidence_supported:true},{task_id:"S_TASK",domain:"service",task_role:"optional",request_part_id:"service_availability",user_requested:true,retrieval_status:"transport_error",evidence_supported:false}],expected:{required:"ready",answer:"partial",unresolved:["service_availability"]}},
 {id:"P02_nonrequested_optional_enrichment_failure",retrieval:{status:"partial",required_retrieval_complete:true,requested_domains:["product","service"],required_domains:["product"],domains:{product:makeDomain("success",true),service:makeDomain("error",false,{searches:[{status:"error",source_status:"application_error",failure_kind:"application_error",error_code:"OPTIONAL_FAILED",error:"optional enrich failed"}]})}},answer_parts:[{task_id:"P_TASK",domain:"product",task_role:"required",request_part_id:"product_price",user_requested:true,retrieval_status:"success",evidence_supported:true},{task_id:"S_ENRICH",domain:"service",task_role:"optional",request_part_id:null,user_requested:false,retrieval_status:"error",evidence_supported:false}],expected:{required:"ready",answer:"complete",unresolved:[],diagnostic:"NON_REQUESTED_OPTIONAL_FAILURE"}},
 {id:"P03_required_error_optional_success",retrieval:{status:"partial",required_retrieval_complete:false,requested_domains:["product","service"],required_domains:["product"],domains:{product:makeDomain("error",true,{has_failures:true,coverage_complete:false,searches:[{status:"error",source_status:"application_error",failure_kind:"application_error",error_code:"UPSTREAM_REJECTED",error:"product lookup failed"}]}),service:makeDomain("success",false)}},answer_parts:[{task_id:"P",domain:"product",task_role:"required",request_part_id:"product_price",user_requested:true,retrieval_status:"application_error",evidence_supported:false},{task_id:"S",domain:"service",task_role:"optional",request_part_id:"service_availability",user_requested:true,retrieval_status:"success",evidence_supported:true}],expected:{required:"blocked",answer:"partial",covered:["service_availability"],unresolved:["product_price"]}},
 {id:"P04_required_valid_empty_not_answerable",retrieval:{status:"empty",required_retrieval_complete:true,requested_domains:["product"],required_domains:["product"],domains:{product:makeDomain("empty",true,{coverage_complete:true,has_failures:false,result_count:0})}},answer_parts:[{task_id:"P",domain:"product",task_role:"required",request_part_id:"product_price",user_requested:true,retrieval_status:"empty",evidence_supported:false}],expected:{required:"ready",answer:"unable_to_verify",unresolved:["product_price"]}},
 {id:"P05_required_missing_result_blocks",retrieval:{status:"failed",required_retrieval_complete:false,requested_domains:["product"],required_domains:["product"],domains:{product:makeDomain("missing_result",true,{coverage_complete:false,has_failures:true,searches:[{status:"missing_result",source_status:"missing_result",failure_kind:"missing_result",error_code:"REQUIRED_RESULT_ARRAY_MISSING",error:"array missing"}]})}},answer_parts:[{task_id:"P",domain:"product",task_role:"required",request_part_id:"product_price",user_requested:true,retrieval_status:"missing_result",evidence_supported:false}],expected:{required:"blocked",answer:"unable_to_verify",unresolved:["product_price"]}},
 {id:"P06_invalid_schema_metadata_survives",retrieval:{status:"failed",required_retrieval_complete:false,requested_domains:["service"],required_domains:["service"],domains:{service:makeDomain("error",true,{coverage_complete:false,has_failures:true,searches:[{status:"error",source_status:"invalid_result_schema",failure_kind:"invalid_result_schema",error_code:"REQUIRED_RESULT_FIELD_NOT_ARRAY",error:"services was not array"}]})}},answer_parts:[{task_id:"S",domain:"service",task_role:"required",request_part_id:"service_duration",user_requested:true,retrieval_status:"invalid_result_schema",evidence_supported:false}],expected:{required:"blocked",answer:"unable_to_verify",failure_kind:"invalid_result_schema",error_code:"REQUIRED_RESULT_FIELD_NOT_ARRAY"}},
 {id:"P07_transport_metadata_survives",retrieval:{status:"failed",required_retrieval_complete:false,requested_domains:["product"],required_domains:["product"],domains:{product:makeDomain("error",true,{coverage_complete:false,has_failures:true,searches:[{status:"error",source_status:"transport_error",failure_kind:"transport_error",error_code:"LOOKUP_TRANSPORT_FAILURE",error:"connection failed"}]})}},answer_parts:[{task_id:"P",domain:"product",task_role:"required",request_part_id:"product_price",user_requested:true,retrieval_status:"transport_error",evidence_supported:false}],expected:{required:"blocked",answer:"unable_to_verify",failure_kind:"transport_error",error_code:"LOOKUP_TRANSPORT_FAILURE"}},
 {id:"P08_missing_request_part_mapping",retrieval:{status:"partial",required_retrieval_complete:true,requested_domains:["product","service"],required_domains:["product"],domains:{product:makeDomain("success",true),service:makeDomain("error",false,{searches:[{status:"error",source_status:"transport_error",failure_kind:"transport_error",error_code:"LOOKUP_TRANSPORT_FAILURE",error:"error"}]})}},answer_parts:[{task_id:"S",domain:"service",task_role:"optional",request_part_id:null,user_requested:true,retrieval_status:"transport_error",evidence_supported:false}],expected:{mapping:"BLOCKED_MISSING_REQUEST_PART_ID",diagnostic:"REQUEST_PART_MAPPING_REQUIRED"}},
 {id:"P09_no_required_domains_not_readiness_success",retrieval:{status:"failed",required_retrieval_complete:true,requested_domains:["service"],required_domains:[],domains:{service:makeDomain("error",false,{coverage_complete:false,has_failures:true})}},answer_parts:[{task_id:"S",domain:"service",task_role:"optional",request_part_id:"service_availability",user_requested:true,retrieval_status:"error",evidence_supported:false}],expected:{required:"no_required_domains",answer:"unable_to_verify"}},
 {id:"P10_partial_domain_task_level_resolution",retrieval:{status:"partial",required_retrieval_complete:true,requested_domains:["product"],required_domains:["product"],domains:{product:makeDomain("partial",true,{coverage_complete:true,has_failures:false,result_count:1,searches:[{status:"success",record_ids:["P1"],result_count:1},{status:"empty",record_ids:[],result_count:0}]})}},answer_parts:[{task_id:"P_PRICE",domain:"product",task_role:"required",request_part_id:"product_price",user_requested:true,retrieval_status:"success",evidence_supported:true},{task_id:"P_STOCK",domain:"product",task_role:"required",request_part_id:"product_stock",user_requested:true,retrieval_status:"empty",evidence_supported:false}],expected:{required:"ready",answer:"partial",covered:["product_price"],unresolved:["product_stock"]}},
 {id:"P11_current_projection_discards_error_type",retrieval:{status:"failed",required_retrieval_complete:false,requested_domains:["product"],required_domains:["product"],domains:{product:makeDomain("error",true,{coverage_complete:false,has_failures:true,searches:[{status:"error",source_status:"transport_error",failure_kind:"transport_error",error_code:"LOOKUP_TRANSPORT_FAILURE",error:"network failure"}]})}},answer_parts:[],expected:{legacyDropsTyped:true,candidatePreservesTyped:true}},
 {id:"P12_top_level_partial_is_not_request_part_mapping",retrieval:{status:"partial",required_retrieval_complete:true,requested_domains:["product","service"],required_domains:["product"],domains:{product:makeDomain("success",true),service:makeDomain("error",false,{searches:[{status:"error",failure_kind:"transport_error",error_code:"LOOKUP_TRANSPORT_FAILURE",error:"network"}]})}},answer_parts:[{task_id:"P",domain:"product",task_role:"required",request_part_id:"product_price",user_requested:true,retrieval_status:"success",evidence_supported:true},{task_id:"S",domain:"service",task_role:"optional",request_part_id:"service_availability",user_requested:true,retrieval_status:"transport_error",evidence_supported:false}],expected:{global:"partial",requiredComplete:true,requiredReadiness:"ready",answer:"partial",unresolved:["service_availability"]}}
];
const results=[];let total=0,passed=0;
function checkCase(id,checks){const failed=checks.filter(x=>!x.pass);total+=checks.length;passed+=checks.length-failed.length;results.push({case:id,status:failed.length?"FAIL":"PASS",assertions:checks.length,assertions_passed:checks.length-failed.length,assertions_failed:failed.length,failed});}
for(const c of tests){
 const legacy=projectContext({retrieval:c.retrieval,request:{requested_domains:c.retrieval.requested_domains},answer_parts:c.answer_parts},false);
 const stageB=projectContext(legacy,true);
 const candidateA=projectContext({retrieval:c.retrieval,request:{requested_domains:c.retrieval.requested_domains},answer_parts:c.answer_parts},true);
 const candidateB=projectContext(candidateA,true);
 const final=projectContext(candidateB,true);
 const readiness=evaluateRequiredReadiness(final.retrieval);
 const answer=evaluateAnswerParts(final.answer_parts);
 const checks=[];
 checks.push({assertion:"global retrieval status is not substituted by required readiness",pass:final.retrieval.status===c.retrieval.status,actual:{global:final.retrieval.status,requiredReadiness:readiness}});
 if(c.expected.requiredReadiness)checks.push({assertion:"required retrieval readiness contract",pass:readiness===c.expected.requiredReadiness,actual:readiness});
 if(c.expected.answer)checks.push({assertion:"answer status derived from explicit request parts, not task_role alone",pass:answer.answer_status===c.expected.answer,actual:{status:answer.answer_status,covered:answer.covered_requests,unresolved:answer.unresolved_requests}});
 if(c.expected.unresolved)checks.push({assertion:"only mapped unresolved request parts are emitted",pass:answer.unresolved_requests.map(x=>x.request_part).sort().join(",")===c.expected.unresolved.slice().sort().join(","),actual:answer.unresolved_requests});
 if(c.expected.covered)checks.push({assertion:"only evidence-supported explicit request parts are covered",pass:answer.covered_requests.map(x=>x.request_part).sort().join(",")===c.expected.covered.slice().sort().join(","),actual:answer.covered_requests});
 if(c.expected.mapping)checks.push({assertion:"missing request-part mapping blocks status assertion",pass:answer.request_part_mapping_status===c.expected.mapping&&answer.answer_status===null,actual:{mapping:answer.request_part_mapping_status,status:answer.answer_status}});
 if(c.expected.diagnostic)checks.push({assertion:"mapping gap diagnostic is explicit",pass:answer.diagnostics.some(d=>d.code===c.expected.diagnostic),actual:answer.diagnostics});
 if(c.expected.failure_kind){
  const x=final.retrieval.domains[c.retrieval.requested_domains[0]].searches[0];
  checks.push({assertion:"typed failure kind survives proposed context layers",pass:x.failure_kind===c.expected.failure_kind,actual:x});
  checks.push({assertion:"typed error code survives proposed context layers",pass:x.error_code===c.expected.error_code,actual:x});
 }
 if(c.expected.legacyDropsTyped){
  const oldSearch=legacy.retrieval.domains.product.searches[0],newSearch=final.retrieval.domains.product.searches[0];
  checks.push({assertion:"current compaction shows the documented field-loss gap",pass:oldSearch.failure_kind===undefined&&oldSearch.error_code===undefined,actual:oldSearch});
  checks.push({assertion:"candidate compaction preserves typed cause/code",pass:newSearch.failure_kind==="transport_error"&&newSearch.error_code==="LOOKUP_TRANSPORT_FAILURE",actual:newSearch});
 }
 if(c.expected.global)checks.push({assertion:"explicitly requested optional failure can still make the answer partial",pass:final.retrieval.status===c.expected.global&&c.retrieval.required_retrieval_complete===(c.expected.requiredComplete??c.retrieval.required_retrieval_complete)&&answer.answer_status===c.expected.answer,actual:{global:final.retrieval.status,required:c.retrieval.required_retrieval_complete,answer:answer.answer_status,unresolved:answer.unresolved_requests}});
 if(c.expected.diagnostic==="NON_REQUESTED_OPTIONAL_FAILURE"){}
 checkCase(c.id,checks);
}
const failed=results.filter(r=>r.status!=="PASS");
return [{json:{suite:"T-405 Retrieval Status Consumer Projection and Request-Part Contract",test_id:"T-405",evidence_status:failed.length?"FAIL":"PASS_SCOPED_SYNTHETIC_CONSUMER_PROJECTION_CONTRACT",run_scope:"synthetic no-I/O projection model only; no live node, LLM, caller or gateway",runtime_integration_claim:false,cases_total:results.length,cases_passed:results.length-failed.length,cases_failed:failed.length,assertions_total:total,assertions_passed:passed,assertions_failed:total-passed,results,observations:["Current Build Answer Context and Build Response Planning Context explicitly map search objects to status/query/counts/record IDs/error text and drop source_status/failure_kind/error_code; the proposed additive projection preserves them.","Global retrieval status is retained independently of required retrieval readiness.","task_role=optional is not synonymous with 'not a user-requested part'. If an optional task maps to an explicitly requested part and fails, that part remains unresolved and answer status is partial/unable-to-verify; an unrequested enrichment failure is diagnostic only.","A missing request-part mapping must be surfaced instead of guessing which part is covered/unresolved.","A valid-empty retrieval may complete retrieval execution but cannot establish an answer fact when no record supports the requested part."],limitations:["This is a test model, not execution of Build Answer Context, Build Response Planning Context, the Agent prompts, Response Writer Context or Response Guard.","No real LLM answer status was tested; actual prompt compliance requires an isolated deterministic or provider-backed test candidate.","No main workflow, caller, child, Sheet, CRM, Qdrant, HTTP, Product Indexer or sender ran."]}}];