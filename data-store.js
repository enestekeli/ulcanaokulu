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
      async killSwitch() {
        throw new Error("Yerel depoda kill switch yok");
      },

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

  function createSupabaseStore({ core, mapper, supabaseLib, config } = {}) {
    const api = core || (typeof window !== "undefined" ? window.AppCore : null);
    const db = mapper || (typeof window !== "undefined" ? window.DataMapper : null);
    const lib = supabaseLib || (typeof window !== "undefined" ? window.supabase : null);
    const cfg = config || (typeof window !== "undefined" ? window.SUPABASE_CONFIG : null);

    if (!api) throw new Error("DataStore: AppCore bulunamadi");
    if (!db) throw new Error("DataStore: DataMapper bulunamadi");
    if (!lib || typeof lib.createClient !== "function") throw new Error("DataStore: Supabase istemcisi bulunamadi");
    if (!cfg?.url || !cfg?.anonKey) throw new Error("Supabase baglanti bilgisi eksik");

    const client = lib.createClient(cfg.url, cfg.anonKey, {
      auth: {
        persistSession: false,
        autoRefreshToken: true,
        detectSessionInUrl: false,
      },
    });

    let cached = { students: [], receipts: [] };

    function state(extra) {
      return { students: cached.students, receipts: cached.receipts, ...extra };
    }

    function snapshot() {
      return JSON.stringify(
        {
          format: BACKUP_FORMAT,
          version: BACKUP_VERSION,
          createdAt: new Date().toISOString(),
          source: "supabase",
          students: cached.students,
          receipts: cached.receipts,
        },
        null,
        2
      );
    }

    function isNetworkError(error) {
      if (!error) return false;
      return !error.code || String(error.message || "").toLowerCase().includes("failed to fetch");
    }

    function throwDb(error, fallback = "Veritabanı işlemi başarısız") {
      if (!error) return;
      if (String(error.code || "") === "42501") throw new Error("Bu işlem için yetkiniz yok veya sistem kapalı.");
      throw new Error(error.message || fallback);
    }

    async function checkGate(userId) {
      const { data: control, error: controlError } = await client
        .from("app_control")
        .select("db_enabled")
        .eq("id", 1)
        .maybeSingle();
      if (controlError) return { reason: isNetworkError(controlError) ? "offline" : "disabled" };
      if (!control?.db_enabled) return { reason: "disabled" };

      // userId filtresi olmadan admin birden fazla profil satiri gorur;
      // maybeSingle() hata firlatir ve yanlis Kod 3 gosterilir.
      const query = client.from("profiles").select("role, active");
      const { data: profile, error: profileError } = await (userId ? query.eq("id", userId) : query).maybeSingle();
      if (profileError) return { reason: isNetworkError(profileError) ? "offline" : "inactive" };
      if (!profile?.active) return { reason: "inactive" };

      return { ok: true, role: profile.role || "personel" };
    }

    async function loadRows() {
      const [studentsRes, installmentsRes, paymentsRes, linesRes] = await Promise.all([
        client.from("students").select("*").order("name", { ascending: true }),
        client.from("installments").select("*").order("due_year", { ascending: true }).order("month_index", { ascending: true }),
        client.from("payments").select("*").order("created_at", { ascending: false }),
        client.from("payment_lines").select("*"),
      ]);

      [studentsRes, installmentsRes, paymentsRes, linesRes].forEach((result) => throwDb(result.error));

      cached = db.fromDatabase(
        {
          students: studentsRes.data || [],
          installments: installmentsRes.data || [],
          payments: paymentsRes.data || [],
          paymentLines: linesRes.data || [],
        },
        api
      );
      return state();
    }

    async function upsertStudentGraph(student) {
      const studentRow = db.toStudentRow(student);
      const installmentRows = db.toInstallmentRows(student);

      const { error: studentError } = await client.from("students").upsert(studentRow);
      throwDb(studentError, "Öğrenci kaydedilemedi");

      if (installmentRows.length) {
        const { error: installmentError } = await client.from("installments").upsert(installmentRows);
        throwDb(installmentError, "Taksitler kaydedilemedi");
      }

      const keepIds = installmentRows.map((item) => item.id);
      let obsoleteQuery = client.from("installments").delete().eq("student_id", student.id);
      if (keepIds.length) obsoleteQuery = obsoleteQuery.not("id", "in", `(${keepIds.join(",")})`);
      const { error: deleteError } = await obsoleteQuery;
      if (deleteError && String(deleteError.code || "") !== "23503") {
        throwDb(deleteError, "Eski taksitler temizlenemedi");
      }
    }

    function subscribeToChanges(callback) {
      if (typeof client.channel !== "function" || typeof callback !== "function") return () => {};

      let timer = null;
      const schedule = () => {
        clearTimeout(timer);
        timer = setTimeout(callback, 350);
      };
      const tables = ["students", "installments", "payments", "payment_lines", "app_control", "profiles"];
      let channel = client.channel(`ulc-live-sync-${Date.now()}`);
      tables.forEach((table) => {
        channel = channel.on("postgres_changes", { event: "*", schema: "public", table }, schedule);
      });
      channel.subscribe();

      return () => {
        clearTimeout(timer);
        client.removeChannel(channel);
      };
    }

    return {
      kind: "supabase",
      client,
      snapshot,
      subscribeToChanges,

      async getSession() {
        const { data, error } = await client.auth.getSession();
        if (error) return { reason: "offline" };
        if (!data?.session) return { needsLogin: true };
        return checkGate(data.session.user.id);
      },

      async signIn({ email, password }) {
        const { data, error } = await client.auth.signInWithPassword({ email, password });
        if (error) throw new Error("E-posta veya şifre hatalı.");
        const gate = await checkGate(data.user.id);
        if (gate.reason) throw new Error(resolveGate(gate).detail);
        return gate;
      },

      async signOut() {
        await client.auth.signOut();
        cached = { students: [], receipts: [] };
        return state();
      },

      async load() {
        const { data, error } = await client.auth.getSession();
        if (error || !data?.session) throw new Error(resolveGate({ reason: "offline" }).detail);
        const gate = await checkGate(data.session.user.id);
        if (gate.reason) throw new Error(resolveGate(gate).detail);
        return loadRows();
      },

      async saveStudents(next) {
        for (const student of next || []) {
          await upsertStudentGraph(student);
        }
        return loadRows();
      },

      async saveStudent(student) {
        await upsertStudentGraph(student);
        return loadRows();
      },

      async removeStudent(id) {
        const { error } = await client.from("students").update({ archived_at: new Date().toISOString() }).eq("id", id);
        throwDb(error, "Öğrenci arşivlenemedi");
        return loadRows();
      },

      async addStudents(list) {
        for (const student of list || []) {
          await upsertStudentGraph(student);
        }
        return loadRows();
      },

      async replaceAll({ students: nextStudents }) {
        const { error } = await client
          .from("students")
          .update({ archived_at: new Date().toISOString() })
          .is("archived_at", null);
        throwDb(error, "Mevcut öğrenciler arşivlenemedi");

        for (const student of nextStudents || []) {
          await upsertStudentGraph(student);
        }
        return loadRows();
      },

      async killSwitch() {
        const { error } = await client.from("app_control").update({ db_enabled: false }).eq("id", 1);
        throwDb(error, "Kill switch çalıştırılamadı");
      },

      async recordPayment({ studentId, installmentId = null, amount, method, note = "" }) {
        const loaded = await loadRows();
        const student = loaded.students.find((item) => item.id === studentId);
        if (!student) throw new Error("Öğrenci bulunamadı");

        const payload = db.toPaymentPayload(student, { installmentId, amount, method, note }, api);
        const { data, error } = await client.rpc("record_payment", payload);
        throwDb(error, "Ödeme kaydedilemedi");

        const paymentId = Array.isArray(data) ? data[0]?.payment_id : data?.payment_id;
        const next = await loadRows();
        const receipt = next.receipts.find((item) => item.id === paymentId) || next.receipts[0] || null;
        return state({ receipt });
      },
    };
  }

  return { createLocalStore, createSupabaseStore, resolveGate, GATE_CODES, STORAGE_KEY, RECEIPT_KEY, BACKUP_FORMAT, BACKUP_VERSION };
})();

if (typeof window !== "undefined") {
  window.DataStore = DataStore;
}

if (typeof module !== "undefined") {
  module.exports = DataStore;
}
