const assert = require("node:assert/strict");
const {
  buildInstallments,
  buildPaymentDistribution,
  createMockData,
  installmentRemaining,
  installmentStatus,
  nextReceiptNumber,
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

test("kalan tutar negatif olmaz", () => {
  const item = { amount: 10000, paidAmount: 12000 };
  assert.equal(installmentRemaining(item), 0);
});
