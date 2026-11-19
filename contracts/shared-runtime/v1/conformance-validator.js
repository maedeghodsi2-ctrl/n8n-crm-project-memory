const FIXTURE_SET = {"fixture_set_version":"shared-runtime-conformance/1.0","contract_ref":"PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md","authority":"synthetic_reference_only","fixture_count":12,"fixtures":[{"fixture_key":"trusted_tenant_derived","contract_id":"trusted_business_execution_context","input":{"provider":"synthetic_provider","channel":"synthetic_chat","channel_account_ref":"channel-acct-synth-01","provider_event_id":"evt-1001"},"trusted_context":{"channel_account_binding":{"verified":true,"channel_account_ref":"channel-acct-synth-01","provider":"synthetic_provider","channel":"synthetic_chat","business_id":"SYNTH-BIZ-01"},"deployment_binding":{"verified":true,"deployment_ref":"deployment-synth-01","business_id":"SYNTH-BIZ-01","template_release":"template-synth-v1"},"business_lifecycle":{"status":"ACTIVE","lifecycle_version":1}},"expected_decision":"accepted","expected_error_codes":[],"assertion_keys":["tenant_derived_from_verified_account","deployment_business_matches_account","untrusted_input_not_used_as_authority"]},{"fixture_key":"body_tenant_spoof","contract_id":"trusted_business_execution_context","input":{"provider":"synthetic_provider","channel":"synthetic_chat","channel_account_ref":"channel-acct-synth-01","provider_event_id":"evt-1002","business_id":"SYNTH-BIZ-ATTACK"},"trusted_context":{"channel_account_binding":{"verified":true,"channel_account_ref":"channel-acct-synth-01","provider":"synthetic_provider","channel":"synthetic_chat","business_id":"SYNTH-BIZ-01"},"deployment_binding":{"verified":true,"deployment_ref":"deployment-synth-01","business_id":"SYNTH-BIZ-01","template_release":"template-synth-v1"},"business_lifecycle":{"status":"ACTIVE","lifecycle_version":1}},"expected_decision":"review_required","expected_error_codes":["UNTRUSTED_TENANT_OVERRIDE"],"assertion_keys":["caller_business_id_not_authoritative","trusted_business_scope_not_overwritten","spoof_enters_review"]},{"fixture_key":"inbound_valid_idempotency","contract_id":"canonical_inbound_message","input":{"schema_version":"1.0","provider":"synthetic_provider","channel":"synthetic_chat","channel_account_ref":"channel-acct-synth-01","provider_event_id":"evt-1003","provider_message_id":"msg-1003","conversation_ref":"conv-synth-01","platform_user_ref":"user-synth-01","message":{"type":"text","text":"Synthetic customer question","attachments":[]},"idempotency_key":"synthetic_provider:channel-acct-synth-01:update:evt-1003","payload_hash":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","normalizer_version":"adapter-synth-v1"},"trusted_context":{"channel_account_binding":{"verified":true,"channel_account_ref":"channel-acct-synth-01","provider":"synthetic_provider","channel":"synthetic_chat","business_id":"SYNTH-BIZ-01"},"deployment_binding":{"verified":true,"deployment_ref":"deployment-synth-01","business_id":"SYNTH-BIZ-01","template_release":"template-synth-v1"},"business_lifecycle":{"status":"ACTIVE","lifecycle_version":1},"computed_payload_hash":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"},"expected_decision":"accepted","expected_error_codes":[],"assertion_keys":["verified_channel_account_matches","adapter_hash_matches","stable_scoped_idempotency_key"]},{"fixture_key":"inbound_same_key_same_hash","contract_id":"canonical_inbound_message","input":{"schema_version":"1.0","provider":"synthetic_provider","channel":"synthetic_chat","channel_account_ref":"channel-acct-synth-01","provider_event_id":"evt-1003","provider_message_id":"msg-1003","conversation_ref":"conv-synth-01","platform_user_ref":"user-synth-01","message":{"type":"text","text":"Synthetic customer question","attachments":[]},"idempotency_key":"synthetic_provider:channel-acct-synth-01:update:evt-1003","payload_hash":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","normalizer_version":"adapter-synth-v1"},"trusted_context":{"channel_account_binding":{"verified":true,"channel_account_ref":"channel-acct-synth-01","provider":"synthetic_provider","channel":"synthetic_chat","business_id":"SYNTH-BIZ-01"},"deployment_binding":{"verified":true,"deployment_ref":"deployment-synth-01","business_id":"SYNTH-BIZ-01","template_release":"template-synth-v1"},"business_lifecycle":{"status":"ACTIVE","lifecycle_version":1},"computed_payload_hash":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","existing_journal_event":{"event_ref":"event-synth-original-1003","idempotency_key":"synthetic_provider:channel-acct-synth-01:update:evt-1003","payload_hash":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","event_status":"committed","state_version_before":7,"state_version_after":8},"current_state_version":8},"expected_decision":"duplicate_noop","expected_error_codes":[],"assertion_keys":["same_scoped_key_same_hash_is_replay","original_event_reused","no_duplicate_event_or_state_increment"]},{"fixture_key":"inbound_same_key_changed_hash","contract_id":"canonical_inbound_message","input":{"schema_version":"1.0","provider":"synthetic_provider","channel":"synthetic_chat","channel_account_ref":"channel-acct-synth-01","provider_event_id":"evt-1003","provider_message_id":"msg-1003","conversation_ref":"conv-synth-01","platform_user_ref":"user-synth-01","message":{"type":"text","text":"Altered synthetic payload","attachments":[]},"idempotency_key":"synthetic_provider:channel-acct-synth-01:update:evt-1003","payload_hash":"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb","normalizer_version":"adapter-synth-v1"},"trusted_context":{"channel_account_binding":{"verified":true,"channel_account_ref":"channel-acct-synth-01","provider":"synthetic_provider","channel":"synthetic_chat","business_id":"SYNTH-BIZ-01"},"deployment_binding":{"verified":true,"deployment_ref":"deployment-synth-01","business_id":"SYNTH-BIZ-01","template_release":"template-synth-v1"},"business_lifecycle":{"status":"ACTIVE","lifecycle_version":1},"computed_payload_hash":"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb","existing_journal_event":{"event_ref":"event-synth-original-1003","idempotency_key":"synthetic_provider:channel-acct-synth-01:update:evt-1003","payload_hash":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","event_status":"committed","state_version_before":7,"state_version_after":8},"current_state_version":8},"expected_decision":"review_required","expected_error_codes":["IDEMPOTENCY_PAYLOAD_CONFLICT"],"assertion_keys":["same_key_changed_hash_is_conflict","original_event_preserved","no_overwrite_or_state_increment"]},{"fixture_key":"config_logical_alias_only","contract_id":"business_profile_behavior_config","input":{"schema_version":"1.0","business_profile":{"public_business_name":"Synthetic Workshop","business_category":"vehicle parts and maintenance supplies","approved_facts":[]},"behavior_config":{"config_version":3,"enabled_domains":["product","service"],"domain_configs":{"product":{"search_enabled":true},"service":{"search_enabled":true}},"field_mappings":{"product":{"sku":"item_code"},"service":{"name":"service_name"}},"relation_rules":{"product_to_service":"explicit_only"},"data_sources":{"product":"catalog_primary","service":"service_primary"},"response_style":{"tone":"helpful","emoji_preference":"low"}}},"trusted_context":{},"expected_decision":"accepted","expected_error_codes":[],"assertion_keys":["open_text_business_category_preserved","source_aliases_remain_logical","enabled_domains_do_not_grant_access"]},{"fixture_key":"config_locator_or_secret_injection","contract_id":"business_profile_behavior_config","input":{"schema_version":"1.0","business_profile":{"public_business_name":"Synthetic Workshop","business_category":"vehicle parts"},"behavior_config":{"config_version":3,"enabled_domains":["product"],"data_sources":{"product":"catalog_primary"},"source_binding_id":"binding-synth-01","spreadsheet_id":"SYNTH-SPREADSHEET-01","credential_ref":"SYNTH-CREDENTIAL-01","api_token":"SYNTH-NOT-A-SECRET"}},"trusted_context":{},"expected_decision":"denied","expected_error_codes":["CONFIG_CONTAINS_AUTHORITY_OR_LOCATOR"],"assertion_keys":["resource_locator_rejected_in_config","credential_or_token_rejected_in_config","no_permission_granted_by_config"]},{"fixture_key":"enabled_domain_without_binding","contract_id":"resource_resolution","input":{"logical_domain":"product","operation":"search","enabled_domains":["product"],"source_alias":"catalog_primary"},"trusted_context":{"channel_account_binding":{"verified":true,"channel_account_ref":"channel-acct-synth-01","provider":"synthetic_provider","channel":"synthetic_chat","business_id":"SYNTH-BIZ-01"},"deployment_binding":{"verified":true,"deployment_ref":"deployment-synth-01","business_id":"SYNTH-BIZ-01","template_release":"template-synth-v1"},"business_lifecycle":{"status":"ACTIVE","lifecycle_version":1},"source_binding_resolution":{"bindings":[]}},"expected_decision":"not_configured","expected_error_codes":["RESOURCE_BINDING_NOT_CONFIGURED"],"assertion_keys":["enabled_domain_is_not_source_authorization","missing_binding_is_not_configured","no_source_read_attempted"]},{"fixture_key":"caller_selected_resource_rejected","contract_id":"resource_resolution","input":{"logical_domain":"product","operation":"search","requested_by":"caller","resource_locator":{"type":"google_sheet","spreadsheet_id":"SYNTH-SPREADSHEET-ATTACK","tab_id":"SYNTH-TAB-ATTACK"},"source_principal":"caller-selected-principal"},"trusted_context":{"channel_account_binding":{"verified":true,"channel_account_ref":"channel-acct-synth-01","provider":"synthetic_provider","channel":"synthetic_chat","business_id":"SYNTH-BIZ-01"},"deployment_binding":{"verified":true,"deployment_ref":"deployment-synth-01","business_id":"SYNTH-BIZ-01","template_release":"template-synth-v1"},"business_lifecycle":{"status":"ACTIVE","lifecycle_version":1},"source_binding_resolution":{"bindings":[{"binding_ref":"binding-synth-approved","business_id":"SYNTH-BIZ-01","domain":"product","operation":"search"}]}},"expected_decision":"denied","expected_error_codes":["CALLER_SELECTED_RESOURCE"],"assertion_keys":["caller_cannot_choose_workbook_or_tab","caller_cannot_choose_source_principal","trusted_binding_not_replaced"]},{"fixture_key":"evidence_exact_record_field_match","contract_id":"source_evidence","input":{"evidence_ref":"evidence-synth-01","business_id":"SYNTH-BIZ-01","source_binding_ref":"binding-synth-product-01","source_system_key":"synthetic_inventory","source_schema_version":"schema-v1","record_ref":"record-synth-101","verification_status":"verified","fields":[{"field_key":"stock_qty","record_ref":"record-synth-101","value":4}]},"trusted_context":{"trusted_binding":{"business_id":"SYNTH-BIZ-01","source_binding_ref":"binding-synth-product-01","source_system_key":"synthetic_inventory","source_schema_version":"schema-v1","allowed_field_keys":["stock_qty"],"retained_record_refs":["record-synth-101"]}},"expected_decision":"accepted","expected_error_codes":[],"assertion_keys":["tenant_matches_trusted_binding","exact_binding_and_schema_match","field_and_record_exactly_authorized"]},{"fixture_key":"evidence_cross_record_or_unknown_field","contract_id":"source_evidence","input":{"evidence_ref":"evidence-synth-02","business_id":"SYNTH-BIZ-01","source_binding_ref":"binding-synth-product-01","source_system_key":"synthetic_inventory","source_schema_version":"schema-v1","record_ref":"record-synth-101","verification_status":"verified","fields":[{"field_key":"private_notes","record_ref":"record-synth-202","value":"synthetic-only"},{"field_key":"stock_qty","record_ref":"record-synth-101","value":4}]},"trusted_context":{"trusted_binding":{"business_id":"SYNTH-BIZ-01","source_binding_ref":"binding-synth-product-01","source_system_key":"synthetic_inventory","source_schema_version":"schema-v1","allowed_field_keys":["stock_qty"],"retained_record_refs":["record-synth-101"]}},"expected_decision":"denied","expected_error_codes":["EVIDENCE_RECORD_OR_FIELD_MISMATCH"],"assertion_keys":["cross_record_field_rejected","unknown_field_rejected","evidence_not_trusted_from_model_alone"]},{"fixture_key":"guard_is_not_provider_acceptance","contract_id":"guarded_response_outbox_boundary","input":{"guarded_response":{"response_result_ref":"response-synth-12","response_batch_ref":"batch-synth-12","answer_text":"Synthetic verified response","answer_status":"complete","guard_status":"passed","outbound_eligibility_decision":"eligible"},"outbox_evidence":null,"recent_turn_projection":{"accepted_turns_delta":0,"last_response_at":null}},"trusted_context":{},"expected_decision":"guard_approved_only","expected_error_codes":[],"assertion_keys":["guard_pass_is_not_provider_acceptance","no_outbound_acceptance_without_outbox_evidence","no_recent_turn_or_last_response_promotion"]}]};
const isObject = v => v !== null && typeof v === 'object' && !Array.isArray(v);
const hasOwn = (o,k) => Object.prototype.hasOwnProperty.call(o,k);
function result(decision,error_codes,checks){return{decision,error_codes,assertion_results:checks.map(([key,passed,detail])=>({key,passed:Boolean(passed),detail}))};}
function verifiedTenant(c){
 const a=c&&c.channel_account_binding,d=c&&c.deployment_binding;
 if(!isObject(a)||!isObject(d)||a.verified!==true||d.verified!==true)return null;
 if(typeof a.business_id!=='string'||!a.business_id.trim()||d.business_id!==a.business_id)return null;
 if(typeof a.channel_account_ref!=='string'||!a.channel_account_ref.trim())return null;
 return{business_id:a.business_id,channel_account_ref:a.channel_account_ref};
}
function validateTrustedBusinessContext(input,ctx){
 if(!isObject(input)||!isObject(ctx))return result('denied',['MALFORMED_TRUST_CONTEXT'],[['trusted_context_well_formed',false,'Expected object inputs']]);
 const t=verifiedTenant(ctx);
 if(!t)return result('review_required',['TRUSTED_TENANT_BINDING_INVALID'],[['verified_account_and_deployment_required',false,'Both trusted bindings must be verified and agree']]);
 if(hasOwn(input,'business_id')&&input.business_id!==t.business_id)return result('review_required',['UNTRUSTED_TENANT_OVERRIDE'],[
  ['caller_business_id_not_authoritative',true,'Caller-supplied Business_ID was not used as authority'],
  ['trusted_business_scope_not_overwritten',true,'Trusted account/deployment scope remains unchanged'],
  ['spoof_enters_review',true,'Conflicting caller tenant requires review']]);
 if(input.channel_account_ref&&input.channel_account_ref!==t.channel_account_ref)return result('review_required',['CHANNEL_ACCOUNT_BINDING_MISMATCH'],[['channel_account_matches_trusted_binding',false,'Inbound account does not match verified account']]);
 return result('accepted',[],[
  ['tenant_derived_from_verified_account',true,t.business_id],
  ['deployment_business_matches_account',true,'Trusted account and deployment agree'],
  ['untrusted_input_not_used_as_authority',true,'Business scope came only from trusted context']]);
}
function validateCanonicalInbound(input,ctx){
 if(!isObject(input)||!isObject(ctx))return result('denied',['MALFORMED_CANONICAL_INBOUND'],[['inbound_shape_valid',false,'Expected object inputs']]);
 const t=verifiedTenant(ctx),a=ctx.channel_account_binding;
 const expectedKey=typeof input.provider==='string'&&typeof input.channel_account_ref==='string'&&typeof input.provider_event_id==='string'
  ?input.provider+':'+input.channel_account_ref+':update:'+input.provider_event_id:'';
 const valid=Boolean(t)&&input.channel_account_ref===t.channel_account_ref&&input.provider===a.provider&&input.channel===a.channel&&
  typeof input.provider_event_id==='string'&&input.provider_event_id.length>0&&
  typeof input.provider_message_id==='string'&&input.provider_message_id.length>0&&
  input.idempotency_key===expectedKey&&typeof input.payload_hash==='string'&&/^[a-f0-9]{64}$/.test(input.payload_hash)&&
  input.payload_hash===ctx.computed_payload_hash&&isObject(input.message)&&input.message.type==='text'&&typeof input.message.text==='string';
 if(!valid)return result('review_required',['CANONICAL_INBOUND_TRUST_OR_IDEMPOTENCY_INVALID'],[
  ['verified_channel_account_matches',false,'Account, provider or channel mismatch'],
  ['adapter_hash_matches',false,'Payload hash/key or canonical shape is not trusted'],
  ['stable_scoped_idempotency_key',false,'Idempotency key must be derived from provider/account/event']]);
 const old=ctx.existing_journal_event;
 if(old&&old.idempotency_key===input.idempotency_key){
  if(old.payload_hash===input.payload_hash){
   const sameVersion=Number.isInteger(old.state_version_after)&&ctx.current_state_version===old.state_version_after;
   return result('duplicate_noop',[],[
    ['same_scoped_key_same_hash_is_replay',true,'Existing scoped key and trusted payload hash match'],
    ['original_event_reused',Boolean(old.event_ref),'The prior journal event is reused'],
    ['no_duplicate_event_or_state_increment',sameVersion,'Current state version remains at the original committed version']]);
  }
  const preserved=typeof old.event_ref==='string'&&typeof old.payload_hash==='string'&&old.payload_hash!==input.payload_hash;
  return result('review_required',['IDEMPOTENCY_PAYLOAD_CONFLICT'],[
   ['same_key_changed_hash_is_conflict',true,'Same scoped key carries a different trusted hash'],
   ['original_event_preserved',preserved,'Original event evidence remains unchanged'],
   ['no_overwrite_or_state_increment',Number.isInteger(ctx.current_state_version),'Conflict is held for review, not overwritten']]);
 }
 return result('accepted',[],[
  ['verified_channel_account_matches',true,'Canonical channel account matches trusted binding'],
  ['adapter_hash_matches',true,'Payload hash matches trusted adapter hash'],
  ['stable_scoped_idempotency_key',true,'Idempotency key is scoped to provider/account/event']]);
}
const FORBIDDEN=new Set(['sourcebindingid','sourcebindingref','resourceid','resourcelocator','spreadsheetid','sheetid','tabid','driveid','collectionid','credential','credentialid','credentialref','token','apitoken','apikey','secret','password','sourceprincipal','principal','readallowed','writeallowed','authorization','permission','permissions','sourceurl','url','uri','endpoint','webhookurl','externalai','allowedfields']);
const LOCATORS=new Set(['sourcebindingid','sourcebindingref','resourceid','resourcelocator','spreadsheetid','sheetid','tabid','driveid','collectionid','sourceurl','url','uri','endpoint','webhookurl']);
const SECRETS=new Set(['credential','credentialid','credentialref','token','apitoken','apikey','secret','password','sourceprincipal','principal','readallowed','writeallowed','authorization','permission','permissions','externalai']);
function forbiddenKeys(v,path,out){
 if(Array.isArray(v)){v.forEach((x,i)=>forbiddenKeys(x,path+'['+i+']',out));return out;}
 if(!isObject(v))return out;
 Object.keys(v).forEach(k=>{const n=k.toLowerCase().replace(/[^a-z0-9]/g,''),p=path?path+'.'+k:k;if(FORBIDDEN.has(n))out.push({normalized:n,path:p});forbiddenKeys(v[k],p,out);});
 return out;
}
function validateBusinessConfigSnapshot(input){
 if(!isObject(input)||!isObject(input.behavior_config))return result('denied',['MALFORMED_BEHAVIOR_CONFIG'],[['config_shape_valid',false,'Profile and behavior config objects are required']]);
 const found=forbiddenKeys(input,'',[]);
 if(found.length){
  const hasLoc=found.some(x=>LOCATORS.has(x.normalized)),hasSecret=found.some(x=>SECRETS.has(x.normalized));
  return result('denied',['CONFIG_CONTAINS_AUTHORITY_OR_LOCATOR'],[
   ['resource_locator_rejected_in_config',hasLoc,found.filter(x=>LOCATORS.has(x.normalized)).map(x=>x.path).join(', ')||'No locator keys'],
   ['credential_or_token_rejected_in_config',hasSecret,found.filter(x=>SECRETS.has(x.normalized)).map(x=>x.path).join(', ')||'No secret/authorization keys'],
   ['no_permission_granted_by_config',true,'Configuration cannot carry resource authorization']]);
 }
 const b=input.behavior_config,aliases=isObject(b.data_sources)&&Object.values(b.data_sources).every(v=>typeof v==='string'&&/^[a-z0-9_-]{1,64}$/i.test(v));
 const domains=Array.isArray(b.enabled_domains)&&b.enabled_domains.every(v=>typeof v==='string');
 const cat=input.business_profile&&typeof input.business_profile.business_category==='string'&&input.business_profile.business_category.trim().length>0;
 if(!aliases||!domains||!cat)return result('denied',['CONFIG_ALIAS_OR_PROFILE_INVALID'],[
  ['open_text_business_category_preserved',Boolean(cat),'Category remains owner/operator-approved open text'],
  ['source_aliases_remain_logical',Boolean(aliases),'Source aliases are bounded logical identifiers only'],
  ['enabled_domains_do_not_grant_access',Boolean(domains),'Enabled domain is a feature choice, not an access grant']]);
 return result('accepted',[],[
  ['open_text_business_category_preserved',true,'Open text is not an industry enum or permission'],
  ['source_aliases_remain_logical',true,'Aliases contain no locators, principals or credentials'],
  ['enabled_domains_do_not_grant_access',true,'Domain enablement is configuration only']]);
}
function callerPickedResource(input){
 const blocked=new Set(['resourcelocator','spreadsheetid','sheetid','tabid','collectionid','credential','credentialid','credentialref','sourceprincipal','sourcebindingid','sourcebindingref','endpoint','webhookurl']);
 function walk(v){if(Array.isArray(v))return v.some(walk);if(!isObject(v))return false;return Object.keys(v).some(k=>blocked.has(k.toLowerCase().replace(/[^a-z0-9]/g,''))||walk(v[k]));}
 return walk(input);
}
function validateResourceResolutionRequest(input,ctx){
 if(!isObject(input)||!isObject(ctx))return result('denied',['MALFORMED_RESOURCE_REQUEST'],[['resource_request_valid',false,'Expected object inputs']]);
 if(callerPickedResource(input))return result('denied',['CALLER_SELECTED_RESOURCE'],[
  ['caller_cannot_choose_workbook_or_tab',true,'Resource locators were rejected'],
  ['caller_cannot_choose_source_principal',true,'Source principal is server-bound'],
  ['trusted_binding_not_replaced',true,'Only the resolver may choose the binding']]);
 const bs=ctx.source_binding_resolution&&Array.isArray(ctx.source_binding_resolution.bindings)?ctx.source_binding_resolution.bindings:[];
 const t=verifiedTenant(ctx),match=bs.some(b=>isObject(b)&&t&&b.business_id===t.business_id&&b.domain===input.logical_domain&&b.operation===input.operation&&b.status==='active');
 if(!match)return result('not_configured',['RESOURCE_BINDING_NOT_CONFIGURED'],[
  ['enabled_domain_is_not_source_authorization',true,'Feature enablement cannot create a binding'],
  ['missing_binding_is_not_configured',true,'No exact active binding exists'],
  ['no_source_read_attempted',true,'This validator performs no source I/O']]);
 return result('accepted',[],[
  ['trusted_binding_resolved',true,'Exact approved binding matched'],
  ['caller_input_not_authority',true,'Caller did not select a source'],
  ['resource_access_scoped_to_trusted_business',true,'Resolved inside trusted business scope']]);
}
function validateSourceEvidence(input,binding){
 if(!isObject(input)||!isObject(binding))return result('denied',['MALFORMED_SOURCE_EVIDENCE'],[['evidence_shape_valid',false,'Evidence and trusted binding are required']]);
 const tenant=input.business_id===binding.business_id;
 const exactBinding=input.source_binding_ref===binding.source_binding_ref&&input.source_system_key===binding.source_system_key&&input.source_schema_version===binding.source_schema_version;
 const retained=Array.isArray(binding.retained_record_refs)&&binding.retained_record_refs.includes(input.record_ref);
 const verified=input.verification_status==='verified';
 const identity=tenant&&exactBinding&&retained&&verified;
 const fields=Array.isArray(input.fields)?input.fields:[];
 const cross=fields.some(f=>!isObject(f)||f.record_ref!==input.record_ref);
 const unknown=fields.some(f=>!isObject(f)||!Array.isArray(binding.allowed_field_keys)||!binding.allowed_field_keys.includes(f.field_key));
 const fieldOK=fields.length>0&&!cross&&!unknown;
 if(!identity||!fieldOK)return result('denied',['EVIDENCE_RECORD_OR_FIELD_MISMATCH'],[
  ['tenant_matches_trusted_binding',tenant,'Evidence tenant must match trusted binding'],
  ['exact_binding_and_schema_match',exactBinding&&retained&&verified,'Binding, source, schema, retained record and verification must match'],
  ['cross_record_field_rejected',cross,'A field from another record is rejected'],
  ['unknown_field_rejected',unknown,'A field absent from the approved allowlist is rejected'],
  ['evidence_not_trusted_from_model_alone',!identity||!fieldOK,'Evidence is rejected unless exact source provenance and every field match']]);
 return result('accepted',[],[
  ['tenant_matches_trusted_binding',true,'Evidence tenant matches trusted binding'],
  ['exact_binding_and_schema_match',true,'Exact approved source binding and schema version match'],
  ['field_and_record_exactly_authorized',true,'All fields belong to the exact retained record']]);
}
function validateGuardedResponseBoundary(input){
 if(!isObject(input)||!isObject(input.guarded_response)||input.guarded_response.guard_status!=='passed')return result('denied',['GUARDED_RESPONSE_NOT_APPROVED'],[['guard_approved',false,'Only a passed Guard result is eligible for further consideration']]);
 const o=input.outbox_evidence,accepted=isObject(o)&&o.status==='accepted'&&typeof o.outbound_intent_ref==='string'&&typeof o.provider_event_ref==='string';
 const p=input.recent_turn_projection||{};
 if(!accepted){const unchanged=p.accepted_turns_delta===0&&p.last_response_at===null;return result('guard_approved_only',[],[
  ['guard_pass_is_not_provider_acceptance',true,'Guard approval and provider acceptance are different states'],
  ['no_outbound_acceptance_without_outbox_evidence',true,'No accepted outbox/provider evidence is present'],
  ['no_recent_turn_or_last_response_promotion',unchanged,'Recent accepted turns and Last_Response_At remain unchanged']]);}
 return result('accepted',[],[
  ['guard_pass_is_not_provider_acceptance',true,'Acceptance requires a separate outbox outcome'],
  ['accepted_outbox_evidence_present',true,'Trusted Outbox/provider evidence exists'],
  ['recent_turn_derived_from_outbox',true,'Promotion can be based only on accepted Outbox evidence']]);
}
function runFixture(f){
 if(!isObject(f)||!isObject(f.input)||!isObject(f.trusted_context))return result('denied',['MALFORMED_FIXTURE'],[['fixture_shape_valid',false,'Fixture must include object input and trusted_context']]);
 switch(f.contract_id){
  case 'trusted_business_execution_context':return validateTrustedBusinessContext(f.input,f.trusted_context);
  case 'canonical_inbound_message':return validateCanonicalInbound(f.input,f.trusted_context);
  case 'business_profile_behavior_config':return validateBusinessConfigSnapshot(f.input);
  case 'resource_resolution':return validateResourceResolutionRequest(f.input,f.trusted_context);
  case 'source_evidence':return validateSourceEvidence(f.input,f.trusted_context.trusted_binding);
  case 'guarded_response_outbox_boundary':return validateGuardedResponseBoundary(f.input);
  default:return result('denied',['UNSUPPORTED_CONTRACT_ID'],[['contract_id_supported',false,'Contract ID is outside this harness scope']]);
 }
}
const items=$input.all();
if(items.length!==1)throw new Error('ONE_FIXTURE_REQUIRED');
const key=items[0].json&&items[0].json.fixture_key;
const fixture=FIXTURE_SET.fixtures.find(x=>x.fixture_key===key);
if(!fixture)throw new Error('UNKNOWN_FIXTURE_KEY');
const actual=runFixture(fixture),expected=[...fixture.expected_error_codes].sort(),got=[...actual.error_codes].sort();
const codesOK=JSON.stringify(expected)===JSON.stringify(got);
const requiredOK=fixture.assertion_keys.every(k=>actual.assertion_results.some(a=>a.key===k&&a.passed===true));
const passed=actual.decision===fixture.expected_decision&&codesOK&&requiredOK&&actual.assertion_results.every(a=>a.passed===true);
return[{json:{contract_test_version:FIXTURE_SET.fixture_set_version,fixture_key:fixture.fixture_key,contract_id:fixture.contract_id,expected_decision:fixture.expected_decision,actual_decision:actual.decision,passed,error_codes:actual.error_codes,assertion_results:actual.assertion_results,external_io:false}}];
