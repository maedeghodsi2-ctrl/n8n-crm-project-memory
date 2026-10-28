
function block(reason){return {status:"blocked",reason,allowed:false,externalIO:false,qdrantWrite:false};}
function normDigits(s){return String(s).replace(/[۰-۹]/g,d=>String("۰۱۲۳۴۵۶۷۸۹".indexOf(d))).replace(/[٠-٩]/g,d=>String("٠١٢٣٤٥٦٧٨٩".indexOf(d)));}
const ROUTES={
 "Webhook":{kind:"generic_search",domains:["product","service"]},
 "Product Search Webhook":{kind:"fixed_search",domain:"product",collection:"products"},
 "Service Search Webhook":{kind:"fixed_search",domain:"service",collection:"services"}
};
function enforceRoute(entry){
 const policy=ROUTES[entry.routeName];
 if(!policy)return block("route_not_approved");
 const p=entry.body&&typeof entry.body==="object"&&!Array.isArray(entry.body)?entry.body:{};
 if(typeof p.mode!=="string"||!p.mode.trim())return block("mode_required");
 const mode=p.mode.trim().toLowerCase();
 if(p.operation!=null&&String(p.operation).trim()&&String(p.operation).trim().toLowerCase()!==mode)return block("mode_operation_conflict");
 if(mode!=="search")return block("public_search_route_only");
 if(typeof p.query!=="string"||!p.query.trim())return block("query_required");
 let domain,collection;
 if(policy.kind==="fixed_search"){
  domain=policy.domain;collection=policy.collection;
  if(p.domain!=null&&String(p.domain).trim().toLowerCase()!==domain)return block("domain_mismatch");
 }else{
  domain=String(p.domain||"").trim().toLowerCase();
  if(!policy.domains.includes(domain))return block("domain_required_or_unsupported");
  collection=domain==="product"?"products":"services";
 }
 if(p.collection!=null&&String(p.collection).trim()!==collection)return block("collection_override");
 if(p.filters!=null&&(typeof p.filters!=="object"||Array.isArray(p.filters)))return block("filter_shape_invalid");
 const filters=p.filters||{},idField=domain==="product"?"Product_ID":"Service_ID";
 const raw=filters[idField]??filters[idField.toLowerCase()]??filters.id;
 let id=null;
 if(raw!=null){
  if(typeof raw==="object")return block("id_filter_must_be_scalar");
  id=raw;
  if(typeof id==="string"){id=id.trim();if(!id)return block("id_filter_empty");const digits=normDigits(id);if(Number.isFinite(Number(digits)))id=Number(digits);}
 }
 return {status:"ready",allowed:true,operation:"search",routeName:entry.routeName,domain,collection,query:p.query.trim(),record_id_filter:id,qdrantWrite:false,externalIO:false};
}
const cases=[
 {id:"WH01_generic_product_search",routeName:"Webhook",body:{mode:"search",domain:"product",query:"Castrol"},expect:"ready"},
 {id:"WH02_generic_service_search",routeName:"Webhook",body:{mode:"search",domain:"service",query:"oil change"},expect:"ready"},
 {id:"WH03_product_search_route",routeName:"Product Search Webhook",body:{mode:"search",query:"Castrol"},expect:"ready"},
 {id:"WH04_service_search_route",routeName:"Service Search Webhook",body:{mode:"search",query:"oil change"},expect:"ready"},
 {id:"WH05_unregistered_route",routeName:"Unknown Webhook",body:{mode:"search",domain:"product",query:"oil"},expect:"blocked",reason:"route_not_approved"},
 {id:"WH06_generic_missing_mode",routeName:"Webhook",body:{domain:"product",query:"oil"},expect:"blocked",reason:"mode_required"},
 {id:"WH07_product_missing_mode",routeName:"Product Search Webhook",body:{query:"oil"},expect:"blocked",reason:"mode_required"},
 {id:"WH08_service_missing_mode",routeName:"Service Search Webhook",body:{query:"oil"},expect:"blocked",reason:"mode_required"},
 {id:"WH09_generic_index_rejected",routeName:"Webhook",body:{mode:"index",domain:"product",Product_ID:"123"},expect:"blocked",reason:"public_search_route_only"},
 {id:"WH10_product_index_rejected",routeName:"Product Search Webhook",body:{mode:"index",Product_ID:"123"},expect:"blocked",reason:"public_search_route_only"},
 {id:"WH11_service_index_rejected",routeName:"Service Search Webhook",body:{mode:"index",Service_ID:"123"},expect:"blocked",reason:"public_search_route_only"},
 {id:"WH12_unsupported_mode",routeName:"Product Search Webhook",body:{mode:"lookup",query:"oil"},expect:"blocked",reason:"public_search_route_only"},
 {id:"WH13_conflict_rejected",routeName:"Webhook",body:{mode:"search",operation:"index",domain:"product",query:"oil"},expect:"blocked",reason:"mode_operation_conflict"},
 {id:"WH14_product_route_wrong_domain",routeName:"Product Search Webhook",body:{mode:"search",domain:"service",query:"oil"},expect:"blocked",reason:"domain_mismatch"},
 {id:"WH15_service_route_wrong_domain",routeName:"Service Search Webhook",body:{mode:"search",domain:"product",query:"oil"},expect:"blocked",reason:"domain_mismatch"},
 {id:"WH16_collection_override_rejected",routeName:"Product Search Webhook",body:{mode:"search",collection:"services",query:"oil"},expect:"blocked",reason:"collection_override"},
 {id:"WH17_query_missing",routeName:"Service Search Webhook",body:{mode:"search",query:" "},expect:"blocked",reason:"query_required"},
 {id:"WH18_filter_array_rejected",routeName:"Product Search Webhook",body:{mode:"search",query:"oil",filters:["bad"]},expect:"blocked",reason:"filter_shape_invalid"},
 {id:"WH19_persian_id_normalized",routeName:"Product Search Webhook",body:{mode:"search",query:"oil",filters:{Product_ID:"۱۲۳"}},expect:"ready",field:"record_id_filter",value:123},
 {id:"WH20_arabic_indic_id_normalized",routeName:"Service Search Webhook",body:{mode:"search",query:"oil",filters:{Service_ID:"١٢٣"}},expect:"ready",field:"record_id_filter",value:123},
 {id:"WH21_generic_domain_missing",routeName:"Webhook",body:{mode:"search",query:"oil"},expect:"blocked",reason:"domain_required_or_unsupported"},
 {id:"WH22_generic_domain_unsupported",routeName:"Webhook",body:{mode:"search",domain:"crm",query:"oil"},expect:"blocked",reason:"domain_required_or_unsupported"}
];
const results=cases.map(c=>{
 const actual=enforceRoute({routeName:c.routeName,body:c.body});
 const pass=actual.status===c.expect&&(!c.reason||actual.reason===c.reason)&&(c.field?actual[c.field]===c.value:true);
 return {caseId:c.id,pass,expected:{status:c.expect,reason:c.reason||null,field:c.field||null,value:c.value??null},actual:{status:actual.status,reason:actual.reason||null,domain:actual.domain||null,collection:actual.collection||null,operation:actual.operation||null,record_id_filter:actual.record_id_filter??null,externalIO:actual.externalIO,qdrantWrite:actual.qdrantWrite}};
});
const failed=results.filter(x=>!x.pass);
return [{json:{test_id:"T-415",status:failed.length?"FAIL":"PASS_SCOPED_N8N_WEBHOOK_ROUTE_BOUNDARY_NO_IO",cases_total:results.length,cases_passed:results.length-failed.length,cases_failed:failed.length,assertions_total:results.length*2,assertions_passed:(results.length-failed.length)*2,assertions_failed:failed.length*2,results,route_policy:{Webhook:"legacy generic search only; domain explicitly product/service", "Product Search Webhook":"product search only", "Service Search Webhook":"service search only",ingestion:"not permitted on any of these three public webhook routes"},safety:{externalIO:false,realHTTP:false,qdrantWrite:false,publicWebhookCalled:false,productionDataUsed:false},limits:["Uses fixed route names as trusted server-side test inputs, not client-controlled body fields.","Pure Code-node route contract only; does not change or invoke Product Indexer."]}}];