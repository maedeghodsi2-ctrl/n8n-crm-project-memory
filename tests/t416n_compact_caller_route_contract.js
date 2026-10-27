

const R={product:{domain:"product",collection:"products"},service:{domain:"service",collection:"services"},ingest:{domain:"product",collection:"products",sources:["SYNTH-SOURCE-01"]}};
function fail(reason){return {status:"blocked",reason,qdrantWrite:false};}
function norm(s){const f="۰۱۲۳۴۵۶۷۸۹",a="٠١٢٣٤٥٦٧٨٩";return String(s).split("").map(c=>f.includes(c)?String(f.indexOf(c)):a.includes(c)?String(a.indexOf(c)):c).join("");}
function run(k,p,auth){const r=R[k];if(!r)return fail("unknown_route");p=p&&typeof p==="object"&&!Array.isArray(p)?p:{};
if(k!=="ingest"){if(p.mode!=="search")return fail("search_only");if(p.operation&&p.operation!=="search")return fail("mode_conflict");if(p.domain&&p.domain!==r.domain)return fail("domain_mismatch");if(p.collection&&p.collection!==r.collection)return fail("collection_override");if(typeof p.query!=="string"||!p.query.trim())return fail("query_required");const fs=p.filters||{},id=fs.Product_ID||fs.Service_ID||fs.id;return {status:"ready",domain:r.domain,collection:r.collection,operation:"search",id:id==null?null:Number(norm(id)),qdrantWrite:false};}
if(p.mode!=="index")return fail("explicit_index_required");if(!auth||auth.ok!==true)return fail("trusted_auth_required");if(!r.sources.includes(auth.source))return fail("source_not_approved");if(p.domain&&p.domain!=="product")return fail("domain_mismatch");if(p.Product_ID==null)return fail("id_required");return {status:"ready",operation:"index",domain:"product",collection:"products",id:Number(norm(p.Product_ID)),qdrantWrite:false};}
const C=[
{id:"01_missing_mode",k:"product",p:{query:"oil"},s:"blocked",r:"search_only"},
{id:"02_product_ignores_lookup_type",k:"product",p:{mode:"search",query:"oil",lookup_type:"service_search"},s:"ready",t:x=>x.domain==="product"&&x.collection==="products"},
{id:"03_domain_override",k:"product",p:{mode:"search",domain:"service",query:"oil"},s:"blocked",r:"domain_mismatch"},
{id:"04_collection_override",k:"product",p:{mode:"search",collection:"services",query:"oil"},s:"blocked",r:"collection_override"},
{id:"05_index_on_search",k:"product",p:{mode:"index",Product_ID:5},s:"blocked",r:"search_only"},
{id:"06_mode_conflict",k:"product",p:{mode:"search",operation:"index",query:"oil"},s:"blocked",r:"mode_conflict"},
{id:"07_service_route_fixed",k:"service",p:{mode:"search",query:"oil change"},s:"ready",t:x=>x.domain==="service"&&x.collection==="services"},
{id:"08_service_domain_override",k:"service",p:{mode:"search",domain:"product",query:"oil"},s:"blocked",r:"domain_mismatch"},
{id:"09_persian_id",k:"product",p:{mode:"search",query:"oil",filters:{Product_ID:"۱۲۳"}},s:"ready",t:x=>x.id===123},
{id:"10_arabic_id",k:"product",p:{mode:"search",query:"oil",filters:{Product_ID:"١٢٣"}},s:"ready",t:x=>x.id===123},
{id:"11_ingest_no_mode",k:"ingest",p:{Product_ID:3},s:"blocked",r:"explicit_index_required"},
{id:"12_body_auth_spoof",k:"ingest",p:{mode:"index",Product_ID:3,auth:true,source:"SYNTH-SOURCE-01"},s:"blocked",r:"trusted_auth_required"},
{id:"13_ingest_unapproved",k:"ingest",p:{mode:"index",Product_ID:3},a:{ok:true,source:"UNKNOWN"},s:"blocked",r:"source_not_approved"},
{id:"14_ingest_envelope_only",k:"ingest",p:{mode:"index",Product_ID:"۱۲۳"},a:{ok:true,source:"SYNTH-SOURCE-01"},s:"ready",t:x=>x.id===123&&x.qdrantWrite===false}
];
const O=C.map(c=>{const x=run(c.k,c.p,c.a);return{id:c.id,pass:x.status===c.s&&(!c.r||x.reason===c.r)&&(!c.t||c.t(x))};});
const bad=O.filter(x=>!x.pass);return [{json:{test_id:"T-416N",status:bad.length?"FAIL":"PASS_SCOPED_N8N_NO_IO_CALLER_ROUTE_BINDING",cases_total:O.length,cases_passed:O.length-bad.length,cases_failed:bad.length,assertions_total:O.length*2,assertions_passed:(O.length-bad.length)*2,assertions_failed:bad.length*2,results:O,safety:{externalIO:false,qdrantWrite:false,productionData:false}}}];
