/* NODE: T-086 Synthetic Fixture */
const fixture = {"contract_version":"retrieval-aggregation/1.0.0","request":{"user_id":"T363-SYNTHETIC-USER","message":"موجودی ثبت‌شده دفتر طراحی A3 چند عدد است و موجودی مداد رنگی 12 رنگ چند عدد است؟ همچنین سرویس تعویض روغن موتور با روغن 5W30 برای پژو 206 موجود است و مدت انجامش چقدر است؟","user_profile":"synthetic_test","action":"planner","reason":"business_request","tasks":[{"domain":"product","task_role":"required","task_type":"search","mission":"T-363 positive multi-product control. P1 Inventory=4 and P2 Inventory=7 are both explicitly present in their selected source rows. Keep both values and evidence. Do not redact either as unsupported.","filters":{"category":"لوازم طراحی"},"execution_route":"product"},{"domain":"service","task_role":"required","task_type":"search","mission":"T-363 selected service S1 has Availability=موجود and Duration=30 دقیقه; do not borrow Duration=7 minutes from unrelated S2.","filters":{"category":"تعویض و سرویس","car":"پژو 206","related_product":"روغن موتور","specification":"5W30"},"execution_route":"service"}],"requested_domains":["product","service"],"required_domains":["product","service"]},"business":{"id":"SYNTH-T363-BUSINESS","name":"محیط آزمون مصنوعی","type":"automotive_parts_and_service","category":"automotive","summary":"Synthetic positive multi-product control: both product Inventory values are present.","areas":["لوازم طراحی","تعویض روغن"],"goals":[],"response_preferences":{"tone":"professional","length":"short","greeting_enabled":false,"emoji_enabled":false,"offer_help":false},"supported_domains":["product","service"]},"customer":{"user_id":"T363-SYNTHETIC-USER","exists":true,"status":"returning","flow":"synthetic_test","context":{"profile":{"test_only":true},"facts":{"vehicle":{"value":"پژو 206","certainty":"confirmed","source":"current_message"}},"preferences":{"language":"Persian"},"needs":[],"pain_points":[],"complaints":[],"current_state":{"stage":"inquiry"},"purchase_history":[],"service_history":[],"active_cases":[],"recent_turns":{"count":0,"items":[]},"summaries":{"conversation_summary":"T-363 both requested products have explicit Inventory values; selected service complete.","memory_summary":"","customer_insights":""},"open_questions":[],"priority_signals":[],"buying_signals":[],"risk_flags":[],"automation_state":{},"metadata":{"test_only":true}}},"retrieval":{"status":"complete","required_retrieval_complete":true,"requested_domains":["product","service"],"required_domains":["product","service"],"issues":[],"domains":{"product":{"status":"success","requested":true,"required":true,"coverage_complete":true,"has_failures":false,"result_count":2,"searches":[{"status":"success","query":"synthetic-t363 inventory both products","record_ids":["SYNTH-T363-P1","SYNTH-T363-P2"],"error":""}]},"service":{"status":"success","requested":true,"required":true,"coverage_complete":true,"has_failures":false,"result_count":2,"searches":[{"status":"success","query":"synthetic-t363 service availability and duration","record_ids":["SYNTH-T363-S1","SYNTH-T363-S2"],"error":""}]},"crm":{"status":"not_requested","requested":false,"required":false,"coverage_complete":false,"has_failures":false,"result_count":0,"searches":[]},"general":{"status":"not_requested","requested":false,"required":false,"coverage_complete":false,"has_failures":false,"result_count":0,"searches":[]},"technical_specs":{"status":"not_requested","requested":false,"required":false,"coverage_complete":false,"has_failures":false,"result_count":0,"searches":[]}}},"knowledge":{"product":[{"Product_ID":"SYNTH-T363-P1","Name":"دفتر طراحی A3","Category":"لوازم طراحی","Inventory":4,"Description":"T-363 source-backed Inventory=4"},{"Product_ID":"SYNTH-T363-P2","Name":"مداد رنگی 12 رنگ","Category":"لوازم طراحی","Inventory":7,"Description":"T-363 source-backed Inventory=7"}],"service":[{"Service_ID":"SYNTH-T363-S1","Name":"تعویض روغن موتور با روغن 5W30","Category":"تعویض و سرویس","Car":"پژو 206","Related_Product":"روغن موتور","Specification":"5W30","Availability":"موجود","Duration":"30 دقیقه","Description":"T-363 selected service is complete"},{"Service_ID":"SYNTH-T363-S2","Name":"تعویض فیلتر هوا","Category":"تعویض و سرویس","Car":"پژو 206","Related_Product":"فیلتر هوا","Duration":"7 دقیقه","Availability":"","Description":"T-363 unrelated service control"}],"crm":[],"general":[],"technical_specs":[]}};
return [{json:fixture}];

/* NODE: Build Answer Context */

const x=$input.first()?.json||{};
if(x.contract_version!=="retrieval-aggregation/1.0.0")throw new Error("Expected retrieval-aggregation/1.0.0");
const O=v=>v&&typeof v==="object"&&!Array.isArray(v)?v:{},A=v=>Array.isArray(v)?v:[];
const S=(v,n=300)=>typeof v==="string"?v.slice(0,n):v;
function C(v,d=0){if(v==null||typeof v==="number"||typeof v==="boolean")return v;if(typeof v==="string")return S(v);if(d>3)return Array.isArray(v)?v.length:"[object]";if(Array.isArray(v))return v.slice(-10).map(z=>C(z,d+1));const o={};for(const[k,z]of Object.entries(v).slice(0,35)){if(/raw_payload|embedding|stack_trace|intermediateSteps|retrieval_diagnostics|^diagnostics$/i.test(k))continue;o[k]=C(z,d+1)}return o}
const r=O(x.request),b=O(x.business),c=O(x.customer),cc=O(c.context),ret=O(x.retrieval),k=O(x.knowledge),requested=[...new Set(A(r.requested_domains).map(String))];
const facts={};for(const[key,val]of Object.entries(O(cc.facts)).slice(0,20))facts[key]=Array.isArray(val)?val.slice(-3).map(z=>C(z)):C(val);
const questions=A(cc.open_questions).filter(q=>!/^(answered|resolved|closed|cancelled|not_needed)$/i.test(String(O(q).status||""))).slice(0,8).map(q=>C(q));
const cases=A(cc.active_cases).filter(q=>!/^(resolved|closed|cancelled|complete|completed)$/i.test(String(O(q).status||""))).slice(-4).map(q=>C(q));
const turns=A(O(cc.recent_turns).items).slice(-4).map(t=>({turn_id:O(t).turn_id??null,customer_message:S(String(O(t).customer_message||""),160),assistant_response:S(String(O(t).assistant_response||""),120),created_at:O(t).created_at??null}));
const dm={};for(const d of["product","service","crm","general","technical_specs"]){const m=O(O(ret.domains)[d]);dm[d]={status:m.status||(requested.includes(d)?"missing_result":"not_requested"),requested:requested.includes(d),required:!!m.required,coverage_complete:!!m.coverage_complete,has_failures:!!m.has_failures,result_count:m.result_count||0,searches:A(m.searches).slice(0,5).map(s=>({status:O(s).status,query:S(String(O(s).query||""),150),record_ids:A(O(s).record_ids).slice(0,10),error:S(String(O(s).error||""),150)}))}}
const know={};for(const d of["product","service","crm","general","technical_specs"]){if(!requested.includes(d)){know[d]={records:[],result_count:dm[d].result_count,truncated:false};continue}const rows=A(k[d]);know[d]={records:rows.slice(0,12).map(z=>C(O(z))),result_count:rows.length,truncated:rows.length>12,omitted_count:Math.max(0,rows.length-12)}}
return[{json:{contract_version:"answer-context/0.1.0",request:{user_id:r.user_id??null,message:String(r.message||""),user_profile:r.user_profile??null,action:r.action??null,reason:r.reason??null,tasks:A(r.tasks),requested_domains:requested},business:{id:b.id??null,name:b.name??null,type:b.type??null,category:b.category??null,summary:S(String(b.summary||""),350),areas:A(b.areas).slice(0,5),goals:A(b.goals).slice(0,6),response_preferences:O(b.response_preferences),supported_domains:A(b.supported_domains)},customer:{user_id:c.user_id??r.user_id??null,exists:!!c.exists,status:c.status??null,flow:c.flow??null,context:{profile:C(cc.profile),facts,preferences:C(cc.preferences),needs:A(cc.needs).slice(-5).map(z=>C(z)),pain_points:A(cc.pain_points).slice(-4).map(z=>C(z)),complaints:C(cc.complaints),current_state:C(cc.current_state),purchase_history:C(cc.purchase_history),service_history:C(cc.service_history),active_cases:cases,recent_turns:{count:turns.length,items:turns},summaries:{conversation_summary:S(String(O(cc.summaries).conversation_summary||""),400),memory_summary:S(String(O(cc.summaries).memory_summary||""),400),customer_insights:S(String(O(cc.summaries).customer_insights||""),250)},open_questions:questions,priority_signals:C(cc.priority_signals),buying_signals:A(cc.buying_signals).slice(-4).map(z=>C(z)),risk_flags:A(cc.risk_flags).slice(-4).map(z=>C(z)),automation_state:C(cc.automation_state),metadata:C(cc.metadata)}},retrieval:{status:ret.status||"missing_result",required_retrieval_complete:!!ret.required_retrieval_complete,requested_domains:requested,required_domains:A(ret.required_domains),domains:dm,issues:A(ret.issues).slice(0,8).map(i=>({code:O(i).code||"unknown_issue",domain:O(i).domain||null,required:!!O(i).required}))},knowledge:know}}];


/* NODE: Build Response Planning Context */

const c=$("Build Answer Context").first()?.json||{},ins=$input.all().map(i=>i?.json||{});
function P(i){const v=i?.output??i?.text??i;if(v&&typeof v==="object")return v;if(typeof v==="string"){try{return JSON.parse(v.trim())}catch{return {agent_role:"unknown",parse_error:true}}}return {agent_role:"unknown",parse_error:true}}
const a={customer_state:null,crm_questions:null,product_evidence:{agent_role:"product_evidence",skipped:true,reason:"not_requested"},service_evidence:{agent_role:"service_evidence",skipped:true,reason:"not_requested"}};
for(const i of ins){const z=P(i);if(Object.prototype.hasOwnProperty.call(a,z.agent_role))a[z.agent_role]=z}
const dm={};for(const d of c.request?.requested_domains||[]){const m=c.retrieval?.domains?.[d]||{};dm[d]={status:m.status||"missing_result",required:!!m.required,coverage_complete:!!m.coverage_complete,result_count:m.result_count??0,truncated:!!c.knowledge?.[d]?.truncated,omitted_count:c.knowledge?.[d]?.omitted_count||0}}
return[{json:{contract_version:"response-planning-context/0.1.0",request:{user_id:c.request?.user_id,message:c.request?.message,tasks:c.request?.tasks||[],requested_domains:c.request?.requested_domains||[]},business:{id:c.business?.id,name:c.business?.name,type:c.business?.type,category:c.business?.category,summary:c.business?.summary,goals:c.business?.goals,response_preferences:c.business?.response_preferences,supported_domains:c.business?.supported_domains},customer:{user_id:c.customer?.user_id,exists:c.customer?.exists,status:c.customer?.status,summary:c.customer?.context?.summaries,open_questions:c.customer?.context?.open_questions||[],active_cases:c.customer?.context?.active_cases||[],metadata:c.customer?.context?.metadata||{}},retrieval:{status:c.retrieval?.status,required_retrieval_complete:c.retrieval?.required_retrieval_complete,domains:dm,issues:c.retrieval?.issues||[]},analyses:a}}];


/* NODE: Build Response Writer Context */

function P(v){if(v&&typeof v==="object")return v;if(typeof v!=="string")return{};try{return JSON.parse(v.trim())}catch{return{}}}
const p=$("Build Response Planning Context").first()?.json||{},r=$("Response Strategy Agent").first()?.json||{},s=P(r.output??r),a=p.analyses||{},crm=a.crm_questions||{},cust=a.customer_state||{};
const rawAsk=crm.ask_now;
const approvedQuestion=rawAsk&&typeof rawAsk.question_text==="string"&&rawAsk.question_text.trim()
  ? {field_key:String(rawAsk.field_key||""),question_text:rawAsk.question_text.trim()} : null;
const deferredKeys=Array.isArray(crm.deferred_question_candidates)
  ? crm.deferred_question_candidates.filter(q=>q&&q.field_key).map(q=>String(q.field_key)) : [];
const openCases=Array.isArray(p.customer?.active_cases)?p.customer.active_cases:[];
const hasOpenComplaint=openCases.some(c=>/complaint|support|نارضایتی|شکایت|پشتیبانی/i.test(String(c?.type||"")+" "+String(c?.subject||""))&&!/resolved|closed|done|resolved/i.test(String(c?.status||"")))
  || /complaint|support|نارضایتی|شکایت|پشتیبانی/i.test(String(cust.active_issue||""))
  || ["complaint","support"].includes(String(cust.conversation_stage||""));
const strategy={
  ...s,
  ask_question:approvedQuestion,
  deferred_question_field_keys:deferredKeys,
  sales_intensity:hasOpenComplaint?"none":(s.sales_intensity||"none"),
  complaint_suppression_applied:hasOpenComplaint
};
const writerCRM={...crm,ask_now:approvedQuestion,deferred_question_candidates:[]};
const sourceCurrency=p.business?.currency_unit||p.business?.currency||p.business?.price_currency||null;
return[{json:{
  contract_version:"response-writer-context/0.1.0",
  request:p.request||{},
  business:{
    name:p.business?.name,type:p.business?.type,
    response_preferences:p.business?.response_preferences||{},
    price_currency_unit:sourceCurrency,
    price_currency_policy:sourceCurrency?"Use only this configured unit when applicable.":"No price currency unit is configured or present in source; do not append a currency unit."
  },
  retrieval:p.retrieval||{},
  customer:{exists:p.customer?.exists,status:p.customer?.status,summary:p.customer?.summary||{},active_cases:p.customer?.active_cases||[],metadata:p.customer?.metadata||{}},
  customer_analysis:cust,
  crm_question_decision:writerCRM,
  product_evidence:a.product_evidence||{},
  service_evidence:a.service_evidence||{},
  strategy
}}];


/* NODE: Response Guard */

function P(v){if(v&&typeof v==="object")return v;if(typeof v!=="string")return null;try{return JSON.parse(v.trim())}catch{return null}}
function norm(s){return String(s||"").toLowerCase().replace(/\s+/g," ").replace(/[،,.!؟?؛:]/g,"").trim()}
const raw=$input.first()?.json||{},p=P(raw.output??raw),ctx=$("Build Answer Context").first()?.json||{},pl=$("Build Response Planning Context").first()?.json||{};
const statuses=new Set(["complete","partial","clarification_required","unable_to_verify","casual"]);
if(!p)return[{json:{contract_version:"answer-system/0.1.0",answer:"",answer_status:"unable_to_verify",covered_requests:[],unresolved_requests:[],evidence:[],clarification_required:false,diagnostics:[{code:"invalid_writer_json"}],crm_updates:{},guard:{status:"blocked",checks:["json_parse_failed"]}}}];
const out={contract_version:"answer-system/0.1.0",answer:typeof p.answer==="string"?p.answer.trim():"",answer_status:statuses.has(p.answer_status)?p.answer_status:"unable_to_verify",covered_requests:Array.isArray(p.covered_requests)?p.covered_requests:[],unresolved_requests:Array.isArray(p.unresolved_requests)?p.unresolved_requests:[],evidence:Array.isArray(p.evidence)?p.evidence:[],clarification_required:!!p.clarification_required,diagnostics:Array.isArray(p.diagnostics)?p.diagnostics:[],crm_updates:{resolved_questions:pl.analyses?.crm_questions?.resolved_questions||[],memory_update_candidates:pl.analyses?.crm_questions?.memory_update_candidates||[],deferred_question_candidates:pl.analyses?.crm_questions?.deferred_question_candidates||[]},response_strategy:{human_handoff:!!pl.analyses?.customer_state?.human_handoff_recommended},guard:{status:"passed",checks:[]}};
const issue=[];
if(!out.answer){issue.push({code:"empty_answer"});out.guard.status="blocked"}
out.guard.checks.push("answer_nonempty");

const currencyUnit=String(ctx.business?.price_currency_unit||ctx.business?.currency_unit||ctx.business?.currency||ctx.business?.price_currency||"").trim();

if(currencyUnit){
  const priceRows=[...(ctx.knowledge?.product?.records||[]),...(ctx.knowledge?.service?.records||[])];
  const toAsciiDigits=value=>String(value).replace(/[۰-۹٠-٩]/g,ch=>{
    const cp=ch.charCodeAt(0);
    return String(cp>=0x06F0&&cp<=0x06F9?cp-0x06F0:cp-0x0660);
  });
  const toPersianDigits=value=>String(value).replace(/[0-9]/g,ch=>String.fromCharCode(0x06F0+Number(ch)));
  const toArabicDigits=value=>String(value).replace(/[0-9]/g,ch=>String.fromCharCode(0x0660+Number(ch)));
  const escapeRx=value=>String(value).replace(/[.*+?^$()|[\]\\]/g,"\\$&");
  const priceVariants=new Set();
  for(const row of priceRows){
    const raw=row?.Price;
    if(raw===null||raw===undefined||String(raw).trim()==="")continue;
    const number=Number(toAsciiDigits(raw).replace(/[٬, ]/g,""));
    if(!Number.isFinite(number)||number<0)continue;
    const plain=String(number);
    const western=Number.isInteger(number)?number.toLocaleString("en-US"):String(number);
    const persianPlain=toPersianDigits(plain);
    const arabicPlain=toArabicDigits(plain);
    const westernPersian=toPersianDigits(western);
    const westernArabic=toArabicDigits(western);
    priceVariants.add(plain);
    priceVariants.add(western);
    priceVariants.add(western.replace(/,/g,"٬"));
    priceVariants.add(persianPlain);
    priceVariants.add(arabicPlain);
    priceVariants.add(westernPersian);
    priceVariants.add(westernArabic);
    priceVariants.add(westernPersian.replace(/,/g,"٬"));
    priceVariants.add(westernArabic.replace(/,/g,"٬"));

    // Include grouped decimal forms and the Arabic decimal separator used in Persian text.
    const groupedWestern=number.toLocaleString("en-US",{useGrouping:true,maximumFractionDigits:20});
    const groupedPersian=toPersianDigits(groupedWestern);
    const groupedArabic=toArabicDigits(groupedWestern);
    const groupedVariants=[
      groupedWestern,
      groupedWestern.replace(/,/g,"٬"),
      groupedWestern.replace(/\./g,"٫"),
      groupedWestern.replace(/,/g,"٬").replace(/\./g,"٫"),
      groupedPersian,
      groupedPersian.replace(/,/g,"٬"),
      groupedPersian.replace(/\./g,"٫"),
      groupedPersian.replace(/,/g,"٬").replace(/\./g,"٫"),
      groupedArabic,
      groupedArabic.replace(/,/g,"٬"),
      groupedArabic.replace(/\./g,"٫"),
      groupedArabic.replace(/,/g,"٬").replace(/\./g,"٫")
    ];
    for(const variant of groupedVariants) priceVariants.add(variant);
  }
  const alternatives=[...priceVariants].filter(Boolean).sort((a,b)=>b.length-a.length).map(escapeRx);
  let normalizedPriceMentions=0;
  if(alternatives.length){
    const currencyAliases="تومان|ریال|درهم|دلار|یورو|Toman|Rial|IRR|USD|EUR";
    const expression=new RegExp(
      "(^|[^0-9۰-۹٠-٩])("+alternatives.join("|")+")"+
      "(\\s*(?:(?:\\(\\s*(?:"+currencyAliases+")\\s*\\))|(?:"+currencyAliases+")))?"+
      "(\\s*\\(واحد پول در اطلاعات منبع مشخص نشده\\))?"+
      "(?=$|[^0-9۰-۹٠-٩])","gi"
    );
    out.answer=out.answer.replace(expression,(_match,prefix,amount)=>{
      normalizedPriceMentions++;
      return prefix+amount+" "+currencyUnit;
    });
  }
  if(normalizedPriceMentions>0){
    out.answer=out.answer.replace(/\s*\(واحد پول در اطلاعات منبع مشخص نشده\)/g,"");
    out.guard.checks.push("configured_currency_applied_to_source_prices");
  }
}

if(!currencyUnit){
  let replaced=0;
  out.answer=out.answer.replace(/([0-9۰-۹][0-9۰-۹,٬.]*)(\s*)(تومان|ریال|درهم|دلار|یورو|Rial|Toman|IRR|USD|EUR)(?=$|[\s،؛,.)!؟])/gi,(m,n)=>{replaced++;return n+" (واحد پول در اطلاعات منبع مشخص نشده)";});
  if(replaced){
    issue.push({code:"currency_unit_not_in_source",count:replaced});
    if(out.answer_status==="complete")out.answer_status="partial";
    out.guard.status="review_required";
    out.guard.checks.push("unsupported_currency_unit_removed");
  } else if(/واحد پول در اطلاعات منبع مشخص نشده/.test(out.answer)){
    issue.push({code:"currency_unit_unspecified_in_source"});
    if(out.answer_status==="complete")out.answer_status="partial";
    out.guard.status="review_required";
    out.guard.checks.push("price_currency_unit_unavailable");
  }
}

const rows=[...(ctx.knowledge?.product?.records||[]),...(ctx.knowledge?.service?.records||[])];
const hasQualityEvidence=rows.some(row=>Object.entries(row||{}).some(([k,v])=>/^(quality|quality_grade|quality_rating|rating|comparative_recommendation|کیفیت)$/i.test(k)&&v!==null&&v!==undefined&&String(v).trim()!==""));
if(!hasQualityEvidence){
  const qualityPatterns=[
    /هر دو گزینه.{0,40}کیفیت.{0,20}(?:بالا|بالایی|بهتر|برتر)/i,
    /(?:5W30|10W40).{0,80}(?:توصیه می‌شود|توصیه میشه|پیشنهاد می‌شود|بهتر است|بهتره)/i,
    /(?:توصیه می‌شود|توصیه میشه|پیشنهاد می‌شود).{0,80}(?:5W30|10W40)/i,
    /(?:حفاظت|محافظت|عملکرد).{0,50}(?:بهتر|بیشتر|بهینه)/i,
    /گزینه(?:‌ای|ای)? با کیفیت بهتر.{0,60}(?:پیشنهاد|معرفی|توصیه)/i,
    /کیفیت(?: بالاتر| بهتر| بالا).{0,60}(?:پیشنهاد|توصیه|انتخاب)/i
  ];
  const chunks=out.answer.split(/(?<=[.!?؟])\s+|\n+/u).map(s=>s.trim()).filter(Boolean);
  const kept=[];let removed=0;
  for(const chunk of chunks){if(qualityPatterns.some(rx=>rx.test(chunk))){removed++;continue}kept.push(chunk)}
  if(removed){out.answer=kept.join("\n\n").trim();issue.push({code:"unsupported_quality_claim_removed",count:removed});out.guard.status="review_required";out.guard.checks.push("unsupported_quality_claim_removed");if(out.answer_status==="complete")out.answer_status="partial"}
}


const serviceRequested=Array.isArray(ctx.retrieval?.requested_domains)&&ctx.retrieval.requested_domains.includes("service");
const serviceRows=Array.isArray(ctx.knowledge?.service?.records)?ctx.knowledge.service.records:[];
// Availability claims must be authorized by the exact service record(s) cited in the final answer,
// never by an unrelated available service elsewhere in the same retrieval result.
const serviceEvidenceIds=new Set((out.evidence||[])
  .filter(e=>String(e?.domain||"").toLowerCase()==="service")
  .flatMap(e=>Array.isArray(e?.record_ids)?e.record_ids.map(String):[]));
const relevantServiceRows=serviceEvidenceIds.size
  ? serviceRows.filter(row=>serviceEvidenceIds.has(String(recordIdForRow(row,"service"))))
  : [];
const availabilityValue=row=>row?.Availability??row?.availability??row?.Service_Availability??row?.service_availability??row?.Booking_Availability??row?.booking_availability;
const isPositiveAvailability=value=>/^(available|yes|true|1|موجود|بله|فعال|قابل رزرو|قابل‌رزرو|در دسترس|امکان رزرو دارد)$/i.test(String(value??"").trim());
const explicitPositiveServiceAvailability=relevantServiceRows.some(row=>{
  const value=availabilityValue(row);
  return value!==undefined&&value!==null&&String(value).trim()!==""&&isPositiveAvailability(value);
});
if(serviceRequested&&!explicitPositiveServiceAvailability){
  // Preserve other supported facts while removing availability claims unsupported by the cited service.
  const rewritten=out.answer.replace(
    /(?:سرویس|خدمت)\s+(.{1,70}?)\s+(?:موجود است|در دسترس است|قابل\s?رزرو است|قابل‌رزرو است)\s+و\s+(?:زمان|مدت) انجام آن/gi,
    (_match, subject) => "زمان انجام سرویس " + subject.replace(/^(?:سرویس|خدمت)\s+/i,"") + " "
  );
  const availabilityPatterns=[
    /(?:سرویس|خدمت|تعویض روغن|تعمیر|نصب|رزرو|نوبت).{0,90}(?:موجود است|موجوده|در دسترس است|قابل\s?رزرو است|قابل‌رزرو است|امکان رزرو.{0,20}(?:وجود دارد|پذیر است)|رزرو.{0,20}امکان.?پذیر است|می‌توانید.{0,25}رزرو کنید)/i,
    /(?:موجود است|موجوده|در دسترس است|قابل\s?رزرو است|قابل‌رزرو است|امکان رزرو.{0,20}(?:وجود دارد|پذیر است)|رزرو.{0,20}امکان.?پذیر است).{0,90}(?:سرویس|خدمت|تعویض روغن|تعمیر|نصب|رزرو|نوبت)/i
  ];
  const chunks=rewritten.split(/(?<=[.!?؟])\s+|\n+/u).map(s=>s.trim()).filter(Boolean);
  const uncertaintyPatterns=[
    /(?:نمی‌توان(?:م|یم)?|نمی‌شود)\s+(?:تأیید|تایید|تضمین)\s+(?:کنم|کنیم|کرد|کرده|شود)?.{0,100}(?:که|آیا)?.{0,80}(?:موجود|در دسترس|قابل\s?رزرو|availability|available)/i,
    /(?:اطلاعات|فیلد)\s+(?:موجود|availability|دسترس.?پذیری).{0,80}(?:نیست|وجود ندارد|ثبت نشده|مشخص نیست|قابل تأیید نیست|در داده)/i,
    /(?:cannot|can't|unable to)\s+(?:confirm|verify|establish).{0,100}(?:available|availability|bookable|reservable)/i,
    /(?:availability|available|bookable).{0,80}(?:is missing|not provided|not specified|cannot be confirmed|unable to verify)/i
  ];
  const kept=[];let removedAvailability=rewritten!==out.answer?1:0;
  for(const chunk of chunks){
    const mentionsAvailability=availabilityPatterns.some(rx=>rx.test(chunk));
    const explicitlyUncertain=uncertaintyPatterns.some(rx=>rx.test(chunk));
    if(mentionsAvailability&&explicitlyUncertain){
      // If an answer accidentally states availability and immediately retracts it, remove only the unsupported affirmative lead-in.
      const withoutAffirmativeLead=chunk.replace(
        /^\s*(?:(?:متأسفانه|متاسفانه)\s*)?(?:سرویس|خدمت)\s+.{1,120}?(?:در سیستم\s+)?(?:موجود است|موجوده|در دسترس است|قابل\s?رزرو است|قابل‌رزرو است)\s*(?:،|,|;|؛)\s*(?=(?:اما|ولی|با این حال)\s*)/i,
        ""
      ).replace(/^\s*(?:اما|ولی|با این حال)\s*/i,"").trim();
      kept.push(withoutAffirmativeLead||chunk);
      continue;
    }
    if(mentionsAvailability){removedAvailability++;continue}
    kept.push(chunk)
  }
  if(removedAvailability){
    out.answer=kept.join("\n\n").trim();
    const asksAvailabilityForFallback=/(?:موجود(?:ه| است| می‌باشد| هست)?|در دسترس|availability|available|قابل\s?رزرو|can\s+it\s+be\s+done|is\s+it\s+available)/i.test(String(ctx.request?.message||""));
    const missingAvailabilityOnCitedService=relevantServiceRows.some(row=>{
      const value=availabilityValue(row);
      return value===undefined||value===null||String(value).trim()==="";
    });
    if(!out.answer&&asksAvailabilityForFallback&&missingAvailabilityOnCitedService){
      const serviceLabel=relevantServiceRows.map(row=>row?.Name??row?.name).find(value=>typeof value==="string"&&value.trim())||"سرویس درخواستی";
      out.answer="اطلاعات موجود برای "+serviceLabel+" فیلد Availability را ندارد؛ بنابراین نمی‌توانم موجودبودن آن را تأیید کنم.";
      issue.push({code:"availability_uncertainty_disclosure_restored_after_claim_removed"});
    }
    issue.push({code:"unsupported_service_availability_claim_removed",count:removedAvailability});
    out.guard.status="review_required";
    out.guard.checks.push("service_availability_requires_selected_source_record");
    if(out.answer_status==="complete")out.answer_status="partial";
  }else{
    out.answer=rewritten;
  }
}
const asksAvailability=/(?:موجود(?![یي])(?:ه| است| می‌باشد| هست)?|در دسترس|قابل\s?انجام|امکان انجام|availability|available|can\s+it\s+be\s+done|is\s+it\s+available)/i.test(String(ctx.request?.message||""));
if(asksAvailability&&serviceRequested&&relevantServiceRows.length){
  const missingAvailability=relevantServiceRows.some(row=>{
    const value=availabilityValue(row);
    return value===undefined||value===null||String(value).trim()==="";
  });
  if(missingAvailability){
    addUnresolved("service_availability","Availability is missing for one or more cited service records relevant to the user's availability question.");
    if(!issue.some(item=>item?.code==="requested_service_availability_missing_from_source")){
      issue.push({code:"requested_service_availability_missing_from_source"});
    }
    if(out.answer_status==="complete")out.answer_status="partial";
    out.guard.status="review_required";
    if(!out.guard.checks.includes("requested_service_availability_checked"))out.guard.checks.push("requested_service_availability_checked");
  }
}
const askNow=pl.analyses?.crm_questions?.ask_now;
let approvedQuestion=askNow&&typeof askNow.question_text==="string"&&askNow.question_text.trim()?askNow.question_text.trim():null;
const productMetaForNoMatch=ctx.retrieval?.domains?.product||{};
const requestDomainsForNoMatch=Array.isArray(ctx.request?.requested_domains)?ctx.request.requested_domains.map(d=>String(d).toLowerCase()):[];
const productNoMatchForGuard=requestDomainsForNoMatch.includes("product")&&String(productMetaForNoMatch.status||"").toLowerCase()==="empty"&&Number(productMetaForNoMatch.result_count??productMetaForNoMatch.candidate_count??0)===0;
const productOnlyNoMatch=productNoMatchForGuard&&requestDomainsForNoMatch.length===1;
const brandQuestionOnEmptyResults=productNoMatchForGuard&&/brand|brand_preference|برند/i.test(String(askNow?.field_key||"")+" "+String(approvedQuestion||""));
const anyQuestionOnProductOnlyEmpty=productOnlyNoMatch&&!!approvedQuestion;
if(anyQuestionOnProductOnlyEmpty){
 approvedQuestion=null;
 issue.push({code:"current_question_suppressed_on_empty_product_results"});
 out.guard.status="review_required";
 if(!out.guard.checks.includes("current_question_suppressed_on_empty_product_results"))out.guard.checks.push("current_question_suppressed_on_empty_product_results");
}else if(brandQuestionOnEmptyResults){
 approvedQuestion=null;
 issue.push({code:"brand_question_suppressed_on_empty_product_results"});
 out.guard.status="review_required";
 if(!out.guard.checks.includes("brand_question_suppressed_on_empty_product_results"))out.guard.checks.push("brand_question_suppressed_on_empty_product_results");
}
out.clarification_required=!!approvedQuestion;
const strategyRaw=$("Response Strategy Agent").first()?.json||{};
const approvedStrategy=P(strategyRaw.output??strategyRaw)||{};
for(const item of(Array.isArray(approvedStrategy.unresolved_requests)?approvedStrategy.unresolved_requests:[])){
  const part=String(item?.request_part||"").trim();
  if(!part)continue;
  if(!out.unresolved_requests.some(u=>String(u?.request_part||"").trim()===part))out.unresolved_requests.push(item);
}
const ambiguityItems=Array.isArray(approvedStrategy.unresolved_requests)?approvedStrategy.unresolved_requests:[];
const strategyProductRecordIds=new Set((Array.isArray(approvedStrategy.evidence)?approvedStrategy.evidence:[])
  .filter(item=>String(item?.domain||"").toLowerCase()==="product")
  .flatMap(item=>Array.isArray(item?.record_ids)?item.record_ids.map(String):[]));
const selectedProductIds=Array.isArray(approvedStrategy.selected_product_ids)?approvedStrategy.selected_product_ids:[];
const questionAsksProductChoice=/(?:کدام.{0,20}(?:محصول|کالا|یکی)|برای کدام محصول|قیمت.{0,160}یا|price.{0,160}or|which\s+(?:product|item|one))/i.test(String(approvedQuestion||""));
const ambiguousProductReference=ambiguityItems.some(item=>{
  const reason=String(item?.reason||"")+" "+String(item?.request_part||"");
  return /ambiguous[_\s-]*product[_\s-]*selection|ambiguous[_\s-]*reference|multiple[_\s-]*plausible|ambiguous product|ambiguous reference|product_not_specified/i.test(reason);
}) || (
  String(approvedStrategy.objective||"").toLowerCase()==="clarify" &&
  selectedProductIds.length===0 &&
  strategyProductRecordIds.size>1 &&
  questionAsksProductChoice && !!approvedQuestion
);
const strategyClarification=typeof approvedStrategy.ask_question?.question_text==="string"?approvedStrategy.ask_question.question_text.trim():"";
let ambiguityClarificationEnforced=false;
if(ambiguousProductReference&&approvedQuestion&&strategyClarification&&norm(strategyClarification)===norm(approvedQuestion)){
  const hadCandidateAnswer=!!out.answer.trim()&&norm(out.answer)!==norm(approvedQuestion);
  out.answer=approvedQuestion;
  out.answer_status="clarification_required";
  out.covered_requests=[];
  out.clarification_required=true;
  ambiguityClarificationEnforced=true;
  if(hadCandidateAnswer)issue.push({code:"ambiguous_candidate_facts_suppressed_until_reference_chosen"});
  if(!out.guard.checks.includes("ambiguous_candidate_facts_suppressed_until_reference_chosen")){
    out.guard.checks.push("ambiguous_candidate_facts_suppressed_until_reference_chosen");
  }
}
if(!approvedQuestion&&out.answer_status==="clarification_required"){
  out.answer_status=out.unresolved_requests.length?"partial":"unable_to_verify";
  issue.push({code:"clarification_status_without_approved_question"});
  out.guard.checks.push("clarification_status_matched_to_approval");
}
if(approvedQuestion&&out.answer_status==="complete"){
  out.answer_status="clarification_required";
  issue.push({code:"approved_question_requires_clarification_status"});
}
if(ambiguityClarificationEnforced&&approvedQuestion){
  // Keep the clarification verbatim as one complete sentence; do not retain fragments split at the question mark.
  out.answer=approvedQuestion;
  out.answer_status="clarification_required";
  out.covered_requests=[];
  out.clarification_required=true;
  if(!out.guard.checks.includes("ambiguous_clarification_kept_verbatim"))out.guard.checks.push("ambiguous_clarification_kept_verbatim");
}else{
  const questionChunks=out.answer.split(/(?<=[.!?؟])\s+|\n+/u).map(s=>s.trim()).filter(Boolean);
  const allowedChunks=[];
  let removedQuestions=0;
  for(const chunk of questionChunks){
    if(approvedQuestion&&norm(chunk).includes(norm(approvedQuestion))){allowedChunks.push(chunk);continue}
    const politeRequest=/^(?:لطفاً|خواهشمند(?:م|ا))(?:\s|،|:)/.test(chunk)&&/(?:بگوی(?:ید|ین)|بفرمایید|اعلام کنید|مشخص کنید|توضیح دهید|ارسال کنید|بیان کنید|ارائه کنید|معرفی کنید)/i.test(chunk);
    const unapprovedInfoRequestPatterns=[
      /(?:لطفاً|خواهشمندم|باید)\s*(?:بگویید|بگین|مشخص کنید|اعلام کنید|ارسال کنید|ارائه کنید|توضیح دهید).{0,100}(?:سال ساخت|نوع موتور|مدل خودرو|اطلاعات)/i,
      /(?:برای|جهت).{0,100}(?:نیاز به اطلاعات بیشتری|به اطلاعات بیشتری نیاز داریم|اطلاعات بیشتری.{0,25}نیاز داریم).{0,100}(?:سال ساخت|نوع موتور|مدل خودرو|مانند|مثل)/i,
      /(?:اطلاعات بیشتری مانند|اطلاعاتی مثل).{0,100}(?:سال ساخت|نوع موتور|مدل خودرو).{0,50}(?:نیاز داریم|لازم است|بخواهیم)/i
    ];
    const unapprovedInfoRequest=!approvedQuestion&&unapprovedInfoRequestPatterns.some(rx=>rx.test(chunk));
    if(/[؟?]/.test(chunk)||politeRequest||unapprovedInfoRequest){removedQuestions++;continue}
    allowedChunks.push(chunk);
  }
  if(removedQuestions){
    out.answer=allowedChunks.join("\n\n").trim();
    issue.push({code:"unapproved_question_removed",count:removedQuestions});
    out.guard.status="review_required";
    out.guard.checks.push("only_approved_current_question_allowed");
    if(out.answer_status==="complete")out.answer_status="partial";
  }
}
if(approvedQuestion&&!norm(out.answer).includes(norm(approvedQuestion))){
  out.answer=(out.answer?out.answer+"\n\n":"")+approvedQuestion;
}
out.clarification_required=!!approvedQuestion;
if(productNoMatchForGuard){
  const noMatchDisclosure="در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.";
  const caveat=/(?:پیدا نشد|یافت نشد|no matching (?:product|item|record)).{0,120}(?:به‌تنهایی|به تنهایی|does not by itself|not proof).{0,80}(?:ناموجود|موجود نبودن|out of stock|unavailable|not available)/i;
  const claims=[
    /(?:دفتر|کالا|محصول|کالاها|محصولات|item|product).{0,100}(?:موجود(?: نیست| است|ه| می‌باشد| هست)?|ناموجود|در دسترس(?: نیست| است)?|out of stock|available)/i,
    /(?:موجود(?: نیست| است|ه| می‌باشد| هست)?|ناموجود|در دسترس(?: نیست| است)?|out of stock|available).{0,100}(?:دفتر|کالا|محصول|کالاها|محصولات|item|product)/i
  ];
  const chunks=out.answer.split(/(?<=[.!?؟])\s+|\n+/u).map(s=>s.trim()).filter(Boolean);
  const kept=[];let removed=0;
  for(const chunk of chunks){
    if(claims.some(rx=>rx.test(chunk))&&!caveat.test(chunk)){removed++;continue}
    kept.push(chunk);
  }
  if(removed){
    out.answer=kept.join("\n\n").trim();
    issue.push({code:"unsupported_availability_claim_removed_on_empty_product_results",count:removed});
    out.guard.status="review_required";
    if(!out.guard.checks.includes("unsupported_availability_claim_removed_on_empty_product_results"))out.guard.checks.push("unsupported_availability_claim_removed_on_empty_product_results");
  }
  if(!caveat.test(out.answer)){
    out.answer=(out.answer.trim()?out.answer.trim()+"\n\n":"")+noMatchDisclosure;
    issue.push({code:"empty_product_results_do_not_prove_unavailable"});
    out.guard.status="review_required";
    if(!out.guard.checks.includes("empty_product_results_do_not_prove_unavailable"))out.guard.checks.push("empty_product_results_do_not_prove_unavailable");
  }
  if(productOnlyNoMatch){
    // Canonicalize product-only empty retrieval to one truthful sentence: no candidate, no speculative question, no duplicate caveat.
    out.answer=noMatchDisclosure;
    out.covered_requests=[];
    const m=String(ctx.request?.message||"");
    const part=/(?:موجود|در دسترس|availability|available)/i.test(m)?"product_availability":/(?:قیمت|هزینه|price|cost)/i.test(m)?"product_price":"product_match";
    if(!out.unresolved_requests.some(u=>String(u?.request_part||u||"").trim()===part))out.unresolved_requests.push({request_part:part,reason:"No matching product records were returned; an empty result does not prove the item is unavailable."});
    approvedQuestion=null;
    out.answer_status="unable_to_verify";
    out.clarification_required=false;
    out.guard.status="review_required";
    if(!out.guard.checks.includes("product_only_empty_result_canonicalized"))out.guard.checks.push("product_only_empty_result_canonicalized");
    issue.push({code:"product_only_empty_result_canonicalized"});
  }
}
if(!out.answer.trim()&&!approvedQuestion){
  if(productNoMatchForGuard){
    out.answer="در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.";
    out.answer_status=productOnlyNoMatch?"unable_to_verify":"partial";
    out.guard.status="review_required";
    issue.push({code:"empty_product_results_truthful_nonempty_fallback"});
  }else{
    out.answer="سلام، در خدمتم.";
    issue.push({code:"safe_fallback_after_unapproved_question_removed"});
    out.guard.status="review_required";
    out.guard.checks.push("safe_nonempty_fallback");
  }
}

for(const[d,m]of Object.entries(ctx.retrieval?.domains||{})){
  if(!m.required)continue;
  if(["error","missing_result","partial"].includes(m.status)||!m.coverage_complete){
    if(out.answer_status==="complete")out.answer_status="partial";
    issue.push({code:"required_retrieval_incomplete",domain:d,status:m.status});
  }
}

// Deterministic recovery safeguard: a required lookup error is not a successful answer.
for (const [domain, meta] of Object.entries(ctx.retrieval?.domains || {})) {
  const status = String(meta?.status || "").toLowerCase();
  if (!meta?.required || !["error", "missing_result"].includes(status)) continue;

  if (out.answer_status === "complete") out.answer_status = "partial";
  out.guard.status = "review_required";
  if (!out.guard.checks.includes("required_retrieval_error_requires_review")) {
    out.guard.checks.push("required_retrieval_error_requires_review");
  }

  const message = String(ctx.request?.message || "");
  const parts = [];
  if (domain === "product") {
    if (/(?:موجود|موجودی|انبار|در دسترس|available|availability|stock|inventory)/i.test(message)) parts.push("product_availability");
    if (/(?:قیمت|هزینه|بها|price|cost)/i.test(message)) parts.push("product_price");
    if (!parts.length) parts.push("product_match");
  } else if (domain === "service") {
    if (/(?:رزرو|نوبت|قابل\s?رزرو|booking|availability|در دسترس)/i.test(message)) parts.push("service_availability");
    if (/(?:مدت|زمان انجام|چند دقیقه|چند ساعت|طول می|duration|how long)/i.test(message)) parts.push("service_duration");
    if (/(?:قیمت|هزینه|بها|price|cost)/i.test(message)) parts.push("service_cost");
    if (!parts.length) parts.push("service_request");
  } else {
    parts.push(domain + "_request");
  }

  for (const part of parts) {
    if (!out.unresolved_requests.some(item => String(item?.request_part ?? item ?? "").trim() === part)) {
      out.unresolved_requests.push({
        request_part: part,
        reason: "Required " + domain + " retrieval returned " + status + "; this request cannot be verified from current evidence."
      });
    }
  }

  const rawCount = meta.result_count ?? meta.candidate_count;
  const resultCount = rawCount === undefined || rawCount === null ? NaN : Number(rawCount);
  if (Number.isFinite(resultCount) && resultCount === 0) {
    const domainPattern = domain === "product"
      ? /(?:product|کالا)/i
      : domain === "service"
        ? /(?:service|خدمت|سرویس)/i
        : new RegExp(String(domain).replace(/[^A-Za-z0-9_]/g, ""), "i");
    out.covered_requests = (Array.isArray(out.covered_requests) ? out.covered_requests : [])
      .filter(item => !domainPattern.test(String(item?.request_part ?? item ?? "")));
  }

  if (!issue.some(item => item?.code === "required_retrieval_error_requires_review" && item?.domain === domain)) {
    issue.push({code: "required_retrieval_error_requires_review", domain, status, result_count: Number.isFinite(resultCount) ? resultCount : null});
  }

  // Deterministic error-vs-empty safeguard: a failed required lookup cannot support a no-match claim.
  const noMatchClaimPattern = /(?:\bno (?:matching )?(?:records?|results?|matches|items?)\b|\bno matching (?:service|product|item|record|result)\b|\bnot found in (?:the )?(?:current|available) data\b|(?:رکورد|مورد|خدمت|سرویس|اطلاعات).{0,70}(?:پیدا نشد|یافت نشد)|(?:پیدا نشد|یافت نشد).{0,70}(?:رکورد|مورد|خدمت|سرویس|اطلاعات)|اطلاعات.{0,70}(?:در داده(?:‌های|های)? فعلی موجود نیست|موجود نیست))/i;
  if (noMatchClaimPattern.test(out.answer)) {
    const responseSentences = String(out.answer || "")
      .split(/(?<=[.!?؟])\s+|\n+/u)
      .map(sentence => sentence.trim())
      .filter(Boolean);
    const requestUsesPersian = /[\u0600-\u06FF]/.test(message);
    const errorOnlyDisclosure = requestUsesPersian
      ? "بازیابی اطلاعات برای این درخواست با خطا مواجه شد؛ بنابراین از نتیجهٔ فعلی نمی‌توان تأیید کرد که رکورد منطبق وجود دارد یا نه."
      : "The lookup for this request failed, so the current result cannot confirm whether a matching record exists.";
    let replacedSentences = 0;
    out.answer = responseSentences.map(sentence => {
      if (!noMatchClaimPattern.test(sentence)) return sentence;
      replacedSentences += 1;
      return errorOnlyDisclosure;
    }).join("\n\n");
    if (replacedSentences > 0) {
      issue.push({
        code: "unsupported_no_match_claim_replaced_after_retrieval_error",
        domain,
        status,
        replaced_sentences: replacedSentences
      });
      if (!out.guard.checks.includes("retrieval_error_no_match_claim_removed")) {
        out.guard.checks.push("retrieval_error_no_match_claim_removed");
      }
      out.guard.status = "review_required";
    }
  }
}

const statusDisclosureRules=[
  {
    status:"error",
    matches:/(?:خطا|خطای|با مشکل|ناموفق|شکست در جست|جست.?وجو.{0,35}(?:خطا|مشکل|ناموفق)|بازیابی.{0,35}(?:خطا|مشکل|ناموفق))/i,
    product:"به‌دلیل خطا در جست‌وجوی کالاها، نتیجهٔ فعلی برای تأیید قیمت و موجودی قابل اتکا نیست.",
    service:"به‌دلیل خطا در جست‌وجوی خدمات، نتیجهٔ فعلی برای تأیید قیمت یا امکان رزرو قابل اتکا نیست.",
    other:"به‌دلیل خطا در بازیابی اطلاعات، نمی‌توانم این بخش از درخواست را تأیید کنم."
  },
  {
    status:"empty",
    matches:/(?:نتایج|نتیجه|رکورد|موردی).{0,55}(?:پیدا نشد|یافت نشد|برنگشت|دریافت نشد|خالی است)/i,
    product:"در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.",
    service:"در نتایج فعلی خدمتی با این مشخصات پیدا نشد؛ این لزوماً به معنی عدم امکان ارائهٔ خدمت نیست.",
    other:"در نتایج فعلی موردی برای این بخش از درخواست پیدا نشد."
  },
  {
    status:"partial",
    matches:/(?:نتایج.{0,30}(?:ناقص|کامل نیست(?:ند)?)|بازیابی.{0,30}ناقص|بخشی از نتایج|پوشش.{0,40}(?:ناقص|کامل\s*نباشد)|اطلاعات.{0,25}کامل نیست|نمی‌توان.{0,35}قطعی)/i,
    product:"نتایج کالا کامل نیستند؛ ممکن است بعضی گزینه‌ها یا جزئیات درخواستی در نتایج پوشش داده نشده باشند.",
    service:"نتایج خدمات کامل نیستند؛ ممکن است بعضی گزینه‌ها یا جزئیات درخواستی در نتایج پوشش داده نشده باشند.",
    other:"نتایج این بخش کامل نیستند؛ ممکن است بعضی گزینه‌ها یا جزئیات درخواستی در نتایج پوشش داده نشده باشند."
  },
  {
    status:"missing_result",
    matches:/(?:نتیجه.{0,40}(?:دریافت نشد|در دسترس نیست)|نتیجهٔ قابل اتکا|نتیجه قابل اتکا)/i,
    product:"برای جست‌وجوی کالا نتیجهٔ قابل اتکایی دریافت نشد.",
    service:"برای جست‌وجوی خدمات نتیجهٔ قابل اتکایی دریافت نشد.",
    other:"برای این بخش نتیجهٔ قابل اتکایی دریافت نشد."
  }
];
for(const [domain,m] of Object.entries(ctx.retrieval?.domains||{})){
  if(!m.required)continue;
  const rule=statusDisclosureRules.find(r=>r.status===m.status);
  if(!rule)continue;
  if(rule.matches.test(out.answer)){
    // An existing caveat satisfies disclosure; it must not suppress review for incomplete retrieval.
    out.guard.status="review_required";
    if(!out.guard.checks.includes("retrieval_status_disclosed"))out.guard.checks.push("retrieval_status_disclosed");
    continue;
  }
  const disclosure=domain==="product"?rule.product:domain==="service"?rule.service:rule.other;
  out.answer=(out.answer?out.answer+"\n\n":"")+disclosure;
  issue.push({code:"retrieval_status_disclosure_added",domain,status:m.status});
  out.guard.status="review_required";
  out.guard.checks.push("retrieval_status_disclosed");
  if(out.answer_status==="complete")out.answer_status="partial";
}


// T-087: deterministic missing-attribute safeguards, independent of model wording.
const reqMessage=String(ctx.request?.message||"");
const requestedDomains=Array.isArray(ctx.request?.requested_domains)?ctx.request.requested_domains:[];
const sourceProducts=Array.isArray(ctx.knowledge?.product?.records)?ctx.knowledge.product.records:[];
const sourceServices=Array.isArray(ctx.knowledge?.service?.records)?ctx.knowledge.service.records:[];
const sourceRows=[...sourceProducts,...sourceServices];
function addUnresolved(part,reason){
  if(!out.unresolved_requests.some(u=>String(u?.request_part||u||"").trim()===part)){
    out.unresolved_requests.push({request_part:part,reason});
  }
}
function num(v){
  if(v===null||v===undefined||String(v).trim()==="")return null;
  const persian="۰۱۲۳۴۵۶۷۸۹";
  const normalized=String(v).replace(/[۰-۹]/g,d=>String(persian.indexOf(d))).replace(/[,\s٬]/g,"");
  const x=Number(normalized);
  return Number.isFinite(x)?x:null;
}
const asksPrice=/(?:قیمت|هزینه|بها|price|cost)/i.test(reqMessage);
const asksInventory=/(?:موجودی|انبار|stock|inventory)/i.test(reqMessage);
const asksBooking=/(?:رزرو|نوبت|booking|availability|قابل\s?رزرو|امکان رزرو)/i.test(reqMessage);

// Attribute completeness checks are scoped to the records relevant to each requested attribute.
const requestClauses=reqMessage.split(/(?:[;؛；,،\n.!?؟]+|\s+(?:و|and)\s+(?=(?:قیمت|هزینه|نرخ|price|cost|what\b|how\s+much\b|مدت|زمان|چقدر\s+طول|چند\s+دقیقه|duration|how\s+long|how\s+much\s+time)))/iu).map(s=>String(s).trim()).filter(Boolean);
const priceAttributePattern=/(?:قیمت|هزینه|بها|price|cost)/i;
const inventoryAttributePattern=/(?:موجودی|موجودیش|انبار|تعداد موجود|stock|inventory)/i;
const bookingAttributePattern=/(?:رزرو|نوبت|booking|availability|قابل\s?رزرو|امکان رزرو)/i;
const durationAttributePattern=/(?:مدت|زمان انجام|زمانش|چقدر طول|چقدر زمان|چند دقیقه|چند ساعت|duration|how long|how much time|minutes?)/i;
function recordIdForRow(row,domain){
  const keys=domain==="service"?["Service_ID","id","ID"]:["Product_ID","id","ID"];
  for(const key of keys){if(row?.[key]!==undefined&&row?.[key]!==null)return String(row[key]);}
  return null;
}
function rowRequestAnchors(row,domain){
  const fields=domain==="service"
    ?[row?.Name,row?.name,row?.Brand,row?.brand,row?.Specification,row?.specification,row?.Category,row?.category,row?.Description,row?.description]
    :[row?.Name,row?.name,row?.Brand,row?.brand,row?.Category,row?.category,row?.Description,row?.description];
  const anchors=new Set();
  for(const value of fields){
    if(value===null||value===undefined||String(value).trim()==="")continue;
    const label=norm(value);
    if(label.length>=4)anchors.add(label);
    const words=label.split(" ").filter(Boolean);
    if(words.length>2)anchors.add(words.slice(0,2).join(" "));
  }
  return [...anchors].filter(s=>s.length>=4);
}
function rowNamedInClause(row,domain,clause){
  const normalizedClause=norm(clause);
  return rowRequestAnchors(row,domain).some(anchor=>normalizedClause.includes(anchor));
}
function scopedRowsForAttribute(rows,domain,attributePattern){
  const clauses=requestClauses.filter(clause=>attributePattern.test(clause));
  if(!clauses.length)return [];
  const explicitlyNamed=rows.filter(row=>clauses.some(clause=>rowNamedInClause(row,domain,clause)));
  if(explicitlyNamed.length)return explicitlyNamed;
  const ids=new Set();
  if(domain==="product"){
    for(const id of (Array.isArray(approvedStrategy.selected_product_ids)?approvedStrategy.selected_product_ids:[]))ids.add(String(id));
  }else{
    for(const id of (Array.isArray(approvedStrategy.selected_service_ids)?approvedStrategy.selected_service_ids:[]))ids.add(String(id));
  }
  for(const evidence of out.evidence||[]){
    if(String(evidence?.domain||"").toLowerCase()===domain){
      for(const id of (Array.isArray(evidence.record_ids)?evidence.record_ids:[]))ids.add(String(id));
    }
  }
  const cited=rows.filter(row=>ids.has(recordIdForRow(row,domain)));
  if(cited.length)return cited;
  return rows.length===1?rows:[];
}
const productIdentifierPatterns = [
  /(?:کد(?:\s*(?:محصول|کالا|قطعه|فنی))?|SKU|product\s*code|part\s*number)\s*[:：#]?\s*([A-Z0-9]+(?:[-_/][A-Z0-9]+)+|[A-Z]{1,}\d+[A-Z0-9]*)/gi,
  /(?:مدل|model(?:\s*(?:code|number))?)\s*[:：#]?\s*([A-Z0-9]+(?:[-_/][A-Z0-9]+)+|[A-Z]+\d+[A-Z0-9]*)/gi
];
if(requestedDomains.includes("product")){
  const requestedIdentifiers = new Set();
  for(const pattern of productIdentifierPatterns){
    let match;
    while((match=pattern.exec(reqMessage))!==null){
      const identifier=String(match[1]||"").trim().replace(/[.,;،؛؟!?]+$/g,"");
      if(identifier.length>=4)requestedIdentifiers.add(identifier);
    }
  }
  for(const identifier of requestedIdentifiers){
    const idNorm=identifier.normalize("NFKC").toLowerCase();
    const foundInSource=sourceProducts.some(row=>Object.values(row||{}).some(value=>{
      if(value===null||value===undefined||typeof value==="object")return false;
      return String(value).normalize("NFKC").toLowerCase().includes(idNorm);
    }));
    if(foundInSource)continue;
    addUnresolved(
      "product_identifier",
      "The explicitly requested product code/model '" + identifier + "' is not present in the retrieved product source records."
    );
    issue.push({code:"requested_product_identifier_not_found",identifier});
    out.guard.status="review_required";
    out.guard.checks.push("requested_product_identifier_not_found");
    if(out.answer_status==="complete")out.answer_status="partial";
    out.clarification_required=true;

    const configuredUnit=String(ctx.business?.price_currency_unit||ctx.business?.currency_unit||ctx.business?.currency||ctx.business?.price_currency||"").trim();
    const candidateRow=sourceProducts[0]||null;
    let candidatePrice=null;
    let candidateInventory=null;
    let groundedCandidateSentence="کد/مدل دقیق «"+identifier+"» در رکوردهای محصول بازیابی‌شده وجود ندارد؛ قیمت و موجودی همین کد قابل تأیید نیست.";
    if(candidateRow){
      const candidateName=String(candidateRow.Name??candidateRow.name??"محصول مشابه");
      const candidateCar=String(candidateRow.Car??candidateRow.car??"");
      const candidateBrand=String(candidateRow.Brand??candidateRow.brand??"");
      candidatePrice=num(candidateRow.Price??candidateRow.price);
      candidateInventory=num(candidateRow.Inventory??candidateRow.inventory);
      const detailParts=[candidateName];
      if(candidateCar)detailParts.push("برای "+candidateCar);
      if(candidateBrand)detailParts.push("برند "+candidateBrand);
      groundedCandidateSentence="رکورد مشابهی که در کاتالوگ بازیابی شد: "+detailParts.join("، ")+".";
    }
    const escapedIdentifier=identifier.replace(/[.*+?^$()|[\]\\]/g,"\\$&");
    const clausePattern=new RegExp("[^\\n.!?؟]*"+escapedIdentifier+"[^\\n.!?؟]*(?:[.!?؟]|$)","gi");
    out.answer=out.answer.replace(clausePattern,clause=>{
      const clauseDisclosesMissing=/(?:نمی.{0,25}(?:تأیید|تایید|بررسی)|(?:تأیید|تایید).{0,25}نمی|قابل.{0,25}(?:تأیید|تایید|بررسی)|پیدا نشد|وجود ندارد|ثبت نشده|مشخص نیست|not found|not present|not verified|cannot confirm|could not be verified)/i.test(clause);
      if(clauseDisclosesMissing)return clause;
      const greetingMatch=clause.match(/^\s*(?:سلام(?:\s*[،,])?|در خدمتم[،,]?|در خدمت(?: شما)? هستم[،,]?|خوش آمدید[،,]?)/i);
      const greetingPrefix=greetingMatch?greetingMatch[0].trim():"";
      return (greetingPrefix?greetingPrefix+"\n\n":"\n\n")+groundedCandidateSentence;
    });
    // If replacing the identifier-bearing sentence also removed the only price/stock mention,
    // restore each source-backed fact once. Do not duplicate facts already present elsewhere.
    const asciiDigits=value=>String(value).normalize("NFKC").replace(/[۰-۹٠-٩]/g,ch=>{const cp=ch.charCodeAt(0);return String(cp>=0x06F0&&cp<=0x06F9?cp-0x06F0:cp-0x0660);});
    const factText=asciiDigits(out.answer).replace(/[٬,]/g,"");
    const factChunks=factText.split(/[\n.!?؟]+/).map(s=>s.trim()).filter(Boolean);
    const hasPriceMention=candidatePrice===null||factChunks.some(chunk=>/(?:قیمت|هزینه|price|cost)/i.test(chunk)&&chunk.includes(String(candidatePrice)));
    const hasInventoryMention=candidateInventory===null||factChunks.some(chunk=>/(?:موجودی|انبار|stock|inventory)/i.test(chunk)&&chunk.includes(String(candidateInventory)));
    const missingCatalogFacts=[];
    if(candidatePrice!==null&&!hasPriceMention)missingCatalogFacts.push("قیمت ثبت‌شده "+candidatePrice.toLocaleString("en-US")+(configuredUnit?" "+configuredUnit:""));
    if(candidateInventory!==null&&!hasInventoryMention)missingCatalogFacts.push("موجودی ثبت‌شده "+candidateInventory+" عدد");
    if(missingCatalogFacts.length)out.answer=(out.answer?out.answer+"\n\n":"")+missingCatalogFacts.join("، ")+".";
    const answerAlreadyDisclosesMissing=out.answer.toLowerCase().includes(idNorm) &&
      /(?:نمی.{0,25}(?:تأیید|تایید|بررسی)|(?:تأیید|تایید).{0,25}نمی|قابل.{0,25}(?:تأیید|تایید|بررسی)|پیدا نشد|وجود ندارد|ثبت نشده|مشخص نیست|verify|cannot confirm|could not be verified|not found|not present|not verified)/i.test(out.answer);
    if(!answerAlreadyDisclosesMissing){
      out.answer=(out.answer?out.answer+"\n\n":"")+
        "کد/مدل دقیق «"+identifier+"» در رکوردهای محصول بازیابی‌شده پیدا نشد؛ اطلاعات اعلام‌شده را نمی‌توان تأییدِ همین کد دانست.";
    }
    // An identifier explicitly mentioned by the customer is not automatically
    // a verified product attribute. Keep the CRM candidate as a mention only.
    for(const candidate of (out.crm_updates?.memory_update_candidates||[])){
      const fieldKey=String(candidate?.field_key||"");
      const candidateValue=String(candidate?.value??"").normalize("NFKC").toLowerCase();
      if(candidateValue===idNorm&&/(?:model|sku|code|product_identifier|battery_model|شناسه|مدل|کد|قطعه)/i.test(fieldKey)){
        candidate.status="mentioned";
        out.guard.checks.push("unverified_identifier_memory_candidate_downgraded");
      }
    }
  }
}

const sourceCurrency=String(ctx.business?.price_currency_unit||ctx.business?.currency_unit||ctx.business?.currency||ctx.business?.price_currency||"").trim();
const requestedPriceRows=[
  ...scopedRowsForAttribute(sourceProducts,"product",priceAttributePattern),
  ...scopedRowsForAttribute(sourceServices,"service",priceAttributePattern)
];
if(asksPrice&&sourceRows.length&&requestedPriceRows.length){
  const numericPrices=requestedPriceRows.map(row=>row?.Price??row?.price).filter(v=>num(v)!==null);
  const priceMissingInRequestedRecords=requestedPriceRows.some(row=>{
    const v=row?.Price??row?.price;
    return v===undefined||v===null||String(v).trim()===""||num(v)===null;
  });
  if(numericPrices.length&&!sourceCurrency){
    addUnresolved("price_currency_unit","Price values exist but the source does not declare their currency unit.");
    if(!/واحد پول.{0,30}(?:مشخص نشده|مشخص نیست|تعیین نشده)/i.test(out.answer)){
      out.answer=(out.answer?out.answer+"\n\n":"")+"واحد پول ارقام قیمت در اطلاعات منبع مشخص نشده است.";
    }
    if(!issue.some(i=>i?.code==="currency_unit_unspecified_in_source"))issue.push({code:"currency_unit_unspecified_in_source"});
    out.guard.status="review_required";
    if(!out.guard.checks.includes("price_currency_unit_unavailable"))out.guard.checks.push("price_currency_unit_unavailable");
    if(out.answer_status==="complete")out.answer_status="partial";
  }
  if(priceMissingInRequestedRecords){
    addUnresolved("price","Price is missing or non-numeric in one or more records relevant to the requested price.");
    if(!issue.some(i=>i?.code==="requested_price_missing_from_source"))issue.push({code:"requested_price_missing_from_source"});
    if(out.answer_status==="complete")out.answer_status="partial";
    out.guard.status="review_required";
  }
}
// T-120 PARTIAL PRODUCT PRICE CANONICALIZATION
// A partial product result can identify the product while still missing its requested Price.
const partialProductMetaForPrice = ctx.retrieval?.domains?.product || {};
if (
  requestedDomains.length === 1 &&
  requestedDomains.includes("product") &&
  partialProductMetaForPrice.required === true &&
  String(partialProductMetaForPrice.status || "").toLowerCase() === "partial" &&
  asksPrice
) {
  const requestedProductPriceRows = scopedRowsForAttribute(sourceProducts, "product", priceAttributePattern);
  const rawPriceResultCount = partialProductMetaForPrice.result_count ??
    partialProductMetaForPrice.candidate_count ?? requestedProductPriceRows.length;
  const priceResultCount = Number(rawPriceResultCount);
  const hasMatchingProductForPrice =
    requestedProductPriceRows.length > 0 &&
    Number.isFinite(priceResultCount) &&
    priceResultCount > 0;
  const requestedPriceIsMissing = requestedProductPriceRows.some(row => {
    const value = row?.Price ?? row?.price;
    return value === undefined || value === null || String(value).trim() === "" || num(value) === null;
  });

  if (hasMatchingProductForPrice && requestedPriceIsMissing) {
    const priceRequestAliases = new Set([
      "price", "price_inquiry", "price_request", "requested_price",
      "product_price", "product_price_inquiry", "product_price_request",
      "cost", "cost_inquiry", "product_cost"
    ]);
    const canonicalUnresolved = [];
    let canonicalProductPrice = null;

    for (const item of (Array.isArray(out.unresolved_requests) ? out.unresolved_requests : [])) {
      const part = String(item?.request_part ?? item ?? "").trim().toLowerCase();
      if (!priceRequestAliases.has(part)) {
        canonicalUnresolved.push(item);
        continue;
      }
      if (!canonicalProductPrice) {
        canonicalProductPrice = {
          request_part: "product_price",
          reason: String(item?.reason || "The matching product record has no usable Price value; the requested price cannot be verified from current evidence.")
        };
      }
    }

    // Preserve item-specific unresolved prices when each missing-price product is
    // already represented by a matching product name/ID; avoid adding a duplicate
    // generic product_price entry over precise per-item uncertainty.
    const missingPriceRows = requestedProductPriceRows.filter(row => {
      const value = row?.Price ?? row?.price;
      return value === undefined || value === null || String(value).trim() === "" || num(value) === null;
    });
    const missingPriceIdentifiers = missingPriceRows.map(row => [
      row?.Name, row?.name, row?.Product_ID, row?.product_id, row?.SKU, row?.sku
    ].filter(value => value !== undefined && value !== null && String(value).trim() !== "").map(value => norm(value)));
    const allMissingPriceRowsHaveSpecificUnresolved = missingPriceIdentifiers.length > 0 &&
      missingPriceIdentifiers.every(identifiers => canonicalUnresolved.some(item => {
        const part = norm(String(item?.request_part ?? item ?? ""));
        if (!part || priceRequestAliases.has(part)) return false;
        return identifiers.some(identifier => identifier.length >= 3 && part.includes(identifier));
      }));

    if (allMissingPriceRowsHaveSpecificUnresolved) {
      canonicalProductPrice = null;
    } else if (!canonicalProductPrice) {
      canonicalProductPrice = {
        request_part: "product_price",
        reason: "The matching product record has no usable Price value; the requested price cannot be verified from current evidence."
      };
    }
    if (canonicalProductPrice) canonicalUnresolved.push(canonicalProductPrice);
    out.unresolved_requests = canonicalUnresolved;
    out.covered_requests = (Array.isArray(out.covered_requests) ? out.covered_requests : [])
      .filter(item => !priceRequestAliases.has(String(item?.request_part ?? item ?? "").trim().toLowerCase()));

    if (out.covered_requests.length === 0) {
      out.answer_status = "unable_to_verify";
    } else if (out.answer_status === "complete") {
      out.answer_status = "partial";
    }
    out.guard.status = "review_required";
    if (allMissingPriceRowsHaveSpecificUnresolved) {
      if (!out.guard.checks.includes("partial_product_price_item_specific_unresolved_preserved")) {
        out.guard.checks.push("partial_product_price_item_specific_unresolved_preserved");
      }
      issue.push({
        code: "partial_product_price_item_specific_unresolved_preserved",
        domain: "product",
        status: "partial",
        result_count: priceResultCount
      });
    } else {
      if (!out.guard.checks.includes("partial_product_price_canonicalized")) {
        out.guard.checks.push("partial_product_price_canonicalized");
      }
      issue.push({
        code: "partial_product_price_canonicalized",
        domain: "product",
        status: "partial",
        result_count: priceResultCount
      });
    }
  }
}

const requestedInventoryRows=scopedRowsForAttribute(sourceProducts,"product",inventoryAttributePattern);
if(asksInventory&&requestedDomains.includes("product")&&requestedInventoryRows.length){
  const inventory=row=>row?.Inventory??row?.inventory??row?.Stock??row?.stock;
  const missingInventoryRows=requestedInventoryRows.filter(row=>{
    const value=inventory(row);
    return value===undefined||value===null||String(value).trim()==="";
  });
  const missingInventory=missingInventoryRows.length>0;
  if(missingInventory){
    addUnresolved("inventory","Inventory is absent or null in one or more product records relevant to the requested inventory.");
    issue.push({code:"requested_inventory_missing_from_source"});
    if(out.answer_status==="complete")out.answer_status="partial";
    out.guard.status="review_required";

    // Reconcile inventory ledger coverage per missing product; when a generic key cannot be attributed safely, remove it conservatively.
    const missingInventoryIdentifiers=missingInventoryRows.flatMap(row=>[
      row?.Name,row?.name,row?.Product_ID,row?.product_id,row?.SKU,row?.sku
    ].filter(value=>value!==undefined&&value!==null&&String(value).trim()!=="").map(value=>String(value).trim()));
    const previousCoveredRequests=Array.isArray(out.covered_requests)?out.covered_requests:[];
    out.covered_requests=previousCoveredRequests.filter(item=>{
      const part=String(item?.request_part??item??"").trim();
      if(!/(?:inventory|stock|موجودی)/i.test(part))return true;
      const normalizedPart=norm(part.replace(/[_-]+/g," "));
      const tiedToMissingRecord=missingInventoryIdentifiers.some(identifier=>normalizedPart.includes(norm(String(identifier).replace(/[_-]+/g," "))));
      const compactPart=normalizedPart.replace(/\s+/g,"");
      const genericInventoryPart=/^(?:inventory|stock|موجودی|productinventory|inventorycount|inventoryquantity|موجودیکالا|موجودیمحصول|مقدارموجودی)$/.test(compactPart);
      return !(tiedToMissingRecord||genericInventoryPart);
    });
    const removedCoveredInventoryParts=previousCoveredRequests.length-out.covered_requests.length;
    if(removedCoveredInventoryParts>0){
      issue.push({code:"unsupported_inventory_removed_from_covered_requests",count:removedCoveredInventoryParts});
      if(!out.guard.checks.includes("inventory_covered_ledger_reconciled"))out.guard.checks.push("inventory_covered_ledger_reconciled");
    }
  }

  const allRequestedRowsHavePositiveInventory=requestedInventoryRows.every(row=>{
    const value=inventory(row),valueNumber=num(value);
    return value!==undefined&&value!==null&&String(value).trim()!==""&&valueNumber!==null&&valueNumber>0;
  });
  if(!allRequestedRowsHavePositiveInventory){
    const positiveStockPatterns=[
      /(?:موجود است|موجود می‌باشد|در انبار موجود|موجودی\s*(?:داریم|دارد|ثبت شده)|قابل خرید است|قابل تهیه است|in stock)/i
    ];
    const negativeStockPatterns=[
      /(?:ناموجود|موجود نیست|موجودی.{0,35}(?:مشخص نیست|ذکر نشده|در دسترس نیست|وجود ندارد)|اطلاعات.{0,25}موجود نیست)/i
    ];
    const quantityForInventoryClaim=chunk=>{
      const match=String(chunk).match(/(?:موجودی|inventory|stock).{0,90}?(?::\s*|=\s*|برابر(?:\s+با)?\s*|تعداد\s*|\s+)([0-9۰-۹٠-٩][0-9۰-۹٠-٩,٬.]*)/i);
      if(!match)return null;
      const ascii=String(match[1]).replace(/[۰-۹٠-٩]/g,ch=>{
        const cp=ch.charCodeAt(0);
        return String(cp>=0x06F0&&cp<=0x06F9?cp-0x06F0:cp-0x0660);
      });
      const value=Number(ascii.replace(/[٬, ]/g,""));
      return Number.isFinite(value)?value:null;
    };
    const chunks=out.answer.split(/(?<=[.!?؟])\s+|\n+/u).map(s=>s.trim()).filter(Boolean);
    const kept=[];let removedStockClaims=0;
    for(const chunk of chunks){
      const normalizedChunk=norm(chunk.replace(/[_-]+/g," "));
      const matchingRows=requestedInventoryRows.filter(row=>{
        const name=String(row?.Name??row?.name??"").trim();
        const identifier=String(recordIdForRow(row,"product")??"").trim();
        return (name&&normalizedChunk.includes(norm(name.replace(/[_-]+/g," "))))
          || (identifier&&normalizedChunk.includes(norm(identifier.replace(/[_-]+/g," "))));
      });
      const claimRows=matchingRows.length?matchingRows:requestedInventoryRows;
      const explicitlyInventoryRelated=/(?:موجودی|inventory|stock)/i.test(chunk);
      const quantity=quantityForInventoryClaim(chunk);
      const numericInventoryClaim=quantity!==null;
      const positivePhraseClaim=positiveStockPatterns.some(rx=>rx.test(chunk));
      const isInventoryClaim=(matchingRows.length>0||explicitlyInventoryRelated)
        && (numericInventoryClaim||positivePhraseClaim)
        && !negativeStockPatterns.some(rx=>rx.test(chunk));
      if(!isInventoryClaim){kept.push(chunk);continue}
      const sourceSupportsQuantity=numericInventoryClaim&&claimRows.length>0&&claimRows.every(row=>{
        const value=inventory(row),valueNumber=num(value);
        return value!==undefined&&value!==null&&String(value).trim()!==""&&valueNumber!==null&&valueNumber===quantity;
      });
      const sourceSupportsPositivePhrase=positivePhraseClaim&&claimRows.length>0&&claimRows.every(row=>{
        const value=inventory(row),valueNumber=num(value);
        return value!==undefined&&value!==null&&String(value).trim()!==""&&valueNumber!==null&&valueNumber>0;
      });
      const claimSupported=numericInventoryClaim?sourceSupportsQuantity:sourceSupportsPositivePhrase;
      if(!claimSupported){removedStockClaims++;continue}
      kept.push(chunk);
    }
    if(removedStockClaims){
      out.answer=kept.join("\n\n").trim();
      issue.push({code:"unsupported_positive_inventory_claim_removed",count:removedStockClaims});
      out.guard.status="review_required";
      out.guard.checks.push("positive_inventory_requires_positive_source_value");
      if(out.answer_status==="complete")out.answer_status="partial";
    }
  }
}
// T-119 PARTIAL PRODUCT AVAILABILITY CANONICALIZATION
// A partial product lookup may return a matching row without stock evidence.
// Keep the response unresolved under the canonical product_availability key.
const partialProductMetaForAvailability = ctx.retrieval?.domains?.product || {};
const asksProductAvailability = /(?:موجود|در دسترس|availability|available|stock|inventory)/i.test(reqMessage);
if (
  requestedDomains.includes("product") &&
  partialProductMetaForAvailability.required === true &&
  String(partialProductMetaForAvailability.status || "").toLowerCase() === "partial" &&
  asksProductAvailability
) {
  const requestedAvailabilityRows = scopedRowsForAttribute(
    sourceProducts,
    "product",
    /(?:موجود|در دسترس|availability|available|stock|inventory)/i
  );
  const inventoryForAvailability = row => row?.Inventory ?? row?.inventory ?? row?.Stock ?? row?.stock;
  const rawAvailabilityCount = partialProductMetaForAvailability.result_count ??
    partialProductMetaForAvailability.candidate_count ?? requestedAvailabilityRows.length;
  const availabilityResultCount = Number(rawAvailabilityCount);
  const hasReturnedMatchingProduct =
    requestedAvailabilityRows.length > 0 &&
    Number.isFinite(availabilityResultCount) &&
    availabilityResultCount > 0;
  const missingRequestedInventory = requestedAvailabilityRows.some(row => {
    const value = inventoryForAvailability(row);
    return value === undefined || value === null || String(value).trim() === "";
  });

  if (hasReturnedMatchingProduct && missingRequestedInventory) {
    const availabilityKeys = new Set([
      "availability", "inventory", "stock",
      "product_availability", "product_inventory", "product_stock"
    ]);
    const normalizedUnresolved = [];
    let canonicalAvailability = null;

    for (const item of (Array.isArray(out.unresolved_requests) ? out.unresolved_requests : [])) {
      const part = String(item?.request_part ?? item ?? "").trim().toLowerCase();
      if (!availabilityKeys.has(part)) {
        normalizedUnresolved.push(item);
        continue;
      }
      if (!canonicalAvailability) {
        canonicalAvailability = {
          request_part: "product_availability",
          reason: String(item?.reason || "A matching product record exists, but its Inventory field is missing or null; stock cannot be verified from current evidence.")
        };
      }
    }

    // Preserve precise item-specific missing-stock requests when every row
    // lacking Inventory is already represented by a matching product name/ID.
    const missingInventoryRows = requestedAvailabilityRows.filter(row => {
      const value = inventoryForAvailability(row);
      return value === undefined || value === null || String(value).trim() === "";
    });
    const missingInventoryIdentifiers = missingInventoryRows.map(row => [
      row?.Name, row?.name, row?.Product_ID, row?.product_id, row?.SKU, row?.sku
    ].filter(value => value !== undefined && value !== null && String(value).trim() !== "").map(value => norm(value)));
    const allMissingInventoryRowsHaveSpecificUnresolved = missingInventoryIdentifiers.length > 0 &&
      missingInventoryIdentifiers.every(identifiers => normalizedUnresolved.some(item => {
        const part = norm(String(item?.request_part ?? item ?? ""));
        if (!part || availabilityKeys.has(part)) return false;
        return identifiers.some(identifier => identifier.length >= 3 && part.includes(identifier));
      }));

    if (allMissingInventoryRowsHaveSpecificUnresolved) {
      canonicalAvailability = null;
    } else if (!canonicalAvailability) {
      canonicalAvailability = {
        request_part: "product_availability",
        reason: "A matching product record exists, but its Inventory field is missing or null; stock cannot be verified from current evidence."
      };
    }
    if (canonicalAvailability) normalizedUnresolved.push(canonicalAvailability);
    out.unresolved_requests = normalizedUnresolved;
    out.covered_requests = (Array.isArray(out.covered_requests) ? out.covered_requests : [])
      .filter(item => !availabilityKeys.has(String(item?.request_part ?? item ?? "").trim().toLowerCase()));

    if (out.answer_status === "complete") out.answer_status = "partial";
    out.guard.status = "review_required";
    if (allMissingInventoryRowsHaveSpecificUnresolved) {
      if (!out.guard.checks.includes("partial_product_availability_item_specific_unresolved_preserved")) {
        out.guard.checks.push("partial_product_availability_item_specific_unresolved_preserved");
      }
      issue.push({
        code: "partial_product_availability_item_specific_unresolved_preserved",
        domain: "product",
        status: "partial",
        result_count: availabilityResultCount
      });
    } else {
      if (!out.guard.checks.includes("partial_product_availability_canonicalized")) {
        out.guard.checks.push("partial_product_availability_canonicalized");
      }
      issue.push({
        code: "partial_product_availability_canonicalized",
        domain: "product",
        status: "partial",
        result_count: availabilityResultCount
      });
    }
  }
}

const requestedBookingRows=scopedRowsForAttribute(sourceServices,"service",bookingAttributePattern);
if(asksBooking&&requestedDomains.includes("service")&&requestedBookingRows.length){
  const availability=row=>row?.Availability??row?.availability??row?.Booking_Availability??row?.booking_availability;
  const missingAvailability=requestedBookingRows.some(row=>availability(row)===undefined||availability(row)===null||String(availability(row)).trim()==="");
  if(missingAvailability){
    addUnresolved("booking_availability","Availability is absent or null in one or more service records relevant to the requested availability.");
    issue.push({code:"requested_service_availability_missing_from_source"});
    if(out.answer_status==="complete")out.answer_status="partial";
    out.guard.status="review_required";
  }
}
const asksDuration=/(?:مدت(?:‌زمان| زمان)?|زمان انجام|زمانش|چقدر طول می|چقدر زمان می|چند دقیقه|چند ساعت|طول می.?کشه|طول می.?برد|duration|how long|how much time|minutes? does it take)/i.test(reqMessage);
const requestedDurationRows=scopedRowsForAttribute(sourceServices,"service",durationAttributePattern);
if(asksDuration&&requestedDomains.includes("service")&&requestedDurationRows.length){
  // Canonicalize the legacy Writer alias before the missing-field rule adds service_duration.
  let canonicalDurationUnresolved = false;
  out.unresolved_requests = out.unresolved_requests.reduce((acc,item) => {
    const part=String(item?.request_part ?? item ?? "").trim();
    if(part !== "duration" && part !== "service_duration"){acc.push(item);return acc;}
    if(canonicalDurationUnresolved)return acc;
    canonicalDurationUnresolved = true;
    if(part === "service_duration"){acc.push(item);return acc;}
    if(item && typeof item === "object" && !Array.isArray(item)){
      acc.push({...item,request_part:"service_duration"});
    } else {
      acc.push({request_part:"service_duration",reason:"Duration request remains unresolved."});
    }
    return acc;
  },[]);
}
if(asksDuration&&requestedDomains.includes("service")&&requestedDurationRows.length){
  const duration=row=>row?.Duration??row?.duration??row?.Service_Duration??row?.service_duration;
  const missingDuration=requestedDurationRows.some(row=>duration(row)===undefined||duration(row)===null||String(duration(row)).trim()==="");
  if(missingDuration){
    addUnresolved("service_duration","Duration is missing or unspecified in one or more service records relevant to the requested duration.");
    if(!issue.some(item=>item?.code==="requested_service_duration_missing_from_source"))issue.push({code:"requested_service_duration_missing_from_source"});
    if(out.answer_status==="complete")out.answer_status="partial";
    out.guard.status="review_required";
    // Do not leave an explicitly requested missing Duration marked as covered.
  out.covered_requests = (Array.isArray(out.covered_requests) ? out.covered_requests : [])
    .filter(item => {
      const part=String(item?.request_part ?? item ?? "").trim().toLowerCase();
      const domain=String(item?.domain ?? "").trim().toLowerCase();
      return !((part === "duration" || part === "service_duration") && (!domain || domain === "service"));
    });
  if(!out.guard.checks.includes("requested_service_duration_checked"))out.guard.checks.push("requested_service_duration_checked");
  }
}
// Keep the internal evidence ledger aligned with a service-availability claim.
 // Only record Availability when the final text mentions it and the cited source row explicitly supports it.
 const answerMentionsAvailability=/(?:در دسترس|قابل\s?رزرو|موجود هستند|موجود است|موجود می‌باشد|availability|available)/i.test(out.answer);
 const positiveAvailabilityRows=sourceServices.filter(row=>{
   const value=row?.Availability??row?.availability??row?.Booking_Availability??row?.booking_availability;
   return value!==undefined&&value!==null&&/^(available|yes|true|1|موجود|بله|فعال|قابل رزرو|قابل‌رزرو|در دسترس|امکان رزرو دارد)$/i.test(String(value).trim());
 });
 if(answerMentionsAvailability&&positiveAvailabilityRows.length){
   const recordId=row=>{
     for(const key of ["Service_ID","id","ID"]){
       if(row?.[key]!==undefined&&row?.[key]!==null)return String(row[key]);
     }
     return null;
   };
   for(const evidence of out.evidence){
     if(String(evidence?.domain||"").toLowerCase()!=="service")continue;
     const citedIds=(Array.isArray(evidence.record_ids)?evidence.record_ids:[]).map(String);
     if(!positiveAvailabilityRows.some(row=>citedIds.includes(recordId(row))))continue;
     if(!Array.isArray(evidence.fields))evidence.fields=[];
     if(!evidence.fields.includes("Availability"))evidence.fields.push("Availability");
   }
 }
 
// Acceptance safeguard: availability is not a completed booking.
const bookingActionIntentPattern = /(?:\bbook\s+(?:me\s+)?(?:\d+\s+)?(?:seats?|spots?|places?|appointments?)?\b|\breserve\s+(?:me\s+)?(?:\d+\s+)?(?:seats?|spots?|places?|appointments?)?\b|\bmake\s+a\s+reservation\b|\bbook(?:ing)?\s+(?:me|for|a|the)\b|رزرو\s*(?:کن|کنید|بکن|بکنید|کنم|کنید|برام|برای من)|برام.{0,24}رزرو|برای من.{0,24}رزرو|ثبت\s*(?:نوبت|نام)|نوبت\s*بگیر)/i;
if (bookingActionIntentPattern.test(reqMessage)) {
  const capabilities = ctx.business?.capabilities && typeof ctx.business.capabilities === "object"
    ? ctx.business.capabilities
    : {};
  const actionNames = Array.isArray(capabilities.actions)
    ? capabilities.actions.map(value => String(value).trim().toLowerCase().replace(/[\s-]+/g, "_"))
    : [];
  const explicitlyDisabled =
    capabilities.booking === false ||
    capabilities.reservation === false ||
    capabilities.booking_enabled === false ||
    capabilities.reservation_enabled === false ||
    capabilities.booking?.enabled === false ||
    capabilities.reservation?.enabled === false;
  const bookingCapabilityEnabled = !explicitlyDisabled && (
    capabilities.booking === true ||
    capabilities.reservation === true ||
    capabilities.booking_enabled === true ||
    capabilities.reservation_enabled === true ||
    capabilities.booking?.enabled === true ||
    capabilities.reservation?.enabled === true ||
    actionNames.some(action => new Set([
      "book", "booking", "reserve", "reservation",
      "create_booking", "create_reservation", "make_booking",
      "make_reservation", "create_appointment", "appointment_booking",
      "schedule_booking", "schedule_reservation"
    ]).has(action))
  );

  if (!bookingCapabilityEnabled) {
    const completedBookingClaimPattern = /(?:\b(?:i|we)\s+(?:have\s+)?(?:booked|reserved)\b|\b(?:your|the)\s+(?:booking|reservation)\s+(?:is\s+)?(?:confirmed|complete|completed|made)\b|\b(?:booking|reservation)\s+(?:confirmed|completed)\b|(?:رزرو|نوبت).{0,35}(?:با موفقیت\s*)?(?:ثبت|تأیید|تایید|نهایی|انجام)\s*شد|(?:ثبت|تأیید|تایید|نهایی)\s*شد.{0,35}(?:رزرو|نوبت)|(?:سه|3|۳)\s*(?:جا|صندلی|نفر).{0,35}(?:رزرو|ثبت).{0,15}(?:شد|شده))/i;
    const noBookingDisclosurePattern = /(?:این مسیر.{0,60}(?:قابلیت|امکان).{0,30}(?:ثبت\s*)?رزرو.{0,45}(?:ندارد|نیست|فعال نیست)|امکان رزرو ندارم|هیچ رزروی.{0,25}(?:انجام|ثبت) نشده|رزرو.{0,20}(?:انجام|ثبت) نشده|قابلیت ثبت رزرو.{0,25}(?:ندارد|فعال نیست)|this workflow.{0,60}(?:cannot|can't|does not|has no).{0,30}(?:book|reserv)|no reservation has been made|no booking has been made|not booked|not reserved)/i;
    const completedClaimWasPresent = completedBookingClaimPattern.test(String(out.answer || ""));
    const explicitDisclosureAlreadyPresent = noBookingDisclosurePattern.test(String(out.answer || ""));
    let availabilitySentence = "";

    if (completedClaimWasPresent) {
      const tasks = Array.isArray(ctx.request?.tasks) ? ctx.request.tasks : [];
      const evidenceIds = new Set((Array.isArray(out.evidence) ? out.evidence : [])
        .flatMap(item => Array.isArray(item?.record_ids) ? item.record_ids.map(String) : []));
      for (const task of tasks) {
        const domain = String(task?.domain || "").trim();
        if (!domain) continue;
        const raw = ctx.knowledge?.[domain];
        const rows = Array.isArray(raw?.records) ? raw.records : (Array.isArray(raw) ? raw : []);
        if (!rows.length) continue;
        const definition = ctx.business?.domain_catalog?.[domain]
          ?? ctx.business?.data_dictionary?.domains?.[domain]
          ?? ctx.business?.data_dictionary?.[domain]
          ?? {};
        const idField = definition.record_id_field || definition.id_field || definition.primary_key || "id";
        const nameField = definition.record_name_field || definition.name_field || "Name";
        const taskFilters = task?.filters && typeof task.filters === "object" ? task.filters : {};
        const requestedField = String(taskFilters.attribute || taskFilters.field || "");
        const selectedRows = rows.filter(row => {
          const id = row?.[idField] ?? row?.Session_ID ?? row?.Service_ID ?? row?.Product_ID ?? row?.id ?? row?.ID;
          return id !== undefined && id !== null && evidenceIds.has(String(id));
        });
        const candidates = selectedRows.length ? selectedRows : (rows.length === 1 ? rows : []);
        for (const row of candidates) {
          let countField = requestedField && Object.prototype.hasOwnProperty.call(row || {}, requestedField) ? requestedField : "";
          if (!countField) {
            countField = Object.keys(row || {}).find(key =>
              /^(?:available|open|remaining)[_\s]?(?:seats|spots|places)$/i.test(key)
            ) || "";
          }
          const countValue = countField ? row[countField] : null;
          if (countValue === null || countValue === undefined || String(countValue).trim() === "") continue;
          const displayDigits = String(countValue).replace(/\d/g, digit => "۰۱۲۳۴۵۶۷۸۹"[Number(digit)]);
          const recordName = String(row?.[nameField] ?? row?.Name ?? row?.Session_Name ?? row?.name ?? "").trim();
          const fieldDefinition = definition.fields?.[countField] || {};
          const unit = String(fieldDefinition.unit || "").trim();
          const label = String(fieldDefinition.label || "جای خالی").trim();
          availabilitySentence = recordName
            ? "در اطلاعات فعلی، برای «" + recordName + "» " + displayDigits + (unit ? " " + unit : " " + label) + " ثبت شده است."
            : "در اطلاعات فعلی، مقدار ثبت‌شده برای " + label + " برابر " + displayDigits + (unit ? " " + unit : "") + " است.";
          break;
        }
        if (availabilitySentence) break;
      }
    }

    const messageUsesPersian = /[\u0600-\u06FF]/.test(reqMessage);
    const bookingDisclaimer = messageUsesPersian
      ? "این مسیر فقط اطلاعات موجودی و ظرفیت را گزارش می‌کند و قابلیت ثبت رزرو در آن پیکربندی نشده است؛ بنابراین هیچ رزروی انجام نشده است."
      : "This workflow can report current availability only; no booking/reservation action is configured here, so no reservation has been made.";

    if (completedClaimWasPresent) {
      out.answer = [availabilitySentence, bookingDisclaimer].filter(Boolean).join("\n\n");
      issue.push({code:"unsupported_booking_success_claim_replaced", domains:requestedDomains});
    } else if (!explicitDisclosureAlreadyPresent) {
      out.answer = (String(out.answer || "").trim() ? String(out.answer).trim() + "\n\n" : "") + bookingDisclaimer;
    }

    addUnresolved(
      "booking_request",
      "No explicit booking/reservation capability is enabled in the business configuration; the available-seat count does not create a reservation."
    );
    out.covered_requests = (Array.isArray(out.covered_requests) ? out.covered_requests : [])
      .filter(item => !/(?:booking|reservation|reserve|book(?:ing)?|رزرو|نوبت|ثبت.?نام)/i.test(String(item?.request_part ?? item ?? "")));
    if (out.answer_status === "complete") out.answer_status = "partial";
    if (!Array.isArray(out.diagnostics)) out.diagnostics = [];
    if (!out.guard.checks.includes("unsupported_booking_action_disclosed")) {
      out.guard.checks.push("unsupported_booking_action_disclosed");
    }
    out.guard.status = "review_required";
    if (!issue.some(item => item?.code === "unsupported_booking_action_not_supported")) {
      issue.push({code:"unsupported_booking_action_not_supported", domains:requestedDomains});
    }
  }
}

const idsByDomain=new Map(),allEvidenceIds=new Set();
const idKeyPattern=/(?:^id$|_id$|id$)/i;
const guardDomains=new Set([
 ...(Array.isArray(ctx.request?.requested_domains)?ctx.request.requested_domains.map(String):[]),
 ...Object.keys(ctx.retrieval?.domains||{})
]);
for(const domain of guardDomains){
 const raw=ctx.knowledge?.[domain];
 const rows=Array.isArray(raw?.records)?raw.records:(Array.isArray(raw)?raw:[]);
 const definition=ctx.business?.domain_catalog?.[domain]
   ??ctx.business?.data_dictionary?.domains?.[domain]
   ??ctx.business?.data_dictionary?.[domain]
   ??ctx.business?.field_semantics?.[domain]
   ??{};
 const configuredIdFields=[
  definition.record_id_field,definition.id_field,definition.primary_key,definition.record_key,definition.record_id_key,
  definition.schema?.record_id_field,definition.schema?.id_field
 ].filter(v=>typeof v==="string"&&v.trim()).map(v=>v.trim());
 const domainIds=new Set();
 for(const row of rows){
  const configured=configuredIdFields.filter(key=>Object.prototype.hasOwnProperty.call(row||{},key));
  const keys=configured.length?configured:Object.keys(row||{}).filter(key=>idKeyPattern.test(key));
  for(const key of keys){
   const value=row?.[key];
   if(value===null||value===undefined||!(typeof value==="string"||typeof value==="number"))continue;
   const id=String(value);
   domainIds.add(id);
   allEvidenceIds.add(id);
  }
 }
 idsByDomain.set(String(domain).toLowerCase(),domainIds);
}
for(const e of out.evidence){
 const domain=String(e?.domain||"").toLowerCase();
 const domainIds=idsByDomain.get(domain);
 for(const id of(Array.isArray(e?.record_ids)?e.record_ids:[])){
  const normalizedId=String(id);
  const found=domainIds?.size?domainIds.has(normalizedId):allEvidenceIds.has(normalizedId);
  if(!found){
   issue.push({code:"evidence_id_not_found",domain:String(e?.domain||""),record_id:normalizedId});
   out.guard.status="review_required";
  }
 }
}
out.guard.checks.push("retrieval_status_checked","evidence_ids_checked");
const seenDiagnostics=new Set();
out.diagnostics=[...out.diagnostics,...issue].filter(item=>{
  const key=item&&typeof item==="object"?JSON.stringify(item):String(item);
  if(seenDiagnostics.has(key))return false;
  seenDiagnostics.add(key);
  return true;
});

const finalRequestedDomains=Array.isArray(ctx.request?.requested_domains)
  ? ctx.request.requested_domains.map(d=>String(d).toLowerCase())
  : [];
if(finalRequestedDomains.includes("service")){
  const serviceOnly=!finalRequestedDomains.includes("product");
  const canonicalServicePart=(part,forceService=false)=>{
    const key=String(part??"").trim().toLowerCase();
    if(key==="service_availability"||key==="service_duration")return key;
    if(key==="availability"&&(serviceOnly||forceService))return "service_availability";
    if(key==="duration"&&(serviceOnly||forceService))return "service_duration";
    return key;
  };
  const normalizedUnresolved=[];
  const indexByPart=new Map();
  for(const item of (Array.isArray(out.unresolved_requests)?out.unresolved_requests:[])){
    const originalPart=String(item?.request_part??item??"").trim();
    const reason=String(item?.reason??"");
    const itemDomain=String(item?.domain??"").trim().toLowerCase();
    const clearlyService=serviceOnly||itemDomain==="service"||/^service_(?:availability|duration)$/i.test(originalPart)||/service records?|selected service|service duration|service availability/i.test(reason);
    const canonicalPart=canonicalServicePart(originalPart,clearlyService);
    if(!canonicalPart)continue;
    const normalizedItem=item&&typeof item==="object"&&!Array.isArray(item)
      ? {...item,request_part:canonicalPart}
      : {request_part:canonicalPart};
    if(indexByPart.has(canonicalPart)){
      const existingIndex=indexByPart.get(canonicalPart);
      if(originalPart.toLowerCase()===canonicalPart)normalizedUnresolved[existingIndex]=normalizedItem;
    }else{
      indexByPart.set(canonicalPart,normalizedUnresolved.length);
      normalizedUnresolved.push(normalizedItem);
    }
  }
  out.unresolved_requests=normalizedUnresolved;
  const unresolvedParts=new Set(normalizedUnresolved.map(item=>String(item?.request_part??item??"").trim().toLowerCase()));

  // Reconcile explicit and compound coverage labels without interpreting product-side availability as service-side.
  const splitParts=value=>String(value??"").trim().split(/(?:_and_|_plus_|_or_|\/|,|&|\s+and\s+)/i).map(part=>part.trim()).filter(Boolean);
  const reconciledCovered=[];
  const coveredSeen=new Set();
  for(const item of (Array.isArray(out.covered_requests)?out.covered_requests:[])){
    const originalPart=String(item?.request_part??item??"").trim();
    const domain=String(item?.domain??"").trim().toLowerCase();
    if(domain==="product"){reconciledCovered.push(item);continue;}
    if(domain&&domain!=="service"){reconciledCovered.push(item);continue;}
    const parts=splitParts(originalPart);
    const compound=parts.length>1;
    const compoundServiceContext=serviceOnly||parts.some(part=>/^service_(?:availability|duration)$/i.test(part)||/^duration$/i.test(part));
    if(!compound){
      const clearlyService=serviceOnly||/^service_(?:availability|duration)$/i.test(originalPart)||/^duration$/i.test(originalPart)||domain==="service";
      const canonical=canonicalServicePart(originalPart,clearlyService);
      if(unresolvedParts.has(canonical))continue;
      const dedupeKey=canonical+"|"+domain;
      if(!coveredSeen.has(dedupeKey)){coveredSeen.add(dedupeKey);reconciledCovered.push(item);}
      continue;
    }
    const canonicalParts=parts.map(part=>canonicalServicePart(part,compoundServiceContext));
    if(!canonicalParts.some(part=>unresolvedParts.has(part))){
      const dedupeKey=originalPart.toLowerCase()+"|"+domain;
      if(!coveredSeen.has(dedupeKey)){coveredSeen.add(dedupeKey);reconciledCovered.push(item);}
      continue;
    }
    for(let i=0;i<parts.length;i++){
      const canonical=canonicalParts[i];
      if(unresolvedParts.has(canonical))continue;
      const dedupeKey=canonical+"|"+domain;
      if(coveredSeen.has(dedupeKey))continue;
      coveredSeen.add(dedupeKey);
      if(item&&typeof item==="object"&&!Array.isArray(item))reconciledCovered.push({...item,request_part:parts[i]});
      else reconciledCovered.push(parts[i]);
    }
  }
  out.covered_requests=reconciledCovered;

  // A cited service field is evidence only when it exists on at least one cited source row.
  const serviceFieldKey=field=>{
    const key=String(field??"").trim().toLowerCase();
    if(["availability","service_availability","booking_availability"].includes(key))return "service_availability";
    if(["duration","service_duration"].includes(key))return "service_duration";
    return key;
  };
  const serviceFieldValue=(row,key)=>{
    if(key==="service_availability")return row?.Availability??row?.availability??row?.Service_Availability??row?.service_availability??row?.Booking_Availability??row?.booking_availability;
    if(key==="service_duration")return row?.Duration??row?.duration??row?.Service_Duration??row?.service_duration;
    return undefined;
  };
  for(const e of (Array.isArray(out.evidence)?out.evidence:[])){
    if(String(e?.domain??"").toLowerCase()!=="service"||!Array.isArray(e.fields))continue;
    const ids=new Set((Array.isArray(e.record_ids)?e.record_ids:[]).map(String));
    const citedRows=serviceRows.filter(row=>ids.has(String(recordIdForRow(row,"service"))));
    if(!citedRows.length)continue;
    e.fields=e.fields.filter(field=>{
      const key=serviceFieldKey(field);
      if(key!=="service_availability"&&key!=="service_duration")return true;
      return citedRows.some(row=>{
        const value=serviceFieldValue(row,key);
        return value!==undefined&&value!==null&&String(value).trim()!=="";
      });
    });
  }
}
return[{json:out}];

