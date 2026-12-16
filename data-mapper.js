// Veritabani satirlari <-> uygulama nesneleri donusumu.
//
// Saf mantik: ag baglantisi, Supabase istemcisi veya DOM bilmiyor. Bu sayede
// canli DB olmadan test edilebiliyor. SupabaseStore yalnizca sorgulari atip
// sonuclari buradan geciriyor.
//
// Iki yon var:
//   fromDatabase(...)      DB satirlari -> { students, receipts }
//   toStudentRow / toInstallmentRows / toPaymentPayload   uygulama -> DB
const DataMapper = (() => {
  function resolveCore(core) {
    const api = core || (typeof window !== "undefined" ? window.AppCore : null);
    if (!api) throw new Error("DataMapper: AppCore bulunamadi");
    return api;
  }

  function push(map, key, value) {
    if (!map.has(key)) map.set(key, []);
    map.get(key).push(value);
  }

  // Vade sirasi: yil * 12 + ay. Siralama ve karsilastirmalarda tek olcut.
  function dueKey(item) {
    return Number(item.dueYear) * 12 + Number(item.monthIndex);
  }

  // Egitim taksitleri vade sirasinda, kirtasiye en sonda. Uygulamanin
  // buildInstallments + buildStationeryInstallment sirasiyla ayni.
  function sortInstallments(items) {
    const tuition = items.filter((item) => item.type !== "stationery").sort((a, b) => dueKey(a) - dueKey(b));
    const stationery = items.filter((item) => item.type === "stationery").sort((a, b) => dueKey(a) - dueKey(b));
    return [...tuition, ...stationery];
  }

  function normalizeType(value) {
    return value === "stationery" ? "stationery" : "tuition";
  }

  function resolveRowIsVinov(row) {
    if (!row) return false;
    if (typeof row.is_vinov === "boolean") return row.is_vinov;
    if (typeof row.isVinov === "boolean") return row.isVinov;
    if (typeof row.vinov === "boolean") return row.vinov;
    const raw = String(row.is_vinov ?? row.isVinov ?? row.vinov ?? "")
      .trim()
      .toLocaleLowerCase("tr-TR");
    return raw === "true" || raw === "1" || raw === "evet";
  }

  // Odemeyi kaydeden personelin ekran etiketi (yalnizca ofis gorur).
  //   admin rolu her zaman:           "kurum"
  //   full_name e-posta ise @ oncesi: "personel@okul.com" -> "personel"
  //   full_name bos ise rol:           "personel"
  //   ayni etiket tekrar ederse kayit sirasina gore 2, 3... eklenir:
  //                                    "personel", "personel2"
  function staffLabels(profiles = []) {
    const labels = new Map();
    const counts = new Map();
    const ordered = (profiles || [])
      .filter((profile) => profile && profile.id)
      .sort(
        (a, b) =>
          String(a.created_at || "").localeCompare(String(b.created_at || "")) ||
          String(a.id).localeCompare(String(b.id))
      );
    for (const profile of ordered) {
      const raw = String(profile.full_name || "").trim();
      const base = profile.role === "admin"
        ? "kurum"
        : (raw.includes("@") ? raw.split("@")[0].trim() : raw) || String(profile.role || "personel");
      const n = (counts.get(base) || 0) + 1;
      counts.set(base, n);
      labels.set(profile.id, n > 1 ? `${base}${n}` : base);
    }
    return labels;
  }

  // -------------------------------------------------------------- DB -> app
  //
  // Beklenen girdi (Supabase'den geldigi haliyle):
  //   students        public.students satirlari
  //   installments    public.installments satirlari (amount yeterli)
  //   payments        public.payments satirlari (iptal edilenler dahil)
  //   paymentLines    public.payment_lines satirlari
  //   profiles        public.profiles satirlari (RLS: admin tumunu, personel
  //                   yalnizca kendini gorur; makbuzda "kim aldi" etiketi icin)
  //   schools         public.schools satirlari (opsiyonel okul adlari)
  function fromDatabase(
    { students = [], installments = [], payments = [], paymentLines = [], profiles = [], schools = [] } = {},
    core
  ) {
    const api = resolveCore(core);
    const staffByUser = staffLabels(profiles);

    const schoolNameById = new Map(
      (schools || [])
        .filter((school) => school && school.id != null)
        .map((school) => [Number(school.id), school.name || `Okul ${school.id}`])
    );

    // Iptal edilen odemeler ne bakiyeye ne makbuz listesine girer.
    const livePayments = payments.filter((row) => !row.voided_at);
    const paymentById = new Map(livePayments.map((row) => [row.id, row]));

    const linesByInstallment = new Map();
    const linesByPayment = new Map();
    for (const line of paymentLines) {
      const payment = paymentById.get(line.payment_id);
      if (!payment) continue;
      push(linesByInstallment, line.installment_id, { line, payment });
      push(linesByPayment, line.payment_id, line);
    }

    const installmentById = new Map();
    const byStudent = new Map();

    for (const row of installments) {
      const touches = linesByInstallment.get(row.id) || [];
      const paidAmount = touches.reduce((sum, entry) => sum + Number(entry.line.amount || 0), 0);

      // Uygulama taksitin uzerinde SON odemenin tarih/yontem/notunu tutuyor.
      // DB'de bu bilgi payments'ta duruyor, burada turetiliyor.
      const latest = touches
        .slice()
        .sort((a, b) => String(a.payment.created_at || "").localeCompare(String(b.payment.created_at || "")))
        .pop();

      const monthIndex = Number(row.month_index);
      const item = {
        id: row.id,
        monthIndex,
        dueYear: Number(row.due_year),
        month: api.monthNames[monthIndex],
        amount: Number(row.amount || 0),
        type: normalizeType(row.type),
        paidAmount,
        paidAt: latest ? api.localDateLabel(latest.payment.paid_on) : null,
        method: latest ? latest.payment.method : null,
        note: latest ? latest.payment.note || "" : row.note || "",
      };

      installmentById.set(row.id, item);
      push(byStudent, row.student_id, item);
    }

    const appStudents = students
      .filter((row) => !row.archived_at)
      .map((row) => {
        const isVinov = resolveRowIsVinov(row);
        const rawSchoolId = row.school_id ?? row.schoolId ?? null;
        const schoolId = rawSchoolId == null || rawSchoolId === "" ? null : Number(rawSchoolId);
        return {
          id: row.id,
          name: row.name || "",
          version: row.version == null ? null : String(row.version),
          schoolId: Number.isFinite(schoolId) ? schoolId : null,
          schoolName:
            row.school_name ||
            (Number.isFinite(schoolId)
              ? schoolNameById.get(schoolId) || `Okul ${schoolId}`
              : ""),
          motherName: row.mother_name || "",
          motherPhone: row.mother_phone || "",
          fatherName: row.father_name || "",
          fatherPhone: row.father_phone || "",
          totalFee: Number(row.total_fee || 0),
          stationeryFee: Number(row.stationery_fee || 0),
          startMonth: Number(row.start_month || 0),
          isVinov,
          vinov: isVinov,
          installments: sortInstallments(byStudent.get(row.id) || []),
        };
      });

    const nameById = new Map(students.map((row) => [row.id, row.name || ""]));

    const appReceipts = livePayments
      .slice()
      // Uygulama makbuzlari yeniden eskiye siralı bekliyor (unshift davranisi).
      .sort((a, b) => String(b.created_at || "").localeCompare(String(a.created_at || "")))
      .map((payment) => {
        const lines = (linesByPayment.get(payment.id) || [])
          .map((line) => ({ line, item: installmentById.get(line.installment_id) }))
          .filter((entry) => entry.item)
          .sort((a, b) => dueKey(a.item) - dueKey(b.item));

        const first = lines[0]?.item;
        const last = lines[lines.length - 1]?.item;
        const period = !first
          ? ""
          : lines.length === 1
            ? api.installmentLabel(first)
            : `${api.installmentLabel(first)} - ${api.installmentLabel(last)}`;

        return {
          id: payment.id,
          number: payment.receipt_no || "",
          studentId: payment.student_id,
          studentName: nameById.get(payment.student_id) || "",
          month: first ? first.month : "",
          dueYear: first ? first.dueYear : null,
          period,
          amount: Number(payment.amount || 0),
          method: payment.method || "",
          note: payment.note || "",
          date: api.localDateLabel(payment.paid_on),
          createdBy: payment.created_by || null,
          createdByName: staffByUser.get(payment.created_by) || "",
          lineItems: lines.map(({ line, item }) => ({
            installmentId: item.id,
            month: item.month,
            dueYear: item.dueYear,
            type: item.type,
            amount: Number(line.amount || 0),
          })),
        };
      });

    return { students: appStudents, receipts: appReceipts };
  }

  // -------------------------------------------------------------- app -> DB

  function toStudentRow(student) {
    const isVinov = Boolean(student.isVinov ?? student.vinov ?? student.is_vinov);
    const rawSchoolId = student.schoolId ?? student.school_id ?? null;
    const schoolId = rawSchoolId == null || rawSchoolId === "" ? null : Number(rawSchoolId);
    return {
      id: student.id,
      name: String(student.name || "").trim(),
      ...(Number.isFinite(schoolId) ? { school_id: schoolId } : {}),
      mother_name: student.motherName || "",
      mother_phone: student.motherPhone || "",
      father_name: student.fatherName || "",
      father_phone: student.fatherPhone || "",
      total_fee: Number(student.totalFee || 0),
      stationery_fee: Number(student.stationeryFee || 0),
      start_month: Number(student.startMonth || 0),
      is_vinov: isVinov,
    };
  }

  // paidAmount / paidAt / method gonderilmez: bunlar DB'de payment_lines'tan
  // turetiliyor. Iki yerde tutulursa kayar.
  function toInstallmentRows(student) {
    return (student.installments || []).map((item) => ({
      id: item.id,
      student_id: student.id,
      month_index: Number(item.monthIndex),
      due_year: Number(item.dueYear),
      amount: Number(item.amount || 0),
      type: normalizeType(item.type),
    }));
  }

  // record_payment RPC yuku.
  //
  // Dagitim ve yeniden bolme hesabi app-core.js'te (testli) kaliyor; burada
  // ogrencinin bir kopyasi uzerinde uygulanip sonuc DB'ye gonderilecek bicime
  // ceviriliyor. Boylece mantik SQL'de tekrarlanmiyor.
  function toPaymentPayload(student, { installmentId = null, amount, method, note = "", paidOn = null }, core) {
    const api = resolveCore(core);
    const value = Number(amount);
    if (!Number.isFinite(value) || value <= 0) throw new Error("Tutar sıfırdan büyük olmalı");

    const before = new Map((student.installments || []).map((item) => [item.id, Number(item.amount || 0)]));
    const draft = JSON.parse(JSON.stringify(student));

    if (installmentId && !draft.installments.some((entry) => entry.id === installmentId)) {
      throw new Error("Taksit bulunamadı");
    }

    const distribution = api.buildPaymentDistribution(draft, value, installmentId);
    if (!distribution.length) throw new Error("Dağıtılacak açık taksit yok");

    const distributedTotal = distribution.reduce((sum, { amount: share }) => sum + Number(share || 0), 0);
    if (distributedTotal < value) {
      throw new Error("Girilen tutar açık taksit bakiyesini aşıyor.");
    }

    const lines = [];
    distribution.forEach(({ item, amount: share }) => {
      item.paidAmount = Number(item.paidAmount || 0) + share;
      lines.push({ installment_id: item.id, amount: share });
    });

    if (installmentId) {
      const target = draft.installments.find((entry) => entry.id === installmentId);
      if (target && target.type !== "stationery") {
        api.rebalanceInstallmentsAfterPayment(draft, target.id);
      }
    }

    const rebalance = draft.installments
      .filter((item) => before.get(item.id) !== Number(item.amount || 0))
      .map((item) => ({ installment_id: item.id, amount: Number(item.amount || 0) }));

    return {
      p_student_id: student.id,
      p_method: method,
      p_note: note || "",
      p_lines: lines,
      p_rebalance: rebalance,
      ...(paidOn ? { p_paid_on: paidOn } : {}),
    };
  }

  return { fromDatabase, toStudentRow, toInstallmentRows, toPaymentPayload, sortInstallments, dueKey, staffLabels };
})();

if (typeof window !== "undefined") {
  window.DataMapper = DataMapper;
}

if (typeof module !== "undefined") {
  module.exports = DataMapper;
}
