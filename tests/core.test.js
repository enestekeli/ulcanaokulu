const assert = require("node:assert/strict");

for (const [input, expected] of [["95.560",95560],["96.000",96000],["95560",95560],["1.234.567",1234567],["95.560,00",95560],["",0]]) {
  assert.equal(require('../app-core').parseMoney(input), expected);
}
for (const input of ["95.6", "95.560,50", "-100", "1e5", "12.34.567", "abc"]) {
  assert.ok(Number.isNaN(require('../app-core').parseMoney(input)), input);
}
const {
  buildInstallments,
  buildPaymentDistribution,
  buildStationeryInstallment,
  createMockData,
  installmentRemaining,
  installmentStatus,
  localDateKey,
  localDateLabel,
  monthIndexFromInput,
  nextReceiptNumber,
  normalizeStudentImportRows,
  rebalanceInstallmentsAfterPayment,
  receiptFileBase,
  studentStatus,
  studentTotals,
  unpaidInstallments,
} = require("../app-core");

function test(name, fn) {
  try {
    fn();
    console.log(`PASS ${name}`);
  } catch (error) {
    console.error(`FAIL ${name}`);
    throw error;
  }
}

test("taksit tutarlari toplam tutara esit bolunur", () => {
  const installments = buildInstallments(100000, 8, 3, 2026);
  assert.equal(installments.length, 3);
  assert.equal(installments.reduce((sum, item) => sum + item.amount, 0), 100000);
  assert.deepEqual(
    installments.map((item) => `${item.month} ${item.dueYear}`),
    ["Eylül 2026", "Ekim 2026", "Kasım 2026"]
  );
});

test("vade ayi bitmeden gecikme sayilmaz", () => {
  const september = buildInstallments(10000, 8, 1, 2026)[0];
  assert.equal(installmentStatus(september, new Date(2026, 8, 15)), "open");
  assert.equal(installmentStatus(september, new Date(2026, 9, 1)), "overdue");
});

test("ogrenci durumu tamamlanan acik ve geciken olarak ayrilir", () => {
  const paid = { totalFee: 10000, installments: buildInstallments(10000, 8, 1, 2026) };
  paid.installments[0].paidAmount = paid.installments[0].amount;
  assert.equal(studentStatus(paid, new Date(2026, 8, 15)), "paid");

  const open = { totalFee: 10000, installments: buildInstallments(10000, 8, 1, 2026) };
  assert.equal(studentStatus(open, new Date(2026, 8, 15)), "open");
  assert.equal(studentStatus(open, new Date(2026, 9, 1)), "overdue");
});

test("toplu odeme en eski acik taksitten baslayarak dagilir", () => {
  const student = { totalFee: 90000, installments: buildInstallments(90000, 8, 3, 2026) };
  student.installments[0].paidAmount = 10000;
  const distribution = buildPaymentDistribution(student, 50000);
  assert.equal(distribution.length, 2);
  assert.equal(distribution[0].item.month, "Eylül");
  assert.equal(distribution[0].amount, 20000);
  assert.equal(distribution[1].item.month, "Ekim");
  assert.equal(distribution[1].amount, 30000);
});

test("tek odeme fazla tutari tek ayda tutup kalani sonraki aylara boler", () => {
  const student = { totalFee: 70000, installments: buildInstallments(70000, 8, 7, 2026) };
  student.installments[0].paidAmount = 20000;
  student.installments[0].amount = 20000;
  rebalanceInstallmentsAfterPayment(student, student.installments[0].id);

  assert.equal(student.installments[0].amount, 20000);
  assert.equal(student.installments[0].paidAmount, 20000);
  assert.equal(student.installments.slice(1).reduce((sum, item) => sum + item.amount, 0), 50000);
  assert.deepEqual(
    student.installments.slice(1).map((item) => item.amount),
    [8334, 8334, 8333, 8333, 8333, 8333]
  );
});

test("tek odeme kismi tutari tek ayda tutup kalan bakiyeyi acik aylara boler", () => {
  const student = { totalFee: 70000, installments: buildInstallments(70000, 8, 7, 2026) };
  student.installments[0].paidAmount = 1000;
  rebalanceInstallmentsAfterPayment(student, student.installments[0].id);

  assert.equal(student.installments[0].paidAmount, 1000);
  assert.equal(student.installments[0].amount, 1000, "odeme alinan ay odenen tutarla kapanmali");
  assert.equal(installmentStatus(student.installments[0]), "paid");
  assert.equal(student.installments.reduce((sum, item) => sum + item.amount, 0), 70000);
  assert.equal(studentTotals(student).remaining, 69000);
  assert.deepEqual(student.installments.slice(1).map((item) => item.amount), [11500, 11500, 11500, 11500, 11500, 11500]);
});

test("10.000'lik aya 9.000 odenince ay kapanir, eksik 1.000 sonraki aylara bolunur", () => {
  const student = { totalFee: 100000, installments: buildInstallments(100000, 8, 10, 2026) };
  student.installments[0].paidAmount = 9000;
  rebalanceInstallmentsAfterPayment(student, student.installments[0].id);

  assert.equal(student.installments[0].amount, 9000, "Eylul 18.100'e sismemeli");
  assert.equal(installmentRemaining(student.installments[0]), 0);
  assert.deepEqual(student.installments.slice(1).map((item) => item.amount), [10112, 10111, 10111, 10111, 10111, 10111, 10111, 10111, 10111]);
  assert.equal(studentTotals(student).total, 100000);
  assert.equal(studentTotals(student).remaining, 91000);
});

test("son taksite eksik odeme yapilinca kalan kaybolmaz, ay acik kalir", () => {
  const student = { totalFee: 30000, installments: buildInstallments(30000, 8, 3, 2026) };
  student.installments[0].paidAmount = 10000;
  student.installments[1].paidAmount = 10000;
  student.installments[2].paidAmount = 9000;
  rebalanceInstallmentsAfterPayment(student, student.installments[2].id);

  assert.equal(student.installments[2].amount, 10000);
  assert.equal(installmentRemaining(student.installments[2]), 1000);
  assert.equal(studentTotals(student).remaining, 1000);
});

test("aradaki ay odenmisse eksik kisim yalnizca sonraki acik aylara gider", () => {
  const student = { totalFee: 40000, installments: buildInstallments(40000, 8, 4, 2026) };
  student.installments[1].paidAmount = 10000; // Ekim onceden tam odenmis
  student.installments[0].paidAmount = 7000;
  rebalanceInstallmentsAfterPayment(student, student.installments[0].id);

  assert.deepEqual(student.installments.map((item) => item.amount), [7000, 10000, 11500, 11500]);
  assert.equal(studentTotals(student).total, 40000);
});

test("kirtasiye taksiti toplam alacaga dahil edilir", () => {
  const stationery = buildStationeryInstallment(5000, 8, 2026);
  const student = { totalFee: 70000, stationeryFee: 5000, installments: [...buildInstallments(70000, 8, 7, 2026), stationery] };
  assert.equal(studentTotals(student).total, 75000);
  assert.equal(unpaidInstallments(student).length, 8);
});

test("egitim taksiti yeniden bolunurken kirtasiye tutari sabit kalir", () => {
  const stationery = buildStationeryInstallment(5000, 8, 2026);
  const student = { totalFee: 70000, stationeryFee: 5000, installments: [...buildInstallments(70000, 8, 7, 2026), stationery] };
  student.installments[0].paidAmount = 12000;
  student.installments[0].amount = 12000;
  rebalanceInstallmentsAfterPayment(student, student.installments[0].id);

  assert.equal(stationery.amount, 5000);
  assert.equal(student.installments.filter((item) => item.type !== "stationery").reduce((sum, item) => sum + item.amount, 0), 70000);
  assert.equal(studentTotals(student).total, 75000);
});

test("mock veri tamamlanan borclu ve makbuzlu kayit uretir", () => {
  const mock = createMockData(2026);
  assert.equal(mock.students.length, 3);
  assert.equal(mock.receipts.length, 1);
  assert.ok(mock.students.some((student) => studentTotals(student).remaining === 0));
  assert.ok(mock.students.some((student) => unpaidInstallments(student).length > 0));
});

test("makbuz sirasi yila gore devam eder", () => {
  const receipts = [{ number: "MKB-2026-0007" }, { number: "MKB-2025-0020" }];
  assert.equal(nextReceiptNumber(receipts, new Date(2026, 8, 3)), "MKB-2026-0008");
});

test("makbuz dosya adi isim ve donemden uretilir", () => {
  const base = receiptFileBase({
    studentName: "Deniz Arslan",
    period: "Eylül 2026 - Ekim 2026",
  });
  assert.equal(base, "deniz-arslan-eylul-2026-ekim-2026");
});

test("yerel tarih anahtari iso ve turkce tarihi eslestirir", () => {
  assert.equal(localDateKey("2026-09-04"), "2026-09-04");
  assert.equal(localDateKey("04.09.2026"), "2026-09-04");
  assert.equal(localDateLabel("2026-09-04"), "04.09.2026");
});

test("kalan tutar negatif olmaz", () => {
  const item = { amount: 10000, paidAmount: 12000 };
  assert.equal(installmentRemaining(item), 0);
});

test("excel ay metni ve numarasi taksit ayina cevrilir", () => {
  assert.equal(monthIndexFromInput("Eylül"), 8);
  assert.equal(monthIndexFromInput("9"), 8);
  assert.equal(monthIndexFromInput(12), 11);
});

test("excel ogrenci satirlari dogrulanip taksit plani uretir", () => {
  const result = normalizeStudentImportRows(
    [
      {
        __rowNumber: 5,
        "Öğrenci Adı": "Mina Kaya",
        "Anne Adı": "Aylin Kaya",
        "Anne Telefon": "0532 000 11 22",
        "Baba Adı": "Emre Kaya",
        "Baba Telefon": "0533 000 11 22",
        "Toplam Tutar": "180.000 TL",
        "Kırtasiye Tutarı": "5.000 TL",
        "İlk Taksit Ayı": "Eylül",
        "Taksit Sayısı": 9,
      },
    ],
    2026
  );

  assert.deepEqual(result.errors, []);
  assert.equal(result.students.length, 1);
  assert.equal(result.students[0].totalFee, 180000);
  assert.equal(result.students[0].stationeryFee, 5000);
  assert.equal(result.students[0].installments.length, 10);
  assert.equal(result.students[0].installments.filter((item) => item.type === "stationery").length, 1);
  assert.equal(result.students[0].installments[0].month, "Eylül");
});

test("excel hatali satirlar yuklemeyi durduracak mesaj uretir", () => {
  const result = normalizeStudentImportRows(
    [
      {
        __rowNumber: 6,
        "Öğrenci Adı": "",
        "Toplam Tutar": "",
        "İlk Taksit Ayı": "Yanlış",
        "Taksit Sayısı": 20,
      },
    ],
    2026
  );

  assert.equal(result.students.length, 0);
  assert.equal(result.errors.length, 1);
  assert.match(result.errors[0], /6\. satır/);
});
