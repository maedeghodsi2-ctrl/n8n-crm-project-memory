// T-409: chained synthetic regression for the Planner mapper and request-part lineage validator.
// Run with Node from the repository root: node tests/t409_planner_lineage_chain.js
// Local contract tests only; no n8n workflow, LLM, network, or external I/O.
const { validate } = require("./t407_request_part_lineage_contract.js");
const { mapPlanner } = require("./t408_planner_to_request_part_mapper_candidate.js");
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
if (typeof module !== "undefined" && module.exports) module.exports = { report };
if (typeof process !== "undefined" && process.stdout && (typeof require === "undefined" || require.main === module)) process.stdout.write(JSON.stringify(report, null, 2));
