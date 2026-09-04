// data-store.js testleri.
//
// Amac: depo katmanina tasinan odeme mantiginin, daha once app.js icinde satir
// satir duran davranisla ayni sonucu uretmesi. Refactor'un sessizce bir seyi
// degistirmedigini burasi garanti eder.
const assert = require("node:assert/strict");

// localStorage taklidi (tarayici disinda calisiyoruz).
const memory = {};
global.localStorage = {
  getItem: (key) => (key in memory ? memory[key] : null),
  setItem: (key, value) => {
    memory[key] = String(value);
  },
};

const core = require("../app-core");
const DataStore = require("../data-store");

function test(name, fn) {
  try {
    fn();
    console.log(`PASS ${name}`);
  } catch (error) {
    console.error(`FAIL ${name}`);
    console.error(error.message);
    process.exitCode = 1;
  }
}

function freshStore(students = [], receipts = []) {
  for (const key of Object.keys(memory)) delete memory[key];
  memory[DataStore.STORAGE_KEY] = JSON.stringify(students);
  memory[DataStore.RECEIPT_KEY] = JSON.stringify(receipts);
  return DataStore.createLocalStore({ core });
}

function makeStudent(totalFee = 90000, count = 3, startMonth = 8, year = 2026) {
  return {
    id: "stu_1",
    name: "Deniz Arslan",
    motherName: "Selin",
    motherPhone: "0532",
    fatherName: "Mert",
    fatherPhone: "0533",
    totalFee,
    stationeryFee: 0,
    startMonth,
    installments: core.buildInstallments(totalFee, startMonth, count, year),
  };
}

// Depo async; testleri sirayla yuruten kucuk bir kosucu.
const queue = [];
function asyncTest(name, fn) {
  queue.push([name, fn]);
}

asyncTest("tek taksit odemesi taksite yazilir ve makbuz uretilir", async () => {
  const student = makeStudent();
  const store = freshStore([student]);
  const first = student.installments[0];

  const result = await store.recordPayment({
    studentId: student.id,
    installmentId: first.id,
    amount: 30000,
    method: "Nakit",
    note: "ilk",
  });

  assert.equal(result.receipt.amount, 30000);
  assert.equal(result.receipt.studentName, "Deniz Arslan");
  assert.equal(result.receipt.number, "MKB-" + new Date().getFullYear() + "-0001");
  assert.equal(result.receipt.lineItems.length, 1);
  assert.equal(result.students[0].installments[0].paidAmount, 30000);
  assert.equal(result.students[0].installments[0].method, "Nakit");
  assert.equal(result.receipts.length, 1);
});

asyncTest("tek odeme fazla tutari tek ayda tutup kalani sonraki aylara boler", async () => {
  const student = makeStudent(90000, 3);
  const store = freshStore([student]);
  const first = student.installments[0];

  const { students } = await store.recordPayment({
    studentId: student.id,
    installmentId: first.id,
    amount: 50000,
    method: "Nakit",
  });

  const plan = students[0].installments;
  assert.equal(plan[0].amount, 50000, "odenen ay buyumeli");
  assert.equal(plan[0].paidAmount, 50000);
  // kalan 40000, iki aya bolunur
  assert.equal(plan[1].amount + plan[2].amount, 40000);
  assert.equal(
    plan.reduce((sum, item) => sum + item.amount, 0),
    90000,
    "toplam egitim ucreti korunmali"
  );
});

asyncTest("toplu odeme en eski acik taksitten baslayarak dagilir", async () => {
  const student = makeStudent(90000, 3);
  const store = freshStore([student]);

  const { students, receipts } = await store.recordPayment({
    studentId: student.id,
    amount: 45000,
    method: "Havale/EFT",
  });

  const plan = students[0].installments;
  assert.equal(plan[0].paidAmount, 30000, "ilk taksit tamamlanmali");
  assert.equal(plan[1].paidAmount, 15000, "kalan ikinci taksite gecmeli");
  assert.equal(plan[2].paidAmount, 0);
  assert.equal(receipts[0].lineItems.length, 2, "makbuzda iki satir olmali");
  assert.equal(receipts[0].amount, 45000);
});

asyncTest("toplu odeme donem etiketi ilk ve son taksiti gosterir", async () => {
  const student = makeStudent(90000, 3);
  const store = freshStore([student]);

  const { receipts } = await store.recordPayment({ studentId: student.id, amount: 45000, method: "Nakit" });
  assert.match(receipts[0].period, / - /, "birden fazla ay tek makbuzda birlesmeli");

  const tek = await store.recordPayment({ studentId: student.id, amount: 5000, method: "Nakit" });
  assert.ok(!tek.receipt.period.includes(" - "), "tek aya dusen odemede aralik yazilmamali");
});

asyncTest("kirtasiye taksiti odenince egitim plani yeniden bolunmez", async () => {
  const student = makeStudent(90000, 3);
  student.stationeryFee = 5000;
  student.installments.push(core.buildStationeryInstallment(5000, 8, 2026));
  const store = freshStore([student]);
  const kirtasiye = student.installments.find((item) => item.type === "stationery");
  const oncekiPlan = student.installments.filter((i) => i.type === "tuition").map((i) => i.amount);

  const { students } = await store.recordPayment({
    studentId: student.id,
    installmentId: kirtasiye.id,
    amount: 5000,
    method: "Nakit",
  });

  const sonrakiPlan = students[0].installments.filter((i) => i.type === "tuition").map((i) => i.amount);
  assert.deepEqual(sonrakiPlan, oncekiPlan, "kirtasiye odemesi egitim taksitlerini degistirmemeli");
});

asyncTest("makbuz numaralari art arda ve tekrarsiz uretilir", async () => {
  const student = makeStudent(90000, 3);
  const store = freshStore([student]);
  const year = new Date().getFullYear();

  const a = await store.recordPayment({ studentId: student.id, amount: 10000, method: "Nakit" });
  const b = await store.recordPayment({ studentId: student.id, amount: 10000, method: "Nakit" });
  const c = await store.recordPayment({ studentId: student.id, amount: 10000, method: "Nakit" });

  assert.deepEqual(
    [a.receipt.number, b.receipt.number, c.receipt.number],
    [`MKB-${year}-0001`, `MKB-${year}-0002`, `MKB-${year}-0003`]
  );
});

asyncTest("gecersiz tutar ve bilinmeyen ogrenci reddedilir", async () => {
  const student = makeStudent();
  const store = freshStore([student]);

  await assert.rejects(
    () => store.recordPayment({ studentId: student.id, amount: 0, method: "Nakit" }),
    /sıfırdan büyük/
  );
  await assert.rejects(
    () => store.recordPayment({ studentId: "yok", amount: 100, method: "Nakit" }),
    /bulunamadı/
  );
});

asyncTest("makbuz ogrenciye id ile baglanir (ayni adli ogrenciler karismasin)", async () => {
  const a = { ...makeStudent(), id: "stu_a", name: "Ali Yilmaz" };
  const b = { ...makeStudent(), id: "stu_b", name: "Ali Yilmaz" };
  const store = freshStore([a, b]);

  const { receipt } = await store.recordPayment({ studentId: "stu_b", amount: 10000, method: "Nakit" });

  assert.equal(receipt.studentId, "stu_b", "makbuz dogru ogrenciye baglanmali");
  assert.equal(receipt.studentName, "Ali Yilmaz", "kesildigi andaki ad da saklanmali");
});

asyncTest("ogrenci ekleme, guncelleme ve silme depoda kalici olur", async () => {
  const store = freshStore([]);
  const student = makeStudent();

  let out = await store.saveStudent(student);
  assert.equal(out.students.length, 1);

  out = await store.saveStudent({ ...student, name: "Yeni Ad" });
  assert.equal(out.students.length, 1, "ayni id ikinci kayit acmamali");
  assert.equal(out.students[0].name, "Yeni Ad");

  out = await store.removeStudent(student.id);
  assert.equal(out.students.length, 0);

  // localStorage'a gercekten yazildi mi
  assert.equal(JSON.parse(memory[DataStore.STORAGE_KEY]).length, 0);
});

asyncTest("Excel ice aktarimi mevcut kayitlarin ustune ekler", async () => {
  const store = freshStore([makeStudent()]);
  const { students } = await store.addStudents([{ ...makeStudent(), id: "stu_2", name: "Ada" }]);
  assert.equal(students.length, 2);
  assert.equal(students[0].name, "Ada", "yeni kayitlar basa gelmeli");
});

asyncTest("replaceAll yedekten geri yuklemede her seyi degistirir", async () => {
  const store = freshStore([makeStudent()], [{ id: "r1", number: "MKB-2020-0001" }]);
  const { students, receipts } = await store.replaceAll({ students: [], receipts: [] });
  assert.equal(students.length, 0);
  assert.equal(receipts.length, 0);
  assert.equal(JSON.parse(memory[DataStore.RECEIPT_KEY]).length, 0);
});

asyncTest("snapshot geri yuklenebilir yedek bicimi uretir", async () => {
  const store = freshStore([makeStudent()]);
  const data = JSON.parse(store.snapshot());
  assert.equal(data.format, DataStore.BACKUP_FORMAT);
  assert.equal(data.version, DataStore.BACKUP_VERSION);
  assert.equal(data.students.length, 1);
  assert.ok(Array.isArray(data.receipts));
  assert.ok(data.createdAt);
});

asyncTest("her yazmadan sonra otomatik yedek tetiklenir", async () => {
  for (const key of Object.keys(memory)) delete memory[key];
  memory[DataStore.STORAGE_KEY] = JSON.stringify([makeStudent()]);
  memory[DataStore.RECEIPT_KEY] = JSON.stringify([]);

  let calls = 0;
  let lastSnapshot = null;
  const store = DataStore.createLocalStore({
    core,
    onPersist: (getSnapshot) => {
      calls += 1;
      lastSnapshot = getSnapshot();
    },
  });

  await store.recordPayment({ studentId: "stu_1", amount: 1000, method: "Nakit" });
  assert.equal(calls, 1, "odeme sonrasi yedek tetiklenmeli");
  assert.equal(JSON.parse(lastSnapshot).receipts.length, 1, "yedek guncel veriyi icermeli");

  await store.removeStudent("stu_1");
  assert.equal(calls, 2, "silme sonrasi da tetiklenmeli");
});

asyncTest("engel sebepleri kullaniciya AYNI mesajla, farkli kodla gosteriliyor", async () => {
  const gates = ["offline", "disabled", "inactive"].map((reason) => DataStore.resolveGate({ reason }));

  assert.deepEqual(
    gates.map((g) => g.code),
    [1, 2, 3],
    "her sebebin kendi kodu olmali"
  );
  assert.equal(new Set(gates.map((g) => g.title)).size, 1, "baslik hepsinde ayni olmali");
  gates.forEach((g) => {
    assert.equal(g.title, "Bağlantı yok");
    assert.ok(!/kapat|yönetici tarafından|pasif|yetki/i.test(g.title), "baslik sebebi ele vermemeli");
    assert.match(g.detail, new RegExp(`Kod ${g.code}`), "detayda kod bulunmali");
  });
});

asyncTest("engel yoksa kapi acik", async () => {
  assert.equal(DataStore.resolveGate({ ok: true }), null);
  assert.equal(DataStore.resolveGate({ needsLogin: true }), null, "giris gerekmesi bir engel degil");
  assert.equal(DataStore.resolveGate(null), null);
  assert.equal(DataStore.resolveGate({ reason: "bilinmeyen" }), null);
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
