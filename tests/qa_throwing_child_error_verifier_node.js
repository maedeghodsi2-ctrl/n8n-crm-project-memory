const received=$input.all().map(x=>x.json);
const checks=[
  {assertion:"caller_continues_after_child_error",pass:received.length===1,expected:"one handled output",actual:received.length},
  {assertion:"child_error_is_preserved",pass:typeof received[0]?.error==="string"&&received[0].error.includes("CASE_THROWN_CHILD_ERROR"),expected:"error envelope includes case id",actual:received[0]?.error??null},
  {assertion:"error_output_is_not_mislabelled_success",pass:received[0]?.error!==undefined&&received[0]?.status!=="success",expected:"error remains visible as error",actual:received[0]}
];
const failures=checks.filter(c=>!c.pass);
return [{json:{
 suite:"QA thrown-child propagation",
 status:failures.length===0?"PASS":"FAIL",
 cases_total:1,cases_passed:failures.length===0?1:0,cases_failed:failures.length?1:0,
 assertions_total:checks.length,assertions_passed:checks.filter(c=>c.pass).length,assertions_failed:failures.length,
 checks,run_scope:"synthetic thrown Code-node child error; no external I/O",
 limitations:["This does not simulate a network transport outage or a production Product/Service child.","The caller node is configured onError=continueRegularOutput only in this dedicated test harness."]
}}];
