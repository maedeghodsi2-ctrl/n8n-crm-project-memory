
function runT407() {
// T-407: Request-Part Lineage Contract Candidate (local/isolated synthetic only).
// This validates schema/link integrity, not natural-language parsing, evidence sufficiency, or production integration.
const PART_FIELDS = ["request_part_id","request_assignment_id","owner_domain","request_text","requested_fact_key","user_requested","mapping_status"];
const unique = (a) => new Set(a).size === a.length;
const same = (a,b) => Array.isArray(a) && Array.isArray(b) && a.length === b.length && a.every((v,i)=>v===b[i]);
const clone = (x) => JSON.parse(JSON.stringify(x));
function validate(x) {
  const d = [];
  const as = Array.isArray(x.planner_assignments) ? x.planner_assignments : null;
  const ps = Array.isArray(x.request_parts) ? x.request_parts : null;
  const ts = Array.isArray(x.tasks) ? x.tasks : null;
  const fps = Array.isArray(x.final_context && x.final_context.request_parts) ? x.final_context.request_parts : null;
  const fts = Array.isArray(x.final_context && x.final_context.tasks) ? x.final_context.tasks : null;
  if (!as) d.push("PLANNER_ASSIGNMENTS_MISSING");
  if (!ps || !ps.length) d.push("REQUEST_PART_LEDGER_MISSING_OR_EMPTY");
  if (!ts || !ts.length) d.push("TASKS_MISSING_OR_EMPTY");
  if (!fps) d.push("FINAL_REQUEST_PARTS_MISSING");
  if (!fts) d.push("FINAL_TASKS_MISSING");
  if (d.length) return {status:"blocked",diagnostics:[...new Set(d)]};
  const aids = as.map(a => String(a.request_assignment_id || "").trim());
  if (aids.some(v=>!v)) d.push("REQUEST_ASSIGNMENT_ID_MISSING");
  if (!unique(aids)) d.push("REQUEST_ASSIGNMENT_ID_DUPLICATE");
  const byA = new Map(as.map(a=>[String(a.request_assignment_id||"").trim(),a]));
  const tids = ts.map(t=>String(t.task_id||"").trim());
  if (tids.some(v=>!v)) d.push("TASK_ID_MISSING");
  if (!unique(tids)) d.push("TASK_ID_DUPLICATE");
  const pids = ps.map(p=>String(p.request_part_id||"").trim());
  if (pids.some(v=>!v)) d.push("REQUEST_PART_ID_MISSING");
  if (!unique(pids)) d.push("REQUEST_PART_ID_DUPLICATE");
  for (const p of ps) {
    for (const f of PART_FIELDS) {
      if (p[f] === undefined || p[f] === null || (typeof p[f]==="string" && !p[f].trim())) d.push("PART_FIELD_MISSING:"+f);
    }
    if (typeof p.user_requested !== "boolean") d.push("USER_REQUESTED_NOT_BOOLEAN");
    if (p.mapping_status !== "assigned") d.push("REQUEST_PART_NOT_ASSIGNED");
    const a = byA.get(String(p.request_assignment_id||"").trim());
    if (!a) { d.push("ORPHAN_ASSIGNMENT_REF"); continue; }
    if (!p.owner_domain || p.owner_domain !== a.owner_domain) d.push("PART_OWNER_DOMAIN_MISMATCH");
    if (a.assignment_status !== "assigned") d.push("SOURCE_ASSIGNMENT_UNRESOLVED");
    const linked = ts.filter(t=>Array.isArray(t.request_assignment_ids) && t.request_assignment_ids.includes(a.request_assignment_id));
    if (linked.length !== 1) d.push(linked.length ? "ASSIGNMENT_LINKED_TO_MULTIPLE_TASKS" : "ASSIGNMENT_NOT_LINKED_TO_TASK");
    for (const t of linked) if (t.domain !== a.owner_domain) d.push("TASK_OWNER_DOMAIN_MISMATCH");
  }
  for (const t of ts) {
    const refs = t.request_assignment_ids;
    const explicitUnrequestedEnrichment = t.task_role === "optional" &&
      t.request_link_status === "unrequested_enrichment" && t.user_requested === false;
    if (!Array.isArray(refs)) { d.push("TASK_ASSIGNMENT_LINKS_MISSING"); continue; }
    if (!refs.length) {
      if (!explicitUnrequestedEnrichment) d.push("TASK_ASSIGNMENT_LINKS_MISSING");
      continue;
    }
    if (t.request_link_status !== undefined && t.request_link_status !== "mapped") d.push("TASK_REQUEST_LINK_STATUS_MISMATCH");
    if (t.user_requested !== undefined && t.user_requested !== true) d.push("TASK_REQUESTED_FLAG_MISMATCH");
    if (!unique(refs)) d.push("TASK_ASSIGNMENT_LINK_DUPLICATE");
    for (const ref of refs) {
      const a = byA.get(String(ref));
      if (!a) d.push("TASK_ORPHAN_ASSIGNMENT_REF");
      else if (a.owner_domain !== t.domain) d.push("TASK_ASSIGNMENT_DOMAIN_MISMATCH");
    }
  }
  const fpids = fps.map(p=>String(p.request_part_id||"").trim());
  if (!unique(fpids)) d.push("FINAL_PART_ID_DUPLICATE");
  if (!same(pids,fpids)) d.push("PART_SET_OR_ORDER_NOT_PRESERVED");
  for (let i=0;i<Math.min(ps.length,fps.length);i++) {
    const proj = p => Object.fromEntries(PART_FIELDS.map(k=>[k,p[k] ?? null]));
    if (JSON.stringify(proj(ps[i])) !== JSON.stringify(proj(fps[i]))) d.push("PART_METADATA_NOT_PRESERVED");
  }
  const ftids = fts.map(t=>String(t.task_id||"").trim());
  if (!same(tids,ftids)) d.push("TASK_SET_OR_ORDER_NOT_PRESERVED");
  for (let i=0;i<Math.min(ts.length,fts.length);i++) {
    if (!same(ts[i].request_assignment_ids,fts[i].request_assignment_ids)) d.push("TASK_LINKS_NOT_PRESERVED");
    if (ts[i].request_link_status !== fts[i].request_link_status || ts[i].user_requested !== fts[i].user_requested) d.push("TASK_REQUEST_SCOPE_NOT_PRESERVED");
  }
  return {status:d.length?"blocked":"ready",diagnostics:[...new Set(d)]};
}
function base() {
  const assignments=[{request_assignment_id:"ra1",request_text:"engine oil",owner_domain:"product",request_kind:"record_request",assignment_status:"assigned"}];
  const parts=[{request_part_id:"rp-price",request_assignment_id:"ra1",owner_domain:"product",request_text:"price",requested_fact_key:"price",user_requested:true,mapping_status:"assigned"}];
  const tasks=[{task_id:"task-product",domain:"product",task_role:"required",task_type:"search",mission:"engine oil",filters:{},request_assignment_ids:["ra1"]}];
  return {planner_assignments:assignments,request_parts:parts,tasks,final_context:{request_parts:clone(parts),tasks:clone(tasks)}};
}
const results=[];
function test(name,input,expected,check=()=>true) {
  const actual=validate(input);
  const pass=actual.status===expected && check(actual,input);
  results.push({case:name,expected,actual,status:pass?"PASS":"FAIL"});
}
const legacy={planner_assignments:[{request_text:"engine oil",owner_domain:"product",request_kind:"record_request",assignment_status:"assigned"}],request_parts:[],tasks:[{domain:"product",task_role:"required",task_type:"search",mission:"engine oil",filters:{}}],final_context:{tasks:[{domain:"product"}]}};
test("L01_legacy_contract_fails_closed",legacy,"blocked",a=>a.diagnostics.includes("REQUEST_PART_LEDGER_MISSING_OR_EMPTY"));
test("L02_single_part_valid",base(),"ready");
const two=base(); two.request_parts.push({...two.request_parts[0],request_part_id:"rp-inventory",requested_fact_key:"inventory"}); two.final_context.request_parts=clone(two.request_parts);
test("L03_two_facts_one_entity_stay_distinct",two,"ready",(_,x)=>x.request_parts.length===2&&new Set(x.request_parts.map(p=>p.request_assignment_id)).size===1);
const mixed=base(); mixed.planner_assignments.push({request_assignment_id:"ra2",request_text:"oil change",owner_domain:"service",request_kind:"service_request",assignment_status:"assigned"}); mixed.request_parts.push({request_part_id:"rp-duration",request_assignment_id:"ra2",owner_domain:"service",request_text:"duration",requested_fact_key:"duration",user_requested:true,mapping_status:"assigned"}); mixed.tasks.push({task_id:"task-service",domain:"service",task_role:"optional",task_type:"search",mission:"oil change",filters:{},request_assignment_ids:["ra2"]}); mixed.final_context={request_parts:clone(mixed.request_parts),tasks:clone(mixed.tasks)};
test("L04_mixed_domains_linked",mixed,"ready");
const missingId=base(); missingId.request_parts[0].request_part_id=""; missingId.final_context.request_parts=clone(missingId.request_parts);
test("L05_missing_part_id_blocks",missingId,"blocked",a=>a.diagnostics.includes("REQUEST_PART_ID_MISSING"));
const dupPart=base(); dupPart.request_parts.push({...dupPart.request_parts[0],requested_fact_key:"inventory"}); dupPart.final_context.request_parts=clone(dupPart.request_parts);
test("L06_duplicate_part_id_blocks",dupPart,"blocked",a=>a.diagnostics.includes("REQUEST_PART_ID_DUPLICATE"));
const wrongOwner=base(); wrongOwner.request_parts[0].owner_domain="service"; wrongOwner.final_context.request_parts=clone(wrongOwner.request_parts);
test("L07_owner_mismatch_blocks",wrongOwner,"blocked",a=>a.diagnostics.includes("PART_OWNER_DOMAIN_MISMATCH"));
const orphan=base(); orphan.request_parts[0].request_assignment_id="ra-gone"; orphan.final_context.request_parts=clone(orphan.request_parts);
test("L08_orphan_assignment_blocks",orphan,"blocked",a=>a.diagnostics.includes("ORPHAN_ASSIGNMENT_REF"));
const noLink=base(); noLink.tasks[0].request_assignment_ids=[]; noLink.final_context.tasks=clone(noLink.tasks);
test("L09_task_link_missing_blocks",noLink,"blocked",a=>a.diagnostics.includes("TASK_ASSIGNMENT_LINKS_MISSING"));
const dropPart=base(); dropPart.final_context.request_parts=[];
test("L10_projection_dropping_part_blocks",dropPart,"blocked",a=>a.diagnostics.includes("PART_SET_OR_ORDER_NOT_PRESERVED"));
const dropLink=base(); dropLink.final_context.tasks[0].request_assignment_ids=[];
test("L11_projection_dropping_task_link_blocks",dropLink,"blocked",a=>a.diagnostics.includes("TASK_LINKS_NOT_PRESERVED"));
const dupAssign=base(); dupAssign.planner_assignments.push({...dupAssign.planner_assignments[0],request_text:"another item"});
test("L12_duplicate_assignment_id_blocks",dupAssign,"blocked",a=>a.diagnostics.includes("REQUEST_ASSIGNMENT_ID_DUPLICATE"));
const unresolved=base(); unresolved.planner_assignments[0].assignment_status="unresolved";
test("L13_unresolved_owner_blocks",unresolved,"blocked",a=>a.diagnostics.includes("SOURCE_ASSIGNMENT_UNRESOLVED"));
const noFact=base(); noFact.request_parts[0].requested_fact_key=""; noFact.final_context.request_parts=clone(noFact.request_parts);
test("L14_missing_fact_key_blocks",noFact,"blocked",a=>a.diagnostics.includes("PART_FIELD_MISSING:requested_fact_key"));
const opt=base(); opt.tasks[0].task_role="optional"; opt.final_context.tasks=clone(opt.tasks);
test("L15_optional_task_can_still_be_requested",opt,"ready",(_,x)=>x.request_parts[0].user_requested===true&&x.tasks[0].task_role==="optional");
const multi=base(); multi.planner_assignments.push({request_assignment_id:"ra2",request_text:"oil filter",owner_domain:"product",request_kind:"record_request",assignment_status:"assigned"}); multi.request_parts.push({request_part_id:"rp-filter-price",request_assignment_id:"ra2",owner_domain:"product",request_text:"oil filter price",requested_fact_key:"price",user_requested:true,mapping_status:"assigned"}); multi.tasks[0].request_assignment_ids.push("ra2"); multi.final_context={request_parts:clone(multi.request_parts),tasks:clone(multi.tasks)};
test("L16_multiple_assignments_same_domain_explicitly_linked",multi,"ready",(_,x)=>x.tasks.length===1&&x.tasks[0].request_assignment_ids.length===2&&x.request_parts.length===2);
const enrich=base(); enrich.tasks.push({task_id:"task-enrichment",domain:"service",task_role:"optional",task_type:"search",mission:"opportunistic enrichment",filters:{},request_assignment_ids:[],request_link_status:"unrequested_enrichment",user_requested:false}); enrich.final_context.tasks=clone(enrich.tasks);
test("L17_explicit_unrequested_optional_enrichment_is_not_an_answer_part",enrich,"ready",(_,x)=>x.tasks[1].request_link_status==="unrequested_enrichment"&&x.tasks[1].user_requested===false&&x.request_parts.length===1);
const unmarked=base(); unmarked.tasks[0].task_role="optional"; unmarked.tasks[0].request_assignment_ids=[]; unmarked.final_context.tasks=clone(unmarked.tasks);
test("L18_empty_optional_link_without_explicit_enrichment_marker_blocks",unmarked,"blocked",a=>a.diagnostics.includes("TASK_ASSIGNMENT_LINKS_MISSING"));
const failed=results.filter(r=>r.status!=="PASS");
const report={suite:"T-407 Request-Part Lineage Contract Candidate",test_id:"T-407",evidence_status:failed.length?"FAIL":"PASS_SCOPED_LOCAL_SYNTHETIC_LINEAGE_CONTRACT",run_scope:"pure JavaScript; synthetic only; no external I/O",production_integration_claim:false,cases_total:results.length,cases_passed:results.length-failed.length,cases_failed:failed.length,results,limitations:["Schema/linkage only; no NLP requested-fact extraction or evidence sufficiency.","Proposed fields are not confirmed production fields.","Local execution does not replace an isolated n8n harness or current-draft parity check."]};

return { validate, report };
}
function runT408() {
// T-408: Planner-to-request-part mapper candidate; synthetic only, no live workflow or I/O.
const clone = x => JSON.parse(JSON.stringify(x));
const unique = xs => new Set(xs).size === xs.length;
function mapPlanner(planner, tasks, config) {
  const errors=[], warnings=[];
  if (!planner || !Array.isArray(planner.request_assignments)) errors.push("PLANNER_ASSIGNMENTS_MISSING");
  if (!Array.isArray(tasks)) errors.push("TASKS_ARRAY_MISSING");
  if (!config || typeof config!=="object") errors.push("DOMAIN_CONFIG_MISSING");
  if (errors.length) return {status:"blocked",diagnostics:[...new Set(errors)],warnings,request_parts:[],planner_assignments:[],tasks:[]};
  const required=Array.isArray(planner.required_domains)?planner.required_domains:[];
  const optional=Array.isArray(planner.optional_domains)?planner.optional_domains:[];
  if (!unique(required) || !unique(optional)) errors.push("DOMAIN_LIST_DUPLICATE");
  if (required.some(d=>optional.includes(d))) errors.push("DOMAIN_ROLE_OVERLAP");
  const roleByDomain=new Map([...required.map(d=>[d,"required"]),...optional.map(d=>[d,"optional"])]);
  const assignments=planner.request_assignments;
  const assignmentIds=[],partIds=[],outAssignments=[],parts=[];
  for(let i=0;i<assignments.length;i++) {
    const a=assignments[i]||{};
    const id=String(a.request_assignment_id||("assign-"+String(i+1).padStart(3,"0"))).trim();
    if(!id) errors.push("ASSIGNMENT_ID_MISSING");
    assignmentIds.push(id);
    const domain=String(a.owner_domain||"").trim();
    if(!domain) errors.push("ASSIGNMENT_OWNER_MISSING");
    if(!roleByDomain.has(domain)) errors.push("ASSIGNMENT_DOMAIN_NOT_SELECTED");
    const dc=config[domain];
    if(!dc || !Array.isArray(dc.supported_fact_keys)) errors.push("DOMAIN_FACT_REGISTRY_MISSING");
    if(a.assignment_status!=="assigned") errors.push("ASSIGNMENT_UNRESOLVED");
    if(!["record_request","service_request"].includes(a.request_kind)) errors.push("REQUEST_KIND_INVALID");
    if(!Array.isArray(a.requested_parts) || !a.requested_parts.length) errors.push("ASSIGNMENT_PARTS_MISSING");
    const partRefs=[];
    for(let j=0;j<(Array.isArray(a.requested_parts)?a.requested_parts.length:0);j++) {
      const p=a.requested_parts[j]||{};
      const pid=String(p.request_part_id||("part-"+String(i+1).padStart(3,"0")+"-"+String(j+1).padStart(2,"0"))).trim();
      partIds.push(pid); partRefs.push(pid);
      const fact=String(p.requested_fact_key||p.fact_key||"").trim();
      const pDomain=String(p.owner_domain||domain).trim();
      if(!pid) errors.push("PART_ID_MISSING");
      if(!String(p.request_text||"").trim()) errors.push("PART_TEXT_MISSING");
      if(!fact) errors.push("FACT_KEY_MISSING");
      if(pDomain!==domain) errors.push("PART_OWNER_DOMAIN_MISMATCH");
      if(p.user_requested===false) errors.push("ASSIGNMENT_PART_MARKED_NOT_REQUESTED");
      if(dc && Array.isArray(dc.supported_fact_keys) && fact && !dc.supported_fact_keys.includes(fact)) errors.push("FACT_KEY_NOT_SUPPORTED_BY_DOMAIN");
      parts.push({request_part_id:pid,request_assignment_id:id,owner_domain:domain,request_text:String(p.request_text||"").trim(),requested_fact_key:fact,user_requested:true,mapping_status:"assigned"});
    }
    outAssignments.push({request_assignment_id:id,request_text:String(a.request_text||"").trim(),owner_domain:domain,request_kind:a.request_kind,assignment_status:a.assignment_status,request_part_ids:partRefs});
  }
  if(!unique(assignmentIds)) errors.push("ASSIGNMENT_ID_DUPLICATE");
  if(!unique(partIds)) errors.push("PART_ID_DUPLICATE");
  const normalizedTasks=[],taskIds=[];
  for(let i=0;i<tasks.length;i++) {
    const t=tasks[i]||{},domain=String(t.domain||"").trim(),expectedRole=roleByDomain.get(domain);
    if(!domain || !expectedRole) errors.push("TASK_DOMAIN_NOT_SELECTED");
    if(t.task_role!==expectedRole) errors.push("TASK_ROLE_MISMATCH");
    const dc=config[domain];
    if(!dc || !Array.isArray(dc.supported_fact_keys)) errors.push("TASK_DOMAIN_CONFIG_MISSING");
    const owned=outAssignments.filter(a=>a.owner_domain===domain).map(a=>a.request_assignment_id);
    const tid=String(t.task_id||("task-"+String(i+1).padStart(3,"0"))).trim();
    taskIds.push(tid);
    const requestLinkStatus=owned.length?"mapped":t.task_role==="optional"?"unrequested_enrichment":"unmapped";
    normalizedTasks.push({...t,task_id:tid,request_assignment_ids:owned,request_link_status:requestLinkStatus,user_requested:owned.length>0});
    if(!owned.length && t.task_role==="optional") warnings.push("OPTIONAL_TASK_WITHOUT_REQUEST_ASSIGNMENT:"+domain);
    else if(!owned.length && t.task_role==="required") errors.push("REQUIRED_TASK_WITHOUT_REQUEST_ASSIGNMENT");
  }
  if(!unique(taskIds)) errors.push("TASK_ID_DUPLICATE");
  for(const a of outAssignments) {
    const matches=normalizedTasks.filter(t=>t.domain===a.owner_domain);
    if(matches.length!==1) errors.push(matches.length===0?"ASSIGNMENT_WITHOUT_TASK":"DOMAIN_HAS_AMBIGUOUS_TASKS");
  }
  if(errors.length) return {status:"blocked",diagnostics:[...new Set(errors)],warnings:[...new Set(warnings)],request_parts:[],planner_assignments:[],tasks:[]};
  const enrichedTasks=normalizedTasks.map(t=>({...t,request_assignment_ids:[...t.request_assignment_ids]}));
  const finalContext={request_parts:clone(parts),tasks:clone(enrichedTasks)};
  return {status:"ready",diagnostics:[],warnings:[...new Set(warnings)],planner_assignments:outAssignments,request_parts:parts,tasks:enrichedTasks,final_context:finalContext};
}
function fixture() {
 return {
  planner:{planner_status:"planned",required_domains:["product"],optional_domains:[],request_assignments:[{request_text:"engine oil",owner_domain:"product",request_kind:"record_request",assignment_status:"assigned",requested_parts:[{request_text:"price",requested_fact_key:"price"}]}]},
  tasks:[{domain:"product",task_role:"required",task_type:"search",mission:"engine oil",filters:{}}],
  config:{product:{supported_fact_keys:["price","inventory","quality"]},service:{supported_fact_keys:["availability","duration"]}}
 };
}
const cases=[];
function add(name,mutate,expected,assert=()=>true) { const f=fixture(); mutate(f); const actual=mapPlanner(f.planner,f.tasks,f.config); cases.push({case:name,status:actual.status===expected&&assert(actual,f)?"PASS":"FAIL",expected,actual}); }
add("M01_current_planner_without_requested_parts_blocks",f=>delete f.planner.request_assignments[0].requested_parts,"blocked",a=>a.diagnostics.includes("ASSIGNMENT_PARTS_MISSING"));
add("M02_single_fact_maps",()=>{},"ready",a=>a.request_parts.length===1&&a.request_parts[0].requested_fact_key==="price");
add("M03_two_facts_same_entity_stay_distinct",f=>f.planner.request_assignments[0].requested_parts.push({request_text:"stock",requested_fact_key:"inventory"}),"ready",a=>a.request_parts.length===2&&new Set(a.request_parts.map(p=>p.request_assignment_id)).size===1);
add("M04_mixed_domains_map_separately",f=>{f.planner.required_domains=["product"];f.planner.optional_domains=["service"];f.planner.request_assignments.push({request_text:"oil change",owner_domain:"service",request_kind:"service_request",assignment_status:"assigned",requested_parts:[{request_text:"duration",requested_fact_key:"duration"}]});f.tasks.push({domain:"service",task_role:"optional",task_type:"search",mission:"oil change",filters:{}});},"ready",a=>a.request_parts.length===2&&a.tasks[1].request_assignment_ids.length===1);
add("M05_unrequested_optional_enrichment_adds_no_part",f=>{f.planner.optional_domains=["service"];f.tasks.push({domain:"service",task_role:"optional",task_type:"search",mission:"related service",filters:{}});},"ready",a=>a.request_parts.length===1&&a.warnings.includes("OPTIONAL_TASK_WITHOUT_REQUEST_ASSIGNMENT:service")&&a.tasks[1].request_link_status==="unrequested_enrichment"&&a.tasks[1].user_requested===false);
add("M06_explicit_optional_request_is_preserved",f=>{f.planner.optional_domains=["product"];f.planner.required_domains=[];f.planner.request_assignments[0].owner_domain="product";f.tasks[0].task_role="optional";},"ready",a=>a.request_parts[0].user_requested===true&&a.tasks[0].task_role==="optional");
add("M07_missing_owner_blocks",f=>{f.planner.request_assignments[0].owner_domain="";},"blocked",a=>a.diagnostics.includes("ASSIGNMENT_OWNER_MISSING"));
add("M08_unresolved_assignment_blocks",f=>{f.planner.request_assignments[0].assignment_status="unresolved";},"blocked",a=>a.diagnostics.includes("ASSIGNMENT_UNRESOLVED"));
add("M09_unconfigured_domain_blocks",f=>{f.planner.required_domains=["unknown"];f.planner.request_assignments[0].owner_domain="unknown";},"blocked",a=>a.diagnostics.includes("DOMAIN_FACT_REGISTRY_MISSING"));
add("M10_unsupported_fact_key_blocks",f=>{f.planner.request_assignments[0].requested_parts[0].requested_fact_key="imagined_field";},"blocked",a=>a.diagnostics.includes("FACT_KEY_NOT_SUPPORTED_BY_DOMAIN"));
add("M11_missing_fact_key_blocks",f=>{f.planner.request_assignments[0].requested_parts[0].requested_fact_key="";},"blocked",a=>a.diagnostics.includes("FACT_KEY_MISSING"));
add("M12_duplicate_assignment_ids_block",f=>{f.planner.request_assignments[0].request_assignment_id="A1";f.planner.request_assignments.push({...f.planner.request_assignments[0],request_text:"another"});},"blocked",a=>a.diagnostics.includes("ASSIGNMENT_ID_DUPLICATE"));
add("M13_duplicate_part_ids_block",f=>{f.planner.request_assignments[0].requested_parts=[{request_part_id:"p1",request_text:"price",requested_fact_key:"price"},{request_part_id:"p1",request_text:"stock",requested_fact_key:"inventory"}];},"blocked",a=>a.diagnostics.includes("PART_ID_DUPLICATE"));
add("M14_assignment_without_task_blocks",f=>{f.tasks=[];},"blocked",a=>a.diagnostics.includes("ASSIGNMENT_WITHOUT_TASK"));
add("M15_multiple_tasks_same_domain_are_ambiguous",f=>{f.tasks.push({...f.tasks[0],mission:"second task"});},"blocked",a=>a.diagnostics.includes("DOMAIN_HAS_AMBIGUOUS_TASKS"));
add("M16_role_mismatch_blocks",f=>{f.planner.required_domains=[];f.planner.optional_domains=["product"];},"blocked",a=>a.diagnostics.includes("TASK_ROLE_MISMATCH"));
add("M17_part_owner_mismatch_blocks",f=>{f.planner.request_assignments[0].requested_parts[0].owner_domain="service";},"blocked",a=>a.diagnostics.includes("PART_OWNER_DOMAIN_MISMATCH"));
add("M18_ids_are_generated_deterministically_when_absent",f=>{delete f.planner.request_assignments[0].request_assignment_id;delete f.tasks[0].task_id;},"ready",a=>a.planner_assignments[0].request_assignment_id==="assign-001"&&a.tasks[0].task_id==="task-001");
const failed=cases.filter(c=>c.status!=="PASS");
const report={suite:"T-408 Planner-to-Request-Part Mapper Candidate (Synthetic Only)",test_id:"T-408",evidence_status:failed.length?"FAIL":"PASS_SCOPED_LOCAL_SYNTHETIC_PLANNER_MAPPING",run_scope:"isolated JavaScript model; synthetic config/planner/tasks only; no n8n, LLM, network, live workflow or external I/O",production_integration_claim:false,cases_total:cases.length,cases_passed:cases.length-failed.length,cases_failed:failed.length,results:cases,limitations:["request assignments with requested_parts and supported_fact_keys are proposed fields, not current production fields.","No natural-language extraction or LLM behavior was tested.","The task/domain contract assumes one emitted task per selected domain, matching the archived Task Generator prompt; current-draft parity is unverified."]};

return { mapPlanner, report };
}
function runT409(validate, mapPlanner) {
// T-409: chained synthetic regression for the Planner mapper and request-part lineage validator.
// Run with Node from the repository root: node tests/t409_planner_lineage_chain.js
// Local contract tests only; no n8n workflow, LLM, network, or external I/O.


const base = () => ({
  planner: {
    planner_status: "planned",
    required_domains: ["product"],
    optional_domains: [],
    request_assignments: [{
      request_text: "engine oil",
      owner_domain: "product",
      request_kind: "record_request",
      assignment_status: "assigned",
      requested_parts: [{ request_text: "price", requested_fact_key: "price" }]
    }]
  },
  tasks: [{ domain: "product", task_role: "required", task_type: "search", mission: "engine oil", filters: {} }],
  config: {
    product: { supported_fact_keys: ["price", "inventory", "quality"] },
    service: { supported_fact_keys: ["availability", "duration"] }
  }
});
const cases = [];
function run(name, mutate, expectedMapper, expectedLineage, postMap = m => m) {
  const f = base();
  mutate(f);
  let mapped = mapPlanner(f.planner, f.tasks, f.config);
  const mapOK = mapped.status === expectedMapper;
  let lineage = null;
  if (mapped.status === "ready") {
    mapped = postMap(mapped);
    lineage = validate({
      planner_assignments: mapped.planner_assignments,
      request_parts: mapped.request_parts,
      tasks: mapped.tasks,
      final_context: mapped.final_context
    });
  }
  const lineageOK = expectedLineage === "not_run" ? lineage === null : lineage && lineage.status === expectedLineage;
  cases.push({
    case: name,
    status: mapOK && lineageOK ? "PASS" : "FAIL",
    expected: { mapper: expectedMapper, lineage: expectedLineage },
    actual: {
      mapper: mapped.status,
      lineage: lineage ? lineage.status : null,
      mapperDiagnostics: mapped.diagnostics || [],
      lineageDiagnostics: lineage ? lineage.diagnostics : []
    }
  });
}
run("J01_single_part_mapper_to_lineage", () => {}, "ready", "ready");
run("J02_two_facts_one_assignment", f => {
  f.planner.request_assignments[0].requested_parts.push({ request_text: "stock", requested_fact_key: "inventory" });
}, "ready", "ready");
run("J03_mixed_product_service_domains", f => {
  f.planner.required_domains = ["product"];
  f.planner.optional_domains = ["service"];
  f.planner.request_assignments.push({
    request_text: "oil change", owner_domain: "service", request_kind: "service_request",
    assignment_status: "assigned", requested_parts: [{ request_text: "duration", requested_fact_key: "duration" }]
  });
  f.tasks.push({ domain: "service", task_role: "optional", task_type: "search", mission: "oil change", filters: {} });
}, "ready", "ready");
run("J04_unrequested_optional_enrichment_explicitly_marked", f => {
  f.planner.optional_domains = ["service"];
  f.tasks.push({ domain: "service", task_role: "optional", task_type: "search", mission: "enrichment", filters: {} });
}, "ready", "ready");
run("J05_explicit_request_in_optional_domain", f => {
  f.planner.required_domains = [];
  f.planner.optional_domains = ["product"];
  f.tasks[0].task_role = "optional";
}, "ready", "ready");
run("J06_current_planner_shape_without_fact_parts_fails_closed", f => {
  delete f.planner.request_assignments[0].requested_parts;
}, "blocked", "not_run");
run("J07_lossy_final_projection_fails_lineage", () => {}, "ready", "blocked", m => {
  m.final_context.request_parts = [];
  return m;
});
run("J08_unrequested_enrichment_without_marker_fails_lineage", f => {
  f.planner.optional_domains = ["service"];
  f.tasks.push({ domain: "service", task_role: "optional", task_type: "search", mission: "enrichment", filters: {} });
}, "ready", "blocked", m => {
  const finalTask = m.final_context.tasks.find(t => t.domain === "service");
  delete finalTask.request_link_status;
  delete finalTask.user_requested;
  const actualTask = m.tasks.find(t => t.domain === "service");
  delete actualTask.request_link_status;
  delete actualTask.user_requested;
  return m;
});
run("J09_unsupported_fact_key_fails_closed", f => {
  f.planner.request_assignments[0].requested_parts[0].requested_fact_key = "invented";
}, "blocked", "not_run");
const failed = cases.filter(c => c.status !== "PASS");
const report = {
  suite: "T-409 Planner Mapper to Request-Part Lineage Chain",
  test_id: "T-409",
  evidence_status: failed.length ? "FAIL" : "PASS_SCOPED_LOCAL_SYNTHETIC_PLANNER_LINEAGE_CHAIN",
  run_scope: "Node.js local contract test using sibling synthetic candidate functions; no n8n, LLM, network, live workflow, or external I/O",
  production_integration_claim: false,
  cases_total: cases.length,
  cases_passed: cases.length - failed.length,
  cases_failed: failed.length,
  results: cases,
  limitations: [
    "This chains synthetic candidate functions and does not prove current production fields.",
    "No natural-language fact extraction, live LLM behavior, or evidence sufficiency is tested.",
    "Current-draft parity remains blocked by n8n MCP internal errors."
  ]
};

return report;
}
const t407=runT407();
const t408=runT408();
const t409=runT409(t407.validate,t408.mapPlanner);

// Current-draft-shaped output: Planner assigns a domain, but has no request-part/fact-key ledger.
const currentPlanner = {
  planner_status: "planned",
  required_domains: ["product"],
  optional_domains: [],
  request_assignments: [{
    request_text: "engine oil",
    owner_domain: "product",
    request_kind: "record_request",
    assignment_status: "assigned"
  }]
};
const currentTasks = [{
  domain: "product", task_role: "required", task_type: "search",
  mission: "engine oil", filters: {}
}];
const domainConfig = {
  product: { supported_fact_keys: ["price", "inventory", "quality"] },
  service: { supported_fact_keys: ["availability", "duration"] }
};
const currentShape = t408.mapPlanner(currentPlanner, currentTasks, domainConfig);

// Additive candidate fixture carries explicit per-fact requested_parts; this is NOT a production field claim.
const candidatePlanner = JSON.parse(JSON.stringify(currentPlanner));
candidatePlanner.request_assignments[0].requested_parts = [
  { request_text: "price", requested_fact_key: "price" },
  { request_text: "stock", requested_fact_key: "inventory" }
];
const candidate = t408.mapPlanner(candidatePlanner, currentTasks, domainConfig);
const candidateLineage = candidate.status === "ready" ? t407.validate({
  planner_assignments: candidate.planner_assignments,
  request_parts: candidate.request_parts,
  tasks: candidate.tasks,
  final_context: candidate.final_context
}) : {status:"not_run",diagnostics:["MAPPER_NOT_READY"]};

// A lossy downstream projection representative of dropping the additive ledger must fail closed.
const lossy = candidate.status === "ready" ? JSON.parse(JSON.stringify(candidate)) : null;
if (lossy) {
  lossy.final_context.request_parts = [];
}
const lossyLineage = lossy ? t407.validate({
  planner_assignments: lossy.planner_assignments,
  request_parts: lossy.request_parts,
  tasks: lossy.tasks,
  final_context: lossy.final_context
}) : {status:"not_run",diagnostics:["MAPPER_NOT_READY"]};

const integrationChecks = [
  {name:"current-draft-shaped-planner-without-requested_parts_blocks",pass:currentShape.status==="blocked" && currentShape.diagnostics.includes("ASSIGNMENT_PARTS_MISSING"),actual:{status:currentShape.status,diagnostics:currentShape.diagnostics}},
  {name:"additive-candidate-per-fact-request_parts_maps",pass:candidate.status==="ready"&&candidate.request_parts.length===2&&candidate.tasks[0].request_assignment_ids.length===1,actual:{status:candidate.status,requestPartCount:candidate.request_parts.length,taskLinks:candidate.tasks[0].request_assignment_ids}},
  {name:"candidate-lineage-validates-through-final-context",pass:candidateLineage.status==="ready",actual:candidateLineage},
  {name:"lossy-final-projection-fails-closed",pass:lossyLineage.status==="blocked"&&(lossyLineage.diagnostics.includes("REQUEST_PART_LEDGER_MISSING_OR_EMPTY")||lossyLineage.diagnostics.includes("PART_SET_OR_ORDER_NOT_PRESERVED")),actual:lossyLineage}
];
const suites=[
  {test_id:"T-407",status:t407.report.evidence_status,cases_total:t407.report.cases_total,cases_passed:t407.report.cases_passed,cases_failed:t407.report.cases_failed,assertions_total:t407.report.cases_total},
  {test_id:"T-408",status:t408.report.evidence_status,cases_total:t408.report.cases_total,cases_passed:t408.report.cases_passed,cases_failed:t408.report.cases_failed},
  {test_id:"T-409",status:t409.evidence_status,cases_total:t409.cases_total,cases_passed:t409.cases_passed,cases_failed:t409.cases_failed}
];
const failedSuites=suites.filter(s=>s.cases_failed!==0);
const failedChecks=integrationChecks.filter(x=>!x.pass);
return [{
 json:{
  test_id:"T-412",
  status:failedSuites.length===0&&failedChecks.length===0?"PASS_SCOPED_N8N_SYNTHETIC_REQUEST_PART_LINEAGE":"FAIL",
  run_scope:"Dedicated manual-trigger + Code-only n8n harness; synthetic fixtures; no credentials or external I/O.",
  source_commits:{
   T407:"b9b6139ed9924b6321389b32660822aae1f34f68",
   T408:"ef0574aa03f8404900945788836658f750409a9e",
   T409:"a3e2cb24e9066d586ed748cbcd42dd169b880bd3"
  },
  suites,
  integration_checks:{total:integrationChecks.length,passed:integrationChecks.length-failedChecks.length,failed:failedChecks.length,results:integrationChecks},
  total_candidate_cases:suites.reduce((n,s)=>n+s.cases_total,0),
  total_candidate_cases_passed:suites.reduce((n,s)=>n+s.cases_passed,0),
  total_candidate_failures:failedSuites.reduce((n,s)=>n+s.cases_failed,0),
  release_limitations:[
   "Current Planner output has request_assignments but does not emit requested_parts/requested_fact_key.",
   "Task Generator output schema is tasks/optional_domains only; downstream Build Final Tasks and Knowledge Builder do not create a stable request-part ledger.",
   "This harness validates candidate contracts only. It does not modify or execute the main workflow, use LLMs, or prove actual response/Guard behavior.",
   "Physical identity mapping, DATA-008 headers, source-of-truth approval, Product Indexer, sender/delivery, persistence/memory and performance gates remain open."
  ]
 }
}];