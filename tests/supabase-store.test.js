const assert = require('node:assert/strict');
const { test } = require('node:test');
const core = require('../app-core');
const mapper = require('../data-mapper');
const DataStore = require('../data-store');

function fixture(handler) {
  const calls = [];
  const client = {
    rpc(name, payload) {
      calls.push({ name, payload });
      return { abortSignal: () => handler(name,payload) };
    },
    auth: { getSession: async () => ({data:{session:{user:{id:'test'}}}}), signOut: async () => ({}) },
  };
  const store = DataStore.createSupabaseStore({ core, mapper, supabaseLib:{createClient:()=>client}, config:{url:'https://example.test',anonKey:'test'} });
  return { store, calls };
}
const rows = {students:[],installments:[],payments:[],paymentLines:[]};

test('receipt correction reverses original amount before preparing atomic RPC', async () => {
  const graph = { students:[{id:'s',name:'QA',total_fee:1000,version:7}],
    installments:[{id:'i',student_id:'s',amount:1000,month_index:8,due_year:2026,type:'tuition'}],
    payments:[{id:'p',student_id:'s',amount:800,method:'Nakit',paid_on:'2026-09-05'}],
    paymentLines:[{payment_id:'p',installment_id:'i',amount:800}] };
  const {store,calls} = fixture(async name => ({data:name==='sync_state'?{ok:true,role:'admin',rows:graph,revision:'1'}:{}}));
  await assert.rejects(()=>store.updatePayment({receiptId:'p',amount:900,method:'Nakit',expectedVersion:6}),/değişti/);
  await assert.rejects(()=>store.updatePayment({receiptId:'p',amount:1001,method:'Nakit',expectedVersion:7}),/bakiye/);
  await store.updatePayment({receiptId:'p',amount:900,method:'Havale/EFT',note:'Düzeltme',expectedVersion:7});
  const writes = calls.filter(c=>c.name==='correct_payment');
  assert.equal(writes.length,1);
  assert.deepEqual(writes[0].payload.p_payload.p_lines,[{installment_id:'i',amount:900}]);
  assert.equal(writes[0].payload.p_payment_id,'p');
  assert.equal(graph.paymentLines[0].amount,800);
  await store.voidPayment('p');
  assert.equal(calls.at(-2).name,'void_payment');
  assert.equal(calls.at(-1).payload.p_revision,null);
});
const student = {
  id: 'student',
  name: 'QA',
  total_fee: 1000,
  start_month: 8,
};
const installment = {
  id: 'installment',
  student_id: 'student',
  amount: 1000,
  month_index: 8,
  due_year: 2026,
  type: 'tuition',
};

test('unchanged refresh uses one small RPC and retains mapped objects',async () => {
  const {store,calls} = fixture(async (_name,p) => ({data:{ok:true,role:'admin',revision:'v1',...(p.p_revision ? {} : {rows})}}));
  const first = await store.load();
  const next = await store.load();
  assert.equal(calls.length,2);
  assert.equal(next.changed,false);
  assert.equal(first.students,next.students);
  assert.equal(calls[1].payload.p_revision,'v1');
});

test('full snapshot maps more than 1000 installments without truncating',async () => {
  const graph = {students:[{id:'student',name:'QA',total_fee:1101}],installments:Array.from({length:1101},(_,i)=>({id:`i${i}`,student_id:'student',amount:1,month_index:8,due_year:2026})),payments:[],paymentLines:[]};
  const {store} = fixture(async()=>({data:{ok:true,rows:graph,revision:'v1'}}));
  assert.equal((await store.load()).students[0].installments.length,1101);
});

test('bulk import uses one atomic write and one refresh',async () => {
  const {store,calls} = fixture(async name => ({data:name==='sync_state'?{ok:true,rows,revision:'v2'}:{count:100}}));
  const students = Array.from({length:100},(_,i)=>({id:core.uid(),name:`QA ${i}`,totalFee:1000,startMonth:8,installments:core.buildInstallments(1000,8,10,2026)}));
  const progress = [];
  await store.addStudents(students,{onProgress:phase=>progress.push(phase)});
  assert.deepEqual(calls.map(c=>c.name),['import_students','sync_state']);
  assert.equal(calls[0].payload.p_students.length,100);
  assert.deepEqual(progress,['saving','refreshing']);
});

test('retry after ambiguous import failure reuses request ID',async () => {
  let writes = 0;
  const {store,calls} = fixture(async name => {
    if (name==='import_students' && ++writes===1) return {error:{message:'Failed to fetch'}};
    return {data:name==='sync_state'?{ok:true,rows,revision:'v2'}:{count:1}};
  });
  const students = [{id:core.uid(),name:'QA',installments:[]}];
  await assert.rejects(()=>store.addStudents(students));
  await store.addStudents(students);
  assert.equal(calls[0].payload.p_request_id,calls[1].payload.p_request_id);
});

test('logout invalidates delayed responses and clears snapshot',async () => {
  let resolve;
  const {store} = fixture(()=>new Promise(done=>{resolve=done;}));
  const load = store.load();
  await new Promise(done=>setImmediate(done));
  store.clearCache();
  resolve({data:{ok:true,revision:'old',rows:{...rows,students:[{id:'old',name:'Secret'}]}}});
  await assert.rejects(()=>load,/Oturum/);
  assert.deepEqual(JSON.parse(store.snapshot()).students,[]);
});

test('kill gate clears cache and carries explicit gate state',async () => {
  const {store} = fixture(async()=>({data:{reason:'disabled'}}));
  await assert.rejects(()=>store.load(),error=>error.gate.reason==='disabled');
});

test('day closing RPC sends selected day and expected version',async () => {
  const {store,calls} = fixture(async name => ({data:name==='sync_state'?{ok:true,rows,revision:'v3',businessDate:'2026-09-05'}:{closed:true}}));
  const next = await store.setDayClosed('2026-09-05',true,7);
  assert.deepEqual(calls[0],{name:'set_day_closed',payload:{p_day:'2026-09-05',p_closed:true,p_expected_version:7}});
  assert.equal(calls[1].name,'sync_state');
  assert.equal(calls[1].payload.p_revision,null);
  assert.equal(next.businessDate,'2026-09-05');
});

test('closed day payment failure clears idempotency key for later retry',async () => {
  let writes = 0;
  const graph = {students:[student],installments:[installment],payments:[],paymentLines:[]};
  const {store,calls} = fixture(async name => {
    if (name === 'sync_state') return {data:{ok:true,role:'admin',rows:graph,revision:`v${writes}`,businessDate:'2026-09-05'}};
    if (name === 'record_payment_once' && ++writes === 1) return {error:{code:'PDC01',message:'closed'}};
    return {data:{payment_id:'payment'}};
  });
  await assert.rejects(()=>store.recordPayment({studentId:'student',installmentId:'installment',amount:100,method:'Nakit'}),/kapatılmış/);
  await assert.rejects(()=>store.recordPayment({studentId:'student',installmentId:'installment',amount:100,method:'Nakit'}),/makbuz/i);
  assert.notEqual(calls.find(c=>c.name==='record_payment_once').payload.p_request_id,calls.filter(c=>c.name==='record_payment_once')[1].payload.p_request_id);
});

test('live JSON restore cannot archive data',async () => {
  const {store,calls} = fixture(async()=>{throw new Error('must not call network');});
  await assert.rejects(()=>store.replaceAll({students:[]}),/JSON/);
  assert.equal(calls.length,0);
});
