const AppCore = (() => {
  const monthNames = [
    "Ocak",
    "Şubat",
    "Mart",
    "Nisan",
    "Mayıs",
    "Haziran",
    "Temmuz",
    "Ağustos",
    "Eylül",
    "Ekim",
    "Kasım",
    "Aralık",
  ];

  function uid(prefix) {
    return `${prefix}_${Date.now()}_${Math.random().toString(16).slice(2)}`;
  }

  function buildInstallments(totalFee, startMonth, count, baseYear = new Date().getFullYear()) {
    const total = Number(totalFee);
    const installmentCount = Number(count);
    const base = Math.floor(total / installmentCount);
    let remainder = total - base * installmentCount;

    return Array.from({ length: installmentCount }, (_, index) => {
      const rawMonth = Number(startMonth) + index;
      const monthIndex = rawMonth % 12;
      const dueYear = baseYear + Math.floor(rawMonth / 12);
      const amount = base + (remainder > 0 ? 1 : 0);
      remainder -= 1;
      return {
        id: uid("ins"),
        monthIndex,
        dueYear,
        month: monthNames[monthIndex],
        amount,
        paidAmount: 0,
        paidAt: null,
        method: null,
        note: "",
      };
    });
  }

  function installmentRemaining(item) {
    return Math.max(Number(item.amount || 0) - Number(item.paidAmount || 0), 0);
  }

  function studentTotals(student) {
    const installments = Array.isArray(student.installments) ? student.installments : [];
    const paid = installments.reduce((sum, item) => sum + Number(item.paidAmount || 0), 0);
    const total = Number(student.totalFee || 0);
    return { total, paid, remaining: Math.max(total - paid, 0) };
  }

  function unpaidInstallments(student) {
    return (student.installments || [])
      .filter((item) => Number(item.paidAmount || 0) < Number(item.amount || 0))
      .sort((a, b) => Number(a.dueYear) * 12 + Number(a.monthIndex) - (Number(b.dueYear) * 12 + Number(b.monthIndex)));
  }

  function installmentStatus(item, now = new Date()) {
    if (Number(item.paidAmount || 0) >= Number(item.amount || 0)) return "paid";
    const dueMonthStart = new Date(Number(item.dueYear), Number(item.monthIndex), 1);
    const currentMonthStart = new Date(now.getFullYear(), now.getMonth(), 1);
    if (dueMonthStart < currentMonthStart) return "overdue";
    return "open";
  }

  function studentStatus(student, now = new Date()) {
    const totals = studentTotals(student);
    if (totals.remaining === 0) return "paid";
    if ((student.installments || []).some((ins) => installmentStatus(ins, now) === "overdue")) return "overdue";
    return "open";
  }

  function installmentLabel(item) {
    return `${item.month} ${item.dueYear}`;
  }

  function buildPaymentDistribution(student, amount) {
    let remainingPayment = Number(amount);
    const lines = [];

    for (const item of unpaidInstallments(student)) {
      if (remainingPayment <= 0) break;
      const amountForInstallment = Math.min(installmentRemaining(item), remainingPayment);
      if (amountForInstallment > 0) {
        lines.push({ item, amount: amountForInstallment });
        remainingPayment -= amountForInstallment;
      }
    }

    return lines;
  }

  function fileSafeName(value) {
    return String(value)
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "")
      .replace(/[^a-zA-Z0-9_-]+/g, "-")
      .replace(/-+/g, "-")
      .replace(/^-+|-+$/g, "");
}

  function receiptFileBase(receipt) {
    return fileSafeName(`${receipt.studentName}-${receipt.period || `${receipt.month}-${receipt.dueYear || ""}`}`).toLocaleLowerCase("tr-TR");
  }

  function nextReceiptNumber(receipts, date = new Date()) {
    const prefix = `MKB-${date.getFullYear()}-`;
    const last = receipts.reduce((max, receipt) => {
      const number = String(receipt.number || "");
      if (!number.startsWith(prefix)) return max;
      const sequence = Number(number.slice(prefix.length));
      return Number.isFinite(sequence) && sequence > max ? sequence : max;
    }, 0);
    return `${prefix}${String(last + 1).padStart(4, "0")}`;
  }

  function createMockData(baseYear = new Date().getFullYear()) {
    const students = [
      {
        id: uid("stu"),
        name: "Deniz Arslan",
        motherName: "Selin Arslan",
        motherPhone: "0532 111 22 33",
        fatherName: "Mert Arslan",
        fatherPhone: "0533 111 22 33",
        totalFee: 180000,
        startMonth: 8,
        installments: buildInstallments(180000, 8, 9, baseYear),
      },
      {
        id: uid("stu"),
        name: "Ada Yılmaz",
        motherName: "Ece Yılmaz",
        motherPhone: "0542 222 33 44",
        fatherName: "Kerem Yılmaz",
        fatherPhone: "0535 222 33 44",
        totalFee: 150000,
        startMonth: 9,
        installments: buildInstallments(150000, 9, 6, baseYear),
      },
      {
        id: uid("stu"),
        name: "Ege Demir",
        motherName: "İpek Demir",
        motherPhone: "0530 333 44 55",
        fatherName: "Can Demir",
        fatherPhone: "0531 333 44 55",
        totalFee: 120000,
        startMonth: 7,
        installments: buildInstallments(120000, 7, 4, baseYear),
      },
    ];

    students[0].installments[0].paidAmount = students[0].installments[0].amount;
    students[0].installments[0].paidAt = "01.09.2026";
    students[2].installments.forEach((item) => {
      item.paidAmount = item.amount;
      item.paidAt = "01.09.2026";
    });

    return {
      students,
      receipts: [
        {
          id: uid("rec"),
          number: `MKB-${baseYear}-0001`,
          studentName: students[0].name,
          month: students[0].installments[0].month,
          dueYear: students[0].installments[0].dueYear,
          period: installmentLabel(students[0].installments[0]),
          amount: students[0].installments[0].amount,
          method: "Havale/EFT",
          note: "Mock ödeme",
          date: "01.09.2026",
          lineItems: [
            {
              month: students[0].installments[0].month,
              dueYear: students[0].installments[0].dueYear,
              amount: students[0].installments[0].amount,
            },
          ],
        },
      ],
    };
  }

  return {
    uid,
    monthNames,
    buildInstallments,
    installmentRemaining,
    studentTotals,
    unpaidInstallments,
    installmentStatus,
    studentStatus,
    installmentLabel,
    buildPaymentDistribution,
    fileSafeName,
    receiptFileBase,
    nextReceiptNumber,
    createMockData,
  };
})();

if (typeof window !== "undefined") {
  window.AppCore = AppCore;
}

if (typeof module !== "undefined") {
  module.exports = AppCore;
}
