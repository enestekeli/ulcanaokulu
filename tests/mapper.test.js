// data-mapper.js testleri: DB satirlari <-> uygulama nesneleri.
const assert = require("node:assert/strict");

const memory = {};
global.localStorage = {
  getItem: (key) => (key in memory ? memory[key] : null),
  setItem: (key, value) => {
    memory[key] = String(value);
  },
};

const core = require("../app-core");
const mapper = require("../data-mapper");
const DataStore = require("../data-store");

const queue = [];
const t = (name, fn) => queue.push([name, fn]);

// --------------------------------------------------------------- yardimcilar

const S1 = "aaaaaaaa-0000-4000-8000-000000000001";
const S2 = "aaaaaaaa-0000-4000-8000-000000000002";
const I1 = "bbbbbbbb-0000-4000-8000-000000000001";
const I2 = "bbbbbbbb-0000-4000-8000-000000000002";
const I3 = "bbbbbbbb-0000-4000-8000-000000000003";
const IK = "bbbbbbbb-0000-4000-8000-00000000000k".replace("k", "9");
const P1 = "cccccccc-0000-4000-8000-000000000001";
const P2 = "cccccccc-0000-4000-8000-000000000002";

function tables(overrides = {}) {
  return {
    students: [
      {
        id: S1,
        name: "Deniz Arslan",
        mother_name: "Selin",
        mother_phone: "0532 111 22 33",
        father_name: "Mert",
        father_phone: "0533 111 22 33",
        total_fee: 90000,
        stationery_fee: 5000,
        start_month: 8,
        archived_at: null,
      },
    ],
    installments: [
      { id: I1, student_id: S1, month_index: 8, due_year: 2026, amount: 30000, type: "tuition", note: "" },
      { id: I2, student_id: S1, month_index: 9, due_year: 2026, amount: 30000, type: "tuition", note: "" },
      { id: I3, student_id: S1, month_index: 10, due_year: 2026, amount: 30000, type: "tuition", note: "" },
      { id: IK, student_id: S1, month_index: 8, due_year: 2026, amount: 5000, type: "stationery", note: "" },
    ],
    payments: [],
    paymentLines: [],
    ...overrides,
  };
}

function makeStudent(totalFee = 90000, count = 3) {
  return {
    id: S1,
    name: "Deniz Arslan",
    motherName: "Selin",
    motherPhone: "0532",
    fatherName: "Mert",
    fatherPhone: "0533",
    totalFee,
    stationeryFee: 0,
    startMonth: 8,
    installments: core.buildInstallments(totalFee, 8, count, 2026),
  };
}

function freshStore(students) {
  for (const key of Object.keys(memory)) delete memory[key];
  memory[DataStore.STORAGE_KEY] = JSON.stringify(students);
  memory[DataStore.RECEIPT_KEY] = JSON.stringify([]);
  return DataStore.createLocalStore({ core });
}

// ------------------------------------------------------------- DB -> app

t("satirlar uygulama bicimine cevriliyor", () => {
  const { students } = mapper.fromDatabase(tables(), core);
  const s = students[0];
  assert.equal(s.name, "Deniz Arslan");
  assert.equal(s.motherPhone, "0532 111 22 33");
  assert.equal(s.totalFee, 90000);
  assert.equal(s.stationeryFee, 5000);
  assert.equal(s.startMonth, 8);
  assert.equal(s.installments.length, 4);
});

t("ay adi month_index'ten turetiliyor", () => {
  const { students } = mapper.fromDatabase(tables(), core);
  assert.equal(students[0].installments[0].month, "Eylül");
  assert.equal(students[0].installments[2].month, "Kasım");
});

t("egitim taksitleri vade sirasinda, kirtasiye en sonda", () => {
  const rows = tables();
  rows.installments.reverse(); // sirasiz gelsin
  const { students } = mapper.fromDatabase(rows, core);
  const types = students[0].installments.map((i) => i.type);
  const months = students[0].installments.filter((i) => i.type === "tuition").map((i) => i.monthIndex);
  assert.deepEqual(months, [8, 9, 10], "egitim taksitleri vade sirasinda olmali");
  assert.equal(types[types.length - 1], "stationery", "kirtasiye en sonda olmali");
});

t("odenen tutar payment_lines'tan turetiliyor", () => {
  const rows = tables({
    payments: [
      { id: P1, student_id: S1, receipt_no: "MKB-2026-0001", amount: 40000, method: "Nakit", note: "ilk",
        paid_on: "2026-09-15", voided_at: null, created_at: "2026-09-15T10:00:00Z" },
    ],
    paymentLines: [
      { id: "l1", payment_id: P1, installment_id: I1, amount: 30000 },
      { id: "l2", payment_id: P1, installment_id: I2, amount: 10000 },
    ],
  });
  const { students } = mapper.fromDatabase(rows, core);
  const [a, b, c] = students[0].installments;
  assert.equal(a.paidAmount, 30000);
  assert.equal(b.paidAmount, 10000);
  assert.equal(c.paidAmount, 0);
});

t("taksitin tarih/yontemi son odemeden geliyor", () => {
  const rows = tables({
    payments: [
      { id: P1, student_id: S1, receipt_no: "MKB-2026-0001", amount: 10000, method: "Nakit", note: "eski",
        paid_on: "2026-09-01", voided_at: null, created_at: "2026-09-01T10:00:00Z" },
      { id: P2, student_id: S1, receipt_no: "MKB-2026-0002", amount: 20000, method: "Havale/EFT", note: "yeni",
        paid_on: "2026-09-20", voided_at: null, created_at: "2026-09-20T10:00:00Z" },
    ],
    paymentLines: [
      { id: "l1", payment_id: P1, installment_id: I1, amount: 10000 },
      { id: "l2", payment_id: P2, installment_id: I1, amount: 20000 },
    ],
  });
  const { students } = mapper.fromDatabase(rows, core);
  const first = students[0].installments[0];
  assert.equal(first.paidAmount, 30000, "iki odeme toplanmali");
  assert.equal(first.method, "Havale/EFT", "son odemenin yontemi");
  assert.equal(first.paidAt, "20.09.2026", "son odemenin tarihi, tr-TR bicimde");
});

t("iptal edilen odeme ne bakiyeye ne makbuz listesine giriyor", () => {
  const rows = tables({
    payments: [
      { id: P1, student_id: S1, receipt_no: "MKB-2026-0001", amount: 30000, method: "Nakit", note: "",
        paid_on: "2026-09-15", voided_at: "2026-09-16T09:00:00Z", created_at: "2026-09-15T10:00:00Z" },
      { id: P2, student_id: S1, receipt_no: "MKB-2026-0002", amount: 5000, method: "Nakit", note: "",
        paid_on: "2026-09-17", voided_at: null, created_at: "2026-09-17T10:00:00Z" },
    ],
    paymentLines: [
      { id: "l1", payment_id: P1, installment_id: I1, amount: 30000 },
      { id: "l2", payment_id: P2, installment_id: I1, amount: 5000 },
    ],
  });
  const { students, receipts } = mapper.fromDatabase(rows, core);
  assert.equal(students[0].installments[0].paidAmount, 5000, "iptal edilen tutar sayilmamali");
  assert.equal(receipts.length, 1);
  assert.equal(receipts[0].number, "MKB-2026-0002");
});

t("makbuzda tahsilati kaydeden personel etiketi (profiles) turetiliyor", () => {
  const U1 = "dddddddd-0000-4000-8000-000000000001";
  const U2 = "dddddddd-0000-4000-8000-000000000002";
  const U3 = "dddddddd-0000-4000-8000-000000000003";
  const rows = tables({
    payments: [
      { id: P1, student_id: S1, receipt_no: "MKB-2026-0001", amount: 10000, method: "Nakit", note: "",
        paid_on: "2026-09-01", voided_at: null, created_at: "2026-09-01T10:00:00Z", created_by: U2 },
      { id: P2, student_id: S1, receipt_no: "MKB-2026-0002", amount: 5000, method: "Havale/EFT", note: "",
        paid_on: "2026-09-02", voided_at: null, created_at: "2026-09-02T10:00:00Z", created_by: "bilinmeyen" },
    ],
    paymentLines: [
      { id: "l1", payment_id: P1, installment_id: I1, amount: 10000 },
      { id: "l2", payment_id: P2, installment_id: I1, amount: 5000 },
    ],
    profiles: [
      { id: U1, full_name: "admin@okul.com", role: "admin", created_at: "2026-09-04T15:15:00Z" },
      { id: U2, full_name: "personel@okul.com", role: "personel", created_at: "2026-09-04T15:16:00Z" },
      { id: U3, full_name: "", role: "personel", created_at: "2026-09-04T15:17:00Z" },
    ],
  });
  const { receipts } = mapper.fromDatabase(rows, core);
  const ilk = receipts.find((r) => r.number === "MKB-2026-0001");
  const ikinci = receipts.find((r) => r.number === "MKB-2026-0002");
  assert.equal(ilk.createdBy, U2);
  assert.equal(ilk.createdByName, "personel", "e-postanin @ oncesi etiket olmali");
  assert.equal(ikinci.createdByName, "", "profili gorunmeyen kullanici icin etiket bos kalmali");

  const labels = mapper.staffLabels(rows.profiles);
  assert.equal(labels.get(U1), "kurum", "admin rolu kurum olarak gorunmeli");
  assert.equal(labels.get(U3), "personel2", "ayni etiket tekrar edince sira numarasi eklenmeli");
  assert.equal(mapper.fromDatabase(tables(), core).receipts.length, 0, "profiles verilmeyince de calismali");
});

t("arsivlenen ogrenci listeye girmiyor", () => {
  const rows = tables();
  rows.students.push({ ...rows.students[0], id: S2, name: "Silinmis", archived_at: "2026-01-01T00:00:00Z" });
  const { students } = mapper.fromDatabase(rows, core);
  assert.equal(students.length, 1);
  assert.equal(students[0].name, "Deniz Arslan");
});

t("makbuz satirlari ve donem etiketi dogru uretiliyor", () => {
  const rows = tables({
    payments: [
      { id: P1, student_id: S1, receipt_no: "MKB-2026-0001", amount: 45000, method: "Havale/EFT", note: "toplu",
        paid_on: "2026-09-15", voided_at: null, created_at: "2026-09-15T10:00:00Z" },
      { id: P2, student_id: S1, receipt_no: "MKB-2026-0002", amount: 5000, method: "Nakit", note: "",
        paid_on: "2026-09-16", voided_at: null, created_at: "2026-09-16T10:00:00Z" },
    ],
    paymentLines: [
      // bilerek ters sirada: eslesici vade sirasina koymali
      { id: "l2", payment_id: P1, installment_id: I2, amount: 15000 },
      { id: "l1", payment_id: P1, installment_id: I1, amount: 30000 },
      { id: "l3", payment_id: P2, installment_id: IK, amount: 5000 },
    ],
  });
  const { receipts } = mapper.fromDatabase(rows, core);

  assert.equal(receipts[0].number, "MKB-2026-0002", "makbuzlar yeniden eskiye siralı olmali");

  const toplu = receipts.find((r) => r.number === "MKB-2026-0001");
  assert.equal(toplu.studentName, "Deniz Arslan");
  assert.equal(toplu.amount, 45000);
  assert.equal(toplu.date, "15.09.2026");
  assert.equal(toplu.lineItems.length, 2);
  assert.equal(toplu.lineItems[0].month, "Eylül", "satirlar vade sirasinda olmali");
  assert.equal(toplu.period, "Eylül 2026 - Ekim 2026");
  assert.equal(toplu.month, "Eylül");
  assert.equal(toplu.dueYear, 2026);

  const kirtasiye = receipts.find((r) => r.number === "MKB-2026-0002");
  assert.equal(kirtasiye.period, "Kırtasiye - Eylül 2026", "tek satirda aralik yazilmamali");
  assert.equal(kirtasiye.lineItems[0].type, "stationery");
});

t("makbuz student_id tasiyor (isim eslesmesine bagimli degil)", () => {
  const rows = tables({
    payments: [
      { id: P1, student_id: S1, receipt_no: "MKB-2026-0001", amount: 30000, method: "Nakit", note: "",
        paid_on: "2026-09-15", voided_at: null, created_at: "2026-09-15T10:00:00Z" },
    ],
    paymentLines: [{ id: "l1", payment_id: P1, installment_id: I1, amount: 30000 }],
  });
  // ayni adli ikinci ogrenci: isim eslesmesi olsa yanlis kisiyi bulurdu
  rows.students.push({ ...rows.students[0], id: S2 });

  const { receipts } = mapper.fromDatabase(rows, core);
  assert.equal(receipts[0].studentId, S1, "makbuz id ile dogru ogrenciye bagli olmali");
});

t("bos veritabani bos liste uretiyor", () => {
  const out = mapper.fromDatabase({}, core);
  assert.deepEqual(out, { students: [], receipts: [] });
});

// ------------------------------------------------------------- app -> DB

t("ogrenci ve taksit satirlari DB sutunlarina cevriliyor", () => {
  const student = makeStudent();
  const row = mapper.toStudentRow(student);
  assert.equal(row.mother_name, "Selin");
  assert.equal(row.total_fee, 90000);
  assert.equal(row.start_month, 8);
  assert.ok(!("installments" in row), "taksitler ogrenci satirina girmemeli");

  const rows = mapper.toInstallmentRows(student);
  assert.equal(rows.length, 3);
  assert.equal(rows[0].student_id, student.id);
  assert.equal(rows[0].month_index, 8);
  assert.equal(rows[0].due_year, 2026);
  assert.ok(!("paid_amount" in rows[0]), "odenen tutar gonderilmemeli (DB'de turetiliyor)");
  assert.ok(!("paid_at" in rows[0]), "odeme tarihi gonderilmemeli");
});

// EN KRITIK TEST: SQL yolu ile yerel yol ayni sonucu vermeli.
t("toplu odeme yuku LocalStore ile ayni dagitimi uretiyor", async () => {
  const student = makeStudent(90000, 3);
  const payload = mapper.toPaymentPayload(student, { amount: 45000, method: "Nakit" }, core);

  const store = freshStore([JSON.parse(JSON.stringify(student))]);
  const { students } = await store.recordPayment({ studentId: student.id, amount: 45000, method: "Nakit" });

  const yerel = students[0].installments.filter((i) => i.paidAmount > 0).map((i) => ({ id: i.id, amount: i.paidAmount }));
  const rpc = payload.p_lines.map((l) => ({ id: l.installment_id, amount: l.amount }));
  assert.deepEqual(rpc, yerel, "RPC satirlari ile yerel dagitim ayni olmali");
  assert.deepEqual(payload.p_rebalance, [], "toplu odeme yeniden bolme yapmamali");
});

t("tek taksite fazla odeme yuku LocalStore ile ayni plani uretiyor", async () => {
  const student = makeStudent(90000, 3);
  const first = student.installments[0];
  const payload = mapper.toPaymentPayload(
    student,
    { installmentId: first.id, amount: 50000, method: "Nakit" },
    core
  );

  const store = freshStore([JSON.parse(JSON.stringify(student))]);
  const { students } = await store.recordPayment({
    studentId: student.id,
    installmentId: first.id,
    amount: 50000,
    method: "Nakit",
  });

  const yerelPlan = students[0].installments.map((i) => ({ installment_id: i.id, amount: i.amount }));
  const rpcPlan = new Map(payload.p_rebalance.map((r) => [r.installment_id, r.amount]));

  for (const beklenen of yerelPlan) {
    const gonderilen = rpcPlan.has(beklenen.installment_id)
      ? rpcPlan.get(beklenen.installment_id)
      : student.installments.find((i) => i.id === beklenen.installment_id).amount;
    assert.equal(gonderilen, beklenen.amount, `taksit ${beklenen.installment_id} tutari ayni olmali`);
  }

  assert.deepEqual(payload.p_lines, [{ installment_id: first.id, amount: 50000 }]);
  assert.equal(
    payload.p_rebalance.reduce((s, r) => s + r.amount, 0) +
      student.installments.filter((i) => !rpcPlan.has(i.id)).reduce((s, i) => s + i.amount, 0),
    90000,
    "plan toplami korunmali"
  );
});

t("kirtasiye odemesi egitim planini yeniden bolmuyor", () => {
  const student = makeStudent(90000, 3);
  student.stationeryFee = 5000;
  student.installments.push(core.buildStationeryInstallment(5000, 8, 2026));
  const kirtasiye = student.installments.find((i) => i.type === "stationery");

  const payload = mapper.toPaymentPayload(
    student,
    { installmentId: kirtasiye.id, amount: 5000, method: "Nakit" },
    core
  );
  assert.deepEqual(payload.p_rebalance, [], "kirtasiye odemesi plani degistirmemeli");
  assert.deepEqual(payload.p_lines, [{ installment_id: kirtasiye.id, amount: 5000 }]);
});

t("gecersiz tutar ve bilinmeyen taksit reddediliyor", () => {
  const student = makeStudent();
  assert.throws(() => mapper.toPaymentPayload(student, { amount: 0, method: "Nakit" }, core), /sıfırdan büyük/);
  assert.throws(
    () => mapper.toPaymentPayload(student, { installmentId: "yok", amount: 100, method: "Nakit" }, core),
    /bulunamadı/
  );
});

t("yuk hazirlanirken ogrenci nesnesi degistirilmiyor", () => {
  const student = makeStudent(90000, 3);
  const once = JSON.stringify(student);
  mapper.toPaymentPayload(student, { installmentId: student.installments[0].id, amount: 50000, method: "Nakit" }, core);
  assert.equal(JSON.stringify(student), once, "toPaymentPayload saf olmali, girdiyi bozmamali");
});

(async () => {
  for (const [name, fn] of queue) {
    try {
      await fn();
      console.log(`PASS ${name}`);
    } catch (error) {
      console.error(`FAIL ${name}`);
      console.error(error.message);
      process.exitCode = 1;
    }
  }
})();
