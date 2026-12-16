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

  function normalizeStudentVinov(student) {
    if (!student || typeof student !== "object") return student;
    const raw = student.isVinov ?? student.vinov ?? student.is_vinov ?? false;
    const flag = typeof raw === "boolean"
      ? raw
      : ["true", "1", "evet", "vinov"].includes(String(raw).trim().toLocaleLowerCase("tr-TR"));
    return {
      ...student,
      isVinov: flag,
      vinov: flag,
    };
  }

  function mapVendorDebtFromDb(row) {
    return {
      id: row.id,
      schoolId: row.school_id == null ? null : Number(row.school_id),
      vendorName: row.vendor_name || "",
      description: row.description || "",
      dueDate: row.due_date ? String(row.due_date).slice(0, 10) : "",
      amount: Number(row.amount || 0),
      paidAmount: Number(row.paid_amount || 0),
      note: row.note || "",
      createdAt: row.created_at ? String(row.created_at).slice(0, 10) : "",
    };
  }

  function mapVendorDebtToDb(item, fallbackSchoolId = null) {
    const schoolId = item?.schoolId ?? item?.school_id ?? fallbackSchoolId;
    return {
      id: item.id,
      ...(schoolId != null && Number.isFinite(Number(schoolId)) ? { school_id: Number(schoolId) } : {}),
      vendor_name: String(item.vendorName || "").trim(),
      description: String(item.description || "").trim(),
      due_date: item.dueDate ? String(item.dueDate).slice(0, 10) : null,
      amount: Number(item.amount || 0),
      paid_amount: Number(item.paidAmount || 0),
      note: String(item.note || "").trim(),
      updated_at: new Date().toISOString(),
    };
  }

  // Yerel depo: uygulamanin bugunku davranisi, tek kapiya toplanmis hali.
  function createLocalStore({ core, onPersist } = {}) {
    const api = core || (typeof window !== "undefined" ? window.AppCore : null);
    if (!api) throw new Error("DataStore: AppCore bulunamadi");

    let students = readJson(STORAGE_KEY, []);
    let receipts = readJson(RECEIPT_KEY, []);

    if (!Array.isArray(students)) students = [];
    if (!Array.isArray(receipts)) receipts = [];
    students = students.map(normalizeStudentVinov);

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
      return { students, receipts, dayClosures: [], schools: [], ...extra };
    }

    function findStudent(id) {
      const student = students.find((item) => item.id === id);
      if (!student) throw new Error("Öğrenci bulunamadı");
      return student;
    }

    return {
      kind: "local",
      snapshot,

      async getSession() {
        return { ok: true, role: "admin" };
      },

      async signIn() {
        throw new Error("Yerel depoda giriş yok");
      },

      async load() {
        students = students.map(normalizeStudentVinov);
        return state();
      },

      async saveStudents(next) {
        students = (Array.isArray(next) ? next : []).map(normalizeStudentVinov);
        persist();
        return state();
      },

      async saveStudent(student) {
        const normalized = normalizeStudentVinov(student);
        const index = students.findIndex((item) => item.id === normalized.id);
        if (index >= 0) students[index] = normalized;
        else students.unshift(normalized);
        persist();
        return state();
      },

      async removeStudent(id) {
        students = students.filter((item) => item.id !== id);
        persist();
        return state();
      },

      async addStudents(list) {
        students = [...(Array.isArray(list) ? list.map(normalizeStudentVinov) : []), ...students];
        persist();
        return state();
      },

      async replaceAll({ students: nextStudents, receipts: nextReceipts }) {
        students = Array.isArray(nextStudents) ? nextStudents.map(normalizeStudentVinov) : [];
        receipts = Array.isArray(nextReceipts) ? nextReceipts : [];
        persist();
        return state();
      },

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
        persistSession: typeof window !== "undefined" && window.tahsilatApi?.platform === "web",
        autoRefreshToken: true,
        detectSessionInUrl: false,
      },
      global: {
        fetch: (input, init) => globalThis.fetch(input, {
          ...init, signal: init?.signal || AbortSignal.timeout(20000),
        }),
      },
    });

    let cached = { students: [], receipts: [], dayClosures: [], schools: [] };
    let profiles = [];
    let revision = null;
    let generation = 0;
    let queue = Promise.resolve();
    const pendingRequests = new Map();
    const activeRequests = new Set();

    function exclusive(action) {
      const expected = generation;
      const result = queue.then(() => {
        if (generation !== expected) throw new Error("Oturum kapandı.");
        return action();
      });
      queue = result.catch(() => {});
      return result;
    }

    function clearCache() {
      generation += 1;
      revision = null;
      cached = { students: [], receipts: [], dayClosures: [], schools: [] };
      profiles = [];
      pendingRequests.clear();
      activeRequests.forEach(controller => controller.abort());
    }

    function state(extra) {
      return {
        students: cached.students,
        receipts: cached.receipts,
        dayClosures: cached.dayClosures || [],
        schools: cached.schools || [],
        ...extra,
      };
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

    function throwDb(error, fallback = "Veritabanı işlemi başarısız") {
      if (!error) return;
      const messages = {
        "42501": "Bu işlem için yetkiniz yok veya sistem kapalı.",
        "40001": "Kayıt başka bilgisayarda değişti. Pencereyi kapatıp yeniden açın.",
        "23503": "Ödeme işlenmiş taksit kaldırılamaz. Mevcut taksit tutarlarını düzenleyin.",
        "23505": "Bu kayıt zaten mevcut.",
        "PDC01": "Bu gün kapatılmış. İşlem için adminin günü yeniden açması gerekiyor.",
        "PGRST202": "Veritabanı güncellemesi eksik. PERSONEL_OGRENCI_YETKISI.sql uygulanmalı.",
      };
      const out = new Error(messages[error.code] || error.message || fallback);
      out.code = error.code;
      throw out;
    }

    async function rpc(name, payload, timeout = 20000) {
      const controller = new AbortController();
      activeRequests.add(controller);
      const timer = setTimeout(() => controller.abort(), timeout);
      try {
        const response = await client.rpc(name, payload).abortSignal(controller.signal);
        throwDb(response.error);
        return response.data;
      } finally {
        clearTimeout(timer);
        activeRequests.delete(controller);
      }
    }

    async function checkGate() {
      return rpc("sync_state", { p_data: false });
    }

    async function loadProfiles() {
      if (typeof client.from !== "function") return profiles;
      const controller = new AbortController();
      activeRequests.add(controller);
      const timer = setTimeout(() => controller.abort(), 15000);
      try {
        let query = client.from("profiles").select("id, full_name, role, created_at");
        if (typeof query?.abortSignal === "function") query = query.abortSignal(controller.signal);
        const { data, error } = await query;
        if (error || !Array.isArray(data)) return profiles;
        return data;
      } catch {
        return profiles;
      } finally {
        clearTimeout(timer);
        activeRequests.delete(controller);
      }
    }

    async function loadSchools() {
      if (typeof client.from !== "function") return cached.schools || [];
      try {
        const { data, error } = await client.from("schools").select("id, name").order("id", { ascending: true });
        if (error || !Array.isArray(data)) return cached.schools || [];
        return data;
      } catch {
        return cached.schools || [];
      }
    }

    async function loadRows({ force = false } = {}) {
      const expected = generation;
      const gate = await rpc("sync_state", { p_revision: force ? null : revision });
      if (expected !== generation) throw new Error("Oturum kapandı.");
      if (gate.reason || gate.needsLogin) {
        clearCache();
        const error = new Error(resolveGate(gate)?.detail || "Oturum sona erdi.");
        error.gate = gate;
        throw error;
      }
      if (gate.rows) {
        const [nextProfiles, nextSchools] = await Promise.all([
          gate.role === "admin" ? loadProfiles() : Promise.resolve([]),
          loadSchools(),
        ]);
        if (expected !== generation) throw new Error("Oturum kapandı.");
        profiles = nextProfiles;
        const mapped = db.fromDatabase({ ...gate.rows, profiles, schools: nextSchools }, api);
        cached = {
          ...mapped,
          students: (mapped.students || []).map(normalizeStudentVinov),
          dayClosures: gate.rows.dayClosures || [],
          schools: nextSchools,
        };
        revision = gate.revision;
      }
      return state({ changed: Boolean(gate.rows), role: gate.role, businessDate: gate.businessDate });
    }

    function subscribeToChanges(callback, onStatus = () => {}) {
      if (typeof client.channel !== "function" || typeof callback !== "function") return () => {};

      let timer = null;
      let stopped = false;
      const schedule = () => {
        if (stopped || timer) return;
        timer = setTimeout(() => { timer = null; callback(); }, 150);
      };
      const tables = [
        "students",
        "installments",
        "payments",
        "payment_lines",
        "day_closures",
        "app_control",
        "profiles",
        "vendor_debts",
        "playgroup_students",
        "playgroup_weeks",
      ];
      let channel = client.channel(`ulc-live-sync-${Date.now()}`);
      tables.forEach((table) => {
        channel = channel.on("postgres_changes", { event: "*", schema: "public", table }, schedule);
      });
      channel.subscribe((status) => {
        if (stopped) return;
        onStatus(status);
        if (status === "SUBSCRIBED") schedule();
      });

      return () => {
        stopped = true;
        clearTimeout(timer);
        Promise.resolve(client.removeChannel(channel)).catch(() => {});
      };
    }

    return {
      kind: "supabase",
      client,
      snapshot,
      subscribeToChanges,
      clearCache,

      async getSession() {
        const { data, error } = await client.auth.getSession();
        if (error) return { reason: "offline" };
        if (!data?.session) return { needsLogin: true };
        return checkGate();
      },

      async signIn({ email, password }) {
        const { data, error } = await client.auth.signInWithPassword({ email, password });
        if (error) throw new Error("E-posta veya şifre hatalı.");
        clearCache();
        const gate = await checkGate();
        if (gate.reason) {
          await client.auth.signOut({ scope: "local" });
          throw new Error(resolveGate(gate).detail);
        }
        return gate;
      },

      async signOut() {
        clearCache();
        await client.auth.signOut({ scope: "local" });
        return state();
      },

      load(options) {
        return exclusive(() => loadRows(options));
      },

      async saveStudents(next) {
        throw new Error("Canlı kayıtlar otomatik olarak yeniden yazılamaz.");
      },

      async saveStudent(student) {
        return exclusive(async () => {
          const normalized = normalizeStudentVinov(student);
          await rpc("save_student_graph", {
            p_student: db.toStudentRow(normalized),
            p_installments: db.toInstallmentRows(normalized),
            p_expected_version: normalized.version ?? null,
          });
          return loadRows({ force: true });
        });
      },

      async removeStudent(id) {
        return exclusive(async () => {
          await rpc("archive_student", { p_student_id: id });
          return loadRows({ force: true });
        });
      },

      addStudents(list, { onProgress = () => {} } = {}) {
        return exclusive(async () => {
          if (!list?.length) return state();
          const graphs = list.map((student) => {
            const normalized = normalizeStudentVinov(student);
            return {
              student: db.toStudentRow(normalized),
              installments: db.toInstallmentRows(normalized),
            };
          });
          const key = JSON.stringify(graphs);
          const id = pendingRequests.get(key) || api.uid("import");
          pendingRequests.set(key, id);
          onProgress("saving", list.length);
          await rpc("import_students", { p_request_id: id, p_students: graphs }, 90000);
          onProgress("refreshing", list.length);
          const next = await loadRows({ force: true });
          pendingRequests.delete(key);
          return next;
        });
      },

      async replaceAll({ students: nextStudents }) {
        throw new Error("Canlı veritabanına JSON veya test verisi yüklenemez. Geri yükleme DB yedeğinden yapılır.");
      },

      async killSwitch() {
        const { error } = await client.from("app_control").update({ db_enabled: false }).eq("id", 1);
        throwDb(error, "Kill switch çalıştırılamadı");
      },

      async setDayClosed(day, closed, expectedVersion = 0) {
        return exclusive(async () => {
          await rpc("set_day_closed", {
            p_day: day,
            p_closed: Boolean(closed),
            p_expected_version: expectedVersion || 0,
          });
          return loadRows({ force: true });
        });
      },

      async voidPayment(receiptId) {
        return exclusive(async () => {
          await rpc("void_payment", { p_payment_id: receiptId, p_reason: "Kullanıcı tahsilatı sildi" });
          return loadRows({ force: true });
        });
      },

      async updatePayment({ receiptId, amount, method, note, expectedVersion }) {
        return exclusive(async () => {
          const loaded = await loadRows({ force: true });
          const receipt = loaded.receipts.find((item) => item.id === receiptId);
          const student = loaded.students.find((item) => item.id === receipt?.studentId);
          if (!student || !receipt) throw new Error("Tahsilat bulunamadı. Listeyi yenileyin.");
          if (String(student.version) !== String(expectedVersion)) throw new Error("Kayıt başka bilgisayarda değişti. Pencereyi kapatıp yeniden açın.");
          const draft = api.reverseReceipt(student, receipt);
          const installmentId = receipt.lineItems.length === 1 ? receipt.lineItems[0].installmentId : null;
          const eligible = installmentId && draft.installments.find((item) => item.id === installmentId);
          const remaining = draft.installments.filter((item) => !eligible || (item.type || "tuition") === (eligible.type || "tuition"))
            .reduce((sum, item) => sum + api.installmentRemaining(item), 0);
          if (!Number.isFinite(amount) || amount <= 0 || amount > remaining) throw new Error("Tutar sıfırdan büyük ve açık bakiye içinde olmalı.");
          const payload = db.toPaymentPayload(draft, { installmentId, amount, method, note }, api);
          await rpc("correct_payment", { p_payment_id: receiptId, p_expected_version: expectedVersion, p_payload: payload });
          return loadRows({ force: true });
        });
      },

      async recordPayment({ studentId, installmentId = null, amount, method, note = "" }) {
        return exclusive(async () => {
          const key = JSON.stringify({ studentId, installmentId, amount, method, note });
          let request = pendingRequests.get(key);
          if (!request) {
            const loaded = await loadRows();
            const student = loaded.students.find((item) => item.id === studentId);
            if (!student) throw new Error("Öğrenci bulunamadı");
            request = { id: api.uid("payment"), payload: db.toPaymentPayload(student, { installmentId, amount, method, note }, api) };
            pendingRequests.set(key, request);
          }
          let data;
          try {
            data = await rpc("record_payment_once", { p_request_id: request.id, p_payload: request.payload }, 90000);
          } catch (error) {
            if (/^(22|23|40|42|PDC01)/.test(error.code || "")) pendingRequests.delete(key);
            throw error;
          }
          const paymentId = Array.isArray(data) ? data[0]?.payment_id : data?.payment_id;
          const next = await loadRows({ force: true });
          const receipt = next.receipts.find((item) => item.id === paymentId);
          if (!receipt) throw new Error("Ödeme kaydedildi, makbuz henüz alınamadı. Tekrar deneyin.");
          pendingRequests.delete(key);
          return state({ receipt });
        });
      },

      async listVendorDebts() {
        return exclusive(async () => {
          const { data, error } = await client
            .from("vendor_debts")
            .select("*")
            .order("created_at", { ascending: false });
          throwDb(error, "Cari borçlar yüklenemedi");
          return (data || []).map(mapVendorDebtFromDb);
        });
      },

      async upsertVendorDebt(item, fallbackSchoolId = null) {
        return exclusive(async () => {
          const payload = mapVendorDebtToDb(item, fallbackSchoolId);
          const { data, error } = await client
            .from("vendor_debts")
            .upsert(payload, { onConflict: "id" })
            .select("*")
            .single();
          throwDb(error, "Cari borç kaydedilemedi");
          return mapVendorDebtFromDb(data);
        });
      },

      async deleteVendorDebt(id) {
        return exclusive(async () => {
          const { error } = await client
            .from("vendor_debts")
            .delete()
            .eq("id", id);
          throwDb(error, "Cari borç silinemedi");
        });
      },

      async listPlaygroup() {
        return exclusive(async () => {
          const [{ data: stuRows, error: stuErr }, { data: weekRows, error: weekErr }] = await Promise.all([
            client.from("playgroup_students").select("*").order("created_at", { ascending: false }),
            client.from("playgroup_weeks").select("*"),
          ]);
          throwDb(stuErr || weekErr, "Oyun grubu verileri yüklenemedi");
          return {
            students: (stuRows || []).map((row) => ({
              id: row.id,
              schoolId: row.school_id == null ? null : Number(row.school_id),
              name: row.name || "",
              parentInfo: row.parent_info || "",
              weeklyFee: Number(row.weekly_fee || 0),
            })),
            weeks: weekRows || [],
          };
        });
      },

      async upsertPlaygroupStudent(studentObj, fallbackSchoolId = 1) {
        return exclusive(async () => {
          const schoolId = studentObj?.schoolId ?? studentObj?.school_id ?? fallbackSchoolId;
          const payload = {
            id: studentObj.id,
            ...(schoolId != null && Number.isFinite(Number(schoolId)) ? { school_id: Number(schoolId) } : {}),
            name: String(studentObj.name || "").trim(),
            parent_info: String(studentObj.parentInfo || "").trim(),
            weekly_fee: Number(studentObj.weeklyFee || 0),
            updated_at: new Date().toISOString(),
          };
          const { data, error } = await client
            .from("playgroup_students")
            .upsert(payload, { onConflict: "id" })
            .select("*")
            .single();
          throwDb(error, "Oyun grubu öğrencisi kaydedilemedi");
          return {
            id: data.id,
            schoolId: data.school_id == null ? null : Number(data.school_id),
            name: data.name || "",
            parentInfo: data.parent_info || "",
            weeklyFee: Number(data.weekly_fee || 0),
          };
        });
      },

      async deletePlaygroupStudent(studentId) {
        return exclusive(async () => {
          const { error } = await client
            .from("playgroup_students")
            .delete()
            .eq("id", studentId);
          throwDb(error, "Oyun grubu öğrencisi silinemedi");
        });
      },

      async upsertPlaygroupWeek(weekKey, studentId, entry, fallbackSchoolId = 1) {
        return exclusive(async () => {
          const schoolId = entry?.schoolId ?? entry?.school_id ?? fallbackSchoolId;
          const payload = {
            ...(schoolId != null && Number.isFinite(Number(schoolId)) ? { school_id: Number(schoolId) } : {}),
            student_id: studentId,
            week_key: weekKey,
            attended: Boolean(entry.attended),
            fee: Number(entry.fee || 0),
            paid: Number(entry.paid || 0),
            method: String(entry.method || ""),
            note: String(entry.note || ""),
            paid_at: String(entry.paidAt || ""),
            receipt_no: String(entry.receiptNo || ""),
            updated_at: new Date().toISOString(),
          };
          const { error } = await client
            .from("playgroup_weeks")
            .upsert(payload, { onConflict: "student_id,week_key" });
          throwDb(error, "Oyun grubu haftalık kaydı güncellenemedi");
        });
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
