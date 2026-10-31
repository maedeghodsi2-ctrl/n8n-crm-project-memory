
let x=$input.first()?.json||{};
if (x.contract_version !== "retrieval-aggregation/1.0.0" &&
    x.action === "direct_reply" &&
    ["casual_message", "clarification_required"].includes(String(x.reason || ""))) {
  const cfg = x.business_config && typeof x.business_config === "object" ? x.business_config : {};
  const businessCfg = cfg.business && typeof cfg.business === "object" ? cfg.business : {};
  const responseCfg = cfg.response && typeof cfg.response === "object" ? cfg.response : {};
  const message = String(x.User_Message ?? x.message ?? "");
  const reason = String(x.reason || "casual_message");
  const notRequested = () => ({
    status: "not_requested", requested: false, required: false,
    coverage_complete: false, has_failures: false, result_count: 0,
    included_count: 0, truncated: false, omitted_count: 0, searches: []
  });
  x = {
    contract_version: "retrieval-aggregation/1.0.0",
    request: {
      user_id: x.User_ID ?? x.user_id ?? null,
      message,
      user_profile: x.User_Profile ?? x.user_profile ?? null,
      action: "general_conversation",
      reason: reason === "clarification_required" ? "clarification_required" : "greeting",
      tasks: [],
      requested_domains: []
    },
    business: {
      id: x.business_id ?? cfg.business_id ?? null,
      name: x.business_name ?? businessCfg.name ?? null,
      type: x.business_type ?? businessCfg.type ?? null,
      category: x.business_category ?? businessCfg.category ?? null,
      price_currency_unit: cfg.price_currency_unit ?? x.price_currency_unit ?? null,
      summary: x.business_summary ?? businessCfg.summary ?? "Direct-reply context; no business retrieval requested.",
      areas: Array.isArray(x.business_areas) ? x.business_areas : (Array.isArray(businessCfg.areas) ? businessCfg.areas : []),
      goals: Array.isArray(businessCfg.goals) ? businessCfg.goals : [],
      response_preferences: {
        tone: x.response_tone ?? responseCfg.tone ?? "professional",
        length: x.response_length ?? responseCfg.length ?? "short",
        greeting_enabled: x.greeting_enabled ?? responseCfg.greeting_enabled ?? true,
        emoji_enabled: x.emoji_enabled ?? responseCfg.emoji_enabled ?? false,
        offer_help: x.offer_help ?? responseCfg.offer_help ?? false
      },
      supported_domains: Array.isArray(cfg.capabilities?.domains) ? cfg.capabilities.domains : []
    },
    customer: {
      user_id: x.User_ID ?? x.user_id ?? null,
      exists: !!(x.customer_exists ?? x.customer_context?.exists ?? false),
      status: x.customer_status ?? null,
      flow: x.flow ?? null,
      context: x.customer_context && typeof x.customer_context === "object" ? x.customer_context : {}
    },
    retrieval: {
      status: "complete",
      required_retrieval_complete: true,
      requested_domains: [],
      required_domains: [],
      domains: {
        product: notRequested(),
        service: notRequested(),
        crm: notRequested(),
        general: notRequested(),
        technical_specs: notRequested()
      },
      issues: []
    },
    knowledge: {
      customer: {}, product: [], service: [], crm: [], general: [],
      technical_specs: [], found_domains: [],
      retrieval_diagnostics: {
        input_item_count: 1,
        requested_domains: [],
        domain_attempt_counts: {},
        domain_result_counts: {}
      }
    }
  };
}
if(x.contract_version!=="retrieval-aggregation/1.0.0")throw new Error("Expected retrieval-aggregation/1.0.0");

const O=v=>v&&typeof v==="object"&&!Array.isArray(v)?v:{},A=v=>Array.isArray(v)?v:[];
const S=(v,n=300)=>typeof v==="string"?v.slice(0,n):v;
function C(v,d=0){
 if(v==null||typeof v==="number"||typeof v==="boolean")return v;
 if(typeof v==="string")return S(v);
 if(d>6)return Array.isArray(v)?v.length:"[object]";
 if(Array.isArray(v))return v.slice(-20).map(z=>C(z,d+1));
 const o={};
 for(const[k,z]of Object.entries(v)){
  if(/raw_payload|embedding|stack_trace|intermediateSteps|retrieval_diagnostics|^diagnostics$/i.test(k))continue;
  o[k]=C(z,d+1);
 }
 return o;
}
const r=O(x.request),b=O(x.business),c=O(x.customer),cc=O(c.context),ret=O(x.retrieval),k=O(x.knowledge);
const requested=[...new Set(A(r.requested_domains).map(v=>String(v)).filter(v=>v.trim()))];
const domainKeys=[...new Set([...requested,...Object.keys(O(ret.domains)),...Object.keys(k).filter(d=>d!=="customer")])].filter(d=>d&&d!=="customer");
const num=(v,fallback)=>v!==null&&v!==undefined&&String(v).trim()!==""&&Number.isFinite(Number(v))?Number(v):fallback;
const facts={};for(const[key,val]of Object.entries(O(cc.facts)).slice(0,20))facts[key]=Array.isArray(val)?val.slice(-3).map(z=>C(z)):C(val);
const questions=A(cc.open_questions).filter(q=>!/^(answered|resolved|closed|cancelled|not_needed)$/i.test(String(O(q).status||""))).slice(0,8).map(q=>C(q));
const cases=A(cc.active_cases).filter(q=>!/^(resolved|closed|cancelled|complete|completed)$/i.test(String(O(q).status||""))).slice(-4).map(q=>C(q));
const turns=A(O(cc.recent_turns).items).slice(-4).map(t=>({turn_id:O(t).turn_id??null,customer_message:S(String(O(t).customer_message||""),160),assistant_response:S(String(O(t).assistant_response||""),120),created_at:O(t).created_at??null}));
const dm={};
for(const d of domainKeys){
 const m=O(O(ret.domains)[d]),raw=k[d],rows=Array.isArray(raw)?raw:A(O(raw).records);
 const resultCount=num(m.result_count,num(O(raw).source_result_count,rows.length));
 const includedCount=num(m.included_count,rows.length);
 const omittedCount=Math.max(num(m.omitted_count,0),Math.max(0,resultCount-includedCount));
 const searches=A(m.searches).slice(0,10).map(s=>{
  const z=O(s),srCount=num(z.result_count,resultCount),srReturned=num(z.returned_count,A(z.record_ids).length),srOmitted=Math.max(num(z.omitted_count,0),Math.max(0,srCount-srReturned));
  return {status:z.status||"",query:S(String(z.query||""),150),result_count:srCount,returned_count:srReturned,omitted_count:srOmitted,truncated:!!z.truncated||srOmitted>0||srCount>srReturned,record_ids:A(z.record_ids).slice(0,20),error:S(String(z.error||""),150)};
 });
 const truncated=!!m.truncated||!!O(raw).truncated||omittedCount>0||resultCount>includedCount||searches.some(s=>s.truncated);
 dm[d]={
  status:m.status||(requested.includes(d)?"missing_result":"not_requested"),
  requested:requested.includes(d),required:!!m.required,coverage_complete:!!m.coverage_complete,has_failures:!!m.has_failures,
  result_count:resultCount,included_count:includedCount,truncated,omitted_count:omittedCount,searches
 };
}
const know={};
for(const d of domainKeys){
 const m=O(O(ret.domains)[d]),raw=k[d],allRows=Array.isArray(raw)?raw:A(O(raw).records);
 const visible=requested.includes(d)?allRows.slice(0,12).map(z=>C(O(z))):[];
 const sourceCount=num(m.result_count,num(O(raw).source_result_count,allRows.length));
 const sourceOmitted=Math.max(num(m.omitted_count,0),Math.max(0,sourceCount-allRows.length));
 const omitted=Math.max(sourceOmitted,Math.max(0,allRows.length-visible.length));
 know[d]=requested.includes(d)
  ? {records:visible,result_count:allRows.length,source_result_count:sourceCount,included_count:visible.length,truncated:!!dm[d]?.truncated||allRows.length>visible.length||sourceCount>allRows.length,omitted_count:omitted}
  : {records:[],result_count:dm[d]?.result_count||0,included_count:0,truncated:false,omitted_count:0};
}
return[{json:{
 contract_version:"answer-context/0.1.0",
 request:{user_id:r.user_id??null,message:String(r.message||""),user_profile:r.user_profile??null,action:r.action??null,reason:r.reason??null,tasks:A(r.tasks),requested_domains:requested},
 business:{
  id:b.id??null,name:b.name??null,type:b.type??null,category:b.category??null,price_currency_unit:b.price_currency_unit??null,
  summary:S(String(b.summary||""),350),areas:A(b.areas).slice(0,5),goals:A(b.goals).slice(0,6),
  response_preferences:O(b.response_preferences),supported_domains:A(b.supported_domains),
  domain_catalog:C(b.domain_catalog),data_dictionary:C(b.data_dictionary),field_semantics:C(b.field_semantics),
  capabilities:C(b.capabilities),policies:C(b.policies),configuration:C(b.configuration),units:C(b.units),locale:b.locale??null,metadata:C(b.metadata)
 },
 customer:{user_id:c.user_id??r.user_id??null,exists:!!c.exists,status:c.status??null,flow:c.flow??null,context:{
  profile:C(cc.profile),facts,preferences:C(cc.preferences),needs:A(cc.needs).slice(-5).map(z=>C(z)),pain_points:A(cc.pain_points).slice(-4).map(z=>C(z)),
  complaints:C(cc.complaints),current_state:C(cc.current_state),purchase_history:C(cc.purchase_history),service_history:C(cc.service_history),active_cases:cases,
  recent_turns:{count:turns.length,items:turns},summaries:{conversation_summary:S(String(O(cc.summaries).conversation_summary||""),400),memory_summary:S(String(O(cc.summaries).memory_summary||""),400),customer_insights:S(String(O(cc.summaries).customer_insights||""),250)},
  open_questions:questions,priority_signals:C(cc.priority_signals),buying_signals:A(cc.buying_signals).slice(-4).map(z=>C(z)),risk_flags:A(cc.risk_flags).slice(-4).map(z=>C(z)),
  automation_state:C(cc.automation_state),metadata:C(cc.metadata)
 }},
 retrieval:{status:ret.status||"missing_result",required_retrieval_complete:!!ret.required_retrieval_complete,requested_domains:requested,required_domains:A(ret.required_domains),domains:dm,issues:A(ret.issues).slice(0,8).map(i=>({code:O(i).code||"unknown_issue",domain:O(i).domain||null,required:!!O(i).required}))},
 knowledge:know
}}];
