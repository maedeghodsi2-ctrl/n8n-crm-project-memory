
function normalizeDigits(value){
 return String(value).replace(/[۰-۹]/g,d=>String("۰۱۲۳۴۵۶۷۸۹".indexOf(d))).replace(/[٠-٩]/g,d=>String("٠١٢٣٤٥٦٧٨٩".indexOf(d)));
}
function blocked(reason){return {status:"blocked",reason,allowed:false,externalIO:false,qdrantWrite:false};}
const routePolicy={
 "Webhook":{kind:"generic_search",domains:["product","service"]},
 "Product Search Webhook":{kind:"fixed_search",domain:"product",collection:"products"},
 "Service Search Webhook":{kind:"fixed_search",domain:"service",collection:"services"}
};
function guard(routeName,rawBody){
 const policy=routePolicy[routeName];
 if(!policy)return blocked("route_not_approved");
 const p=rawBody&&typeof rawBody==="object"&&!Array.isArray(rawBody)?{...rawBody}:{};
 if(typeof p.mode!=="string"||p.mode.trim().toLowerCase()!=="search")return blocked("public_route_requires_explicit_search");
 if(p.operation!=null&&String(p.operation).trim()&&String(p.operation).trim().toLowerCase()!=="search")return blocked("mode_operation_conflict");
 let domain,collection;
 if(policy.kind==="fixed_search"){
  domain=policy.domain;collection=policy.collection;
  if(p.domain!=null&&String(p.domain).trim().toLowerCase()!==domain)return blocked("domain_mismatch");
 }else{
  domain=String(p.domain||"").trim().toLowerCase();
  if(!policy.domains.includes(domain))return blocked("domain_required_or_unsupported");
  collection=domain==="product"?"products":"services";
 }
 if(p.collection!=null&&String(p.collection).trim()!==collection)return blocked("collection_override");
 if(typeof p.query!=="string"||!p.query.trim())return blocked("query_required");
 if(p.filters!=null&&(typeof p.filters!=="object"||Array.isArray(p.filters)))return blocked("filter_shape_invalid");
 const filters={...(p.filters||{})};
 const idField=domain==="product"?"Product_ID":"Service_ID";
 const idKey=[idField,idField.toLowerCase(),"id"].find(k=>filters[k]!==undefined&&filters[k]!==null);
 if(idKey){
  if(typeof filters[idKey]==="object")return blocked("id_filter_must_be_scalar");
  if(typeof filters[idKey]==="string"){
   const v=normalizeDigits(filters[idKey].trim());
   if(!v)return blocked("id_filter_empty");
   if(Number.isFinite(Number(v)))filters[idKey]=Number(v);
  }
 }
 return {status:"guarded",allowed:true,routeName,body:{...p,mode:"search",domain,collection,filters},externalIO:false,qdrantWrite:false};
}
function runActiveLoader(body){
 const item={json:{body}};

  const root = item.json || {};
  const p = root.body || root || {};
  const mode = String(p.mode || p.operation || "index").trim().toLowerCase();

  if (mode === "search") {
    const query = String(p.query ?? "").trim();
    if (!query) throw new Error("Retrieval search requires a non-empty query.");

    const requestedDomain = String(
      p.domain ||
      (String(p.lookup_type || "").toLowerCase().startsWith("service") ? "service" : "product")
    ).trim().toLowerCase();

    if (!["product", "service"].includes(requestedDomain)) {
      throw new Error("Unsupported retrieval domain: " + requestedDomain);
    }

    const collection = requestedDomain === "service" ? "services" : "products";
    const sourceFilters = p.filters && typeof p.filters === "object" ? p.filters : {};
    const filters = {};
    const must = [];

    function addExactFilter(field, qdrantKey, rawValue) {
      if (rawValue === undefined || rawValue === null) return;
      if (typeof rawValue === "object") {
        throw new Error("Filter '" + field + "' must be a single exact value.");
      }
      const value = typeof rawValue === "string" ? rawValue.trim() : rawValue;
      if (value === "") return;
      filters[field] = value;
      must.push({ key: qdrantKey, match: { value } });
    }

    function addRecordIdFilter(field, qdrantKey, rawValue) {
      if (rawValue === undefined || rawValue === null) return;
      if (typeof rawValue === "object") {
        throw new Error("Record identifier filter '" + field + "' must be a single value.");
      }
      let value = rawValue;
      if (typeof value === "string") {
        value = value.trim();
        if (!value) return;
        // Qdrant payload IDs are numeric in these catalogs; normalize numeric strings
        // so a CRM-resolved "1004" matches the stored integer 1004.
        if (value !== "" && Number.isFinite(Number(value))) value = Number(value);
      }
      filters[field] = value;
      must.push({ key: qdrantKey, match: { value } });
    }

    function toNumber(rawValue, label) {
      if (typeof rawValue === "number" && Number.isFinite(rawValue)) return rawValue;
      if (typeof rawValue !== "string") {
        throw new Error("Numeric filter '" + label + "' must be a number.");
      }

      const normalized = rawValue
        .trim()
        .replace(/[۰-۹]/g, d => String("۰۱۲۳۴۵۶۷۸۹".indexOf(d)))
        .replace(/[٠-٩]/g, d => String("٠١٢٣٤٥٦٧٨٩".indexOf(d)))
        .replace(/[٬,\s]/g, "");

      const value = Number(normalized);
      if (!normalized || !Number.isFinite(value)) {
        throw new Error("Numeric filter '" + label + "' has an invalid value.");
      }
      return value;
    }

    function addNumericFilter(field, qdrantKey, rawValue) {
      if (rawValue === undefined || rawValue === null) return;

      if (typeof rawValue !== "object" || Array.isArray(rawValue)) {
        const value = toNumber(rawValue, field);
        filters[field] = value;
        must.push({ key: qdrantKey, match: { value } });
        return;
      }

      const aliases = {
        gt: "gt",
        gte: "gte",
        lt: "lt",
        lte: "lte",
        min: "gte",
        max: "lte",
        min_value: "gte",
        max_value: "lte"
      };
      const range = {};

      for (const [inputKey, outputKey] of Object.entries(aliases)) {
        if (rawValue[inputKey] !== undefined && rawValue[inputKey] !== null) {
          range[outputKey] = toNumber(rawValue[inputKey], field + "." + inputKey);
        }
      }

      if (rawValue.eq !== undefined && rawValue.eq !== null) {
        const value = toNumber(rawValue.eq, field + ".eq");
        filters[field] = { eq: value };
        must.push({ key: qdrantKey, match: { value } });
        return;
      }

      if (Object.keys(range).length === 0) {
        throw new Error(
          "Numeric filter '" + field + "' must use a number or one of gt/gte/lt/lte (min/max aliases are also supported)."
        );
      }

      filters[field] = range;
      must.push({ key: qdrantKey, range });
    }

    function addNumericAliases(field, qdrantKey, source, aliasMap) {
      const range = {};
      for (const [alias, operator] of Object.entries(aliasMap)) {
        if (source[alias] !== undefined && source[alias] !== null) {
          range[operator] = toNumber(source[alias], alias);
        }
      }
      if (Object.keys(range).length) {
        filters[field] = { ...(filters[field] && typeof filters[field] === "object" ? filters[field] : {}), ...range };
        must.push({ key: qdrantKey, range });
      }
    }

    if (requestedDomain === "product") {
      addRecordIdFilter("Product_ID", "metadata.Product_ID", sourceFilters.Product_ID ?? sourceFilters.product_id ?? sourceFilters.id);
      addExactFilter("brand", "metadata.Brand", sourceFilters.brand);
      addExactFilter("car", "metadata.Car", sourceFilters.car);
      addExactFilter("category", "metadata.Category", sourceFilters.category);

      addNumericFilter("price", "metadata.Price", sourceFilters.price);
      addNumericFilter("inventory", "metadata.Inventory", sourceFilters.inventory);

      addNumericAliases("price", "metadata.Price", sourceFilters, {
        min_price: "gte",
        max_price: "lte",
        price_min: "gte",
        price_max: "lte",
        price_gt: "gt",
        price_gte: "gte",
        price_lt: "lt",
        price_lte: "lte"
      });

      addNumericAliases("inventory", "metadata.Inventory", sourceFilters, {
        min_inventory: "gte",
        max_inventory: "lte",
        inventory_min: "gte",
        inventory_max: "lte",
        inventory_gt: "gt",
        inventory_gte: "gte",
        inventory_lt: "lt",
        inventory_lte: "lte"
      });
    } else {
      addRecordIdFilter("Service_ID", "metadata.Service_ID", sourceFilters.Service_ID ?? sourceFilters.service_id ?? sourceFilters.id);
      addExactFilter("category", "metadata.Category", sourceFilters.category ?? sourceFilters.service_type);
      addExactFilter("car", "metadata.Car", sourceFilters.car ?? sourceFilters.model);
      addExactFilter("related_product", "metadata.Related_Product", sourceFilters.related_product);
      addExactFilter("brand", "metadata.Brand", sourceFilters.brand);
      addExactFilter("specification", "metadata.Specification", sourceFilters.specification);
      addExactFilter("availability", "metadata.Availability", sourceFilters.availability);
    }

    return {
      json: {
        operation: "search",
        domain: requestedDomain,
        collection,
        query,
        text: query,
        filters,
        qdrant_filter: { must },
        user_id: p.user_id ?? null
      }
    };
  }

  // Index operation. Keep the input schema mapped strictly to product fields.
  const name = p.Name || "";
  const category = p.Category || "";
  const description = p.Description || "";
  const brand = p.Brand || "";
  const car = p.Car || "";
  const price = p.Price ?? 0;
  const inventory = p.Inventory ?? 0;

  const text = `
نام محصول: ${name}

دسته:
${category}

توضیحات:
${description}

برند:
${brand}

خودرو:
${car}

قیمت:
${price}

موجودی:
${inventory}
`.trim();

  return {
    json: {
      operation: "index",
      domain: "product",
      collection: "products",
      Product_ID: p.Product_ID,
      Name: name,
      Category: category,
      Price: price,
      Inventory: inventory,
      Brand: brand,
      Car: car,
      Description: description,
      text
    }
  };

}
const cases=[
 {caseId:"AL01_generic_product_search",route:"Webhook",body:{mode:"search",domain:"product",query:"Castrol"},expect:"search"},
 {caseId:"AL02_generic_service_search",route:"Webhook",body:{mode:"search",domain:"service",query:"oil change"},expect:"search"},
 {caseId:"AL03_fixed_product_search",route:"Product Search Webhook",body:{mode:"search",query:"Castrol"},expect:"search"},
 {caseId:"AL04_fixed_service_search",route:"Service Search Webhook",body:{mode:"search",query:"oil change"},expect:"search"},
 {caseId:"AL05_missing_mode_blocked",route:"Product Search Webhook",body:{query:"Castrol"},expect:"blocked",reason:"public_route_requires_explicit_search"},
 {caseId:"AL06_index_mode_blocked",route:"Webhook",body:{mode:"index",domain:"product",Product_ID:"123"},expect:"blocked",reason:"public_route_requires_explicit_search"},
 {caseId:"AL07_operation_index_conflict",route:"Product Search Webhook",body:{mode:"search",operation:"index",query:"Castrol"},expect:"blocked",reason:"mode_operation_conflict"},
 {caseId:"AL08_wrong_product_domain",route:"Product Search Webhook",body:{mode:"search",domain:"service",query:"oil"},expect:"blocked",reason:"domain_mismatch"},
 {caseId:"AL09_wrong_service_domain",route:"Service Search Webhook",body:{mode:"search",domain:"product",query:"oil"},expect:"blocked",reason:"domain_mismatch"},
 {caseId:"AL10_collection_override",route:"Product Search Webhook",body:{mode:"search",collection:"services",query:"oil"},expect:"blocked",reason:"collection_override"},
 {caseId:"AL11_missing_query",route:"Service Search Webhook",body:{mode:"search",query:" "},expect:"blocked",reason:"query_required"},
 {caseId:"AL12_filter_array",route:"Product Search Webhook",body:{mode:"search",query:"oil",filters:["bad"]},expect:"blocked",reason:"filter_shape_invalid"},
 {caseId:"AL13_persian_product_id",route:"Product Search Webhook",body:{mode:"search",query:"oil",filters:{Product_ID:"۱۲۳"}},expect:"search",expectRecordId:123},
 {caseId:"AL14_arabic_service_id",route:"Service Search Webhook",body:{mode:"search",query:"oil change",filters:{Service_ID:"١٢٣"}},expect:"search",expectRecordId:123},
 {caseId:"AL15_invalid_route",route:"Unknown",body:{mode:"search",query:"oil",domain:"product"},expect:"blocked",reason:"route_not_approved"},
 {caseId:"AL16_generic_domain_required",route:"Webhook",body:{mode:"search",query:"oil"},expect:"blocked",reason:"domain_required_or_unsupported"},
 {caseId:"AL17_invalid_mode_blocked",route:"Service Search Webhook",body:{mode:"lookup",query:"oil"},expect:"blocked",reason:"public_route_requires_explicit_search"},
 {caseId:"AL18_non_ascii_product_id_text_preserved",route:"Product Search Webhook",body:{mode:"search",query:"oil",filters:{Product_ID:"ABC-1"}},expect:"search",expectRecordId:"ABC-1"}
];
const results=cases.map(c=>{
 const g=guard(c.route,c.body);
 let actual={status:g.status,reason:g.reason||null,operation:null,domain:null,collection:null,record_id_filter:null,qdrantWrite:g.qdrantWrite};
 if(g.allowed){
  try{
   const loaded=runActiveLoader(g.body);
   const value=Array.isArray(loaded)?loaded[0]?.json:loaded?.json;
   const idField=g.body.domain==="product"?"Product_ID":"Service_ID";
   const filter=value?.qdrant_filter?.must?.find(f=>f.key==="metadata."+idField)?.match?.value;
   actual={status:"search",reason:null,operation:value?.operation||null,domain:value?.domain||null,collection:value?.collection||null,record_id_filter:filter??null,qdrantWrite:false,outputKeys:Object.keys(value||{})};
  }catch(e){actual={status:"loader_error",reason:String(e.message||e),qdrantWrite:false};}
 }
 let pass=actual.status===c.expect&&(!c.reason||actual.reason===c.reason);
 if(c.expect==="search")pass=pass&&actual.operation==="search"&&actual.domain===(g.body?.domain||(c.route==="Product Search Webhook"?"product":c.route==="Service Search Webhook"?"service":null))&&actual.collection===(actual.domain==="product"?"products":"services");
 if(c.expectRecordId!==undefined)pass=pass&&actual.record_id_filter===c.expectRecordId;
 return {caseId:c.caseId,pass,expected:{status:c.expect,reason:c.reason||null,record_id_filter:c.expectRecordId??null},actual};
});
const failed=results.filter(x=>!x.pass);
return [{json:{test_id:"T-416",status:failed.length?"FAIL":"PASS_SCOPED_ACTIVE_LOADER_ROUTE_GUARD_CANDIDATE",active_loader_version_id:"38f32a65-5c5e-456c-b565-893d197fc7e6",active_loader_source_length:7537,cases_total:results.length,cases_passed:results.length-failed.length,cases_failed:failed.length,assertions_total:results.length*2,assertions_passed:(results.length-failed.length)*2,assertions_failed:failed.length*2,results,safety:{externalIO:false,realHTTP:false,qdrantWrite:false,indexerWorkflowExecuted:false,productionDataUsed:false},limitations:["The exact active loader source body was embedded in a separate Code-only harness after a server-side route guard; the actual Product Indexer workflow was not changed or executed.","The guard must be connected before the shared loader for all three webhook routes in any future reviewed candidate.","This test does not prove embedding API availability or live Qdrant exact filter behavior."]}}];