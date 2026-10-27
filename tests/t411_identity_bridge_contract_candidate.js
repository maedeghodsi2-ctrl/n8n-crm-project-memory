'use strict';
// T-411 local-only candidate contract. Fixtures are synthetic V2_Identity_Map/V2_Customers rows.
const MAP_ROWS = [
 ['A001','bale','BALE-A001-DEMO','777001','C-A001-001','active','IDMAP-C-A001-001'],
 ['A001','bale','BALE-A001-DEMO','777002','C-A001-002','active','IDMAP-C-A001-002'],
 ['A001','bale','BALE-A001-DEMO','777003','C-A001-003','active','IDMAP-C-A001-003'],
 ['A001','bale','BALE-A001-DEMO','777004','C-A001-004','active','IDMAP-C-A001-004'],
 ['B002','webchat','WEB-B002-DEMO','777001','C-B002-001','active','IDMAP-C-B002-001'],
 ['B002','webchat','WEB-B002-DEMO','888002','C-B002-002','active','IDMAP-C-B002-002'],
 ['B002','webchat','WEB-B002-DEMO','888003','C-B002-003','active','IDMAP-C-B002-003'],
 ['B002','webchat','WEB-B002-DEMO','888004','C-B002-004','active','IDMAP-C-B002-004'],
];
const CUSTOMER_ROWS = [
 ['A001','C-A001-001','bale','BALE-A001-DEMO','777001'],
 ['A001','C-A001-002','bale','BALE-A001-DEMO','777002'],
 ['A001','C-A001-003','bale','BALE-A001-DEMO','777003'],
 ['A001','C-A001-004','bale','BALE-A001-DEMO','777004'],
 ['B002','C-B002-001','webchat','WEB-B002-DEMO','777001'],
 ['B002','C-B002-002','webchat','WEB-B002-DEMO','888002'],
 ['B002','C-B002-003','webchat','WEB-B002-DEMO','888003'],
 ['B002','C-B002-004','webchat','WEB-B002-DEMO','888004'],
];
const MAPS = MAP_ROWS.map(([Business_ID,Channel,Channel_Account_ID,Platform_User_ID,Customer_ID,Mapping_Status,Source_Ref]) => ({Business_ID,Channel,Channel_Account_ID,Platform_User_ID,Customer_ID,Mapping_Status,Source_Ref}));
const CUSTOMERS = CUSTOMER_ROWS.map(([Business_ID,Customer_ID,Channel,Channel_Account_ID,Platform_User_ID]) => ({Business_ID,Customer_ID,Channel,Channel_Account_ID,Platform_User_ID}));
const FIELDS = ['Business_ID','Channel','Channel_Account_ID','Platform_User_ID'];
const str = v => typeof v === 'string' && v.trim().length > 0;
const sameScope = (row,input) => FIELDS.every(k => row[k] === input[k]);
const reject = status => ({status,scope:null,Customer_ID:null,binding_source_ref:null});
function resolveIdentity(input,maps=MAPS,customers=CUSTOMERS) {
  if (!input || typeof input !== 'object' || Array.isArray(input)) return reject('INVALID_INPUT');
  if (!str(input.Business_ID)) return reject('REJECTED_MISSING_BUSINESS');
  if (input.scope_source !== 'trusted_workflow_config') return reject('REJECTED_UNTRUSTED_BUSINESS_SCOPE');
  if (!str(input.Channel)) return reject('REJECTED_MISSING_CHANNEL');
  if (!str(input.Channel_Account_ID)) return reject('REJECTED_MISSING_CHANNEL_ACCOUNT');
  if (!str(input.Platform_User_ID)) return reject('REJECTED_MISSING_PLATFORM_ID');
  const active = maps.filter(m => sameScope(m,input) && m.Mapping_Status === 'active');
  if (!active.length) return reject('REJECTED_NO_ACTIVE_BINDING');
  if (active.length !== 1) return reject('REJECTED_AMBIGUOUS_IDENTITY');
  const binding = active[0];
  const customerRows = customers.filter(c => c.Customer_ID === binding.Customer_ID);
  if (!customerRows.length) return reject('REJECTED_CUSTOMER_NOT_FOUND');
  if (customerRows.length !== 1) return reject('REJECTED_AMBIGUOUS_CUSTOMER_ID');
  const customer = customerRows[0];
  if (customer.Business_ID !== input.Business_ID || !sameScope(customer,input)) return reject('REJECTED_SCOPE_MISMATCH');
  return {status:'RESOLVED',scope:{Business_ID:input.Business_ID,Customer_ID:customer.Customer_ID,Channel:input.Channel,Channel_Account_ID:input.Channel_Account_ID,Platform_User_ID:input.Platform_User_ID},Customer_ID:customer.Customer_ID,binding_source_ref:binding.Source_Ref || null};
}
const base = (overrides={}) => ({Business_ID:'A001',Channel:'bale',Channel_Account_ID:'BALE-A001-DEMO',Platform_User_ID:'777001',scope_source:'trusted_workflow_config',...overrides});
const cases = [
 ['I01-A001-exact',base(),'RESOLVED','C-A001-001'],
 ['I02-B002-same-platform-id-isolated',base({Business_ID:'B002',Channel:'webchat',Channel_Account_ID:'WEB-B002-DEMO'}),'RESOLVED','C-B002-001'],
 ['I03-missing-business',base({Business_ID:undefined}),'REJECTED_MISSING_BUSINESS'],
 ['I04-untrusted-business-source',base({scope_source:'inferred_from_message'}),'REJECTED_UNTRUSTED_BUSINESS_SCOPE'],
 ['I05-missing-channel',base({Channel:''}),'REJECTED_MISSING_CHANNEL'],
 ['I06-missing-account',base({Channel_Account_ID:null}),'REJECTED_MISSING_CHANNEL_ACCOUNT'],
 ['I07-missing-platform-id',base({Platform_User_ID:''}),'REJECTED_MISSING_PLATFORM_ID'],
 ['I08-unknown-platform-id',base({Platform_User_ID:'999999'}),'REJECTED_NO_ACTIVE_BINDING'],
 ['I09-wrong-channel-account',base({Channel_Account_ID:'WEB-B002-DEMO'}),'REJECTED_NO_ACTIVE_BINDING'],
 ['I10-business-account-mismatch',base({Business_ID:'B002'}),'REJECTED_NO_ACTIVE_BINDING'],
 ['I11-wrong-channel',base({Channel:'webchat'}),'REJECTED_NO_ACTIVE_BINDING'],
 ['I12-inactive-only-binding',base(),'REJECTED_NO_ACTIVE_BINDING',null,MAPS.map(m=>({...m,Mapping_Status:'inactive'}))],
 ['I13-duplicate-active-different-customers',base(),'REJECTED_AMBIGUOUS_IDENTITY',null,[...MAPS,{...MAPS[0],Customer_ID:'C-OTHER'}]],
 ['I14-duplicate-active-same-customer',base(),'REJECTED_AMBIGUOUS_IDENTITY',null,[...MAPS,{...MAPS[0]}]],
 ['I15-customer-id-cross-business',base(),'REJECTED_SCOPE_MISMATCH',null,MAPS.map(m=>m.Source_Ref==='IDMAP-C-A001-001'?{...m,Customer_ID:'C-B002-001'}:m)],
 ['I16-customer-directory-missing',base(),'REJECTED_CUSTOMER_NOT_FOUND',null,MAPS,CUSTOMERS.filter(c=>c.Customer_ID!=='C-A001-001')],
 ['I17-platform-id-number-not-coerced',base({Platform_User_ID:777001}),'REJECTED_MISSING_PLATFORM_ID'],
 ['I18-legacy-user-id-only',{Platform_User_ID:'777001',User_ID:'777001'},'REJECTED_MISSING_BUSINESS'],
 ['I19-duplicate-customer-id-directory',base(),'REJECTED_AMBIGUOUS_CUSTOMER_ID',null,MAPS,[...CUSTOMERS,{...CUSTOMERS[0]}]],
 ['I20-no-fallback-to-other-business',base({Platform_User_ID:'888002'}),'REJECTED_NO_ACTIVE_BINDING'],
 ['I21-invalid-input-array',[],'INVALID_INPUT'],
];
function run() {
 const results = cases.map(([id,input,expectedStatus,expectedCustomer=null,maps=MAPS,customers=CUSTOMERS]) => {
   const actual = resolveIdentity(input,maps,customers);
   const statusPass = actual.status === expectedStatus;
   const customerPass = (actual.Customer_ID ?? null) === expectedCustomer;
   return {id,expected_status:expectedStatus,actual_status:actual.status,expected_customer:expectedCustomer,actual_customer:actual.Customer_ID ?? null,pass:statusPass && customerPass};
 });
 return {test_id:'T-411',status:results.every(r=>r.pass)?'PASS_SCOPED_LOCAL_SYNTHETIC_IDENTITY_CONTRACT':'FAIL',cases_total:results.length,cases_passed:results.filter(r=>r.pass).length,cases_failed:results.filter(r=>!r.pass).length,assertions_total:results.length*2,assertions_passed:results.reduce((n,r)=>n+(r.pass?2:0),0),results,scope_limitations:['Local JavaScript reference model using synthetic V2 fixture rows only.','V2 identity map is a test fixture, not an approved physical identity source.','scope_source=trusted_workflow_config is a candidate field, not a verified production field.','No n8n, Sheets, CRM, Qdrant, HTTP gateway, caller, sender, or external I/O was used.']};
}
if (require.main === module) { const r=run(); process.stdout.write(JSON.stringify(r,null,2)+'\n'); if (r.cases_failed) process.exit(1); }
module.exports={MAPS,CUSTOMERS,resolveIdentity,cases,run};
