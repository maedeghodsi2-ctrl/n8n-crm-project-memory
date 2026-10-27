
function reject(reason){return {status:"blocked",reason,externalIO:false,qdrantWrite:false};}
function digitNorm(v){return String(v).replace(/[۰-۹]/g,d=>String("۰۱۲۳۴۵۶۷۸۹".indexOf(d))).replace(/[٠-٩]/g,d=>String("٠١٢٣٤٥٦٧٨٩".indexOf(d)));}
function check(req,policy){
 req=req&&typeof req==="object"&&!Array.isArray(req)?req:{};
 if(policy.kind==="search"){
  if(typeof req.mode!=="string"||!req.mode.trim())return reject("mode_required");
  const mode=req.mode.trim().toLowerCase();
  if(req.operation!=null&&String(req.operation).trim()&&String(req.operation).trim().toLowerCase()!==mode)return reject("mode_operation_conflict");
  if(mode!=="search")return reject("search_route_only");
  if(req.domain!=null&&String(req.domain).trim().toLowerCase()!==policy.domain)return reject("domain_mismatch");
  if(req.collection!=null&&String(req.collection).trim()!==policy.collection)return reject("collection_override");
  if(typeof req.query!=="string"||!req.query.trim())return reject("query_required");
  if(req.filters!=null&&(typeof req.filters!=="object"||Array.isArray(req.filters)))return reject("filter_shape_invalid");
  const input=req.filters||{},filters={},must=[];
  const idField=policy.domain==="product"?"Product_ID":"Service_ID";
  const idValue=input[idField]??input[idField.toLowerCase()]??input.id;
  if(idValue!=null){
   if(typeof idValue==="object")return reject("id_filter_must_be_scalar");
   let value=idValue;
   if(typeof value==="string"){value=value.trim();const d=digitNorm(value);if(!value)return reject("id_filter_empty");if(Number.isFinite(Number(d)))value=Number(d);}
   filters[idField]=value;must.push({key:"metadata."+idField,match:{value}});
  }
  const exact=policy.domain==="product"?{brand:"Brand",car:"Car",category:"Category"}:{category:"Category",car:"Car",related_product:"Related_Product",brand:"Brand",specification:"Specification",availability:"Availability"};
  for(const [logical,key] of Object.entries(exact)){
   const v=input[logical]??(logical==="category"?input.service_type:undefined)??(logical==="car"?input.model:undefined);
   if(v==null||v==="")continue;if(typeof v==="object")return reject("exact_filter_must_be_scalar");
   filters[logical]=v;must.push({key:"metadata."+key,match:{value:v}});
  }
  if(policy.domain==="product"){
   for(const logical of ["price","inventory"]){const v=input[logical];if(v==null)continue;if(typeof v!=="string"&&typeof v!=="number")return reject("numeric_filter_invalid");const d=typeof v==="string"?digitNorm(v.trim()).replace(/[٬,\s]/g,""):v;const n=Number(d);if(d===""||!Number.isFinite(n))return reject("numeric_filter_invalid");filters[logical]=n;must.push({key:logical==="price"?"metadata.Price":"metadata.Inventory",match:{value:n}});}
  }
  return {status:"ready",operation:"search",domain:policy.domain,collection:policy.collection,query:req.query.trim(),filters,qdrant_filter:{must},externalIO:false,qdrantWrite:false};
 }
 if(policy.kind==="ingestion"){
  if(req.mode!=="index")return reject("explicit_index_mode_required");
  if(policy.ingestionAuthorized!==true)return reject("ingestion_not_authorized");
  if(typeof req.source_id!=="string"||!policy.authorizedSourceIds.includes(req.source_id))return reject("source_not_approved");
  if(!["product","service"].includes(req.domain))return reject("ingestion_domain_invalid");
  const field=req.domain==="product"?"Product_ID":"Service_ID",raw=req[field];
  if(raw==null||String(raw).trim()==="")return reject("record_id_required");
  const d=typeof raw==="string"?digitNorm(raw.trim()):String(raw);
  const id=/^[0-9]+$/.test(d)?Number(d):d;
  return {status:"ready",operation:"index",domain:req.domain,collection:req.domain==="product"?"products":"services",record_id_field:field,record_id:id,externalIO:false,qdrantWrite:false};
 }
 return reject("route_policy_unknown");
}
const prod={kind:"search",domain:"product",collection:"products"};
const serv={kind:"search",domain:"service",collection:"services"};
const ing={kind:"ingestion",ingestionAuthorized:true,authorizedSourceIds:["SYNTH-SOURCE-01"]};
const cases=[
 ["R01_missing_mode",{query:"oil"},prod,"blocked","mode_required"],
 ["R02_unsupported_mode",{mode:"lookup",query:"oil"},prod,"blocked","search_route_only"],
 ["R03_index_rejected_on_search_route",{mode:"index",Product_ID:123},prod,"blocked","search_route_only"],
 ["R04_conflict_rejected",{mode:"search",operation:"index",query:"oil"},prod,"blocked","mode_operation_conflict"],
 ["R05_wrong_domain",{mode:"search",domain:"service",query:"oil"},prod,"blocked","domain_mismatch"],
 ["R06_collection_override",{mode:"search",collection:"services",query:"oil"},prod,"blocked","collection_override"],
 ["R07_query_missing",{mode:"search",query:" "},prod,"blocked","query_required"],
 ["R08_valid_product_search",{mode:"search",domain:"product",query:" Castrol ",filters:{brand:"Castrol",Product_ID:"123"}},prod,"ready",null],
 ["R09_persian_id_normalized",{mode:"search",query:"oil",filters:{Product_ID:"۱۲۳"}},prod,"ready",null],
 ["R10_arabic_id_normalized",{mode:"search",query:"oil",filters:{Product_ID:"١٢٣"}},prod,"ready",null],
 ["R11_array_filters_rejected",{mode:"search",query:"oil",filters:["x"]},prod,"blocked","filter_shape_invalid"],
 ["R12_invalid_numeric_filter",{mode:"search",query:"oil",filters:{price:"unknown"}},prod,"blocked","numeric_filter_invalid"],
 ["R13_valid_service_search",{mode:"search",query:"oil change",filters:{availability:"available"}},serv,"ready",null],
 ["R14_ingestion_missing_mode",{domain:"product",Product_ID:"123",source_id:"SYNTH-SOURCE-01"},ing,"blocked","explicit_index_mode_required"],
 ["R15_ingestion_unauthorized",{mode:"index",domain:"product",Product_ID:"123",source_id:"SYNTH-SOURCE-01"},{...ing,ingestionAuthorized:false},"blocked","ingestion_not_authorized"],
 ["R16_ingestion_unknown_source",{mode:"index",domain:"product",Product_ID:"123",source_id:"unknown"},ing,"blocked","source_not_approved"],
 ["R17_authorized_ingestion_contract",{mode:"index",domain:"product",Product_ID:"۱۲۳",source_id:"SYNTH-SOURCE-01"},ing,"ready",null],
 ["R18_malformed_input",[],prod,"blocked","mode_required"]
];
const results=cases.map(([id,input,policy,expected,reason])=>{
 const actual=check(input,policy);
 let extra=true;
 if(id==="R08_valid_product_search")extra=actual.operation==="search"&&actual.collection==="products"&&actual.qdrant_filter.must.find(x=>x.key==="metadata.Product_ID")?.match?.value===123;
 if(id==="R09_persian_id_normalized"||id==="R10_arabic_id_normalized")extra=actual.qdrant_filter?.must?.[0]?.match?.value===123;
 if(id==="R13_valid_service_search")extra=actual.collection==="services"&&actual.qdrant_filter.must[0]?.key==="metadata.Availability";
 if(id==="R17_authorized_ingestion_contract")extra=actual.operation==="index"&&actual.record_id===123&&actual.qdrantWrite===false;
 return {caseId:id,pass:actual.status===expected&&(!reason||actual.reason===reason)&&extra,expected:{status:expected,reason:reason||null},actual:{status:actual.status,reason:actual.reason||null,operation:actual.operation||null,domain:actual.domain||null,collection:actual.collection||null,record_id:actual.record_id??null,qdrantWrite:actual.qdrantWrite}};
});
const failures=results.filter(x=>!x.pass);
return [{json:{test_id:"T-414",status:failures.length?"FAIL":"PASS_SCOPED_N8N_NO_IO_INDEXER_ROUTE_POLICY_CANDIDATE",cases_total:results.length,cases_passed:results.length-failures.length,cases_failed:failures.length,assertions_total:results.length*2,assertions_passed:(results.length-failures.length)*2,assertions_failed:failures.length*2,results,limitations:["Candidate policy model only; current Product Indexer is unchanged.","Route policy must come from server-side webhook/config context, never from a caller-supplied route label.","Synthetic source authorization is a fixture, not an approved production credential/source.","No HTTP or Qdrant write occurs even when the result describes operation=index."],safety:{externalIO:false,realHTTP:false,qdrantWrite:false,indexerWorkflowExecuted:false,productionDataUsed:false}}}];