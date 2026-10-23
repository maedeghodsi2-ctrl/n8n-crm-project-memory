const input = $input.first()?.json || {};
const scenario = String(input.scenario || "");
const caseId = String(input.case_id || "");
const common = {
  case_id: caseId,
  scenario,
  synthetic: true,
  source_io: false,
  data: null,
  error: null
};
if (scenario === "success") {
  return [{json:{...common,status:"success",data:[{id:"SYN-P-1",name:"Synthetic Oil",price:1000,unit:"تومان"}]}}];
}
if (scenario === "valid_empty") {
  return [{json:{...common,status:"success",data:[]}}];
}
if (scenario === "child_error") {
  return [{json:{...common,status:"child_error",error:{code:"SYNTHETIC_CHILD_ERROR",message:"Synthetic child failure envelope"}}}];
}
if (scenario === "transport_error") {
  return [{json:{...common,status:"transport_error",error:{code:"SYNTHETIC_TRANSPORT_ERROR",message:"Synthetic transport-failure envelope"}}}];
}
return [{json:{...common,status:"invalid_input",error:{code:"UNSUPPORTED_TEST_SCENARIO"}}}];
