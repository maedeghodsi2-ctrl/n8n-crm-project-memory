
return $input.all().map(item => {
  const root = item.json || {};
  const p = root.body && typeof root.body === "object" ? root.body : root;
  const fail = reason => ({ json: { route_status: "blocked", reason, externalIO: false, qdrantWrite: false } });
  if (String(p.mode || "").trim().toLowerCase() !== "search") return fail("search_only_route");
  if (p.operation != null && String(p.operation).trim() && String(p.operation).trim().toLowerCase() !== "search") return fail("mode_operation_conflict");
  if (p.domain != null && String(p.domain).trim().toLowerCase() !== "service") return fail("domain_mismatch");
  if (p.collection != null && String(p.collection).trim() !== "services") return fail("collection_override");
  if (typeof p.query !== "string" || !p.query.trim()) return fail("query_required");
  if (p.filters != null && (typeof p.filters !== "object" || Array.isArray(p.filters))) return fail("filter_shape_invalid");
  const filters = p.filters && typeof p.filters === "object" && !Array.isArray(p.filters) ? p.filters : {};
  return { json: {
    route_status: "ready",
    operation: "search",
    domain: "service",
    collection: "services",
    query: p.query.trim(),
    filters,
    user_id: p.user_id == null ? null : p.user_id,
    route_binding: "service-search",
    externalIO: false,
    qdrantWrite: false
  }};
});
