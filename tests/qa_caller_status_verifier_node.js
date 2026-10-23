const actual = $input.all().map(i => i.json);
const expected = {
  CASE_SUCCESS: {status:"success",dataCount:1,code:null},
  CASE_EMPTY: {status:"success",dataCount:0,code:null},
  CASE_CHILD_ERROR: {status:"child_error",dataCount:null,code:"SYNTHETIC_CHILD_ERROR"},
  CASE_TRANSPORT_ERROR: {status:"transport_error",dataCount:null,code:"SYNTHETIC_TRANSPORT_ERROR"}
};
const assertions=[];
for (const [caseId,want] of Object.entries(expected)) {
  const rows=actual.filter(r=>r.case_id===caseId);
  assertions.push({case:caseId,assertion:"exactly_one_result",pass:rows.length===1,expected:1,actual:rows.length});
  if (rows.length!==1) continue;
  const row=rows[0];
  assertions.push({case:caseId,assertion:"status_preserved",pass:row.status===want.status,expected:want.status,actual:row.status});
  assertions.push({case:caseId,assertion:"synthetic_no_io_marker",pass:row.synthetic===true&&row.source_io===false,expected:"synthetic=true/source_io=false",actual:{synthetic:row.synthetic,source_io:row.source_io}});
  if (want.dataCount!==null) assertions.push({case:caseId,assertion:"result_count",pass:Array.isArray(row.data)&&row.data.length===want.dataCount,expected:want.dataCount,actual:Array.isArray(row.data)?row.data.length:null});
  else assertions.push({case:caseId,assertion:"error_code_preserved",pass:row.error?.code===want.code,expected:want.code,actual:row.error?.code??null});
}
const cases=Object.entries(expected).map(([case_id,want])=>{
  const row=actual.find(r=>r.case_id===case_id);
  return {case_id,expected_status:want.status,actual_status:row?.status??null,
    status:assertions.filter(a=>a.case===case_id).every(a=>a.pass)?"PASS":"FAIL"};
});
const failures=assertions.filter(a=>!a.pass);
return [{json:{
  suite:"QA caller status harness — mocked subworkflow envelopes",
  run_scope:"all subworkflow invocations target dedicated mock stub; synthetic data only; no external I/O",
  workflow_calls_expected:4,
  workflow_calls_observed:actual.length,
  cases_total:cases.length,
  cases_passed:cases.filter(c=>c.status==="PASS").length,
  cases_failed:cases.filter(c=>c.status!=="PASS").length,
  assertions_total:assertions.length,
  assertions_passed:assertions.filter(a=>a.pass).length,
  assertions_failed:failures.length,
  cases,assertions,
  limitations:[
    "Child-error and transport-error are synthetic error envelopes returned by the mock child; this does not simulate a thrown child execution failure or an actual network/transport outage.",
    "This verifies Execute Sub-workflow wiring and status-envelope handling only, not the production Product/Service callers or live gateway.",
    "No Google Sheets, CRM, Qdrant, HTTP endpoint, Product Indexer, caller/sender or real message was accessed."
  ]
}}];
