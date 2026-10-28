'use strict';
// T-418 request-part v2 candidate; synthetic data and pure JavaScript only.
const CONFIG={product:{supported_fact_keys:["price","inventory","quality"]},service:{supported_fact_keys:["duration","availability"]}};
const clone=x=>JSON.parse(JSON.stringify(x)), okstr=x=>typeof x==="string"&&!!x.trim(), uniq=a=>new Set(a).size===a.length, pad=n=>String(n).padStart(3,"0");
function blocked(d){return {status:"blocked",diagnostics:[...new Set(d)]};}
function prepareLedger(planner,cfg=CONFIG){
 const d=[];if(!planner||!Array.isArray(planner.request_assignments))return blocked(["PLANNER_ASSIGNMENTS_MISSING"]);
 if(!cfg||typeof cfg!=="object")return blocked(["DOMAIN_CONFIG_MISSING"]);
 const assignments=[],parts=[],aids=[],pids=[];
 planner.request_assignments.forEach((raw,i)=>{
  raw=raw||{};const aid=okstr(raw.request_assignment_id)?raw.request_assignment_id.trim():"ra-"+pad(i+1);aids.push(aid);
  if(!okstr(raw.request_text))d.push("ASSIGNMENT_TEXT_MISSING");
  if(!["record_request","service_request","action_request","comparison_request"].includes(raw.request_kind))d.push("REQUEST_KIND_INVALID");
  if(!Array.isArray(raw.requested_parts)||!raw.requested_parts.length){d.push("ASSIGNMENT_PARTS_MISSING");return;}
  const domain=okstr(raw.owner_domain)?raw.owner_domain.trim():null,dc=domain?cfg[domain]:null,keys=dc&&Array.isArray(dc.supported_fact_keys)?dc.supported_fact_keys:null;
  const refs=[];let assigned=0;
  raw.requested_parts.forEach((rp,j)=>{
   rp=rp||{};const pid=okstr(rp.request_part_id)?rp.request_part_id.trim():"rp-"+pad(i+1)+"-"+pad(j+1);pids.push(pid);
   const txt=String(rp.request_text||"").trim();if(!txt)d.push("PART_TEXT_MISSING");
   const candidate=okstr(rp.requested_fact_key)?rp.requested_fact_key.trim():okstr(rp.fact_key)?rp.fact_key.trim():null;
   let mapping="unresolved",reason=null,key=null;
   if(raw.assignment_status==="unresolved")reason="ASSIGNMENT_UNRESOLVED";
   else if(!domain)reason="OWNER_DOMAIN_UNRESOLVED";
   else if(!keys)reason="DOMAIN_FACT_REGISTRY_MISSING";
   else if(!candidate)reason="FACT_KEY_MISSING";
   else if(!keys.includes(candidate))reason="FACT_KEY_NOT_SUPPORTED_BY_DOMAIN";
   else{mapping="assigned";key=candidate;assigned++;}
   parts.push({request_part_id:pid,request_assignment_id:aid,owner_domain:domain,request_text:txt,requested_fact_key:key,requested_fact_candidate:candidate,user_requested:true,mapping_status:mapping,unresolved_reason:reason});refs.push(pid);
  });
  if(raw.assignment_status!==undefined&&!["assigned","unresolved"].includes(raw.assignment_status))d.push("ASSIGNMENT_STATUS_INVALID");
  const status=raw.assignment_status==="unresolved"||!domain||assigned===0?"unresolved":"assigned";
  assignments.push({request_assignment_id:aid,request_text:String(raw.request_text||"").trim(),owner_domain:domain,request_kind:raw.request_kind,assignment_status:status,request_part_ids:refs,unresolved_reason:status==="unresolved"?(domain?"NO_MAPPED_REQUEST_PART":"OWNER_DOMAIN_UNRESOLVED"):null});
 });
 if(!uniq(aids))d.push("REQUEST_ASSIGNMENT_ID_DUPLICATE");if(!uniq(pids))d.push("REQUEST_PART_ID_DUPLICATE");if(d.length)return blocked(d);
 return {status:parts.some(p=>p.mapping_status==="assigned")?"ready":"ready_with_unresolved",diagnostics:[],planner_assignments:assignments,request_parts:parts,tasks:[]};
}
function defaultTasks(l){
 return l.planner_assignments.filter(a=>a.assignment_status==="assigned").map((a,i)=>({task_id:"task-"+pad(i+1),request_assignment_id:a.request_assignment_id,domain:a.owner_domain,task_role:a.owner_domain==="service"?"optional":"required",task_type:"search",mission:a.request_text,filters:{},request_part_ids:l.request_parts.filter(p=>p.request_assignment_id===a.request_assignment_id&&p.mapping_status==="assigned").map(p=>p.request_part_id)})).filter(t=>t.request_part_ids.length);
}
function mapTasks(l,seeds){
 if(!l||!["ready","ready_with_unresolved"].includes(l.status))return blocked(["LEDGER_NOT_READY"]);if(!Array.isArray(seeds))return blocked(["TASKS_ARRAY_MISSING"]);
 const d=[],as=new Map(l.planner_assignments.map(a=>[a.request_assignment_id,a])),ps=new Map(l.request_parts.map(p=>[p.request_part_id,p])),tids=[],links=[],tasks=[];
 seeds.forEach((raw,i)=>{
  const t=raw||{},tid=okstr(raw.task_id)?raw.task_id.trim():"task-"+pad(i+1);tids.push(tid);
  const refs=Array.isArray(t.request_part_ids)?t.request_part_ids:[];if(!Array.isArray(t.request_part_ids))d.push("TASK_PART_LINKS_MISSING");
  const aid=okstr(t.request_assignment_id)?t.request_assignment_id.trim():null;
  const enrichment=!aid&&refs.length===0&&t.task_role==="optional"&&t.request_link_status==="unrequested_enrichment"&&t.user_requested===false;
  if(enrichment){tasks.push({...clone(t),task_id:tid,request_assignment_id:null,request_assignment_ids:[],request_part_ids:[],request_link_status:"unrequested_enrichment",user_requested:false});return;}
  if(!aid){d.push("TASK_ASSIGNMENT_LINK_MISSING");return;}const a=as.get(aid);if(!a){d.push("TASK_ORPHAN_ASSIGNMENT_REF");return;}
  if(a.assignment_status!=="assigned")d.push("TASK_LINKS_UNRESOLVED_ASSIGNMENT");if(t.domain!==a.owner_domain)d.push("TASK_OWNER_DOMAIN_MISMATCH");
  if(!refs.length)d.push("TASK_PART_LINKS_MISSING_OR_EMPTY");if(!uniq(refs))d.push("TASK_PART_LINK_DUPLICATE");
  refs.forEach(pid=>{links.push(pid);const p=ps.get(pid);if(!p){d.push("TASK_ORPHAN_PART_REF");return;}if(p.request_assignment_id!==aid)d.push("TASK_PART_ASSIGNMENT_MISMATCH");if(p.owner_domain!==t.domain)d.push("TASK_PART_DOMAIN_MISMATCH");if(p.mapping_status!=="assigned")d.push("TASK_LINKS_UNRESOLVED_PART");});
  tasks.push({...clone(t),task_id:tid,request_assignment_id:aid,request_assignment_ids:[aid],request_part_ids:refs.slice(),request_link_status:"mapped",user_requested:true});
 });
 if(!uniq(tids))d.push("TASK_ID_DUPLICATE");
 l.request_parts.forEach(p=>{const n=links.filter(x=>x===p.request_part_id).length;if(p.mapping_status==="assigned"&&!n)d.push("ASSIGNED_PART_NOT_LINKED_TO_TASK");if(p.mapping_status==="assigned"&&n>1)d.push("ASSIGNED_PART_LINKED_MULTIPLE_TIMES");if(p.mapping_status==="unresolved"&&n)d.push("UNRESOLVED_PART_LINKED_TO_TASK");});
 if(d.length)return blocked(d);
 const final_context={planner_assignments:clone(l.planner_assignments),request_parts:clone(l.request_parts),tasks:clone(tasks)};
 return {status:l.request_parts.some(p=>p.mapping_status==="unresolved")?"ready_with_unresolved":"ready",diagnostics:[],planner_assignments:l.planner_assignments,request_parts:l.request_parts,tasks,final_context};
}
function validateProjection(s,p){
 const d=[],fields=["request_part_id","request_assignment_id","owner_domain","request_text","requested_fact_key","requested_fact_candidate","user_requested","mapping_status","unresolved_reason"];
 if(!s||!p)return {status:"blocked",diagnostics:["PROJECTION_MISSING"]};
 if(!Array.isArray(p.request_parts))d.push("PROJECTED_PARTS_MISSING");else{
  const ids=x=>x.map(v=>v.request_part_id);if(JSON.stringify(ids(s.request_parts))!==JSON.stringify(ids(p.request_parts)))d.push("PART_SET_OR_ORDER_NOT_PRESERVED");
  for(let i=0;i<Math.min(s.request_parts.length,p.request_parts.length);i++)for(const f of fields)if((s.request_parts[i][f]??null)!==(p.request_parts[i][f]??null))d.push("PART_METADATA_NOT_PRESERVED:"+f);
 }
 const tk=t=>({task_id:t.task_id,request_assignment_id:t.request_assignment_id??null,request_part_ids:t.request_part_ids,request_link_status:t.request_link_status,user_requested:t.user_requested});
 if(!Array.isArray(p.tasks)||JSON.stringify(s.tasks.map(tk))!==JSON.stringify(p.tasks.map(tk)))d.push("TASK_PART_LINKS_NOT_PRESERVED");
 return {status:d.length?"blocked":"ready",diagnostics:[...new Set(d)]};
}
function validateCoverage(parts,c){
 if(!Array.isArray(c))return {status:"blocked",diagnostics:["COVERAGE_ARRAY_MISSING"]};const d=[],ids=c.map(x=>x.request_part_id);if(!uniq(ids))d.push("COVERAGE_PART_DUPLICATE");const by=new Map(c.map(x=>[x.request_part_id,x]));
 for(const p of parts){
  const x=by.get(p.request_part_id);if(!x){d.push("COVERAGE_PART_MISSING");continue;}const claims=Array.isArray(x.claims)?x.claims:[],refs=Array.isArray(x.evidence_refs)?x.evidence_refs:[];
  if(p.mapping_status==="unresolved"){if(x.status!=="unresolved"||x.answerable!==false||claims.length||refs.length||!okstr(x.unresolved_reason))d.push("UNRESOLVED_PART_OVERCLAIMED");continue;}
  if(x.status==="supported"){if(x.answerable!==true||!refs.length||!claims.length)d.push("SUPPORTED_COVERAGE_WITHOUT_EVIDENCE");}
  else if(x.status==="valid_empty"){if(x.answerable!==false||claims.length||x.out_of_stock_claim===true)d.push("VALID_EMPTY_MISREPRESENTED_AS_STOCK_FACT");}
  else if(["retrieval_error","transport_error","malformed_result"].includes(x.status)){if(x.answerable!==false||claims.length||!okstr(x.failure_kind)||!okstr(x.error_code))d.push("RETRIEVAL_FAILURE_NOT_PRESERVED");}
  else if(x.status==="unsupported_capability"){if(x.answerable!==false||claims.length||!okstr(x.unresolved_reason))d.push("UNSUPPORTED_CAPABILITY_OVERCLAIMED");}
  else d.push("COVERAGE_STATUS_INVALID");
 }
 for(const x of c)if(!parts.some(p=>p.request_part_id===x.request_part_id))d.push("COVERAGE_ORPHAN_PART_REF");
 return {status:d.length?"blocked":"ready",diagnostics:[...new Set(d)]};
}
const ra=(text,domain,parts,kind="record_request",status="assigned",id)=>({request_assignment_id:id,request_text:text,owner_domain:domain,request_kind:kind,assignment_status:status,requested_parts:parts.map(p=>({request_text:p.text,requested_fact_key:p.fact}))});
function pipe(assignments,builder=defaultTasks){const l=prepareLedger({request_assignments:assignments});if(l.status==="blocked")return l;const m=mapTasks(l,builder(l));if(m.status==="blocked")return m;const p=validateProjection(m,m.final_context);return p.status==="ready"?m:{status:"blocked",diagnostics:p.diagnostics};}
const tests=[];function test(name,fn,expected,check){let x;try{x=fn();}catch(e){x={status:"error",diagnostics:[String(e.message||e)]};}tests.push({name,expected,actual_status:x.status,diagnostics:x.diagnostics||[],pass:x.status===expected&&(!check||check(x))});}
test("P01_single_fact",()=>pipe([ra("oil","product",[{text:"price",fact:"price"}])]),"ready",x=>x.tasks.length===1);
test("P02_two_facts_one_assignment",()=>pipe([ra("oil","product",[{text:"price",fact:"price"},{text:"stock",fact:"inventory"}])]),"ready",x=>x.tasks[0].request_part_ids.length===2);
test("P03_mixed_domains",()=>pipe([ra("oil","product",[{text:"price",fact:"price"}]),ra("oil change","service",[{text:"duration",fact:"duration"}],"service_request")]),"ready",x=>x.tasks.length===2&&x.tasks[0].domain!==x.tasks[1].domain);
test("P04_distinct_entities_same_domain_get_distinct_tasks",()=>pipe([ra("engine oil","product",[{text:"price",fact:"price"}]),ra("oil filter","product",[{text:"price",fact:"price"}])]),"ready",x=>x.tasks.length===2&&x.tasks.every(t=>t.request_assignment_ids.length===1));
test("P05_mixed_supported_and_unknown_fact",()=>pipe([ra("oil","product",[{text:"price",fact:"price"},{text:"warranty",fact:"warranty"}])]),"ready_with_unresolved",x=>x.request_parts[1].requested_fact_key===null&&x.request_parts[1].mapping_status==="unresolved"&&x.tasks[0].request_part_ids.length===1);
test("P06_all_unknown_fact_preserved",()=>pipe([ra("oil","product",[{text:"warranty",fact:"warranty"}])]),"ready_with_unresolved",x=>x.tasks.length===0&&x.request_parts.length===1);
test("P07_owner_domain_unknown",()=>pipe([ra("unknown item",null,[{text:"price",fact:"price"}])]),"ready_with_unresolved",x=>x.request_parts[0].unresolved_reason==="OWNER_DOMAIN_UNRESOLVED");
test("P08_source_assignment_unresolved",()=>pipe([ra("ambiguous item","product",[{text:"price",fact:"price"}],"record_request","unresolved")]),"ready_with_unresolved",x=>x.tasks.length===0);
test("P09_missing_parts_blocks",()=>pipe([{request_text:"oil",owner_domain:"product",request_kind:"record_request",assignment_status:"assigned"}]),"blocked",x=>x.diagnostics.includes("ASSIGNMENT_PARTS_MISSING"));
test("P10_duplicate_assignment_id",()=>pipe([ra("a","product",[{text:"price",fact:"price"}],"record_request","assigned","same"),ra("b","product",[{text:"stock",fact:"inventory"}],"record_request","assigned","same")]),"blocked",x=>x.diagnostics.includes("REQUEST_ASSIGNMENT_ID_DUPLICATE"));
test("P11_duplicate_part_id",()=>pipe([{request_text:"oil",owner_domain:"product",request_kind:"record_request",assignment_status:"assigned",requested_parts:[{request_part_id:"same",request_text:"price",requested_fact_key:"price"},{request_part_id:"same",request_text:"stock",requested_fact_key:"inventory"}]}]),"blocked",x=>x.diagnostics.includes("REQUEST_PART_ID_DUPLICATE"));
test("P12_missing_part_text",()=>pipe([ra("oil","product",[{text:"",fact:"price"}])]),"blocked",x=>x.diagnostics.includes("PART_TEXT_MISSING"));
test("P13_missing_task_assignment_link",()=>pipe([ra("oil","product",[{text:"price",fact:"price"}])],l=>[{task_id:"t1",domain:"product",task_role:"required",request_part_ids:["rp-001-001"]}]),"blocked",x=>x.diagnostics.includes("TASK_ASSIGNMENT_LINK_MISSING"));
test("P14_orphan_task_assignment",()=>pipe([ra("oil","product",[{text:"price",fact:"price"}])],l=>[{task_id:"t1",request_assignment_id:"missing",domain:"product",task_role:"required",request_part_ids:["rp-001-001"]}]),"blocked",x=>x.diagnostics.includes("TASK_ORPHAN_ASSIGNMENT_REF"));
test("P15_cross_domain_task",()=>pipe([ra("oil","product",[{text:"price",fact:"price"}])],l=>[{task_id:"t1",request_assignment_id:"ra-001",domain:"service",task_role:"required",request_part_ids:["rp-001-001"]}]),"blocked",x=>x.diagnostics.includes("TASK_OWNER_DOMAIN_MISMATCH"));
test("P16_unresolved_part_linked",()=>pipe([ra("oil","product",[{text:"warranty",fact:"warranty"}])],l=>[{task_id:"t1",request_assignment_id:"ra-001",domain:"product",task_role:"required",request_part_ids:["rp-001-001"]}]),"blocked",x=>x.diagnostics.includes("TASK_LINKS_UNRESOLVED_PART"));
test("P17_assigned_part_without_task",()=>pipe([ra("oil","product",[{text:"price",fact:"price"}])],l=>[]),"blocked",x=>x.diagnostics.includes("ASSIGNED_PART_NOT_LINKED_TO_TASK"));
test("P18_duplicate_task_links",()=>pipe([ra("oil","product",[{text:"price",fact:"price"}])],l=>[{task_id:"t1",request_assignment_id:"ra-001",domain:"product",task_role:"required",request_part_ids:["rp-001-001"]},{task_id:"t2",request_assignment_id:"ra-001",domain:"product",task_role:"required",request_part_ids:["rp-001-001"]}]),"blocked",x=>x.diagnostics.includes("ASSIGNED_PART_LINKED_MULTIPLE_TIMES"));
test("P19_explicit_unrequested_enrichment",()=>pipe([ra("oil","product",[{text:"price",fact:"price"}])],l=>[...defaultTasks(l),{task_id:"extra",domain:"service",task_role:"optional",request_part_ids:[],request_link_status:"unrequested_enrichment",user_requested:false}]),"ready",x=>x.tasks.some(t=>t.request_link_status==="unrequested_enrichment"&&!t.user_requested));
test("P20_unmarked_optional_task",()=>pipe([ra("oil","product",[{text:"price",fact:"price"}])],l=>[...defaultTasks(l),{task_id:"extra",domain:"service",task_role:"optional",request_part_ids:[]}]),"blocked",x=>x.diagnostics.includes("TASK_ASSIGNMENT_LINK_MISSING"));
test("P21_optional_role_can_be_requested",()=>pipe([ra("oil change","service",[{text:"duration",fact:"duration"}],"service_request")]),"ready",x=>x.tasks[0].task_role==="optional"&&x.tasks[0].user_requested===true);
test("P22_projection_drops_part",()=>{const x=pipe([ra("oil","product",[{text:"price",fact:"price"}])]);const p=clone(x.final_context);p.request_parts=[];return validateProjection(x,p);},"blocked",x=>x.diagnostics.includes("PART_SET_OR_ORDER_NOT_PRESERVED"));
test("P23_projection_changes_mapping_state",()=>{const x=pipe([ra("oil","product",[{text:"warranty",fact:"warranty"}])]);const p=clone(x.final_context);p.request_parts[0].mapping_status="assigned";return validateProjection(x,p);},"blocked",x=>x.diagnostics.includes("PART_METADATA_NOT_PRESERVED:mapping_status"));
test("P24_valid_empty_no_stock_claim",()=>{const x=pipe([ra("oil","product",[{text:"inventory",fact:"inventory"}])]);const p=x.request_parts[0];return validateCoverage([p],[{request_part_id:p.request_part_id,status:"valid_empty",answerable:false,claims:[],evidence_refs:[],out_of_stock_claim:false}]);},"ready");
test("P25_valid_empty_claims_out_of_stock",()=>{const x=pipe([ra("oil","product",[{text:"inventory",fact:"inventory"}])]);const p=x.request_parts[0];return validateCoverage([p],[{request_part_id:p.request_part_id,status:"valid_empty",answerable:false,claims:["out of stock"],evidence_refs:[],out_of_stock_claim:true}]);},"blocked",x=>x.diagnostics.includes("VALID_EMPTY_MISREPRESENTED_AS_STOCK_FACT"));
test("P26_retrieval_error_has_typed_code",()=>{const x=pipe([ra("oil","product",[{text:"price",fact:"price"}])]);const p=x.request_parts[0];return validateCoverage([p],[{request_part_id:p.request_part_id,status:"retrieval_error",answerable:false,claims:[],evidence_refs:[],failure_kind:"transport",error_code:"TIMEOUT"}]);},"ready");
test("P27_retrieval_error_no_error_code",()=>{const x=pipe([ra("oil","product",[{text:"price",fact:"price"}])]);const p=x.request_parts[0];return validateCoverage([p],[{request_part_id:p.request_part_id,status:"retrieval_error",answerable:false,claims:[],evidence_refs:[],failure_kind:"transport"}]);},"blocked",x=>x.diagnostics.includes("RETRIEVAL_FAILURE_NOT_PRESERVED"));
test("P28_supported_claim_requires_evidence",()=>{const x=pipe([ra("oil","product",[{text:"price",fact:"price"}])]);const p=x.request_parts[0];return validateCoverage([p],[{request_part_id:p.request_part_id,status:"supported",answerable:true,claims:["price X"],evidence_refs:[]}]);},"blocked",x=>x.diagnostics.includes("SUPPORTED_COVERAGE_WITHOUT_EVIDENCE"));
test("P29_unresolved_part_cannot_be_supported",()=>{const x=pipe([ra("oil","product",[{text:"warranty",fact:"warranty"}])]);const p=x.request_parts[0];return validateCoverage([p],[{request_part_id:p.request_part_id,status:"supported",answerable:true,claims:["warranty X"],evidence_refs:["ROW"]}]);},"blocked",x=>x.diagnostics.includes("UNRESOLVED_PART_OVERCLAIMED"));
test("P30_capability_gap_is_kept_unresolved",()=>{const x=pipe([ra("repair","service",[{text:"online booking",fact:"booking"}],"service_request")]);const p=x.request_parts[0];return validateCoverage([p],[{request_part_id:p.request_part_id,status:"unresolved",answerable:false,claims:[],evidence_refs:[],unresolved_reason:"CAPABILITY_NOT_CONFIGURED"}]);},"ready");
const failed=tests.filter(t=>!t.pass),report={test_id:"T-418",title:"Request-part lineage v2: per-assignment tasks and unresolved-part preservation",date:"2026-10-28",status:failed.length?"FAIL":"PASS_SCOPED_LOCAL_SYNTHETIC_REQUEST_PART_V2",cases_total:tests.length,cases_passed:tests.length-failed.length,cases_failed:failed.length,assertions_total:tests.length*2,assertions_passed:(tests.length-failed.length)*2,assertions_failed:failed.length*2,results:tests,limitations:["Pure local candidate contract only; not n8n runtime or LLM extraction proof.","supported_fact_keys are synthetic test configuration, not approved production source mapping.","No main workflow was changed; DATA-008/ID-001 and current prompt integration remain open."],safety:{externalIO:false,liveWorkflowExecution:false,googleSheetsReadWrite:false,qdrantWrite:false,sendPath:false}};
function runSuite(){return report;}
if(typeof module!=="undefined"&&module.exports)module.exports={prepareLedger,mapTasks,validateProjection,validateCoverage,runSuite};
