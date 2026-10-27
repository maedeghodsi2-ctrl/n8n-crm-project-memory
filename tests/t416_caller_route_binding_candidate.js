// T-416 candidate code for isolated testing.
// Intended to be evaluated with new Function(source)() or in a Code-only n8n node.
// It does not call any network, webhook, HTTP, Sheets, or Qdrant service.
const routes={
 product:{kind:"search",domain:"product",collection:"products"},
 service:{kind:"search",domain:"service",collection:"services"},
 ingest:{kind:"ingest",domain:"product",collection:"products",sources:["SYNTH-SOURCE-01"]}
};
const fail=reason=>({status:"blocked",reason,externalIO:false,qdrantWrite:false});
function digits(v){const fa="۰۱۲۳۴۵۶۷۸۹",ar="٠١٢٣٤٥٦٧٨٩";return String(v).split("").map(c=>fa.includes(c)?String(fa.indexOf(c)):ar.includes(c)?String(ar.indexOf(c)):c).join("");}
function routeRequest(routeKey,p,trust){
 const r=routes[routeKey];if(!r)return fail("unknown_route");
 p=p&&typeof p==="object"&&!Array.isArray(p)?p:{};
 if(r.kind==="search"){
  if(typeof p.mode!=="string"||p.mode.trim().toLowerCase()!=="search")return fail("search_mode_required");
  if(p.operation&&String(p.operation).trim().toLowerCase()!=="search")return fail("mode_conflict");
  if(p.domain&&p.domain!==r.domain)return fail("domain_mismatch");
  if(p.collection&&p.collection!==r.collection)return fail("collection_override");
  if(typeof p.query!=="string"||!p.query.trim())return fail("query_required");
  if(p.filters!=null&&(typeof p.filters!=="object"||Array.isArray(p.filters)))return fail("filter_shape_invalid");
  const fs=p.filters||{},must=[],idField=r.domain==="product"?"Product_ID":"Service_ID",raw=fs[idField]??fs.id;
  if(raw!=null){const d=digits(raw).trim();must.push({key:"metadata."+idField,match:{value:d&&Number.isFinite(Number(d))?Number(d):raw}});}
  const fields=r.domain==="product"?{brand:"Brand",car:"Car"}:{availability:"Availability",car:"Car"};
  for(const [k,v] of Object.entries(fields))if(fs[k]!=null)must.push({key:"metadata."+v,match:{value:fs[k]}});
  return {status:"ready",operation:"search",domain:r.domain,collection:r.collection,query:p.query.trim(),qdrant_filter:{must},externalIO:false,qdrantWrite:false};
 }
 if(p.mode!=="index")return fail("explicit_index_mode_required");
 if(!trust||trust.auth!==true)return fail("trusted_server_auth_required");
 if(!r.sources.includes(trust.source))return fail("source_not_approved");
 if(p.domain&&p.domain!=="product")return fail("ingest_domain_mismatch");
 if(p.Product_ID==null||String(p.Product_ID).trim()==="")return fail("record_id_required");
 const d=digits(p.Product_ID).trim(),id=d&&Number.isFinite(Number(d))?Number(d):d;
 return {status:"ready",operation:"index",domain:"product",collection:"products",record_id:id,externalIO:false,qdrantWrite:false};
}
const cases=[
 {id:"P01_product_lookup_caller_payload",route:"product",p:{mode:"search",query:"oil",lookup_type:"service_search"},want:"ready",test:r=>r.domain==="product"&&r.collection==="products"},
 {id:"P02_product_route_rejects_service_domain",route:"product",p:{mode:"search",domain:"service",query:"oil"},want:"blocked",reason:"domain_mismatch"},
 {id:"P03_product_route_rejects_collection_override",route:"product",p:{mode:"search",collection:"services",query:"oil"},want:"blocked",reason:"collection_override"},
 {id:"P04_product_route_ignores_payload_route_key",route:"product",p:{mode:"search",routeKey:"service",query:"oil"},want:"ready",test:r=>r.domain==="product"},
 {id:"P05_product_route_missing_mode",route:"product",p:{query:"oil"},want:"blocked",reason:"search_mode_required"},
 {id:"P06_product_route_blocks_index",route:"product",p:{mode:"index",Product_ID:9},want:"blocked",reason:"search_mode_required"},
 {id:"P07_mode_operation_conflict",route:"product",p:{mode:"search",operation:"index",query:"oil"},want:"blocked",reason:"mode_conflict"},
 {id:"P08_query_required",route:"product",p:{mode:"search",query:" "},want:"blocked",reason:"query_required"},
 {id:"P09_persian_id_filter",route:"product",p:{mode:"search",query:"oil",filters:{Product_ID:"۱۲۳"}},want:"ready",test:r=>r.qdrant_filter.must[0].match.value===123},
 {id:"P10_arabic_indic_id_filter",route:"product",p:{mode:"search",query:"oil",filters:{Product_ID:"١٢٣"}},want:"ready",test:r=>r.qdrant_filter.must[0].match.value===123},
 {id:"S01_service_lookup_caller_payload",route:"service",p:{mode:"search",domain:"service",query:"oil change",lookup_type:"service_search"},want:"ready",test:r=>r.domain==="service"&&r.collection==="services"},
 {id:"S02_service_route_rejects_product_domain",route:"service",p:{mode:"search",domain:"product",query:"oil"},want:"blocked",reason:"domain_mismatch"},
 {id:"S03_service_route_blocks_index",route:"service",p:{mode:"index",Service_ID:3},want:"blocked",reason:"search_mode_required"},
 {id:"S04_service_route_ignores_payload_route_key",route:"service",p:{mode:"search",routeKey:"product",query:"oil"},want:"ready",test:r=>r.domain==="service"},
 {id:"I01_ingestion_requires_explicit_mode",route:"ingest",p:{Product_ID:12},want:"blocked",reason:"explicit_index_mode_required"},
 {id:"I02_payload_cannot_self_authorize",route:"ingest",p:{mode:"index",Product_ID:12,auth:true,source:"SYNTH-SOURCE-01"},want:"blocked",reason:"trusted_server_auth_required"},
 {id:"I03_bad_trusted_source",route:"ingest",p:{mode:"index",Product_ID:12},trust:{auth:true,source:"UNKNOWN"},want:"blocked",reason:"source_not_approved"},
 {id:"I04_ingest_domain_mismatch",route:"ingest",p:{mode:"index",domain:"service",Product_ID:12},trust:{auth:true,source:"SYNTH-SOURCE-01"},want:"blocked",reason:"ingest_domain_mismatch"},
 {id:"I05_authorized_ingestion_envelope_only",route:"ingest",p:{mode:"index",Product_ID:"۱۲۳"},trust:{auth:true,source:"SYNTH-SOURCE-01"},want:"ready",test:r=>r.record_id===123&&r.qdrantWrite===false}
];
const results=cases.map(c=>{const r=routeRequest(c.route,c.p,c.trust);const passed=r.status===c.want&&(!c.reason||r.reason===c.reason)&&(!c.test||c.test(r));return{id:c.id,passed,expected:c.want,actual:{status:r.status,reason:r.reason||null,domain:r.domain||null,collection:r.collection||null,operation:r.operation||null,record_id:r.record_id??null,qdrantWrite:r.qdrantWrite}};});
const failed=results.filter(r=>!r.passed);
return [{json:{test_id:"T-416",status:failed.length?"FAIL":"PASS_SCOPED_LOCAL_SYNTHETIC_CALLER_ROUTE_BINDING",cases_total:results.length,cases_passed:results.length-failed.length,cases_failed:failed.length,assertions_total:results.length*2,assertions_passed:(results.length-failed.length)*2,assertions_failed:failed.length*2,route_config:routes,results,safety:{externalIO:false,realHTTP:false,qdrantWrite:false,liveWebhookCalled:false,liveIndexerExecuted:false,productionData:false},limitations:["Pure synthetic JavaScript execution only, not n8n runtime evidence.","Server route key and auth context are harness inputs, not trusted fields accepted from the caller body.","The authorized ingestion source is synthetic only; no real source or credential is approved.","A separate n8n harness creation attempt failed SDK parsing before workflow creation; no workflow was created or changed."]}}];
