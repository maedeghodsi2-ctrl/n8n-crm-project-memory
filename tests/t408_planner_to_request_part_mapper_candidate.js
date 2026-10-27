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
if (typeof module !== "undefined" && module.exports) module.exports = {mapPlanner, report};
if (typeof process !== "undefined" && process.stdout && (typeof require === "undefined" || require.main === module)) process.stdout.write(JSON.stringify(report,null,2));
