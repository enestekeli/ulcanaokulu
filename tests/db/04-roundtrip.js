// Uctan uca gidis-donus testi.
//
//   uygulama nesnesi
//     -> DataMapper.toStudentRow / toInstallmentRows  -> gercek Postgres
//     -> DataMapper.toPaymentPayload -> record_payment()
//     -> tablolar okunur -> DataMapper.fromDatabase -> uygulama nesnesi
//
// Sonuc, ayni islemleri yapan LocalStore'un urettigiyle karsilastirilir.
// Sutun adi hatalari ve RPC imza uyusmazliklari ancak burada yakalanir.
//
// tests/db/run.sh tarafindan, sema kurulu kap ayaktayken calistirilir.
const { execFileSync } = require("node:child_process");
const assert = require("node:assert/strict");

const CONTAINER = process.argv[2] || "ulc-pg-test";

const memory = {};
global.localStorage = {
  getItem: (k) => (k in memory ? memory[k] : null),
  setItem: (k, v) => {
    memory[k] = String(v);
  },
};

const core = require("../../app-core");
const mapper = require("../../data-mapper");
const DataStore = require("../../data-store");

// Her "psql -c" ayri oturum acar; auth.uid()'in gordugu JWT claim'i bu yuzden
// her komutun basina yeniden konuyor. SET ciktisi olmadigi icin sonucu bozmaz.
let currentUser = null;

function psql(sql) {
  const prefixed = currentUser ? `set request.jwt.claim.sub = '${currentUser}'; ${sql}` : sql;
  return execFileSync(
    "docker",
    ["exec", "-i", CONTAINER, "psql", "-U", "postgres", "-d", "app", "-v", "ON_ERROR_STOP=1", "-A", "-t", "-c", prefixed],
    { encoding: "utf8", env: { ...process.env, MSYS_NO_PATHCONV: "1" } }
  )
    .split(String.fromCharCode(10))
    // psql, RETURNING degerinin yanina "INSERT 0 1" gibi komut etiketi de basar.
    .filter((line) => !/^(INSERT|UPDATE|DELETE|SELECT|SET|UPDATE)(\s|$)/.test(line.trim()))
    .join(String.fromCharCode(10))
    .trim();
}

function rows(table) {
  const out = psql(`select coalesce(json_agg(t), '[]'::json)::text from (select * from public.${table}) t`);
  return JSON.parse(out);
}

const lit = (v) => (v === null || v === undefined ? "null" : `'${String(v).replace(/'/g, "''")}'`);

let failed = 0;
function check(label, fn) {
  try {
    fn();
    console.log(`PASS  ${label}`);
  } catch (error) {
    console.error(`FAIL  ${label}\n      ${error.message}`);
    failed += 1;
  }
}

(async () => {
  // Temiz baslangic; auth kullanicisi ve admin profili.
  psql("delete from public.payment_lines; delete from public.payments; delete from public.installments; delete from public.students; delete from public.receipt_counters;");
  const adminId = psql(
    `insert into auth.users (email) values ('roundtrip@test.local')
     on conflict (email) do update set email = excluded.email returning id`
  );
  psql(`update public.profiles set role = 'admin' where id = '${adminId}'`);
  currentUser = adminId;

  // ---------------------------------------------------- uygulama -> DB
  const student = {
    id: core.uid("stu"),
    name: "Deniz Arslan",
    motherName: "Selin Arslan",
    motherPhone: "0532 111 22 33",
    fatherName: "Mert Arslan",
    fatherPhone: "0533 111 22 33",
    totalFee: 90000,
    stationeryFee: 5000,
    startMonth: 8,
    installments: [
      ...core.buildInstallments(90000, 8, 3, 2026),
      core.buildStationeryInstallment(5000, 8, 2026),
    ],
  };

  const sRow = mapper.toStudentRow(student);
  psql(
    `insert into public.students (id, name, mother_name, mother_phone, father_name, father_phone,
       total_fee, stationery_fee, start_month)
     values (${lit(sRow.id)}, ${lit(sRow.name)}, ${lit(sRow.mother_name)}, ${lit(sRow.mother_phone)},
             ${lit(sRow.father_name)}, ${lit(sRow.father_phone)}, ${sRow.total_fee},
             ${sRow.stationery_fee}, ${sRow.start_month})`
  );
  for (const r of mapper.toInstallmentRows(student)) {
    psql(
      `insert into public.installments (id, student_id, month_index, due_year, amount, type)
       values (${lit(r.id)}, ${lit(r.student_id)}, ${r.month_index}, ${r.due_year}, ${r.amount}, ${lit(r.type)})`
    );
  }

  check("toStudentRow/toInstallmentRows gercek semaya yaziliyor", () => {
    assert.equal(rows("students").length, 1);
    assert.equal(rows("installments").length, 4);
  });

  // ------------------------------------------- odeme: RPC ve LocalStore
  // Ayni iki islem hem gercek DB'de hem yerel depoda yapilir.
  const localCopy = JSON.parse(JSON.stringify(student));
  for (const key of Object.keys(memory)) delete memory[key];
  memory[DataStore.STORAGE_KEY] = JSON.stringify([localCopy]);
  memory[DataStore.RECEIPT_KEY] = JSON.stringify([]);
  const store = DataStore.createLocalStore({ core });

  // 1) ilk taksite fazla odeme (plan yeniden bolunur)
  const first = student.installments[0];
  const payload1 = mapper.toPaymentPayload(
    student,
    { installmentId: first.id, amount: 50000, method: "Nakit", note: "fazla" },
    core
  );
  psql(
    `select * from public.record_payment(${lit(payload1.p_student_id)}, ${lit(payload1.p_method)},
       ${lit(payload1.p_note)}, ${lit(JSON.stringify(payload1.p_lines))}::jsonb,
       ${lit(JSON.stringify(payload1.p_rebalance))}::jsonb)`
  );
  const local1 = await store.recordPayment({
    studentId: student.id,
    installmentId: first.id,
    amount: 50000,
    method: "Nakit",
    note: "fazla",
  });

  check("RPC ile yerel depo ayni taksit planini uretiyor", () => {
    const dbPlan = rows("installments")
      .sort((a, b) => a.due_year * 12 + a.month_index - (b.due_year * 12 + b.month_index) || (a.type > b.type ? 1 : -1))
      .filter((r) => r.type === "tuition")
      .map((r) => r.amount);
    const localPlan = local1.students[0].installments.filter((i) => i.type === "tuition").map((i) => i.amount);
    assert.deepEqual(dbPlan, localPlan);
  });

  // 2) kalan bakiyeye toplu odeme
  const after1 = mapper.fromDatabase(
    { students: rows("students"), installments: rows("installments"), payments: rows("payments"), paymentLines: rows("payment_lines") },
    core
  );
  const payload2 = mapper.toPaymentPayload(
    after1.students[0],
    { amount: 25000, method: "Havale/EFT", note: "toplu" },
    core
  );
  psql(
    `select * from public.record_payment(${lit(payload2.p_student_id)}, ${lit(payload2.p_method)},
       ${lit(payload2.p_note)}, ${lit(JSON.stringify(payload2.p_lines))}::jsonb,
       ${lit(JSON.stringify(payload2.p_rebalance))}::jsonb)`
  );
  const local2 = await store.recordPayment({
    studentId: student.id,
    amount: 25000,
    method: "Havale/EFT",
    note: "toplu",
  });

  // ---------------------------------------------------- DB -> uygulama
  const restored = mapper.fromDatabase(
    { students: rows("students"), installments: rows("installments"), payments: rows("payments"), paymentLines: rows("payment_lines") },
    core
  );
  const dbStudent = restored.students[0];
  const localStudent = local2.students[0];

  check("ogrenci alanlari gidip donunce korunuyor", () => {
    for (const key of ["id", "name", "motherName", "motherPhone", "fatherName", "fatherPhone", "totalFee", "stationeryFee", "startMonth"]) {
      assert.equal(dbStudent[key], localStudent[key], `alan farkli: ${key}`);
    }
  });

  check("taksitler (tutar, odenen, tip, ay) yerel depoyla ayni", () => {
    const shape = (list) =>
      list.map((i) => ({ id: i.id, month: i.month, dueYear: i.dueYear, type: i.type, amount: i.amount, paidAmount: i.paidAmount }));
    assert.deepEqual(shape(dbStudent.installments), shape(localStudent.installments));
  });

  check("odeme sonrasi bakiye iki tarafta da ayni", () => {
    assert.deepEqual(core.studentTotals(dbStudent), core.studentTotals(localStudent));
  });

  check("makbuzlar yeniden eskiye, tutar ve donem etiketi ayni", () => {
    assert.equal(restored.receipts.length, local2.receipts.length, "makbuz sayisi");
    const shape = (list) => list.map((r) => ({ amount: r.amount, method: r.method, period: r.period, satir: r.lineItems.length }));
    assert.deepEqual(shape(restored.receipts), shape(local2.receipts));
  });

  check("makbuz numaralari DB tarafinda sirali uretilmis", () => {
    const yil = new Date().getFullYear();
    assert.deepEqual(
      restored.receipts.map((r) => r.number).sort(),
      [`MKB-${yil}-0001`, `MKB-${yil}-0002`]
    );
  });

  check("makbuzda ogrenci adi ve tarih dogru cozuluyor", () => {
    assert.equal(restored.receipts[0].studentName, "Deniz Arslan");
    assert.match(restored.receipts[0].date, /^\d{2}\.\d{2}\.\d{4}$/);
  });

  if (failed) {
    console.error(`\n${failed} gidis-donus testi BASARISIZ`);
    process.exit(1);
  }
  console.log("--- gidis-donus testleri tamam ---");
})().catch((error) => {
  console.error("HATA:", error.message);
  if (error.stderr) console.error(String(error.stderr));
  process.exit(1);
});
