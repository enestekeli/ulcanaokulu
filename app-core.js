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

  const studentImportHeaders = [
    "Öğrenci Adı",
    "Anne Adı",
    "Anne Telefon",
    "Baba Adı",
    "Baba Telefon",
    "Toplam Tutar",
    "Kırtasiye Tutarı",
    "İlk Taksit Ayı",
    "Taksit Sayısı",
  ];

  // Kimlikler UUID: Supabase tablolarindaki uuid sutunlariyla uyumlu olmali.
  // prefix imzada kaliyor ki cagri yerleri okunur kalsin, degere girmiyor.
  function uid(prefix) {
    if (typeof crypto !== "undefined" && typeof crypto.randomUUID === "function") {
      return crypto.randomUUID();
    }
    // Eski ortamlar icin v4 bicimli yedek uretici.
    return "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx".replace(/[xy]/g, (char) => {
      const rand = (Math.random() * 16) | 0;
      const value = char === "x" ? rand : (rand & 0x3) | 0x8;
      return value.toString(16);
    });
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
        type: "tuition",
        paidAmount: 0,
        paidAt: null,
        method: null,
        note: "",
      };
    });
  }

  function buildStationeryInstallment(amount, startMonth, baseYear = new Date().getFullYear()) {
    const value = Number(amount || 0);
    if (!(value > 0)) return null;
    const monthIndex = Number(startMonth);
    return {
      id: uid("ins"),
      monthIndex,
      dueYear: baseYear,
      month: monthNames[monthIndex],
      amount: value,
      type: "stationery",
      paidAmount: 0,
      paidAt: null,
      method: null,
      note: "",
    };
  }

  function installmentRemaining(item) {
    return Math.max(Number(item.amount || 0) - Number(item.paidAmount || 0), 0);
  }

  function studentTotals(student) {
    const installments = Array.isArray(student.installments) ? student.installments : [];
    const paid = installments.reduce((sum, item) => sum + Number(item.paidAmount || 0), 0);
    const total = installments.length
      ? installments.reduce((sum, item) => sum + Number(item.amount || 0), 0)
      : Number(student.totalFee || 0) + Number(student.stationeryFee || 0);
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
    if (item.type === "stationery") return `Kırtasiye - ${item.month} ${item.dueYear}`;
    return `${item.month} ${item.dueYear}`;
  }

  function parseLocalDate(value) {
    if (!value) return null;
    if (value instanceof Date && !Number.isNaN(value.getTime())) {
      return new Date(value.getFullYear(), value.getMonth(), value.getDate());
    }

    const raw = String(value).trim();
    let match = raw.match(/^(\d{4})-(\d{2})-(\d{2})$/);
    if (match) return new Date(Number(match[1]), Number(match[2]) - 1, Number(match[3]));

    match = raw.match(/^(\d{1,2})\.(\d{1,2})\.(\d{4})$/);
    if (match) return new Date(Number(match[3]), Number(match[2]) - 1, Number(match[1]));

    const parsed = new Date(raw);
    if (Number.isNaN(parsed.getTime())) return null;
    return new Date(parsed.getFullYear(), parsed.getMonth(), parsed.getDate());
  }

  function localDateKey(value) {
    const date = parseLocalDate(value);
    if (!date) return "";
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, "0");
    const day = String(date.getDate()).padStart(2, "0");
    return `${year}-${month}-${day}`;
  }

  function localDateLabel(value) {
    const date = parseLocalDate(value);
    return date ? date.toLocaleDateString("tr-TR") : "";
  }

  function normalizeText(value) {
    return String(value ?? "")
      .trim()
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "")
      .toLocaleLowerCase("tr-TR");
  }

  function monthIndexFromInput(value) {
    if (typeof value === "number" && Number.isFinite(value)) {
      if (value >= 1 && value <= 12) return value - 1;
      if (value >= 0 && value <= 11) return value;
    }

    const text = normalizeText(value);
    if (!text) return null;

    const numeric = Number(text.replace(",", "."));
    if (Number.isFinite(numeric)) return monthIndexFromInput(numeric);

    const index = monthNames.findIndex((month) => normalizeText(month) === text);
    return index >= 0 ? index : null;
  }

  function parseMoney(value) {
    if (typeof value === "number" && Number.isFinite(value)) return Math.round(value);

    const raw = String(value ?? "").trim();
    if (!raw) return NaN;

    const cleaned = raw
      .replace(/[^\d,.-]/g, "")
      .replace(/\.(?=\d{3}(\D|$))/g, "")
      .replace(",", ".");
    return Math.round(Number(cleaned));
  }

  function pickField(row, names) {
    for (const name of names) {
      if (row[name] !== undefined && row[name] !== null && String(row[name]).trim() !== "") return row[name];
    }

    const entries = Object.entries(row);
    for (const name of names) {
      const normalizedName = normalizeText(name);
      const found = entries.find(([key, value]) => normalizeText(key) === normalizedName && String(value ?? "").trim() !== "");
      if (found) return found[1];
    }

    return "";
  }

  function normalizeStudentImportRows(rows, baseYear = new Date().getFullYear()) {
    const students = [];
    const errors = [];

    (rows || []).forEach((row, index) => {
      const rowNumber = row.__rowNumber || index + 2;
      const name = String(pickField(row, ["Öğrenci Adı", "Ogrenci Adi", "Öğrenci", "Ogrenci", "Ad Soyad", "Adı Soyadı", "name"])).trim();
      const motherName = String(pickField(row, ["Anne Adı", "Anne", "Anne Adi", "motherName"])).trim();
      const motherPhone = String(pickField(row, ["Anne Telefon", "Anne Tel", "Anne Numarası", "motherPhone"])).trim();
      const fatherName = String(pickField(row, ["Baba Adı", "Baba", "Baba Adi", "fatherName"])).trim();
      const fatherPhone = String(pickField(row, ["Baba Telefon", "Baba Tel", "Baba Numarası", "fatherPhone"])).trim();
      const rawTotalFee = pickField(row, ["Toplam Tutar", "Toplam", "Yıllık Ücret", "Yillik Ucret", "Ücret", "Ucret", "totalFee"]);
      const rawStationeryFee = pickField(row, ["Kırtasiye Tutarı", "Kirtasiye Tutari", "Kırtasiye", "Kirtasiye", "stationeryFee"]);
      const rawStartMonth = pickField(row, ["İlk Taksit Ayı", "Ilk Taksit Ayi", "Başlangıç Ayı", "Baslangic Ayi", "startMonth"]);
      const rawInstallmentCount = pickField(row, ["Taksit Sayısı", "Taksit Sayisi", "Taksit", "installmentCount"]);
      const totalFee = parseMoney(rawTotalFee);
      const stationeryFee = String(rawStationeryFee ?? "").trim() === "" ? 0 : parseMoney(rawStationeryFee);
      const startMonth = monthIndexFromInput(rawStartMonth);
      const installmentCount = Number(rawInstallmentCount);

      if (
        !name &&
        !motherName &&
        !motherPhone &&
        !fatherName &&
        !fatherPhone &&
        String(rawTotalFee ?? "").trim() === "" &&
        String(rawStationeryFee ?? "").trim() === "" &&
        String(rawStartMonth ?? "").trim() === "" &&
        String(rawInstallmentCount ?? "").trim() === ""
      ) {
        return;
      }

      const rowErrors = [];
      if (!name) rowErrors.push("öğrenci adı boş");
      if (!Number.isFinite(totalFee) || totalFee <= 0) rowErrors.push("toplam tutar geçersiz");
      if (!Number.isFinite(stationeryFee) || stationeryFee < 0) rowErrors.push("kırtasiye tutarı geçersiz");
      if (startMonth === null) rowErrors.push("ilk taksit ayı geçersiz");
      if (!Number.isInteger(installmentCount) || installmentCount < 1 || installmentCount > 12) rowErrors.push("taksit sayısı 1-12 arasında olmalı");

      if (rowErrors.length) {
        errors.push(`${rowNumber}. satır: ${rowErrors.join(", ")}`);
        return;
      }

      students.push({
        id: uid("stu"),
        name,
        motherName,
        motherPhone,
        fatherName,
        fatherPhone,
        totalFee,
        stationeryFee,
        startMonth,
        installments: [
          ...buildInstallments(totalFee, startMonth, installmentCount, baseYear),
          ...(stationeryFee > 0 ? [buildStationeryInstallment(stationeryFee, startMonth, baseYear)] : []),
        ],
      });
    });

    return { students, errors };
  }

  function buildPaymentDistribution(student, amount, startInstallmentId = null) {
    let remainingPayment = Number(amount);
    const lines = [];
    const openInstallments = unpaidInstallments(student);
    const startIndex = startInstallmentId
      ? Math.max(
          openInstallments.findIndex((item) => item.id === startInstallmentId),
          0
        )
      : 0;

    for (const item of openInstallments.slice(startIndex)) {
      if (remainingPayment <= 0) break;
      const amountForInstallment = Math.min(installmentRemaining(item), remainingPayment);
      if (amountForInstallment > 0) {
        lines.push({ item, amount: amountForInstallment });
        remainingPayment -= amountForInstallment;
      }
    }

    return lines;
  }

  function rebalanceInstallmentsAfterPayment(student, startInstallmentId = null) {
    const installments = [...(student.installments || [])].sort(
      (a, b) => Number(a.dueYear) * 12 + Number(a.monthIndex) - (Number(b.dueYear) * 12 + Number(b.monthIndex))
    );
    if (!installments.length) return;

    const startIndex = startInstallmentId
      ? Math.max(
          installments.findIndex((item) => item.id === startInstallmentId),
          0
        )
      : 0;

    installments.forEach((item) => {
      const paidAmount = Number(item.paidAmount || 0);
      if (paidAmount > Number(item.amount || 0)) item.amount = paidAmount;
    });

    let adjustable = installments
      .slice(startIndex)
      .filter((item) => item.type !== "stationery" && Number(item.paidAmount || 0) < Number(item.amount || 0));

    // Odeme alinan ay, odenen tutarla kapanir; eksik kalan kisim sonraki acik
    // aylara bolunur (fazla odemenin simetrigi). Onceden bu ay da yeniden
    // bolmeye katiliyor ve odenen tutarin ustune bir taksitlik pay daha
    // aliyordu: 10.000'lik aya 9.000 odeyince ay 18.100 gorunuyordu.
    // Sonrasinda acik ay yoksa eksik kisim kaybolmasin diye ay acik kalir.
    const start = startInstallmentId ? installments.find((item) => item.id === startInstallmentId) : null;
    if (start && start.type !== "stationery" && Number(start.paidAmount || 0) > 0) {
      const later = adjustable.filter((item) => item !== start);
      if (later.length && later.length < adjustable.length) {
        start.amount = Number(start.paidAmount || 0);
        adjustable = later;
      }
    }
    if (!adjustable.length) return;

    const adjustableSet = new Set(adjustable);
    const fixedTotal = installments
      .filter((item) => item.type !== "stationery" && !adjustableSet.has(item))
      .reduce((sum, item) => sum + Number(item.amount || 0), 0);
    const targetTotal = Math.max(Number(student.totalFee || 0) - fixedTotal, 0);
    const paidMinimum = adjustable.reduce((sum, item) => sum + Number(item.paidAmount || 0), 0);
    let remainingDraft = Math.max(targetTotal - paidMinimum, 0);
    const base = Math.floor(remainingDraft / adjustable.length);
    let remainder = remainingDraft - base * adjustable.length;

    adjustable.forEach((item) => {
      const paidAmount = Number(item.paidAmount || 0);
      item.amount = paidAmount + base + (remainder > 0 ? 1 : 0);
      remainder -= 1;
    });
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

  function parseMoneyInput(value) {
    if (typeof value === "number") return Number.isSafeInteger(value) && value >= 0 ? value : NaN;
    const text = String(value ?? "").trim();
    if (!text) return 0;
    if (!/^(?:\d+|\d{1,3}(?:\.\d{3})+)(?:,\d{1,2})?$/.test(text)) return NaN;
    const amount = Number(text.replace(/\./g, "").replace(",", "."));
    return Number.isSafeInteger(amount) ? amount : NaN;
  }

  // Work on a copy: a failed correction must leave the current state intact.
  function reverseReceipt(student, receipt) {
    const draft = JSON.parse(JSON.stringify(student));
    for (const line of receipt.lineItems || []) {
      const item = draft.installments.find(entry => line.installmentId
        ? entry.id === line.installmentId
        : entry.month === line.month && Number(entry.dueYear) === Number(line.dueYear)
          && (entry.type || "tuition") === (line.type || "tuition"));
      if (!item || Number(item.paidAmount) < Number(line.amount)) throw new Error("Tahsilatın taksit eşleşmesi bulunamadı. Listeyi yenileyin.");
      item.paidAmount = Math.round((Number(item.paidAmount) - Number(line.amount)) * 100) / 100;
      if (!item.paidAmount) { item.paidAt = null; item.method = null; item.note = ""; }
    }
    if (!receipt.lineItems?.length) throw new Error("Tahsilatın taksit bilgileri eksik.");
    return draft;
  }

  return {
    parseMoney: parseMoneyInput,
    reverseReceipt,
    uid,
    monthNames,
    studentImportHeaders,
    buildInstallments,
    buildStationeryInstallment,
    installmentRemaining,
    studentTotals,
    unpaidInstallments,
    installmentStatus,
    studentStatus,
    installmentLabel,
    parseLocalDate,
    localDateKey,
    localDateLabel,
    monthIndexFromInput,
    normalizeStudentImportRows,
    buildPaymentDistribution,
    rebalanceInstallmentsAfterPayment,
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
