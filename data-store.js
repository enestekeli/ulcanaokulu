// Veri erisim katmani.
//
// Arayuz kodu (app.js) artik localStorage'i veya Supabase'i dogrudan bilmiyor;
// her okuma/yazma buradan geciyor. Canli DB'ye gecerken ayni arayuzu uygulayan
// createSupabaseStore yazilacak ve app.js'e dokunulmayacak.
//
// Sozlesme: her degistiren islem guncel { students, receipts } dizilerini geri
// dondurur. Cagiran taraf kendi kopyasini bunlarla degistirir; boylece ekrandaki
// veri ile depodaki veri ayrisamaz.
const DataStore = (() => {
  const STORAGE_KEY = "ulc_tahsilat_v1";
  const RECEIPT_KEY = "ulc_tahsilat_receipts_v1";
  const BACKUP_FORMAT = "ulc-tahsilat-backup";
  const BACKUP_VERSION = 1;

  // Girisi engelleyen her durum kullaniciya AYNI mesajla gosterilir; ayirt edici
  // tek sey kod. Sistemi kapatan kisi, kilitledigi kullaniciya sebebi soylemek
  // zorunda degil. Kod, ofis telefonda okudugunda yoneticiye sebebi soyler.
  //
  //   1  aga/sunucuya ulasilamiyor
  //   2  sistem kapali (app_control.db_enabled = false)
  //   3  kullanici pasif (profiles.active = false)
  const GATE_CODES = { offline: 1, disabled: 2, inactive: 3 };

  function resolveGate(session) {
    const reason = session && session.reason;
    if (!reason || !(reason in GATE_CODES)) return null;
    return {
      code: GATE_CODES[reason],
      reason,
      title: "Bağlantı yok",
      detail: `Kod ${GATE_CODES[reason]} · Birazdan tekrar deneyin. Sorun sürerse yöneticinize bildirin.`,
    };
  }

  function readJson(key, fallback) {
    try {
      return JSON.parse(localStorage.getItem(key)) ?? fallback;
    } catch {
      return fallback;
    }
  }

  // Yerel depo: uygulamanin bugunku davranisi, tek kapiya toplanmis hali.
  function createLocalStore({ core, onPersist } = {}) {
    const api = core || (typeof window !== "undefined" ? window.AppCore : null);
    if (!api) throw new Error("DataStore: AppCore bulunamadi");

    let students = readJson(STORAGE_KEY, []);
    let receipts = readJson(RECEIPT_KEY, []);

    if (!Array.isArray(students)) students = [];
    if (!Array.isArray(receipts)) receipts = [];

    function snapshot() {
      return JSON.stringify(
        {
          format: BACKUP_FORMAT,
          version: BACKUP_VERSION,
          createdAt: new Date().toISOString(),
          students,
          receipts,
        },
        null,
        2
      );
    }

    function persist() {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(students));
      localStorage.setItem(RECEIPT_KEY, JSON.stringify(receipts));
      if (typeof onPersist === "function") onPersist(snapshot);
    }

    function state(extra) {
      return { students, receipts, ...extra };
    }

    function findStudent(id) {
      const student = students.find((item) => item.id === id);
      if (!student) throw new Error("Öğrenci bulunamadı");
      return student;
    }

    return {
      kind: "local",
      snapshot,

      // Yerel depoda kimlik dogrulama yok; kapi hep acik. SupabaseStore burada
      // gercek oturum/rol/kill switch durumunu dondurecek.
      async getSession() {
        return { ok: true, role: "admin" };
      },

      async signIn() {
        throw new Error("Yerel depoda giriş yok");
      },

      async load() {
        return state();
      },

      // normalizeData gibi toplu duzeltmeler icin.
      async saveStudents(next) {
        students = next;
        persist();
        return state();
      },

      async saveStudent(student) {
        const index = students.findIndex((item) => item.id === student.id);
        if (index >= 0) students[index] = student;
        else students.unshift(student);
        persist();
        return state();
      },

      async removeStudent(id) {
        students = students.filter((item) => item.id !== id);
        persist();
        return state();
      },

      // Excel ice aktarimi: mevcut kayitlarin ustune ekler.
      async addStudents(list) {
        students = [...list, ...students];
        persist();
        return state();
      },

      // Yedekten geri yukleme ve mock veri.
      async replaceAll({ students: nextStudents, receipts: nextReceipts }) {
        students = Array.isArray(nextStudents) ? nextStudents : [];
        receipts = Array.isArray(nextReceipts) ? nextReceipts : [];
        persist();
        return state();
      },

      // Tek kapi: hem tek taksit odemesi hem toplu odeme.
      //
      //   installmentId verilirse  -> tutarin tamami o taksite yazilir, taksit
      //                               buyurse kalan aylar yeniden bolunur.
      //   installmentId verilmezse -> en eski acik taksitten baslayarak dagitilir.
      //
      // Supabase surumu ayni dagitimi hesaplayip record_payment RPC'sine
      // gonderecek; hesap mantigi her iki durumda da app-core.js'te kalir.
      async recordPayment({ studentId, installmentId = null, amount, method, note = "" }) {
        const student = findStudent(studentId);
        const value = Number(amount);
        if (!Number.isFinite(value) || value <= 0) throw new Error("Tutar sıfırdan büyük olmalı");

        const paidAt = new Date().toLocaleDateString("tr-TR");
        let lineItems;
        let period;
        let month;
        let dueYear;

        if (installmentId) {
          const item = student.installments.find((entry) => entry.id === installmentId);
          if (!item) throw new Error("Taksit bulunamadı");

          item.paidAmount = Number(item.paidAmount || 0) + value;
          item.paidAt = paidAt;
          item.method = method;
          item.note = note;
          if (Number(item.paidAmount || 0) > Number(item.amount || 0)) {
            item.amount = Number(item.paidAmount || 0);
          }
          if (item.type !== "stationery") {
            api.rebalanceInstallmentsAfterPayment(student, item.id);
          }

          month = item.month;
          dueYear = item.dueYear;
          period = api.installmentLabel(item);
          lineItems = [{ month: item.month, dueYear: item.dueYear, type: item.type, amount: value }];
        } else {
          const distribution = api.buildPaymentDistribution(student, value);
          if (!distribution.length) throw new Error("Dağıtılacak açık taksit yok");

          distribution.forEach(({ item, amount: share }) => {
            item.paidAmount = Number(item.paidAmount || 0) + share;
            item.paidAt = paidAt;
            item.method = method;
            item.note = note;
          });

          const first = distribution[0].item;
          const last = distribution[distribution.length - 1].item;
          month = first.month;
          dueYear = first.dueYear;
          period =
            distribution.length === 1
              ? api.installmentLabel(first)
              : `${api.installmentLabel(first)} - ${api.installmentLabel(last)}`;
          lineItems = distribution.map(({ item, amount: share }) => ({
            month: item.month,
            dueYear: item.dueYear,
            type: item.type,
            amount: share,
          }));
        }

        const receipt = {
          id: api.uid("rec"),
          number: api.nextReceiptNumber(receipts),
          studentId: student.id,
          // studentName de tutulur: makbuz, kesildigi andaki adi gostermeli.
          studentName: student.name,
          month,
          dueYear,
          period,
          amount: value,
          method,
          note,
          date: paidAt,
          lineItems,
        };
        receipts.unshift(receipt);

        persist();
        return state({ receipt });
      },
    };
  }

  return { createLocalStore, resolveGate, GATE_CODES, STORAGE_KEY, RECEIPT_KEY, BACKUP_FORMAT, BACKUP_VERSION };
})();

if (typeof window !== "undefined") {
  window.DataStore = DataStore;
}

if (typeof module !== "undefined") {
  module.exports = DataStore;
}
