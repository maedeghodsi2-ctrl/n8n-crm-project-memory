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
if (typeof module !== "undefined" && module.exports) module.exports = {validate, report};
if (typeof process !== "undefined" && process.stdout && (typeof require === "undefined" || require.main === module)) process.stdout.write(JSON.stringify(report,null,2));
