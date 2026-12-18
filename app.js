const currentYear = new Date().getFullYear();
const {
  uid,
  parseMoney,
  monthNames,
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
  buildPaymentDistribution,
  fileSafeName,
  receiptFileBase,
  normalizeStudentImportRows,
  createMockData,
} = window.AppCore;

// Veri erisimi data-store.js uzerinden. state.students/receipts yalnizca
// ekranin kopyasi; kaynak depo, her yazmadan sonra apply() ile tazeleniyor.
const store = DataStore.createSupabaseStore({
  core: window.AppCore,
  mapper: window.DataMapper,
  supabaseLib: window.supabase,
  config: window.SUPABASE_CONFIG,
});

const state = {
  students: [],
  receipts: [],
  dayClosures: [],
  schools: [],
  schoolId: null,
  selectedSchool: "all",
  activeView: "students",
  search: "",
  studentStatusFilter: "all",
  openMonths: null,
  role: null,
  businessDate: null,
};

let initialSchoolAppliedForSession = false;

const currentUser = {
  id: null,
  email: "",
  name: "",
};

function resolveUserSchoolId(session = null, dataResult = null) {
  const candidates = [
    session?.school_id,
    session?.schoolId,
    session?.profile?.school_id,
    session?.profile?.schoolId,
    session?.user?.user_metadata?.school_id,
    session?.user?.user_metadata?.schoolId,
    session?.user?.app_metadata?.school_id,
    dataResult?.school_id,
    dataResult?.schoolId,
    state.schoolId,
  ];

  for (const val of candidates) {
    if (val !== undefined && val !== null && String(val).trim() !== "") {
      const num = Number(val);
      if (Number.isFinite(num) && num > 0) return String(num);
    }
  }
  return null;
}

function syncCurrentUserFromSession(session) {
  currentUser.id = session?.user?.id || session?.id || null;
  currentUser.email = String(session?.user?.email || session?.email || "").trim().toLocaleLowerCase("tr-TR");
  currentUser.name = String(
    session?.user?.user_metadata?.full_name ||
    session?.user?.user_metadata?.name ||
    session?.name ||
    ""
  ).trim();
}

function isAdmin() {
  return state.role === "admin";
}

function getVisibleStudents() {
  const list = state.students || [];
  if (!isAdmin() || !state.selectedSchool || state.selectedSchool === "all") {
    return list;
  }
  const targetId = Number(state.selectedSchool);
  return list.filter((student) => Number(student.schoolId ?? student.school_id ?? 0) === targetId);
}

function getVisibleReceipts() {
  const list = state.receipts || [];
  if (!isAdmin() || !state.selectedSchool || state.selectedSchool === "all") {
    return list;
  }
  const visibleIds = new Set(getVisibleStudents().map((s) => s.id));
  return list.filter((receipt) => visibleIds.has(receipt.studentId));
}

function isReceiptCreatedByAdmin(receipt) {
  if (!receipt) return false;
  const roleVal = String(
    receipt.createdByRole || receipt.created_by_role || receipt.creatorRole || ""
  ).trim().toLocaleLowerCase("tr-TR");
  if (roleVal === "admin") return true;

  const creatorName = String(receipt.createdByName || receipt.created_by_name || "").trim().toLocaleLowerCase("tr-TR");
  if (creatorName.includes("admin")) return true;

  return false;
}

function isReceiptOwnedByCurrentUser(receipt) {
  if (!receipt) return false;
  if (isReceiptCreatedByAdmin(receipt)) return false;

  const receiptUserId = receipt.createdById || receipt.created_by || receipt.userId || receipt.user_id || null;
  if (currentUser.id && receiptUserId) {
    return String(currentUser.id) === String(receiptUserId);
  }

  const receiptCreatorName = String(receipt.createdByName || receipt.created_by_name || "").trim().toLocaleLowerCase("tr-TR");
  if (currentUser.name && receiptCreatorName) {
    return currentUser.name.toLocaleLowerCase("tr-TR") === receiptCreatorName;
  }

  if (currentUser.email && receiptCreatorName) {
    return currentUser.email === receiptCreatorName;
  }

  return !isReceiptCreatedByAdmin(receipt);
}

function canManageReceipt(receipt) {
  if (!receipt) return false;
  if (isAdmin()) return true;
  if (isReceiptCreatedByAdmin(receipt)) return false;
  return isReceiptOwnedByCurrentUser(receipt);
}

function can(action, payload = null) {
  if (isAdmin()) return true;

  switch (action) {
    case "student:delete":
    case "day:close":
    case "day:reopen":
    case "data:export":
    case "data:import":
    case "data:restore":
      return false;
    case "receipt:edit":
    case "receipt:delete":
      return canManageReceipt(payload);
    default:
      return true;
  }
}

function assertPermission(action, payload = null, message = "Bu işlem için yetkiniz bulunmuyor.") {
  if (!can(action, payload)) {
    throw new Error(message);
  }
}

function isVinovStudent(student) {
  if (!student) return false;
  if (typeof student.isVinov === "boolean") return student.isVinov;
  if (typeof student.vinov === "boolean") return student.vinov;
  const rawFlag = String(student.paymentChannel || student.payment_channel || student.vinovStatus || "")
    .trim()
    .toLocaleLowerCase("tr-TR");
  if (rawFlag === "vinov" || rawFlag === "true" || rawFlag === "1" || rawFlag === "evet") {
    return true;
  }
  const haystack = [student.note, student.notes, student.description]
    .filter(Boolean)
    .join(" ")
    .toLocaleLowerCase("tr-TR");
  return /\bvinov\b/.test(haystack);
}

const els = {
  savedCount: document.querySelector("#savedCount"),
  navStudents: document.querySelector("#navStudents"),
  navOverdue: document.querySelector("#navOverdue"),
  navDaily: document.querySelector("#navDaily"),
  navReceipts: document.querySelector("#navReceipts"),
  navVinovCount: document.querySelector("#navVinovCount"),
  navPlaygroupCount: document.querySelector("#navPlaygroupCount"),
  navPgReportCount: document.querySelector("#navPgReportCount"),
  adminSchoolFilterWrap: document.querySelector("#adminSchoolFilterWrap"),
  adminSchoolFilter: document.querySelector("#adminSchoolFilter"),
  periodLabel: document.querySelector("#periodLabel"),
  overdueFigure: document.querySelector("#overdueFigure"),
  collectionBar: document.querySelector("#collectionBar"),
  collectionLabel: document.querySelector("#collectionLabel"),
  planPreview: document.querySelector("#planPreview"),
  dataMenu: document.querySelector("#dataMenu"),
  backupStatus: document.querySelector("#backupStatus"),
  totalAmount: document.querySelector("#totalAmount"),
  paidAmount: document.querySelector("#paidAmount"),
  remainingAmount: document.querySelector("#remainingAmount"),
  overdueCount: document.querySelector("#overdueCount"),
  studentRows: document.querySelector("#studentRows"),
  installmentList: document.querySelector("#installmentList"),
  dailyDate: document.querySelector("#dailyDate"),
  dailyTotal: document.querySelector("#dailyTotal"),
  dailyCount: document.querySelector("#dailyCount"),
  dailyCash: document.querySelector("#dailyCash"),
  dailyTransfer: document.querySelector("#dailyTransfer"),
  dailyCard: document.querySelector("#dailyCard"),
  dayStatus: document.querySelector("#dayStatus"),
  dayStatusDetail: document.querySelector("#dayStatusDetail"),
  closeDayBtn: document.querySelector("#closeDayBtn"),
  reopenDayBtn: document.querySelector("#reopenDayBtn"),
  dailyCollectionList: document.querySelector("#dailyCollectionList"),
  receiptList: document.querySelector("#receiptList"),
  searchInput: document.querySelector("#searchInput"),
  studentStatusFilter: document.querySelector("#studentStatusFilter"),
  paymentStudentFilter: document.querySelector("#paymentStudentFilter"),
  studentStatementPdfBtn: document.querySelector("#studentStatementPdfBtn"),
  openOnlyFilter: document.querySelector("#openOnlyFilter"),
  studentModal: document.querySelector("#studentModal"),
  paymentModal: document.querySelector("#paymentModal"),
  receiptEditModal: document.querySelector("#receiptEditModal"),
  bulkPaymentModal: document.querySelector("#bulkPaymentModal"),
  monthsModal: document.querySelector("#monthsModal"),
  studentForm: document.querySelector("#studentForm"),
  paymentForm: document.querySelector("#paymentForm"),
  bulkPaymentForm: document.querySelector("#bulkPaymentForm"),
  modalTitle: document.querySelector("#modalTitle"),
  monthsTitle: document.querySelector("#monthsTitle"),
  monthsSubtitle: document.querySelector("#monthsSubtitle"),
  monthsList: document.querySelector("#monthsList"),
  deleteStudentBtn: document.querySelector("#deleteStudentBtn"),
  paymentSummary: document.querySelector("#paymentSummary"),
  paymentKindButtons: document.querySelectorAll("[data-payment-kind]"),
  bulkStudentId: document.querySelector("#bulkStudentId"),
  bulkPaymentSummary: document.querySelector("#bulkPaymentSummary"),
  installmentEditor: document.querySelector("#installmentEditor"),
  appShell: document.querySelector("#appShell"),
  gate: document.querySelector("#gate"),
  loginForm: document.querySelector("#loginForm"),
  loginEmail: document.querySelector("#loginEmail"),
  loginPassword: document.querySelector("#loginPassword"),
  loginError: document.querySelector("#loginError"),
  loginSubmit: document.querySelector("#loginSubmit"),
  gateBlocked: document.querySelector("#gateBlocked"),
  gateTitle: document.querySelector("#gateTitle"),
  gateDetail: document.querySelector("#gateDetail"),
  gateRetry: document.querySelector("#gateRetry"),
  logoutBtn: document.querySelector("#logoutBtn"),
};

let stopLiveSync = null;
let livePollTimer = null;
let gateRetryTimer = null;
let refreshInFlight = false;
let refreshFailures = 0;
let pendingRemoteRefresh = false;
let writeBusy = false;
let uiGeneration = 0;
let importDraft = null;
let receiptEditDraft = null;

function operationStatus(message, busy = false) {
  const status = document.querySelector("#operationStatus");
  if (!status) return;
  status.hidden = !message;
  const span = status.querySelector("span");
  const progress = status.querySelector("progress");
  if (span) span.textContent = message;
  if (progress) progress.hidden = !busy;
}

function runAction(action, { write = false } = {}) {
  return async (event) => {
    event?.preventDefault();
    if (write && writeBusy) return;
    const origin = event?.currentTarget;
    const button = origin?.matches?.("button")
      ? origin
      : origin?.matches?.("form")
        ? origin.querySelector("button[type='submit']")
        : event?.target?.closest?.("button") || null;
    const wasDisabled = button?.disabled;
    if (button) button.disabled = true;
    if (write) writeBusy = true;
    try {
      await action(event);
    } catch (error) {
      if (!els.appShell.hidden) {
        operationStatus(error.message || "İşlem tamamlanamadı.");
        await window.tahsilatApi.notify({ type: "error", title: "İşlem tamamlanamadı", message: error.message || "Bağlantıyı kontrol edip tekrar deneyin." });
      }
    } finally {
      if (button) button.disabled = wasDisabled;
      if (write) {
        writeBusy = false;
        renderDayStatus();
        renderPaymentAvailability();
        refreshFromStore();
      }
    }
  };
}

function renderAdminSchoolFilter() {
  const wrap = els.adminSchoolFilterWrap || document.querySelector("#adminSchoolFilterWrap");
  const select = els.adminSchoolFilter || document.querySelector("#adminSchoolFilter");
  const studentSchoolWrap = document.querySelector("#studentSchoolFieldWrap");
  const studentSchoolSelect = document.querySelector("#studentSchool");

  if (!isAdmin()) {
    if (wrap) wrap.hidden = true;
    if (studentSchoolWrap) studentSchoolWrap.hidden = true;
    state.selectedSchool = "all";
    return;
  }

  if (wrap) wrap.hidden = false;
  if (studentSchoolWrap) studentSchoolWrap.hidden = false;

  const schoolMap = new Map([
    [1, "Okul 1"],
    [2, "Okul 2"],
  ]);

  (state.schools || []).forEach((sc) => {
    if (sc && sc.id != null) {
      schoolMap.set(Number(sc.id), sc.name || `Okul ${sc.id}`);
    }
  });
  (state.students || []).forEach((st) => {
    const sid = st.schoolId ?? st.school_id;
    if (sid != null && Number.isFinite(Number(sid))) {
      const numId = Number(sid);
      if (!schoolMap.has(numId)) {
        schoolMap.set(numId, st.schoolName || `Okul ${numId}`);
      }
    }
  });

  if (select) {
    const nextHtml = [
      `<option value="all">Tüm okullar</option>`,
      ...[...schoolMap.entries()].map(([id, name]) => `<option value="${id}">${escapeHtml(name)}</option>`),
    ].join("");

    if (select.dataset.optionsHash !== nextHtml) {
      select.innerHTML = nextHtml;
      select.dataset.optionsHash = nextHtml;
    }

    if (!initialSchoolAppliedForSession && state.schoolId && schoolMap.has(Number(state.schoolId))) {
      initialSchoolAppliedForSession = true;
      state.selectedSchool = String(state.schoolId);
    }

    const currentPref = String(state.selectedSchool || select.value || "all");
    const validValue = currentPref === "all" || schoolMap.has(Number(currentPref)) ? currentPref : "all";
    if (select.value !== validValue) {
      select.value = validValue;
    }
    state.selectedSchool = validValue;
  }

  if (studentSchoolSelect) {
    const studentOptionsHtml = [...schoolMap.entries()]
      .map(([id, name]) => `<option value="${id}">${escapeHtml(name)}</option>`)
      .join("");
    if (studentSchoolSelect.dataset.optionsHash !== studentOptionsHtml) {
      const currentVal = studentSchoolSelect.value;
      studentSchoolSelect.innerHTML = studentOptionsHtml;
      studentSchoolSelect.dataset.optionsHash = studentOptionsHtml;
      if (currentVal && schoolMap.has(Number(currentVal))) {
        studentSchoolSelect.value = currentVal;
      }
    }
  }
}

function applyPermissions() {
  const navBills = document.querySelector("#navBills");
  if (navBills) navBills.hidden = !isAdmin();
  if (!isAdmin() && state.activeView === "bills") {
    state.activeView = "students";
  }

  renderAdminSchoolFilter();
  renderDayStatus();
  renderPaymentAvailability();

  const deleteStudentBtn = document.querySelector("#deleteStudentBtn");
  if (deleteStudentBtn) {
    const hasStudentId = Boolean(document.querySelector("#studentId")?.value);
    deleteStudentBtn.hidden = !hasStudentId || !can("student:delete");
  }

  const exportBtn = document.querySelector("#exportBtn");
  if (exportBtn) exportBtn.hidden = !can("data:export");

  const templateBtn = document.querySelector("#excelTemplateBtn");
  if (templateBtn) templateBtn.hidden = !can("data:export");

  const importBtn = document.querySelector("#excelImportBtn");
  if (importBtn) importBtn.hidden = !can("data:import");

  const backupBtn = document.querySelector("#backupBtn");
  if (backupBtn) backupBtn.hidden = !can("data:export");

  const quickBackupBtn = document.querySelector("#quickBackupBtn");
  if (quickBackupBtn) quickBackupBtn.hidden = !can("data:export");

  const restoreBtn = document.querySelector("#restoreBtn");
  if (restoreBtn) restoreBtn.hidden = !can("data:restore");

  const mockDataBtn = document.querySelector("#mockDataBtn");
  if (mockDataBtn) mockDataBtn.hidden = !can("data:restore");

  if (els.dataMenu) {
    const visibleItems = [...els.dataMenu.querySelectorAll(".menu-panel button")].filter((btn) => !btn.hidden);
    els.dataMenu.hidden = visibleItems.length === 0;
  }
}

function apply(result) {
  if (els.appShell.hidden) return result;
  state.students = result.students;
  state.receipts = result.receipts;
  state.dayClosures = result.dayClosures || [];
  if (Array.isArray(result.schools)) state.schools = result.schools;
  if (result.role) state.role = result.role;
  const resolvedSchool = resolveUserSchoolId(null, result);
  if (resolvedSchool) {
    state.schoolId = resolvedSchool;
    if (!initialSchoolAppliedForSession) {
      state.selectedSchool = resolvedSchool;
    }
  }
  if (result.businessDate) {
    const previous = state.businessDate;
    state.businessDate = result.businessDate;
    if (els.dailyDate && (!els.dailyDate.value || els.dailyDate.value === previous)) {
      els.dailyDate.value = result.businessDate;
    }
  }
  return result;
}

function anyModalOpen() {
  return [
    els.receiptEditModal,
    els.studentModal,
    els.paymentModal,
    els.bulkPaymentModal,
    els.monthsModal,
    document.querySelector("#pgStudentModal"),
    document.querySelector("#pgPaymentModal"),
    document.querySelector("#meterModal"),
    document.querySelector("#billModal"),
  ].some((dialog) => dialog?.open);
}

const numberFormat = new Intl.NumberFormat("tr-TR", { maximumFractionDigits: 0 });

function currency(value) {
  return `${numberFormat.format(Number(value || 0))} ₺`;
}

// ============================================================================
// UYGULAMA İÇİ BELGE / DEKONT ÖNİZLEME MODALI (MOBİL & WEB GERİ DÖNÜŞ UYUMLU)
// ============================================================================
function closePrintablePreviewModal() {
  const overlay = document.querySelector("#inAppDocPreviewModal");
  if (overlay) {
    overlay.remove();
  }
  document.body.style.overflow = "";
}

function openPrintablePreviewModal(html, { title = "Belge Önizleme" } = {}) {
  closePrintablePreviewModal();

  const overlay = document.createElement("div");
  overlay.id = "inAppDocPreviewModal";
  overlay.setAttribute("role", "dialog");
  overlay.setAttribute("aria-modal", "true");
  overlay.style.cssText = [
    "position:fixed",
    "inset:0",
    "z-index:99999",
    "display:flex",
    "flex-direction:column",
    "background:#0f172a",
    "padding-top:env(safe-area-inset-top, 0px)",
    "padding-bottom:env(safe-area-inset-bottom, 0px)",
  ].join(";");

  const toolbar = document.createElement("div");
  toolbar.style.cssText = [
    "display:flex",
    "align-items:center",
    "justify-content:space-between",
    "gap:10px",
    "padding:10px 14px",
    "background:#16171b",
    "color:#ffffff",
    "border-bottom:1px solid rgba(255,255,255,0.14)",
    "flex:none",
  ].join(";");

  const backBtn = document.createElement("button");
  backBtn.type = "button";
  backBtn.textContent = "← Geri Dön";
  backBtn.style.cssText = [
    "height:36px",
    "padding:0 14px",
    "border-radius:6px",
    "border:1px solid rgba(255,255,255,0.28)",
    "background:#272930",
    "color:#ffffff",
    "font-size:13.5px",
    "font-weight:600",
    "cursor:pointer",
    "white-space:nowrap",
  ].join(";");

  const titleEl = document.createElement("strong");
  titleEl.textContent = title;
  titleEl.style.cssText = [
    "font-size:13.5px",
    "font-weight:600",
    "color:#e2e8f0",
    "overflow:hidden",
    "text-overflow:ellipsis",
    "white-space:nowrap",
  ].join(";");

  const printBtn = document.createElement("button");
  printBtn.type = "button";
  printBtn.textContent = "Yazdır / PDF";
  printBtn.style.cssText = [
    "height:36px",
    "padding:0 14px",
    "border-radius:6px",
    "border:0",
    "background:#c9a865",
    "color:#16171b",
    "font-size:13.5px",
    "font-weight:700",
    "cursor:pointer",
    "white-space:nowrap",
  ].join(";");

  toolbar.append(backBtn, titleEl, printBtn);

  const frameWrap = document.createElement("div");
  frameWrap.style.cssText = [
    "flex:1",
    "min-height:0",
    "overflow:auto",
    "-webkit-overflow-scrolling:touch",
    "background:#e2e8f0",
    "padding:10px",
  ].join(";");

  const iframe = document.createElement("iframe");
  iframe.title = title;
  iframe.style.cssText = [
    "width:100%",
    "height:100%",
    "min-height:78vh",
    "border:0",
    "border-radius:6px",
    "background:#ffffff",
    "box-shadow:0 4px 20px rgba(15,23,42,0.18)",
  ].join(";");

  frameWrap.appendChild(iframe);
  overlay.append(toolbar, frameWrap);
  document.body.appendChild(overlay);
  document.body.style.overflow = "hidden";

  const frameDoc = iframe.contentWindow?.document;
  if (frameDoc) {
    frameDoc.open();
    frameDoc.write(html);
    frameDoc.close();
  }

  let closedByPop = false;
  const onPopState = () => {
    closedByPop = true;
    window.removeEventListener("popstate", onPopState);
    document.removeEventListener("keydown", onKeyDown);
    closePrintablePreviewModal();
  };

  const onKeyDown = (event) => {
    if (event.key === "Escape") {
      cleanupAndClose();
    }
  };

  function cleanupAndClose() {
    window.removeEventListener("popstate", onPopState);
    document.removeEventListener("keydown", onKeyDown);
    closePrintablePreviewModal();
    if (!closedByPop && window.history.state?.docPreviewOpen) {
      window.history.back();
    }
  }

  try {
    window.history.pushState({ ...(window.history.state || {}), docPreviewOpen: true }, "");
    window.addEventListener("popstate", onPopState);
  } catch {
    // History API kısıtlıysa yalnızca butonla kapatılır
  }

  document.addEventListener("keydown", onKeyDown);
  backBtn.addEventListener("click", cleanupAndClose);
  printBtn.addEventListener("click", () => {
    try {
      iframe.contentWindow?.focus();
      iframe.contentWindow?.print();
    } catch {
      window.print();
    }
  });
}

async function normalizeData() {
  if (store.kind === "supabase") return;
  let changed = false;
  if (!Array.isArray(state.students)) state.students = [];
  if (!Array.isArray(state.receipts)) state.receipts = [];

  state.students.forEach((student) => {
    if (!Array.isArray(student.installments)) {
      student.installments = [];
      changed = true;
    }
    student.installments.forEach((item, index) => {
      if (!item.dueYear) {
        const rawMonth = Number(student.startMonth || 0) + index;
        item.dueYear = currentYear + Math.floor(rawMonth / 12);
        changed = true;
      }
      if (!item.month) {
        item.month = monthNames[item.monthIndex];
        changed = true;
      }
      if (!item.type) {
        item.type = "tuition";
        changed = true;
      }
    });
    if (!Number.isFinite(Number(student.stationeryFee))) {
      student.stationeryFee = 0;
      changed = true;
    }
    const stationeryInstallment = student.installments.find((item) => item.type === "stationery");
    if (stationeryInstallment) {
      const stationeryFee = Number(stationeryInstallment.amount || 0);
      if (Number(student.stationeryFee || 0) !== stationeryFee) {
        student.stationeryFee = stationeryFee;
        changed = true;
      }
    } else if (Number(student.stationeryFee || 0) > 0) {
      const item = buildStationeryInstallment(Number(student.stationeryFee || 0), Number(student.startMonth || 0), currentYear);
      if (item) {
        student.installments.push(item);
        changed = true;
      }
    }
  });
  if (changed) apply(await store.saveStudents(state.students));
}

function statusLabel(status) {
  if (status === "paid") return "Ödendi";
  if (status === "overdue") return "Gecikti";
  return "Açık";
}

function installmentTypeLabel(item) {
  return item?.type === "stationery" ? "Kırtasiye" : "Eğitim";
}

function installmentKind(item) {
  return item?.type === "stationery" ? "stationery" : "tuition";
}

function studentCategoryTotals(student) {
  return (student.installments || []).reduce(
    (acc, item) => {
      const bucket = item.type === "stationery" ? "stationery" : "tuition";
      acc[bucket].total += Number(item.amount || 0);
      acc[bucket].paid += Number(item.paidAmount || 0);
      acc[bucket].remaining += installmentRemaining(item);
      return acc;
    },
    {
      tuition: { total: 0, paid: 0, remaining: 0 },
      stationery: { total: 0, paid: 0, remaining: 0 },
    }
  );
}

function render() {
  applyPermissions();
  renderMetrics();
  if (state.activeView === "students") renderStudents();
  if (state.activeView === "payments") {
    renderPaymentFilter();
    renderInstallments();
  }
  if (state.activeView === "daily") renderDailyCollections();
  if (state.activeView === "receipts") renderReceipts();
  if (state.activeView === "vinov") renderVinovSection();
  if (state.activeView === "playgroup") renderPlaygroup();
  if (state.activeView === "pgReport") renderPlaygroupMonthlyReport();
  if (state.activeView === "bills" && isAdmin()) renderBills();
}

function renderBillsNavCount() {
  const navCount = document.querySelector("#navBillsCount");
  if (!navCount) return;
  if (!isAdmin()) {
    navCount.textContent = "";
    return;
  }
  const visibleMeterIds = new Set(getVisibleMeters().map((m) => m.id));
  const visibleBillCount = (billsState.bills || []).filter((b) => visibleMeterIds.has(b.meter_id)).length;
  navCount.textContent = visibleBillCount || "";
}

function renderMetrics() {
  const visibleStudents = getVisibleStudents();
  const visibleReceipts = getVisibleReceipts();

  

  const totals = visibleStudents.reduce(
    (acc, student) => {
      const item = studentTotals(student);
      acc.total += item.total;
      acc.paid += item.paid;
      acc.remaining += item.remaining;
      acc.overdue += student.installments.filter((ins) => installmentStatus(ins) === "overdue").length;
      return acc;
    },
    { total: 0, paid: 0, remaining: 0, overdue: 0 }
  );

  if (els.savedCount) els.savedCount.textContent = `${visibleStudents.length} öğrenci · ${visibleReceipts.length} makbuz`;
  if (els.totalAmount) els.totalAmount.textContent = currency(totals.total);
  if (els.paidAmount) els.paidAmount.textContent = currency(totals.paid);
  if (els.remainingAmount) els.remainingAmount.textContent = currency(totals.remaining);
  if (els.overdueCount) els.overdueCount.textContent = totals.overdue;
  if (els.overdueFigure) els.overdueFigure.classList.toggle("on", totals.overdue > 0);

  if (els.navStudents) els.navStudents.textContent = visibleStudents.length || "";
  if (els.navReceipts) els.navReceipts.textContent = visibleReceipts.length || "";
  if (els.navOverdue) els.navOverdue.textContent = totals.overdue || "";
  if (els.navDaily) els.navDaily.textContent = getDailyRows(new Date()).length || "";
  if (els.navVinovCount) {
    els.navVinovCount.textContent = visibleStudents.filter(isVinovStudent).length || "";
  }
  if (els.navPlaygroupCount) {
    els.navPlaygroupCount.textContent = getVisiblePlaygroupStudents().length || "";
  }

  renderBillsNavCount();

  const ratio = totals.total > 0 ? Math.round((totals.paid / totals.total) * 100) : 0;
  if (els.collectionBar) els.collectionBar.style.width = `${ratio}%`;
  if (els.collectionLabel) els.collectionLabel.textContent = visibleStudents.length
    ? `Tahsilat oranı %${ratio}`
    : "Henüz kayıt yok";

  const period = `${monthNames[new Date().getMonth()]} ${currentYear}`;
  if (els.periodLabel) {
    els.periodLabel.textContent = visibleStudents.length
      ? `${period} · ${totals.overdue ? `${totals.overdue} taksit gecikmede` : "geciken taksit yok"}`
      : period;
  }
}

function renderStudents() {
  if (!els.studentRows) return;
  const visibleStudents = getVisibleStudents();
  const query = state.search.toLocaleLowerCase("tr-TR");
  const rows = visibleStudents.filter((student) => {
    const haystack = [student.name, student.motherName, student.motherPhone, student.fatherName, student.fatherPhone]
      .join(" ")
      .toLocaleLowerCase("tr-TR");
    if (!haystack.includes(query)) return false;
    if (state.studentStatusFilter === "all") return true;
    if (state.studentStatusFilter === "open") return studentTotals(student).remaining > 0;
    return studentStatus(student) === state.studentStatusFilter;
  });

  if (!rows.length) {
    const filterLabels = {
      overdue: "Geciken taksiti olan öğrenci yok.",
      open: "Borcu kalan öğrenci yok; hepsi tamamlanmış.",
      paid: "Ödemesi tamamlanan öğrenci yok.",
    };
    let empty;
    if (!visibleStudents.length) {
      empty = `<strong>Henüz öğrenci eklenmedi</strong>
               <p>İlk öğrenciyi ekleyin; toplam tutarı girdiğinizde taksit planı otomatik oluşur.</p>
               <button class="primary-button" type="button" data-action="new-student">Öğrenci ekle</button>`;
    } else if (state.search) {
      empty = `<strong>Eşleşen kayıt yok</strong>
               <p>“${escapeHtml(state.search)}” için sonuç bulunamadı. Ad, veli adı veya telefonun bir kısmını yazmayı deneyin.</p>`;
    } else {
      empty = `<strong>Kayıt yok</strong>
               <p>${filterLabels[state.studentStatusFilter] || "Bu filtreye uyan öğrenci yok."}</p>`;
    }
    els.studentRows.innerHTML = `<tr><td colspan="9"><div class="empty">${empty}</div></td></tr>`;
    return;
  }

  els.studentRows.innerHTML = rows
    .map((student) => {
      const totals = studentTotals(student);
      const categoryTotals = studentCategoryTotals(student);
      const openInstallments = unpaidInstallments(student);
      const status = studentStatus(student);
      const hasOverdue = status === "overdue";
      const vinovBadge = isVinovStudent(student)
        ? ` <span class="tag now" style="margin-left:6px;vertical-align:middle;">vinov</span>`
        : "";
      const schoolBadge = isAdmin() && state.selectedSchool === "all" && student.schoolName
        ? ` <span class="tag" style="margin-left:6px;vertical-align:middle;">${escapeHtml(student.schoolName)}</span>`
        : "";

      const count = student.installments.length;
      const paidCount = count - openInstallments.length;
      const ratio = totals.total > 0 ? Math.round((totals.paid / totals.total) * 100) : 0;
      const tone = status === "paid" ? "done" : hasOverdue ? "late" : "";

      return `
        <tr class="${hasOverdue ? "is-overdue" : ""}">
          <td class="col-name">
            <button class="person person-link" type="button" data-action="months" data-id="${student.id}"
              title="${escapeHtml(student.name)} — taksit aylarını aç">
              <strong>${escapeHtml(student.name)}${vinovBadge}${schoolBadge}</strong>
              <span>${currency(totals.total)} toplam</span>
            </button>
          </td>
          <td>
            <div class="person dim">
              <strong>${escapeHtml(student.motherName || "—")}</strong>
              <span>${escapeHtml(student.motherPhone || "—")}</span>
            </div>
          </td>
          <td>
            <div class="person dim">
              <strong>${escapeHtml(student.fatherName || "—")}</strong>
              <span>${escapeHtml(student.fatherPhone || "—")}</span>
            </div>
          </td>
          <td>
            <div class="progress ${tone}" title="${count} taksitin ${paidCount} tanesi tamamlandı">
              <div class="track"><i style="width: ${ratio}%"></i></div>
              <span class="progress-label">${paidCount}/${count}</span>
            </div>
          </td>
          <td class="num"><span class="money ${totals.paid ? "" : "zero"}">${currency(totals.paid)}</span></td>
          <td class="num"><span class="money ${categoryTotals.tuition.remaining ? "due" : "zero"}">${currency(categoryTotals.tuition.remaining)}</span></td>
          <td class="num"><span class="money ${categoryTotals.stationery.remaining ? "due" : "zero"}">${currency(categoryTotals.stationery.remaining)}</span></td>
          <td><span class="status ${status}">${statusLabel(status)}</span></td>
          <td class="actions-cell">
            <div class="row-actions">
              <button class="small-button accent" type="button" data-action="pay" data-id="${student.id}" ${
        !openInstallments.length ? "disabled" : ""
      }>Ödeme al</button>
              <button class="small-button" type="button" data-action="edit" data-id="${student.id}">Düzenle</button>
            </div>
          </td>
        </tr>
      `;
    })
    .join("");
  renderPaymentAvailability();
}

function renderVinovSection() {
  const listEl = document.querySelector("#vinovRows");
  const summaryEl = document.querySelector("#vinovSummary");
  const allVinov = getVisibleStudents().filter(isVinovStudent);

  if (els.navVinovCount) {
    els.navVinovCount.textContent = allVinov.length || "";
  }

  if (!listEl) return;

  const totals = allVinov.reduce(
    (acc, student) => {
      const t = studentTotals(student);
      acc.count += 1;
      acc.total += t.total;
      acc.paid += t.paid;
      acc.remaining += t.remaining;
      return acc;
    },
    { count: 0, total: 0, paid: 0, remaining: 0 }
  );

  if (summaryEl) {
    summaryEl.innerHTML = `
      <div class="stat-card"><span>Vinovlu Öğrenci</span><strong>${totals.count}</strong></div>
      <div class="stat-card"><span>Toplam Tutar</span><strong>${currency(totals.total)}</strong></div>
      <div class="stat-card"><span>Ödenen</span><strong class="pos">${currency(totals.paid)}</strong></div>
      <div class="stat-card"><span>Kalan Borç</span><strong class="due">${currency(totals.remaining)}</strong></div>
    `;
  }

  const query = String(state.search || "").trim().toLocaleLowerCase("tr-TR");
  const rows = allVinov.filter((student) => {
    if (!query) return true;
    const haystack = [
      student.name,
      student.motherName,
      student.motherPhone,
      student.fatherName,
      student.fatherPhone,
    ]
      .join(" ")
      .toLocaleLowerCase("tr-TR");
    return haystack.includes(query);
  });

  if (!rows.length) {
    listEl.innerHTML = `
      <tr>
        <td colspan="7">
          <div class="empty">
            <strong>Vinovlu öğrenci kaydı bulunamadı</strong>
            <p>Öğrenci eklerken veya düzenlerken "Vinovlu öğrenci" kutusunu işaretleyerek buradan takip edebilirsiniz.</p>
          </div>
        </td>
      </tr>`;
    return;
  }

  listEl.innerHTML = rows
    .map((student) => {
      const t = studentTotals(student);
      const openIns = unpaidInstallments(student);
      const st = studentStatus(student);
      const contact = [
        student.motherName || student.motherPhone
          ? `Anne: ${[student.motherName, student.motherPhone].filter(Boolean).join(" · ")}`
          : "",
        student.fatherName || student.fatherPhone
          ? `Baba: ${[student.fatherName, student.fatherPhone].filter(Boolean).join(" · ")}`
          : "",
      ]
        .filter(Boolean)
        .join(" / ");

      return `
        <tr class="${st === "overdue" ? "is-overdue" : ""}">
          <td>
            <button class="person person-link" type="button" data-action="months" data-id="${student.id}">
              <strong>${escapeHtml(student.name)}</strong>
              <span>${openIns.length} kalan taksit</span>
            </button>
          </td>
          <td><span class="muted">${escapeHtml(contact || "—")}</span></td>
          <td class="num"><span class="money">${currency(t.total)}</span></td>
          <td class="num"><span class="money ${t.paid ? "" : "zero"}">${currency(t.paid)}</span></td>
          <td class="num"><span class="money ${t.remaining ? "due" : "zero"}">${currency(t.remaining)}</span></td>
          <td class="pg-status-cell ${st}"><span class="status ${st}">${statusLabel(st)}</span></td>
          <td class="actions-cell">
            <div class="row-actions">
              <button class="small-button accent" type="button" data-action="pay" data-id="${student.id}" ${
                !openIns.length ? "disabled" : ""
              }>Ödeme al</button>
              <button class="small-button" type="button" data-action="edit" data-id="${student.id}">Düzenle</button>
            </div>
          </td>
        </tr>`;
    })
    .join("");
  renderPaymentAvailability();
}

function openMonthsModal(studentId) {
  const student = state.students.find((item) => item.id === studentId);
  if (!student) { els.monthsModal?.close(); return; }
  els.monthsModal.dataset.studentId = studentId;

  const openInstallments = unpaidInstallments(student);
  const totals = studentTotals(student);
  els.monthsTitle.textContent = student.name;
  els.monthsSubtitle.textContent = `${openInstallments.length} kalan taksit, toplam ${currency(totals.remaining)} açık bakiye`;
  els.monthsList.innerHTML = openInstallments.length
    ? openInstallments
        .map((item) => {
          const status = installmentStatus(item);
          const remaining = installmentRemaining(item);
          return `
            <article class="month-row">
              <div>
                <strong>${escapeHtml(installmentLabel(item))}</strong>
                <span class="status ${status}">${statusLabel(status)}</span>
              </div>
              <div class="month-amount">${currency(remaining)}</div>
              <button class="small-button accent" type="button" data-action="pay-installment" data-student="${student.id}" data-installment="${item.id}">Ödeme al</button>
            </article>
          `;
        })
        .join("")
    : `<div class="empty"><strong>Kalan taksit yok</strong><p>Bu öğrencinin tüm taksitleri tahsil edilmiş.</p></div>`;

  if (!els.monthsModal.open) els.monthsModal.showModal();
  renderPaymentAvailability();
}

function renderPaymentFilter() {
  if (!els.paymentStudentFilter) return;
  const visibleStudents = getVisibleStudents();
  const previous = els.paymentStudentFilter.value;
  els.paymentStudentFilter.innerHTML = [
    `<option value="all">Tüm öğrenciler</option>`,
    ...visibleStudents.map((student) => `<option value="${student.id}">${escapeHtml(student.name)}</option>`),
  ].join("");
  const stillExists = previous && visibleStudents.some((student) => student.id === previous);
  els.paymentStudentFilter.value = stillExists ? previous : "all";
  renderBulkStudentOptions();
}

function renderBulkStudentOptions() {
  if (!els.bulkStudentId) return;
  const previous = els.bulkStudentId.value;
  const payable = getVisibleStudents().filter((student) => studentTotals(student).remaining > 0);
  els.bulkStudentId.innerHTML = payable.length
    ? payable.map((student) => `<option value="${student.id}">${escapeHtml(student.name)}</option>`).join("")
    : `<option value="">Borcu kalan öğrenci yok</option>`;
  els.bulkStudentId.value = payable.some((student) => student.id === previous) ? previous : payable[0]?.id || "";
}

function renderInstallments() {
  if (!els.installmentList) return;
  const visibleStudents = getVisibleStudents();
  const filter = els.paymentStudentFilter?.value || "all";
  const openOnly = Boolean(els.openOnlyFilter?.checked);
  const groups = new Map();
  let totalRows = 0;
  renderStudentStatementAvailability();

  visibleStudents.forEach((student) => {
    if (filter !== "all" && student.id !== filter) return;
    student.installments.forEach((item) => {
      if (openOnly && installmentStatus(item) === "paid") return;
      const key = Number(item.dueYear) * 12 + Number(item.monthIndex);
      if (!groups.has(key)) groups.set(key, { key, month: item.month, year: item.dueYear, items: [] });
      groups.get(key).items.push({ student, item });
      totalRows++;
    });
  });

  if (!groups.size) {
    els.installmentList.innerHTML = `
      <div class="empty">
        ${
          openOnly && visibleStudents.length
            ? `<strong>Açık taksit yok</strong>
               <p>${
                 filter === "all" ? "Tüm taksitler tahsil edilmiş." : "Seçili öğrencinin tüm taksitleri tahsil edilmiş."
               } Geçmişi görmek için “Sadece açık taksitler” işaretini kaldırın.</p>`
            : `<strong>Taksit kaydı yok</strong>
               <p>${
                 filter === "all"
                   ? "Öğrenci ekledikçe taksitler burada vade ayına göre listelenir."
                   : "Seçili öğrencinin taksit planı bulunmuyor."
               }</p>`
        }
      </div>`;
    return;
  }

  const ordered = [...groups.values()].sort((a, b) => a.key - b.key);
  const now = new Date();
  const currentKey = now.getFullYear() * 12 + now.getMonth();

  if (!state.openMonths) {
    state.openMonths = new Set();
    if (totalRows <= 15) ordered.forEach((group) => state.openMonths.add(group.key));
  }

  els.installmentList.innerHTML = ordered
    .map((group) => {
      const isOpen = state.openMonths.has(group.key);
      const open = group.items.filter(({ item }) => installmentStatus(item) !== "paid");
      const openSum = open.reduce((sum, { item }) => sum + installmentRemaining(item), 0);
      const late = group.items.some(({ item }) => installmentStatus(item) === "overdue");

      const tags = [
        group.key === currentKey ? `<span class="tag now">bu ay</span>` : "",
        late ? `<span class="tag late">gecikmiş</span>` : "",
      ].join("");

      const body = `<div class="group-body">
        <div class="row list-head">
          <div>Öğrenci</div>
          <div>Dönem</div>
          <div class="right">Taksit</div>
          <div class="right">Ödenen</div>
          <div class="right">Kalan</div>
          <div>Durum</div>
          <div></div>
        </div>
        ${group.items
          .map(({ student, item }) => {
            const status = installmentStatus(item);
            const remaining = installmentRemaining(item);
            return `
              <div class="row">
                <div class="cell"><strong>${escapeHtml(student.name)}</strong></div>
                <div class="cell"><div class="value muted">${escapeHtml(installmentLabel(item))}</div></div>
                <div class="cell right"><div class="value">${currency(item.amount)}</div></div>
                <div class="cell right"><div class="value ${item.paidAmount ? "" : "muted"}">${currency(
              item.paidAmount
            )}</div></div>
                <div class="cell right"><div class="value ${remaining ? "" : "muted"}">${currency(remaining)}</div></div>
                <div class="cell"><span class="status ${status}">${statusLabel(status)}</span></div>
                <div class="cell right">
                  <button class="small-button ${status === "paid" ? "" : "accent"}" type="button"
                    data-action="pay-installment" data-student="${student.id}" data-installment="${item.id}"
                    ${status === "paid" ? "disabled" : ""}>Ödeme al</button>
                </div>
              </div>`;
          })
          .join("")}
      </div>`;

      return `
        <details class="month-group ${late ? "late" : ""}" data-key="${group.key}" ${isOpen ? "open" : ""}>
          <summary class="group-head">
            <svg class="chev" viewBox="0 0 10 6" aria-hidden="true"><path d="M1 1l4 4 4-4" /></svg>
            <h3>${escapeHtml(group.month)} ${group.year}</h3>
            ${tags}
            <div class="rule"></div>
            <div class="group-sum">${
              open.length
                ? `<b>${open.length}</b> açık · <b>${currency(openSum)}</b>`
                : `${group.items.length} taksit · tamamı tahsil edildi`
            }</div>
            <button class="small-button group-pdf" type="button" data-action="unpaid-month-pdf" data-key="${group.key}"
              title="${escapeHtml(group.month)} ${group.year} ödenmeyen taksit listesini PDF al">Ödenmeyen PDF</button>
          </summary>
          ${body}
        </details>`;
    })
    .join("");

  els.installmentList.querySelectorAll("details.month-group").forEach((node) => {
    node.addEventListener("toggle", () => {
      const key = Number(node.dataset.key);
      if (node.open) state.openMonths.add(key);
      else state.openMonths.delete(key);
    });
  });
  renderPaymentAvailability();
}

function renderStudentStatementAvailability() {
  if (!els.studentStatementPdfBtn) return;
  const student = getVisibleStudents().find((item) => item.id === els.paymentStudentFilter?.value);
  els.studentStatementPdfBtn.disabled = !student;
  els.studentStatementPdfBtn.title = student ? `${student.name} ekstresi` : "Ekstre için tek öğrenci seçin";
}

function selectedDailyDate() {
  return els.dailyDate?.value || localDateKey(new Date());
}

function paymentDay() {
  return state.businessDate || localDateKey(new Date());
}

function dayClosure(day) {
  return (state.dayClosures || []).find((item) => item.day === day && item.closed);
}

function dayRecord(day) {
  return (state.dayClosures || []).find((item) => item.day === day);
}

function formatClosureTime(value) {
  if (!value) return "";
  return new Date(value).toLocaleString("tr-TR", {
    timeZone: "Europe/Istanbul",
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  });
}

function isPaymentDayClosed() {
  return Boolean(dayClosure(paymentDay()));
}

function renderDayStatus() {
  if (!els.dayStatus || !els.closeDayBtn || !els.reopenDayBtn) return;
  const day = selectedDailyDate();
  const record = dayRecord(day);
  const closure = record?.closed ? record : null;
  const isClosed = Boolean(closure);
  const canClose = can("day:close");
  const canReopen = can("day:reopen");
  const isFuture = day > paymentDay();

  els.dayStatus.textContent = isClosed ? "Gün kapalı" : "Gün açık";
  els.dayStatus.closest(".day-closing")?.classList.toggle("closed", isClosed);
  els.dayStatusDetail.textContent = isClosed
    ? `${closure.closed_by_name || "Admin"} kapattı${closure.closed_at ? ` · ${formatClosureTime(closure.closed_at)}` : ""}`
    : isFuture
      ? "İleri tarih kapatılamaz."
      : "Ödeme alınabilir.";

  els.closeDayBtn.hidden = !canClose || isClosed;
  els.reopenDayBtn.hidden = !canReopen || !isClosed;
  els.closeDayBtn.disabled = writeBusy || isFuture || !canClose;
  els.reopenDayBtn.disabled = writeBusy || !canReopen;
}

function renderPaymentAvailability() {
  const closed = isPaymentDayClosed();
  document.querySelectorAll(".payment-day-notice").forEach((node) => {
    node.hidden = !closed;
    node.textContent = `${localDateLabel(paymentDay())} kapalı. Yeni ödeme alınamaz.`;
  });

  document.querySelectorAll("[data-action='pay'], [data-action='pay-installment']").forEach((button) => {
    if (!button.dataset.dayLockedBase) {
      button.dataset.dayLockedBase = button.disabled ? "disabled" : "enabled";
    }
    button.disabled = closed || button.dataset.dayLockedBase === "disabled";
  });

  [els.paymentForm, els.bulkPaymentForm].forEach((form) => {
    if (!form) return;
    form.querySelectorAll("input, select, button[type='submit'], [data-payment-kind]").forEach((control) => {
      if (!control.dataset.dayLockedBase) {
        control.dataset.dayLockedBase = control.disabled ? "disabled" : "enabled";
      }
      control.disabled = closed || control.dataset.dayLockedBase === "disabled";
    });
  });
}

async function changeDayClosed(closed) {
  assertPermission(
    closed ? "day:close" : "day:reopen",
    null,
    closed ? "Gün kapatma yetkiniz bulunmuyor." : "Günü yeniden açma yetkiniz bulunmuyor."
  );
  const day = selectedDailyDate();
  const expectedVersion = dayRecord(day)?.version || 0;
  const approved = await window.tahsilatApi.confirm({
    title: closed ? "Gün kapatılsın mı?" : "Gün yeniden açılsın mı?",
    message: `${localDateLabel(day)} ${closed ? "kapatılacak" : "yeniden açılacak"}.`,
    detail: closed
      ? "Bu tarihe yeni ödeme eklenemez ve mevcut ödeme değiştirilemez."
      : "Bu tarihte düzeltme yapılabilir. İş bitince günü tekrar kapatın.",
    confirmLabel: closed ? "Günü kapat" : "Yeniden aç",
    danger: closed,
  });
  if (!approved) return;

  apply(await store.setDayClosed(day, closed, expectedVersion));
  render();
  operationStatus(`${localDateLabel(day)} ${closed ? "kapatıldı" : "yeniden açıldı"}.`);
}

function getDailyRows(date = selectedDailyDate()) {
  const key = localDateKey(date);
  const visibleStudents = getVisibleStudents();
  return getVisibleReceipts()
    .filter((receipt) => localDateKey(receipt.date) === key)
    .map((receipt) => {
      const student =
        (receipt.studentId && visibleStudents.find((item) => item.id === receipt.studentId)) ||
        visibleStudents.find((item) => item.name === receipt.studentName) ||
        {};
      return {
        studentId: student.id || receipt.studentId || "",
        studentName: receipt.studentName,
        motherName: student.motherName || "",
        motherPhone: student.motherPhone || "",
        fatherName: student.fatherName || "",
        fatherPhone: student.fatherPhone || "",
        period: receipt.period || `${receipt.month} ${String(receipt.dueYear ?? "")}`.trim(),
        amount: Number(receipt.amount || 0),
        method: receipt.method || "-",
        note: receipt.note || "",
        paidAt: localDateLabel(receipt.date),
        receiptNumber: receipt.number || "",
        receiptId: receipt.id,
        receiptObj: receipt,
      };
    })
    .sort((a, b) => a.studentName.localeCompare(b.studentName, "tr-TR") || a.receiptNumber.localeCompare(b.receiptNumber, "tr-TR"));
}

function dailyTotals(rows) {
  return rows.reduce(
    (acc, row) => {
      acc.total += Number(row.amount || 0);
      acc.count += 1;
      if (row.method === "Nakit") acc.cash += Number(row.amount || 0);
      if (row.method === "Havale/EFT") acc.transfer += Number(row.amount || 0);
      if (row.method === "Kredi kartı") acc.card += Number(row.amount || 0);
      return acc;
    },
    { total: 0, count: 0, cash: 0, transfer: 0, card: 0 }
  );
}

function renderDailyCollections() {
  if (!els.dailyCollectionList) return;
  const rows = getDailyRows();
  const totals = dailyTotals(rows);
  renderDayStatus();

  if (els.dailyTotal) els.dailyTotal.textContent = currency(totals.total);
  if (els.dailyCount) els.dailyCount.textContent = totals.count;
  if (els.dailyCash) els.dailyCash.textContent = currency(totals.cash);
  if (els.dailyTransfer) els.dailyTransfer.textContent = currency(totals.transfer);
  if (els.dailyCard) els.dailyCard.textContent = currency(totals.card);

  if (!rows.length) {
    els.dailyCollectionList.innerHTML = `
      <div class="empty">
        <strong>Bu tarihte tahsilat yok</strong>
        <p>${escapeHtml(localDateLabel(selectedDailyDate()))} için kaydedilmiş ödeme bulunmuyor.</p>
      </div>`;
    renderPaymentAvailability();
    return;
  }

  const head = `
    <div class="row daily-row list-head">
      <div>Öğrenci</div>
      <div>Dönem</div>
      <div class="right">Tutar</div>
      <div>Yöntem</div>
      <div>Veli telefonu</div>
      <div>Not</div>
    </div>`;

  els.dailyCollectionList.innerHTML =
    head +
    rows
      .map(
        (row) => `
        <div class="row daily-row">
          <div class="cell"><strong>${escapeHtml(row.studentName)}</strong></div>
          <div class="cell"><div class="value muted">${escapeHtml(row.period)}</div></div>
          <div class="cell right"><div class="value">${currency(row.amount)}</div></div>
          <div class="cell"><div class="value muted">${escapeHtml(row.method)}</div></div>
          <div class="cell"><div class="value muted">${escapeHtml(row.motherPhone || row.fatherPhone || "-")}</div></div>
          <div class="cell"><div class="value muted">${escapeHtml(row.note || "-")}</div><div class="row-actions">${receiptActions(row.receiptObj)}</div></div>
        </div>`
      )
      .join("");
  renderPaymentAvailability();
}

function renderReceipts() {
  if (!els.receiptList) return;
  const visibleReceipts = getVisibleReceipts();
  if (!visibleReceipts.length) {
    els.receiptList.innerHTML = `
      <div class="empty">
        <strong>Henüz makbuz kesilmedi</strong>
        <p>Bir taksite ödeme aldığınızda makbuz otomatik oluşur ve burada listelenir.</p>
      </div>`;
    return;
  }

  const query = (document.querySelector("#receiptSearchInput")?.value || "")
    .trim()
    .toLocaleLowerCase("tr-TR");
  const methodFilter = document.querySelector("#receiptMethodFilter")?.value || "all";

  const filtered = visibleReceipts.filter((receipt) => {
    if (methodFilter !== "all" && (receipt.method || "") !== methodFilter) return false;
    if (!query) return true;
    const periodText = receipt.period || `${receipt.month || ""} ${String(receipt.dueYear ?? "")}`;
    const haystack = [receipt.number, receipt.studentName, periodText, receipt.method, receipt.note, receipt.createdByName]
      .join(" ")
      .toLocaleLowerCase("tr-TR");
    return haystack.includes(query);
  });

  if (!filtered.length) {
    els.receiptList.innerHTML = `
      <div class="empty">
        <strong>Eşleşen makbuz yok</strong>
        <p>Arama metnini veya yöntem filtresini değiştirerek tekrar deneyin.</p>
      </div>`;
    return;
  }

  const head = `
    <div class="row receipt-row list-head">
      <div>Makbuz no</div>
      <div>Öğrenci</div>
      <div>Dönem</div>
      <div class="right">Tutar</div>
      <div>Yöntem</div>
      <div class="right">Tarih</div>
      <div></div>
    </div>`;

  els.receiptList.innerHTML =
    head +
    filtered
      .map(
        (receipt) => `
        <div class="row receipt-row">
          <div class="cell"><strong class="receipt-number">${escapeHtml(receipt.number)}</strong></div>
          <div class="cell"><strong>${escapeHtml(receipt.studentName)}</strong></div>
          <div class="cell"><div class="value muted">${escapeHtml(
            receipt.period || `${receipt.month} ${String(receipt.dueYear ?? "")}`
          )}</div></div>
          <div class="cell right"><div class="value">${currency(receipt.amount)}</div></div>
          <div class="cell"><div class="value muted">${escapeHtml(receipt.method || "—")}${
            receipt.createdByName
              ? ` · <span class="staff-tag" title="Tahsilatı kaydeden kullanıcı">${escapeHtml(receipt.createdByName)}</span>`
              : ""
          }</div></div>
          <div class="cell right"><div class="value muted">${escapeHtml(receipt.date)}</div></div>
          <div class="cell right">
            <div class="row-actions">
              ${receiptActions(receipt)}
              <button class="small-button" type="button" data-action="pdf-receipt" data-id="${receipt.id}">PDF</button>
              <button class="small-button" type="button" data-action="word-receipt" data-id="${receipt.id}">Word</button>
            </div>
          </div>
        </div>
      `
      )
      .join("");
}

function openStudentModal(student) {
  const tuitionInstallments = (student?.installments || []).filter((item) => item.type !== "stationery");
  els.studentForm.reset();
  els.studentForm.dataset.version = student?.version ?? "";
  document.querySelector("#studentId").value = student?.id || "";
  document.querySelector("#studentName").value = student?.name || "";
  document.querySelector("#totalFee").value = student?.totalFee || "";
  document.querySelector("#stationeryFee").value = student?.stationeryFee || "";
  document.querySelector("#motherName").value = student?.motherName || "";
  document.querySelector("#motherPhone").value = student?.motherPhone || "";
  document.querySelector("#fatherName").value = student?.fatherName || "";
  document.querySelector("#fatherPhone").value = student?.fatherPhone || "";
  document.querySelector("#startMonth").value = student?.startMonth ?? 9;
  document.querySelector("#installmentCount").value = tuitionInstallments.length || 9;
  const vinovCheckbox = document.querySelector("#studentIsVinov");
  if (vinovCheckbox) vinovCheckbox.checked = isVinovStudent(student);
  const schoolSelect = document.querySelector("#studentSchool");
  if (schoolSelect) {
    renderAdminSchoolFilter();
    const defaultSchool =
      student?.schoolId ??
      student?.school_id ??
      (state.selectedSchool !== "all" ? state.selectedSchool : state.schoolId || "1");
    schoolSelect.value = String(defaultSchool);
  }
  els.modalTitle.textContent = student ? "Öğrenciyi düzenle" : "Öğrenci ekle";
  els.deleteStudentBtn.hidden = !student || !can("student:delete");
  updatePlanPreview();
  renderInstallmentEditor(tuitionInstallments.length ? tuitionInstallments : null, { useExistingAmounts: true });
  els.studentModal.showModal();
  document.querySelector("#studentName").focus();
}

function buildStudentStationeryInstallments(current, stationeryFee, startMonth) {
  const existing = (current?.installments || []).find((item) => item.type === "stationery");
  if (!(stationeryFee > 0)) return [];

  const item = existing || buildStationeryInstallment(stationeryFee, startMonth, currentYear);
  const paidAmount = Number(item.paidAmount || 0);
  return [
    {
      ...item,
      monthIndex: Number(startMonth),
      dueYear: item.dueYear || currentYear,
      month: monthNames[Number(startMonth)],
      amount: Math.max(stationeryFee, paidAmount),
      type: "stationery",
    },
  ];
}

function installmentEditorKey(item) {
  return `${item.monthIndex}-${item.dueYear}`;
}

function updateInstallmentEditorTotal() {
  const total = parseMoney(document.querySelector("#totalFee").value);
  const totalDraft = [...els.installmentEditor.querySelectorAll(".installment-amount")].reduce(
    (sum, input) => sum + parseMoney(input.value || 0),
    0
  );
  const totalNode = els.installmentEditor.querySelector(".installment-editor-total");
  if (!totalNode) return;
  const delta = totalDraft - total;
  totalNode.classList.toggle("warn", delta !== 0);
  totalNode.textContent = `Toplam ${currency(totalDraft)}${delta ? ` · fark ${currency(Math.abs(delta))}` : ""}`;
}

function renderInstallmentEditor(sourceInstallments = null, options = {}) {
  const { useExistingAmounts = true } = options;
  const total = parseMoney(document.querySelector("#totalFee").value);
  const count = Number(document.querySelector("#installmentCount").value);
  const startMonth = Number(document.querySelector("#startMonth").value);
  const currentStudentId = document.querySelector("#studentId").value;
  const currentStudent = state.students.find((student) => student.id === currentStudentId);
  const installments = sourceInstallments || currentStudent?.installments?.filter((item) => item.type !== "stationery") || null;

  if (!(total > 0) || !(count > 0)) {
    els.installmentEditor.innerHTML = "";
    return;
  }

  const generated = buildInstallments(total, startMonth, count);
  const existingByKey = new Map((installments || []).map((item) => [installmentEditorKey(item), item]));
  const rows = generated.map((item) => {
    const key = installmentEditorKey(item);
    const existing = existingByKey.get(key);
    const paidAmount = Number(existing?.paidAmount || 0);
    return {
      ...item,
      id: existing?.id || item.id,
      amount: useExistingAmounts ? Number(existing?.amount || item.amount) : item.amount,
      paidAmount,
      paidAt: existing?.paidAt || null,
      method: existing?.method || null,
      note: existing?.note || "",
    };
  });
  const totalDraft = rows.reduce((sum, item) => sum + Number(item.amount || 0), 0);
  const delta = totalDraft - total;
  const totalTone = delta === 0 ? "" : " warn";

  els.installmentEditor.innerHTML = `
    <div class="installment-editor-head">
      <strong>Taksit tutarları</strong>
      <span class="installment-editor-total${totalTone}">Toplam ${currency(totalDraft)}${delta ? ` · fark ${currency(Math.abs(delta))}` : ""}</span>
    </div>
    <div class="installment-editor-list">
      ${rows
        .map((item) => {
          const key = installmentEditorKey(item);
          return `
            <label class="installment-edit-row">
              <span>
                <strong>${escapeHtml(installmentLabel(item))}</strong>
                ${item.paidAmount ? `<em>${currency(item.paidAmount)} ödenmiş</em>` : ""}
              </span>
              <div class="input-affix">
                <input class="installment-amount" data-key="${key}" data-id="${item.id}" data-month-index="${item.monthIndex}"
                  data-due-year="${item.dueYear}" data-month="${escapeHtml(item.month)}" data-paid-amount="${item.paidAmount}"
                  data-paid-at="${escapeHtml(item.paidAt || "")}" data-method="${escapeHtml(item.method || "")}"
                  data-note="${escapeHtml(item.note || "")}" type="text" inputmode="decimal" data-money value="${Number(item.amount).toLocaleString("tr-TR", { maximumFractionDigits: 2 })}" />
                <span>₺</span>
              </div>
            </label>`;
        })
        .join("")}
    </div>
  `;

  els.installmentEditor.querySelectorAll(".installment-amount").forEach((input) => {
    input.addEventListener("input", updateInstallmentEditorTotal);
  });
}

function readInstallmentEditor() {
  return [...els.installmentEditor.querySelectorAll(".installment-amount")].map((input) => ({
    id: input.dataset.id || uid("ins"),
    monthIndex: Number(input.dataset.monthIndex),
    dueYear: Number(input.dataset.dueYear),
    month: input.dataset.month,
    type: "tuition",
    amount: parseMoney(input.value),
    paidAmount: Number(input.dataset.paidAmount || 0),
    paidAt: input.dataset.paidAt || null,
    method: input.dataset.method || null,
    note: input.dataset.note || "",
  }));
}

async function saveStudent(event) {
  event.preventDefault();
  const id = document.querySelector("#studentId").value || uid("stu");
  const current = state.students.find((student) => student.id === id);
  const totalFee = parseMoney(document.querySelector("#totalFee").value);
  const stationeryFee = parseMoney(document.querySelector("#stationeryFee").value || 0);
  const startMonth = Number(document.querySelector("#startMonth").value);
  const installmentCount = Number(document.querySelector("#installmentCount").value);
  const editedInstallments = readInstallmentEditor();
  const isVinov = Boolean(document.querySelector("#studentIsVinov")?.checked);
  const schoolSelectVal = document.querySelector("#studentSchool")?.value;
  const schoolId = isAdmin() && schoolSelectVal ? Number(schoolSelectVal) : (current?.schoolId ?? null);

  if (!Number.isFinite(totalFee) || totalFee < 0) {
    await window.tahsilatApi.notify({
      type: "warning",
      title: "Toplam tutar geçersiz",
      message: "Toplam tutar sıfır veya pozitif bir sayı olmalı.",
    });
    return;
  }

  if (!Number.isFinite(stationeryFee) || stationeryFee < 0) {
    await window.tahsilatApi.notify({
      type: "warning",
      title: "Kırtasiye tutarı geçersiz",
      message: "Kırtasiye tutarı boş, sıfır veya pozitif sayı olmalı.",
    });
    return;
  }

  if (editedInstallments.length !== installmentCount) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "Taksit planı eksik",
      message: "Taksit tutarları oluşturulamadı.",
      detail: "Taksit sayısını kontrol edip tekrar deneyin.",
    });
    return;
  }

  const existingByKey = new Map(
    (current?.installments || [])
      .filter((item) => item.type !== "stationery")
      .map((item) => [installmentEditorKey(item), item])
  );

  const belowPaidInstallment = editedInstallments.find((item) => {
    const prev = existingByKey.get(installmentEditorKey(item));
    const paid = Number(prev?.paidAmount ?? item.paidAmount ?? 0);
    if (!(paid > 0)) return false;
    return !Number.isFinite(item.amount) || Number(item.amount) < paid;
  });

  if (belowPaidInstallment) {
    const prev = existingByKey.get(installmentEditorKey(belowPaidInstallment));
    const paid = Number(prev?.paidAmount ?? belowPaidInstallment.paidAmount ?? 0);
    await window.tahsilatApi.notify({
      type: "warning",
      title: "Tutar ödenen tutarın altında",
      message: `${installmentLabel(belowPaidInstallment)} taksiti için ${currency(paid)} ödeme alınmış.`,
      detail: `Bu taksit tutarı en az ${currency(paid)} olmalı. Daha düşük bir tutar girmek isterseniz önce ilgili ödemeyi silin.`,
    });
    return;
  }

  const currentStationery = (current?.installments || []).find((item) => item.type === "stationery");
  const paidStationery = Number(currentStationery?.paidAmount || 0);
  if (currentStationery && paidStationery > 0 && stationeryFee < paidStationery) {
    await window.tahsilatApi.notify({
      type: "warning",
      title: "Kırtasiye tutarı ödenen tutarın altında",
      message: `Kırtasiye için ${currency(paidStationery)} ödeme alınmış.`,
      detail: `Kırtasiye tutarı en az ${currency(paidStationery)} olmalı. Daha düşük bir tutar girmek isterseniz önce ilgili ödemeyi silin.`,
    });
    return;
  }

  const student = {
    id,
    version: els.studentForm.dataset.version || null,
    schoolId,
    name: document.querySelector("#studentName").value.trim(),
    motherName: document.querySelector("#motherName").value.trim(),
    motherPhone: document.querySelector("#motherPhone").value.trim(),
    fatherName: document.querySelector("#fatherName").value.trim(),
    fatherPhone: document.querySelector("#fatherPhone").value.trim(),
    totalFee,
    stationeryFee,
    startMonth,
    isVinov,
    vinov: isVinov,
    installments: [...editedInstallments, ...buildStudentStationeryInstallments(current, stationeryFee, startMonth)],
  };

  apply(await store.saveStudent(student));
  els.studentModal.close();
  render();
}

async function deleteStudent() {
  assertPermission("student:delete", null, "Öğrenci silme yetkiniz bulunmuyor.");
  const id = document.querySelector("#studentId").value;
  const student = state.students.find((item) => item.id === id);
  if (!student) return;

  const approved = await window.tahsilatApi.confirm({
    title: "Öğrenci arşivlenecek",
    message: `${student.name} aktif listeden kaldırılsın mı?`,
    detail: "Taksitler ve ödeme kayıtları veritabanında korunur. Kesilmiş makbuzlar listede kalır.",
    confirmLabel: "Arşivle",
    danger: true,
  });
  if (!approved) return;

  apply(await store.removeStudent(id));
  els.studentModal.close();
  render();
}

function openPaymentModal(studentId, installmentId) {
  if (isPaymentDayClosed()) {
    window.tahsilatApi.notify({
      type: "warning",
      title: "Gün kapalı",
      message: `${localDateLabel(paymentDay())} için ödeme alınamaz.`,
      detail: "Düzeltme gerekiyorsa admin önce günü yeniden açmalı.",
    });
    return;
  }
  const student = state.students.find((item) => item.id === studentId);
  if (!student) return;

  const selectedInstallment = installmentId ? student.installments.find((item) => item.id === installmentId) : null;
  const categoryTotals = studentCategoryTotals(student);
  const defaultKind = selectedInstallment
    ? installmentKind(selectedInstallment)
    : categoryTotals.tuition.remaining > 0
      ? "tuition"
      : "stationery";
  const installment = selectedInstallment || findPaymentInstallment(student, defaultKind);
  if (!installment) return;
  if (els.monthsModal?.open) els.monthsModal.close();

  renderPaymentKindButtons(student, installmentKind(installment));
  renderPaymentSummary(student, installment);
  els.paymentModal.showModal();
  renderPaymentAvailability();
}

function findPaymentInstallment(student, kind) {
  const matchesKind = (item) => (kind === "stationery" ? item.type === "stationery" : item.type !== "stationery");
  const openMatching = (student.installments || [])
    .filter((item) => matchesKind(item) && installmentRemaining(item) > 0)
    .sort((a, b) => Number(a.dueYear) - Number(b.dueYear) || Number(a.monthIndex) - Number(b.monthIndex));

  return openMatching[0] || null;
}

function renderPaymentKindButtons(student, activeKind) {
  const categoryTotals = studentCategoryTotals(student);
  els.paymentKindButtons.forEach((button) => {
    const kind = button.dataset.paymentKind;
    const remaining = kind === "stationery" ? categoryTotals.stationery.remaining : categoryTotals.tuition.remaining;
    button.classList.toggle("active", kind === activeKind);
    button.disabled = remaining <= 0;
    button.dataset.dayLockedBase = button.disabled ? "disabled" : "enabled";
  });
}

function renderPaymentSummary(student, installment) {
  const categoryTotals = studentCategoryTotals(student);
  const remaining = installmentRemaining(installment);
  const selectedCategory = installment.type === "stationery" ? categoryTotals.stationery : categoryTotals.tuition;
  const payableTotal = selectedCategory.remaining;
  document.querySelector("#paymentStudentId").value = student.id;
  document.querySelector("#paymentInstallmentId").value = installment.id;
  const amountInput = document.querySelector("#paymentAmount");
  amountInput.value = remaining > 0 ? remaining.toLocaleString("tr-TR", { maximumFractionDigits: 2 }) : "";
  amountInput.max = payableTotal;
  amountInput.setCustomValidity("");
  document.querySelector("#paymentMethod").value = "Nakit";
  document.querySelector("#paymentNote").value = "";
  [amountInput, document.querySelector("#paymentMethod"), document.querySelector("#paymentNote"), els.paymentForm.querySelector("button[type='submit']")].forEach((control) => {
    if (!control) return;
    control.disabled = false;
    control.dataset.dayLockedBase = "enabled";
  });
  els.paymentSummary.innerHTML = `
    <strong>${escapeHtml(student.name)}</strong>
    <div class="payment-type-line">
      <span>${escapeHtml(installmentTypeLabel(installment))}</span>
      <p>${escapeHtml(installmentLabel(installment))}: sabit ${currency(installment.amount)} · kalan ${currency(remaining)}</p>
    </div>
    <div class="payment-balance-grid">
      <div><span>Eğitim kalan</span><strong>${currency(categoryTotals.tuition.remaining)}</strong></div>
      <div><span>Kırtasiye kalan</span><strong>${currency(categoryTotals.stationery.remaining)}</strong></div>
    </div>
    <p>Seçili kalem bakiyesi ${currency(payableTotal)}. Eksik ödeme aynı ayda borç kalır; fazla ödeme girilirse aşan kısım sonraki aylardan düşülür.</p>
  `;
}

async function savePayment(event) {
  event.preventDefault();
  if (isPaymentDayClosed()) {
    await window.tahsilatApi.notify({
      type: "warning",
      title: "Gün kapalı",
      message: `${localDateLabel(paymentDay())} için ödeme alınamaz.`,
      detail: "Düzeltme gerekiyorsa admin önce günü yeniden açmalı.",
    });
    return;
  }
  const student = state.students.find((item) => item.id === document.querySelector("#paymentStudentId").value);
  const installment = student?.installments.find((item) => item.id === document.querySelector("#paymentInstallmentId").value);
  if (!student || !installment) return;

  const categoryTotals = studentCategoryTotals(student);
  const payableTotal = installment.type === "stationery" ? categoryTotals.stationery.remaining : categoryTotals.tuition.remaining;
  const entered = parseMoney(document.querySelector("#paymentAmount").value);

  if (!Number.isFinite(entered) || entered <= 0) return;

  if (entered > payableTotal) {
    await window.tahsilatApi.notify({
      type: "warning",
      title: "Tutar açık bakiyeyi aşıyor",
      message: `${installmentTypeLabel(installment)} bakiyesi ${currency(payableTotal)}.`,
      detail: `Girilen ${currency(entered)} kaydedilemez. Tutarı açık bakiyeye düşürüp tekrar deneyin.`,
    });
    return;
  }

  const { receipt } = apply(
    await store.recordPayment({
      studentId: student.id,
      installmentId: installment.id,
      amount: entered,
      method: document.querySelector("#paymentMethod").value,
      note: document.querySelector("#paymentNote").value.trim(),
    })
  );

  els.paymentModal.close();
  render();
  saveReceiptPdf(receipt.id);
}

function openBulkPaymentModal() {
  if (isPaymentDayClosed()) {
    window.tahsilatApi.notify({
      type: "warning",
      title: "Gün kapalı",
      message: `${localDateLabel(paymentDay())} için ödeme alınamaz.`,
      detail: "Düzeltme gerekiyorsa admin önce günü yeniden açmalı.",
    });
    return;
  }
  renderBulkStudentOptions();
  els.bulkPaymentForm.reset();
  document.querySelector("#bulkPaymentMethod").value = "Nakit";
  updateBulkPaymentSummary();
  els.bulkPaymentModal.showModal();
  renderPaymentAvailability();
}

function updateBulkPaymentSummary() {
  const student = state.students.find((item) => item.id === els.bulkStudentId.value);
  const amountInput = document.querySelector("#bulkPaymentAmount");
  const submit = els.bulkPaymentForm.querySelector("button[type='submit']");
  if (!student) {
    els.bulkPaymentSummary.innerHTML = `<strong>Ödeme alınacak öğrenci yok</strong><p>Borcu kalan öğrenci eklenince toplu ödeme yapılabilir.</p>`;
    amountInput.value = "";
    amountInput.max = "";
    amountInput.disabled = true;
    amountInput.dataset.dayLockedBase = "disabled";
    if (submit) submit.disabled = true;
    if (submit) submit.dataset.dayLockedBase = "disabled";
    renderPaymentAvailability();
    return;
  }
  amountInput.disabled = false;
  amountInput.dataset.dayLockedBase = "enabled";
  if (submit) submit.disabled = false;
  if (submit) submit.dataset.dayLockedBase = "enabled";

  const totals = studentTotals(student);
  const open = unpaidInstallments(student);
  amountInput.max = totals.remaining;
  if (!amountInput.value) amountInput.value = totals.remaining;
  const entered = parseMoney(amountInput.value || 0);
  const distribution = buildPaymentDistribution(student, Math.min(entered || totals.remaining, totals.remaining));
  const preview = distribution
    .slice(0, 3)
    .map(({ item, amount }) => `${installmentLabel(item)}: ${currency(amount)}`)
    .join(" · ");
  const more = distribution.length > 3 ? ` · +${distribution.length - 3} taksit` : "";

  els.bulkPaymentSummary.innerHTML = `
    <strong>${escapeHtml(student.name)}</strong>
    <p>${open.length} açık taksit, toplam ${currency(totals.remaining)} bakiye</p>
    <p>${escapeHtml(preview || "Dağıtım için tutar girin")}${more}</p>
  `;
  renderPaymentAvailability();
}

async function saveBulkPayment(event) {
  event.preventDefault();
  if (isPaymentDayClosed()) {
    await window.tahsilatApi.notify({
      type: "warning",
      title: "Gün kapalı",
      message: `${localDateLabel(paymentDay())} için ödeme alınamaz.`,
      detail: "Düzeltme gerekiyorsa admin önce günü yeniden açmalı.",
    });
    return;
  }
  const student = state.students.find((item) => item.id === els.bulkStudentId.value);
  if (!student) return;

  const totals = studentTotals(student);
  const entered = parseMoney(document.querySelector("#bulkPaymentAmount").value);
  if (!Number.isFinite(entered) || entered <= 0) return;

  if (entered > totals.remaining) {
    await window.tahsilatApi.notify({
      type: "warning",
      title: "Tutar açık bakiyeyi aşıyor",
      message: `Bu öğrencinin açık bakiyesi ${currency(totals.remaining)}.`,
      detail: `Girilen ${currency(entered)} kaydedilemez. Tutarı açık bakiyeye düşürüp tekrar deneyin.`,
    });
    return;
  }

  const { receipt } = apply(
    await store.recordPayment({
      studentId: student.id,
      amount: entered,
      method: document.querySelector("#bulkPaymentMethod").value,
      note: document.querySelector("#bulkPaymentNote").value.trim(),
    })
  );

  els.bulkPaymentModal.close();
  render();
  saveReceiptPdf(receipt.id);
}

function receiptHtml(receipt) {
  const lineItems = Array.isArray(receipt.lineItems) && receipt.lineItems.length
    ? receipt.lineItems
    : [{ month: receipt.month, dueYear: receipt.dueYear, amount: receipt.amount }];

  return `
    <!doctype html>
    <html lang="tr">
      <head>
        <meta charset="UTF-8">
        <title>${escapeHtml(receipt.number)}</title>
        <style>
          @page { size: A4; margin: 18mm; }
          body { margin: 0; color: #151922; font-family: Aptos, Arial, sans-serif; }
          .receipt { border: 1px solid #d8dde6; padding: 34px; }
          .top { display: flex; justify-content: space-between; gap: 24px; border-bottom: 2px solid #151922; padding-bottom: 22px; }
          h1 { margin: 0; font-size: 30px; letter-spacing: 0; }
          .number { text-align: right; color: #596273; }
          .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 18px; margin: 28px 0; }
          .box { border: 1px solid #d8dde6; padding: 16px; }
          span { display: block; color: #596273; font-size: 12px; margin-bottom: 5px; }
          strong { font-size: 17px; }
          .amount { background: #151922; color: white; padding: 20px; margin: 22px 0; }
          .amount span { color: #cfd6e4; }
          .amount strong { font-size: 28px; }
          table { width: 100%; border-collapse: collapse; margin: 24px 0; }
          th, td { border-bottom: 1px solid #d8dde6; padding: 10px 0; text-align: left; }
          th { color: #596273; font-size: 12px; }
          td:last-child, th:last-child { text-align: right; }
          .sign { margin-top: 64px; display: flex; justify-content: flex-end; }
          .sign div { width: 220px; border-top: 1px solid #151922; padding-top: 10px; text-align: center; }
        </style>
      </head>
      <body>
        <section class="receipt">
          <div class="top">
            <div>
              <h1>Tahsilat Makbuzu</h1>
              <p>Ödeme kaydı</p>
            </div>
            <div class="number">
              <p><strong>${escapeHtml(receipt.number)}</strong></p>
              <p>${escapeHtml(receipt.date)}</p>
            </div>
          </div>
          <div class="grid">
            <div class="box"><span>Öğrenci</span><strong>${escapeHtml(receipt.studentName)}</strong></div>
            <div class="box"><span>Dönem</span><strong>${escapeHtml(receipt.period || `${receipt.month} ${receipt.dueYear || ""}`)}</strong></div>
            <div class="box"><span>Ödeme yöntemi</span><strong>${escapeHtml(receipt.method)}</strong></div>
            <div class="box"><span>Not</span><strong>${escapeHtml(receipt.note || "-")}</strong></div>
          </div>
          <table>
            <thead>
              <tr><th>Taksit dönemi</th><th>Tutar</th></tr>
            </thead>
            <tbody>
              ${lineItems
                .map(
                  (line) =>
                    `<tr><td>${escapeHtml(installmentLabel(line))}</td><td>${currency(line.amount)}</td></tr>`
                )
                .join("")}
            </tbody>
          </table>
          <div class="amount"><span>Tahsil edilen tutar</span><strong>${currency(receipt.amount)}</strong></div>
          <div class="sign"><div>Yetkili imza</div></div>
        </section>
      </body>
    </html>
  `;
}

async function saveReceiptPdf(receiptId) {
  const receipt = state.receipts.find((item) => item.id === receiptId);
  if (!receipt) return;

  const html = receiptHtml(receipt);
  const fileName = `${receiptFileBase(receipt)}.pdf`;
  const result = await window.tahsilatApi.saveReceiptPdf({ html, fileName });
  if (result?.error) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "Makbuz kaydedilemedi",
      message: "PDF oluşturulurken hata oluştu.",
      detail: result.error,
    });
  }
}

async function saveReceiptWord(receiptId) {
  const receipt = state.receipts.find((item) => item.id === receiptId);
  if (!receipt) return;
  await window.tahsilatApi.saveFile({
    content: `\ufeff${receiptHtml(receipt)}`,
    fileName: `${receiptFileBase(receipt)}.doc`,
    title: "Makbuzu Word olarak kaydet",
    filters: [{ name: "Word belgesi", extensions: ["doc"] }],
  });
}

function studentStatementPayload(student) {
  const totals = studentTotals(student);
  const installments = [...(student.installments || [])]
    .sort((a, b) => Number(a.dueYear) - Number(b.dueYear) || Number(a.monthIndex) - Number(b.monthIndex) || installmentKind(a).localeCompare(installmentKind(b), "tr-TR"))
    .map((item) => ({
      period: installmentLabel(item),
      type: installmentTypeLabel(item),
      amount: Number(item.amount || 0),
      paid: Number(item.paidAmount || 0),
      remaining: installmentRemaining(item),
      status: statusLabel(installmentStatus(item)),
      paidAt: item.paidAt || "",
      method: item.method || "",
      note: item.note || "",
    }));

  const receipts = state.receipts
    .filter((receipt) => receipt.studentId === student.id || (!receipt.studentId && receipt.studentName === student.name))
    .map((receipt) => ({
      number: receipt.number || "",
      date: localDateLabel(receipt.date) || receipt.date || "",
      period: receipt.period || `${receipt.month || ""} ${receipt.dueYear || ""}`.trim(),
      amount: Number(receipt.amount || 0),
      method: receipt.method || "",
      note: receipt.note || "",
    }))
    .sort((a, b) => localDateKey(a.date).localeCompare(localDateKey(b.date)) || a.number.localeCompare(b.number, "tr-TR"));

  return {
    student,
    totals,
    installments,
    receipts,
    generatedAt: localDateLabel(new Date()),
  };
}

function studentStatementHtml(report) {
  const { student, totals, installments, receipts } = report;
  const contact = [
    student.motherName || student.motherPhone ? `Anne: ${[student.motherName, student.motherPhone].filter(Boolean).join(" · ")}` : "",
    student.fatherName || student.fatherPhone ? `Baba: ${[student.fatherName, student.fatherPhone].filter(Boolean).join(" · ")}` : "",
  ].filter(Boolean);

  return `
    <!doctype html>
    <html lang="tr">
      <head>
        <meta charset="UTF-8">
        <title>${escapeHtml(student.name)} Ekstre</title>
        <style>
          @page { size: A4; margin: 14mm; }
          body { margin: 0; color: #151922; font-family: Aptos, Arial, sans-serif; }
          h1 { margin: 0; font-size: 28px; letter-spacing: 0; }
          h2 { margin: 26px 0 10px; font-size: 17px; }
          .muted { color: #596273; }
          .top { display: flex; justify-content: space-between; gap: 20px; border-bottom: 2px solid #151922; padding-bottom: 18px; }
          .date { text-align: right; font-size: 13px; }
          .student { margin-top: 16px; display: grid; grid-template-columns: 1.2fr 1fr; gap: 10px; }
          .box { border: 1px solid #d8dde6; padding: 11px; }
          .box span { display: block; color: #596273; font-size: 11px; margin-bottom: 5px; }
          .box strong { font-size: 16px; }
          .summary { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; margin: 18px 0; }
          .summary .box { min-height: 54px; }
          .summary strong { font-size: 20px; }
          table { width: 100%; border-collapse: collapse; margin-top: 8px; page-break-inside: auto; }
          tr { page-break-inside: avoid; page-break-after: auto; }
          th, td { border-bottom: 1px solid #d8dde6; padding: 8px 6px; text-align: left; font-size: 11.5px; vertical-align: top; }
          th { color: #596273; font-size: 10px; text-transform: uppercase; }
          td.num, th.num { text-align: right; white-space: nowrap; }
          .status { font-weight: 700; }
          .empty { margin-top: 8px; padding: 16px; border: 1px solid #d8dde6; text-align: center; color: #596273; }
          .note { color: #596273; font-size: 10.5px; }
        </style>
      </head>
      <body>
        <section>
          <div class="top">
            <div>
              <h1>Öğrenci Hesap Ekstresi</h1>
              <p class="muted">Taksit planı ve tahsilat özeti</p>
            </div>
            <div class="date">
              <span class="muted">Düzenleme tarihi</span><br>
              <strong>${escapeHtml(report.generatedAt)}</strong>
            </div>
          </div>

          <div class="student">
            <div class="box"><span>Öğrenci</span><strong>${escapeHtml(student.name)}</strong></div>
            <div class="box"><span>Veli iletişim</span><strong>${escapeHtml(contact.join(" / ") || "-")}</strong></div>
          </div>

          <div class="summary">
            <div class="box"><span>Toplam borç</span><strong>${currency(totals.total)}</strong></div>
            <div class="box"><span>Toplam ödenen</span><strong>${currency(totals.paid)}</strong></div>
            <div class="box"><span>Kalan bakiye</span><strong>${currency(totals.remaining)}</strong></div>
          </div>

          <h2>Taksit planı</h2>
          <table>
            <thead>
              <tr>
                <th>Dönem</th>
                <th>Tür</th>
                <th class="num">Taksit</th>
                <th class="num">Ödenen</th>
                <th class="num">Kalan</th>
                <th>Durum</th>
                <th>Ödeme bilgisi</th>
              </tr>
            </thead>
            <tbody>
              ${installments
                .map(
                  (item) => `
                  <tr>
                    <td>${escapeHtml(item.period)}</td>
                    <td>${escapeHtml(item.type)}</td>
                    <td class="num">${currency(item.amount)}</td>
                    <td class="num">${currency(item.paid)}</td>
                    <td class="num">${currency(item.remaining)}</td>
                    <td class="status">${escapeHtml(item.status)}</td>
                    <td>
                      ${escapeHtml([item.paidAt, item.method].filter(Boolean).join(" · ") || "-")}
                      ${item.note ? `<div class="note">${escapeHtml(item.note)}</div>` : ""}
                    </td>
                  </tr>`
                )
                .join("")}
            </tbody>
          </table>

          <h2>Tahsilat geçmişi</h2>
          ${
            receipts.length
              ? `<table>
                  <thead>
                    <tr>
                      <th>Makbuz</th>
                      <th>Tarih</th>
                      <th>Dönem</th>
                      <th class="num">Tutar</th>
                      <th>Yöntem</th>
                      <th>Not</th>
                    </tr>
                  </thead>
                  <tbody>
                    ${receipts
                      .map(
                        (receipt) => `
                        <tr>
                          <td>${escapeHtml(receipt.number)}</td>
                          <td>${escapeHtml(receipt.date)}</td>
                          <td>${escapeHtml(receipt.period)}</td>
                          <td class="num">${currency(receipt.amount)}</td>
                          <td>${escapeHtml(receipt.method || "-")}</td>
                          <td>${escapeHtml(receipt.note || "-")}</td>
                        </tr>`
                      )
                      .join("")}
                  </tbody>
                </table>`
              : `<div class="empty">Bu öğrenci için tahsilat kaydı bulunmuyor.</div>`
          }
        </section>
      </body>
    </html>
  `;
}

async function exportStudentStatementPdf() {
  const student = getVisibleStudents().find((item) => item.id === els.paymentStudentFilter?.value);
  if (!student) {
    await window.tahsilatApi.notify({
      type: "info",
      title: "Öğrenci seçin",
      message: "Ekstre almak için Ödeme Takibi ekranında tek bir öğrenci seçin.",
    });
    return;
  }

  const report = studentStatementPayload(student);
  const result = await window.tahsilatApi.saveStudentStatementPdf({
    html: studentStatementHtml(report),
    fileName: `ogrenci-ekstre-${fileSafeName(student.name).toLocaleLowerCase("tr-TR")}.pdf`,
  });
  if (result?.error) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "Ekstre kaydedilemedi",
      message: "Öğrenci ekstresi PDF'i oluşturulurken hata oluştu.",
      detail: result.error,
    });
  }
}

function dailyReportPayload() {
  const date = selectedDailyDate();
  const rows = getDailyRows();
  return {
    date,
    dateLabel: localDateLabel(date),
    totals: dailyTotals(rows),
    rows,
  };
}

function dailyReportHtml(report) {
  return `
    <!doctype html>
    <html lang="tr">
      <head>
        <meta charset="UTF-8">
        <title>Günlük Tahsilat Raporu</title>
        <style>
          @page { size: A4; margin: 14mm; }
          body { margin: 0; color: #151922; font-family: Aptos, Arial, sans-serif; }
          h1 { margin: 0; font-size: 26px; letter-spacing: 0; }
          .muted { color: #596273; }
          .top { display: flex; justify-content: space-between; gap: 20px; border-bottom: 2px solid #151922; padding-bottom: 18px; }
          .date { text-align: right; font-size: 14px; }
          .summary { display: grid; grid-template-columns: repeat(5, 1fr); gap: 8px; margin: 20px 0; }
          .box { border: 1px solid #d8dde6; padding: 10px; }
          .box span { display: block; color: #596273; font-size: 11px; margin-bottom: 5px; }
          .box strong { font-size: 16px; }
          table { width: 100%; border-collapse: collapse; margin-top: 12px; }
          th, td { border-bottom: 1px solid #d8dde6; padding: 9px 7px; text-align: left; font-size: 12px; }
          th { color: #596273; font-size: 10.5px; text-transform: uppercase; }
          td.num, th.num { text-align: right; }
          .empty { margin-top: 28px; padding: 24px; border: 1px solid #d8dde6; text-align: center; color: #596273; }
        </style>
      </head>
      <body>
        <section>
          <div class="top">
            <div>
              <h1>Günlük Tahsilat Raporu</h1>
              <p class="muted">Alınan ödeme kayıtları</p>
            </div>
            <div class="date"><strong>${escapeHtml(report.dateLabel)}</strong></div>
          </div>
          <div class="summary">
            <div class="box"><span>Toplam</span><strong>${currency(report.totals.total)}</strong></div>
            <div class="box"><span>Adet</span><strong>${report.totals.count}</strong></div>
            <div class="box"><span>Nakit</span><strong>${currency(report.totals.cash)}</strong></div>
            <div class="box"><span>Havale/EFT</span><strong>${currency(report.totals.transfer)}</strong></div>
            <div class="box"><span>Kredi kartı</span><strong>${currency(report.totals.card)}</strong></div>
          </div>
          ${
            report.rows.length
              ? `<table>
                  <thead>
                    <tr>
                      <th>Öğrenci</th>
                      <th>Dönem</th>
                      <th class="num">Tutar</th>
                      <th>Yöntem</th>
                      <th>Veli telefonu</th>
                      <th>Not</th>
                    </tr>
                  </thead>
                  <tbody>
                    ${report.rows
                      .map(
                        (row) => `
                        <tr>
                          <td>${escapeHtml(row.studentName)}</td>
                          <td>${escapeHtml(row.period)}</td>
                          <td class="num">${currency(row.amount)}</td>
                          <td>${escapeHtml(row.method)}</td>
                          <td>${escapeHtml(row.motherPhone || row.fatherPhone || "-")}</td>
                          <td>${escapeHtml(row.note || "-")}</td>
                        </tr>`
                      )
                      .join("")}
                  </tbody>
                </table>`
              : `<div class="empty">Bu tarihte tahsilat kaydı bulunmuyor.</div>`
          }
        </section>
      </body>
    </html>
  `;
}

function unpaidMonthPayload(key) {
  const monthIndex = ((key % 12) + 12) % 12;
  const year = Math.floor(key / 12);
  const rows = [];

  getVisibleStudents().forEach((student) => {
    (student.installments || []).forEach((item) => {
      if (Number(item.dueYear) * 12 + Number(item.monthIndex) !== key) return;
      const status = installmentStatus(item);
      if (status === "paid") return;
      rows.push({
        studentName: student.name,
        motherName: student.motherName || "",
        motherPhone: student.motherPhone || "",
        fatherName: student.fatherName || "",
        fatherPhone: student.fatherPhone || "",
        kind: installmentKind(item),
        type: installmentTypeLabel(item),
        amount: Number(item.amount || 0),
        paid: Number(item.paidAmount || 0),
        remaining: installmentRemaining(item),
        status: statusLabel(status),
        overdue: status === "overdue",
      });
    });
  });

  rows.sort(
    (a, b) =>
      a.studentName.localeCompare(b.studentName, "tr-TR") ||
      Number(a.kind === "stationery") - Number(b.kind === "stationery")
  );

  const totals = rows.reduce(
    (acc, row) => {
      acc.count += 1;
      acc.amount += row.amount;
      acc.paid += row.paid;
      acc.remaining += row.remaining;
      if (row.overdue) acc.overdue += 1;
      acc.studentNames.add(row.studentName);
      return acc;
    },
    { count: 0, amount: 0, paid: 0, remaining: 0, overdue: 0, studentNames: new Set() }
  );

  return {
    key,
    monthLabel: `${monthNames[monthIndex]} ${year}`,
    fileKey: `${year}-${String(monthIndex + 1).padStart(2, "0")}`,
    generatedAt: localDateLabel(new Date()),
    rows,
    totals: { ...totals, students: totals.studentNames.size, studentNames: undefined },
  };
}

function unpaidMonthHtml(report) {
  return `
    <!doctype html>
    <html lang="tr">
      <head>
        <meta charset="UTF-8">
        <title>Ödenmeyen Taksitler ${escapeHtml(report.monthLabel)}</title>
        <style>
          @page { size: A4; margin: 14mm; }
          body { margin: 0; color: #151922; font-family: Aptos, Arial, sans-serif; }
          h1 { margin: 0; font-size: 26px; letter-spacing: 0; }
          .muted { color: #596273; }
          .top { display: flex; justify-content: space-between; gap: 20px; border-bottom: 2px solid #151922; padding-bottom: 18px; }
          .date { text-align: right; font-size: 13px; }
          .date strong { display: block; font-size: 18px; }
          .summary { display: grid; grid-template-columns: repeat(4, 1fr); gap: 8px; margin: 20px 0; }
          .box { border: 1px solid #d8dde6; padding: 10px; }
          .box span { display: block; color: #596273; font-size: 11px; margin-bottom: 5px; }
          .box strong { font-size: 16px; }
          table { width: 100%; border-collapse: collapse; margin-top: 12px; page-break-inside: auto; }
          tr { page-break-inside: avoid; page-break-after: auto; }
          th, td { border-bottom: 1px solid #d8dde6; padding: 8px 6px; text-align: left; font-size: 11.5px; vertical-align: top; }
          th { color: #596273; font-size: 10px; text-transform: uppercase; }
          td.num, th.num { text-align: right; white-space: nowrap; }
          .late { color: #b42318; font-weight: 700; }
          .sub { color: #596273; font-size: 10.5px; }
          tfoot td { font-weight: 700; border-top: 2px solid #151922; border-bottom: 0; }
          .empty { margin-top: 28px; padding: 24px; border: 1px solid #d8dde6; text-align: center; color: #596273; }
        </style>
      </head>
      <body>
        <section>
          <div class="top">
            <div>
              <h1>Ödenmeyen Taksit Listesi</h1>
              <p class="muted">${escapeHtml(report.monthLabel)} vadeli, tahsilatı tamamlanmamış taksitler · Düzenleme: ${escapeHtml(report.generatedAt)}</p>
            </div>
            <div class="date"><span class="muted">Vade ayı</span><strong>${escapeHtml(report.monthLabel)}</strong></div>
          </div>
          <div class="summary">
            <div class="box"><span>Açık taksit</span><strong>${report.totals.count}</strong></div>
            <div class="box"><span>Öğrenci</span><strong>${report.totals.students}</strong></div>
            <div class="box"><span>Toplam kalan</span><strong>${currency(report.totals.remaining)}</strong></div>
            <div class="box"><span>Geciken</span><strong>${report.totals.overdue}</strong></div>
          </div>
          ${
            report.rows.length
              ? `<table>
                  <thead>
                    <tr>
                      <th>Öğrenci</th>
                      <th>Veli</th>
                      <th>Tür</th>
                      <th class="num">Taksit</th>
                      <th class="num">Ödenen</th>
                      <th class="num">Kalan</th>
                      <th>Durum</th>
                    </tr>
                  </thead>
                  <tbody>
                    ${report.rows
                      .map((row) => {
                        const contact = [
                          row.motherName || row.motherPhone ? [row.motherName, row.motherPhone].filter(Boolean).join(" ") : "",
                          row.fatherName || row.fatherPhone ? [row.fatherName, row.fatherPhone].filter(Boolean).join(" ") : "",
                        ].filter(Boolean);
                        return `
                        <tr>
                          <td>${escapeHtml(row.studentName)}</td>
                          <td>${contact.length ? contact.map((line) => `<div class="sub">${escapeHtml(line)}</div>`).join("") : "-"}</td>
                          <td>${escapeHtml(row.type)}</td>
                          <td class="num">${currency(row.amount)}</td>
                          <td class="num">${currency(row.paid)}</td>
                          <td class="num">${currency(row.remaining)}</td>
                          <td class="${row.overdue ? "late" : ""}">${escapeHtml(row.status)}</td>
                        </tr>`;
                      })
                      .join("")}
                  </tbody>
                  <tfoot>
                    <tr>
                      <td colspan="3">Toplam · ${report.totals.count} taksit, ${report.totals.students} öğrenci</td>
                      <td class="num">${currency(report.totals.amount)}</td>
                      <td class="num">${currency(report.totals.paid)}</td>
                      <td class="num">${currency(report.totals.remaining)}</td>
                      <td></td>
                    </tr>
                  </tfoot>
                </table>`
              : `<div class="empty">Bu ay için ödenmeyen taksit bulunmuyor.</div>`
          }
        </section>
      </body>
    </html>
  `;
}

async function exportUnpaidMonthPdf(key) {
  if (!Number.isFinite(key)) return;
  const report = unpaidMonthPayload(key);
  if (!report.rows.length) {
    await window.tahsilatApi.notify({
      type: "info",
      title: "Ödenmeyen taksit yok",
      message: `${report.monthLabel} vadeli tüm taksitler tahsil edilmiş.`,
    });
    return;
  }
  const result = await window.tahsilatApi.saveUnpaidMonthPdf({
    html: unpaidMonthHtml(report),
    fileName: `odenmeyen-taksitler-${report.fileKey}.pdf`,
  });
  if (result?.error) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "PDF kaydedilemedi",
      message: "Ödenmeyen taksit listesi PDF'i oluşturulurken hata oluştu.",
      detail: result.error,
    });
  }
}

async function exportDailyPdf() {
  const report = dailyReportPayload();
  const result = await window.tahsilatApi.saveDailyPdf({
    html: dailyReportHtml(report),
    fileName: `gunluk-tahsilat-${report.date}.pdf`,
  });
  if (result?.error) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "PDF kaydedilemedi",
      message: "Günlük tahsilat PDF'i oluşturulurken hata oluştu.",
      detail: result.error,
    });
  }
}

async function exportDailyExcel() {
  const report = dailyReportPayload();
  const result = await window.tahsilatApi.saveDailyExcel({
    ...report,
    fileName: `gunluk-tahsilat-${report.date}.xlsx`,
  });
  if (result?.error) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "Excel kaydedilemedi",
      message: "Günlük tahsilat Excel'i oluşturulurken hata oluştu.",
      detail: result.error,
    });
  }
}

async function exportData() {
  assertPermission("data:export", null, "Veri dışa aktarma yetkiniz bulunmuyor.");
  const rows = [
    ["Öğrenci", "Anne", "Anne Telefon", "Baba", "Baba Telefon", "Eğitim Toplamı", "Kırtasiye", "Toplam", "Ödenen", "Kalan", "Taksit Sayısı"],
    ...getVisibleStudents().map((student) => {
      const totals = studentTotals(student);
      return [
        student.name,
        student.motherName,
        student.motherPhone,
        student.fatherName,
        student.fatherPhone,
        student.totalFee,
        student.stationeryFee || 0,
        totals.total,
        totals.paid,
        totals.remaining,
        student.installments.filter((item) => item.type !== "stationery").length,
      ];
    }),
  ];
  const csv = rows.map((row) => row.map((cell) => {
    let value = String(cell ?? "");
    if (typeof cell === "string" && /^[\s]*[=+@-]/.test(value)) value = "'" + value;
    return `"${value.replaceAll('"', '""')}"`;
  }).join(";")).join("\n");
  await window.tahsilatApi.saveFile({
    content: `\ufeff${csv}`,
    fileName: `tahsilat-listesi-${localDateKey(new Date())}.csv`,
    title: "Excel listesini kaydet",
    filters: [{ name: "Excel CSV", extensions: ["csv"] }],
  });
}

async function downloadStudentExcelTemplate() {
  assertPermission("data:export", null, "Excel şablonu indirme yetkiniz bulunmuyor.");
  const result = await window.tahsilatApi.saveStudentExcelTemplate();
  if (result?.canceled) return;

  if (result?.error) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "Excel şablonu kaydedilemedi",
      message: "Şablon oluşturulurken hata oluştu.",
      detail: result.error,
    });
    return;
  }

  await window.tahsilatApi.notify({
    title: "Excel şablonu hazır",
    message: "Boş öğrenci kayıt şablonu kaydedildi.",
    detail: result.filePath,
  });
}

async function importStudentExcel() {
  assertPermission("data:import", null, "Excel içe aktarma yetkiniz bulunmuyor.");
  operationStatus("Excel dosyası okunuyor...", true);
  const file = await window.tahsilatApi.openStudentExcel();
  operationStatus("");
  if (file?.canceled) return;

  if (file?.error) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "Excel dosyası okunamadı",
      message: "Seçilen dosya açılamadı.",
      detail: file.error,
    });
    return;
  }

  const fingerprint = JSON.stringify(file.rows);
  if (!importDraft || importDraft.fingerprint !== fingerprint) {
    importDraft = { fingerprint, ...normalizeStudentImportRows(file.rows, currentYear) };
  }
  const { students, errors } = importDraft;
  if (errors.length) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "Excel içe aktarma durdu",
      message: "Bazı satırlarda eksik veya hatalı bilgi var.",
      detail: errors.slice(0, 8).join("\n") + (errors.length > 8 ? `\n...${errors.length - 8} satır daha` : ""),
    });
    return;
  }

  if (!students.length) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "Aktarılacak öğrenci yok",
      message: "Excel dosyasında geçerli öğrenci satırı bulunamadı.",
      detail: "Boş şablondaki başlıkları değiştirmeden öğrenci satırlarını doldurun.",
    });
    return;
  }

  const duplicateCount = students.filter(student => state.students.some(existing =>
    existing.name.toLocaleLowerCase("tr-TR") === student.name.toLocaleLowerCase("tr-TR") &&
    existing.motherPhone === student.motherPhone && existing.fatherPhone === student.fatherPhone
  )).length;
  const approved = await window.tahsilatApi.confirm({
    title: "Excel içe aktarımı",
    message: `${students.length} öğrenci mevcut listeye eklenecek.`,
    detail: duplicateCount ? `${duplicateCount} satırın adı ve veli telefonu mevcut kayıtlarla aynı. Devam ederseniz ayrı öğrenci olarak eklenir.` : "Öğrenciler ve taksitleri birlikte kaydedilecek.",
    confirmLabel: "İçe aktar",
  });
  if (!approved) return;

  apply(await store.addStudents(students, { onProgress: (phase, count) => {
    operationStatus(phase === "saving" ? `${count} öğrenci ve taksitleri kaydediliyor...` : "Kayıtlar kaydedildi, liste güncelleniyor...", true);
  } }));
  importDraft = null;
  operationStatus(`${students.length} öğrenci ve taksitleri kaydedildi.`);
  state.search = "";
  els.searchInput.value = "";
  state.studentStatusFilter = "all";
  els.studentStatusFilter.value = "all";
  await normalizeData();
  render();

  await window.tahsilatApi.notify({
    title: "Excel içe aktarıldı",
    message: `${students.length} öğrenci ve taksit planları eklendi.`,
    detail: file.filePath,
  });
}

async function backupData() {
  assertPermission("data:export", null, "Yedek dışa aktarma yetkiniz bulunmuyor.");
  const result = await window.tahsilatApi.saveFile({
    content: store.snapshot(),
    fileName: `tahsilat-yedek-${localDateKey(new Date())}.json`,
    title: "Yedeği kaydet",
    filters: [{ name: "Tahsilat yedeği", extensions: ["json"] }],
  });
  if (result.canceled) return;

  if (result.error) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "Yedek alınamadı",
      message: "Dosya yazılamadı.",
      detail: result.error,
    });
    return;
  }

  await window.tahsilatApi.notify({
    title: "Yedek alındı",
    message: `${state.students.length} öğrenci ve ${state.receipts.length} makbuz kaydedildi.`,
    detail: result.filePath,
  });
}

async function restoreData() {
  assertPermission("data:restore", null, "Toplu veri yükleme/silme yetkiniz bulunmuyor.");
  const file = await window.tahsilatApi.openFile({
    title: "Yedek dosyası seç",
    filters: [{ name: "Tahsilat yedeği", extensions: ["json"] }],
  });
  if (file.canceled) return;

  if (file.error) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "Yedek okunamadı",
      message: "Dosya açılamadı.",
      detail: file.error,
    });
    return;
  }

  let data;
  try {
    data = JSON.parse(file.content);
  } catch {
    data = null;
  }

  if (!data || !Array.isArray(data.students) || !Array.isArray(data.receipts)) {
    await window.tahsilatApi.notify({
      type: "error",
      title: "Geçersiz yedek",
      message: "Seçilen dosya bir tahsilat yedeği değil.",
      detail: "Uygulamanın oluşturduğu .json yedek dosyalarından birini seçin.",
    });
    return;
  }

  const approved = await window.tahsilatApi.confirm({
    title: "Yedekten geri yükleme",
    message: "Mevcut kayıtların tamamı yedekteki kayıtlarla değiştirilecek.",
    detail: `Yedek ${data.students.length} öğrenci ve ${data.receipts.length} makbuz içeriyor. Şu anda ekranda ${state.students.length} öğrenci ve ${state.receipts.length} makbuz var; bunlar silinecek. İşlem geri alınamaz.`,
    confirmLabel: "Geri yükle",
    danger: true,
  });
  if (!approved) return;

  apply(await store.replaceAll({ students: data.students, receipts: data.receipts }));
  await normalizeData();
  render();

  await window.tahsilatApi.notify({
    title: "Geri yükleme tamam",
    message: `${state.students.length} öğrenci ve ${state.receipts.length} makbuz yüklendi.`,
  });
}

async function loadMockData() {
  assertPermission("data:restore", null, "Mock veri yükleme yetkiniz bulunmuyor.");
  const approved = await window.tahsilatApi.confirm({
    title: "Mock veri yüklenecek",
    message: "Mevcut kayıtlar test verisiyle değiştirilsin mi?",
    detail:
      "Bu işlem ekrandaki öğrenci ve makbuz kayıtlarını mock kayıtlarla değiştirir. Gerçek veriniz varsa önce Veri > Yedek al ile yedek alın.",
    confirmLabel: "Mock veri yükle",
    danger: true,
  });
  if (!approved) return;

  const mock = createMockData(currentYear);
  apply(await store.replaceAll({ students: mock.students, receipts: mock.receipts }));
  state.studentStatusFilter = "all";
  els.studentStatusFilter.value = "all";
  state.openMonths = null;
  await normalizeData();
  render();

  await window.tahsilatApi.notify({
    title: "Mock veri yüklendi",
    message: `${state.students.length} öğrenci ve ${state.receipts.length} makbuz test için hazırlandı.`,
  });
}

function escapeHtml(value) {
  return String(value ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#039;");
}

function seedMonths() {
  const startMonthEl = document.querySelector("#startMonth");
  if (!startMonthEl) return;
  startMonthEl.innerHTML = monthNames
    .map((month, index) => `<option value="${index}" ${index === 9 ? "selected" : ""}>${month}</option>`)
    .join("");
}

function updatePlanPreview() {
  const total = parseMoney(document.querySelector("#totalFee")?.value);
  const count = Number(document.querySelector("#installmentCount")?.value);
  const startMonth = Number(document.querySelector("#startMonth")?.value);

  if (!els.planPreview) return;
  if (!(total > 0) || !(count > 0)) {
    els.planPreview.textContent = "Tutar ve taksit sayısını girin, plan burada özetlenir.";
    return;
  }

  const plan = buildInstallments(total, startMonth, count);
  const first = plan[0];
  const last = plan[plan.length - 1];
  const varies = plan.some((item) => item.amount !== last.amount);

  els.planPreview.textContent =
    `${count} taksit · ${first.month} ${first.dueYear} — ${last.month} ${last.dueYear} · ` +
    (varies ? `ayda ${currency(last.amount)}, ilk taksitler ${currency(first.amount)}` : `ayda ${currency(last.amount)}`);
}

async function refreshFromStore({ force = false } = {}) {
  if (els.gate?.hidden === false || els.appShell?.hidden) return;
  if (writeBusy) {
    pendingRemoteRefresh = true;
    return;
  }
  if (refreshInFlight) {
    pendingRemoteRefresh = true;
    return;
  }

  refreshInFlight = true;
  const expected = uiGeneration;
  pendingRemoteRefresh = false;
  try {
    const result = await store.load({ force });
    if (expected !== uiGeneration || writeBusy) return;
    refreshFailures = 0;
    apply(result);
    if (result.changed || (isAdmin() && !billsState.bills.length)) {
      await Promise.allSettled([
        syncPlaygroupFromSupabase({ migrateLocalIfEmpty: false }),
        syncBillsFromSupabase(),
      ]);
      render();
      if (els.monthsModal?.open) openMonthsModal(els.monthsModal.dataset.studentId);
    }
    if (els.backupStatus) els.backupStatus.textContent = `Güncel · ${new Date().toLocaleTimeString("tr-TR")}`;
  } catch (error) {
    if (expected !== uiGeneration) return;
    if (!error.gate && ++refreshFailures < 2) {
      if (els.backupStatus) els.backupStatus.textContent = "Bağlantı bekleniyor…";
      return;
    }
    refreshFailures = 0;
    blockScreen(error.gate || { reason: "offline" });
  } finally {
    refreshInFlight = false;
    if (pendingRemoteRefresh && !anyModalOpen() && !writeBusy) {
      pendingRemoteRefresh = false;
      refreshFromStore();
    }
  }
}

function stopSync() {
  if (typeof stopLiveSync === "function") stopLiveSync();
  stopLiveSync = null;
  clearInterval(livePollTimer);
  livePollTimer = null;
  pendingRemoteRefresh = false;
}

function startSync() {
  stopSync();
  if (typeof store.subscribeToChanges === "function") {
    stopLiveSync = store.subscribeToChanges(() => refreshFromStore());
  }
  livePollTimer = setInterval(() => refreshFromStore(), 3000);
}

async function startApp() {
  try {
    apply(await store.load());
    render();
    await normalizeData();
    await Promise.allSettled([
      syncPlaygroupFromSupabase(),
      syncBillsFromSupabase(),
    ]);
    startSync();
  } catch (error) {
    blockScreen(error.gate || { reason: "offline" });
    return;
  }
  render();
}

function clearScreen() {
  clearTimeout(gateRetryTimer);
  uiGeneration += 1;
  refreshFailures = 0;
  stopSync();
  store.clearCache();
  closePrintablePreviewModal();
  if (els.appShell) els.appShell.hidden = true;
  state.students = [];
  state.receipts = [];
  state.dayClosures = [];
  state.schools = [];
  state.schoolId = null;
  state.selectedSchool = "all";
  initialSchoolAppliedForSession = false;
  state.openMonths = null;
  state.role = null;
  state.businessDate = null;
  state.search = "";
  billsState.meters = [];
  billsState.bills = [];
  currentUser.id = null;
  currentUser.email = "";
  currentUser.name = "";
  if (els.searchInput) els.searchInput.value = "";
  importDraft = null;
  operationStatus("");
  [
    els.receiptEditModal,
    els.studentModal,
    els.paymentModal,
    els.bulkPaymentModal,
    els.monthsModal,
    document.querySelector("#pgStudentModal"),
    document.querySelector("#pgPaymentModal"),
    document.querySelector("#meterModal"),
    document.querySelector("#billModal"),
  ].forEach((dialog) => dialog?.close());
  [
    els.studentForm,
    els.paymentForm,
    els.bulkPaymentForm,
    document.querySelector("#receiptEditForm"),
    document.querySelector("#pgStudentForm"),
    document.querySelector("#pgPaymentForm"),
    document.querySelector("#meterForm"),
    document.querySelector("#billForm"),
  ].forEach((form) => form?.reset());
  receiptEditDraft = null;
  const editSummary = document.querySelector("#receiptEditSummary");
  if (editSummary) editSummary.textContent = "";
  [els.monthsList, els.installmentEditor, els.paymentSummary, els.bulkPaymentSummary].forEach((node) => node?.replaceChildren());
  renderMetrics();
  renderStudents();
  renderPaymentFilter();
  renderInstallments();
  renderDailyCollections();
  renderReceipts();
  renderVinovSection();
}

function blockScreen(gate) {
  clearScreen();
  if (gate.needsLogin) return showGate("login");
  const blocked = DataStore.resolveGate(gate);
  if (els.gateTitle) els.gateTitle.textContent = blocked.title;
  if (els.gateDetail) els.gateDetail.textContent = blocked.detail;
  showGate("blocked");
  if (gate.reason === "offline") gateRetryTimer = setTimeout(openGate, 5000);
}

function showGate(section) {
  if (els.gate) els.gate.hidden = false;
  if (els.loginForm) els.loginForm.hidden = section !== "login";
  if (els.gateBlocked) els.gateBlocked.hidden = section !== "blocked";
}

async function openGate() {
  const expected = uiGeneration;
  let session;
  try {
    session = await store.getSession();
  } catch {
    session = { reason: "offline" };
  }
  if (expected !== uiGeneration) return;

  const blocked = DataStore.resolveGate(session);
  if (blocked) {
    clearScreen();
    if (session.reason === "inactive" && typeof store.signOut === "function") {
      await store.signOut();
      if (els.loginError) els.loginError.hidden = true;
      showGate("login");
      els.loginEmail?.focus();
      return;
    }
    if (els.gateTitle) els.gateTitle.textContent = blocked.title;
    if (els.gateDetail) els.gateDetail.textContent = blocked.detail;
    showGate("blocked");
    if (session.reason === "offline") gateRetryTimer = setTimeout(openGate, 5000);
    return;
  }

  if (session.needsLogin) {
    clearScreen();
    if (els.loginError) els.loginError.hidden = true;
    showGate("login");
    els.loginEmail?.focus();
    return;
  }

  state.role = session.role || "personel";
  state.schoolId = resolveUserSchoolId(session);
  if (!initialSchoolAppliedForSession && state.schoolId) {
    state.selectedSchool = String(state.schoolId);
  }
  syncCurrentUserFromSession(session);
  applyPermissions();
  if (els.gate) els.gate.hidden = true;
  if (els.appShell) els.appShell.hidden = false;
  await startApp();
}

async function logout() {
  clearScreen();
  if (els.appShell) els.appShell.hidden = true;
  if (els.loginPassword) els.loginPassword.value = "";
  if (els.loginError) els.loginError.hidden = true;
  showGate("login");
  els.loginEmail?.focus();
  await store.signOut();
}

function receiptActions(receipt) {
  if (!receipt || (!can("receipt:edit", receipt) && !can("receipt:delete", receipt))) return "";
  const closed = Boolean(dayClosure(localDateKey(receipt.date)));
  const disabledAttr = closed ? 'disabled title="Önce tahsilat gününü yeniden açın"' : "";

  const editBtn = can("receipt:edit", receipt)
    ? `<button class="small-button" type="button" data-action="edit-receipt" data-id="${escapeHtml(receipt.id)}" ${disabledAttr}>Düzenle</button>`
    : "";

  const deleteBtn = can("receipt:delete", receipt)
    ? `<button class="small-button danger" type="button" data-action="void-receipt" data-id="${escapeHtml(receipt.id)}" ${disabledAttr}>Sil</button>`
    : "";

  return `${editBtn}${deleteBtn}`;
}

function openReceiptEdit(id) {
  const receipt = state.receipts.find((item) => item.id === id);
  const student = state.students.find((item) => item.id === receipt?.studentId);
  if (!receipt || !student || !can("receipt:edit", receipt) || dayClosure(localDateKey(receipt.date))) return;
  receiptEditDraft = { receiptId: id, expectedVersion: student.version };
  document.querySelector("#receiptEditSummary").textContent = `${receipt.studentName} · ${receipt.number} · ${receipt.date}`;
  const input = document.querySelector("#receiptEditAmount");
  input.value = receipt.amount.toLocaleString("tr-TR");
  input.setCustomValidity("");
  document.querySelector("#receiptEditMethod").value = receipt.method;
  document.querySelector("#receiptEditNote").value = receipt.note || "";
  els.receiptEditModal.showModal();
}

async function deleteReceipt(id) {
  const receipt = state.receipts.find((item) => item.id === id);
  if (!receipt) return;
  assertPermission("receipt:delete", receipt, "Bu makbuzu silme yetkiniz bulunmuyor.");
  if (dayClosure(localDateKey(receipt.date))) throw new Error("Önce tahsilat gününü yeniden açın.");
  const approved = await window.tahsilatApi.confirm({
    title: "Tahsilatı sil",
    message: `${receipt.studentName} için ${currency(receipt.amount)} tahsilat silinsin mi?`,
    detail: "Makbuz iptal edilir ve tutar öğrencinin kalan borcuna geri eklenir.",
  });
  if (!approved) return;
  apply(await store.voidPayment(id));
  render();
}

// ============================================================================
// OYUN GRUBU & AYLIK FİNANSAL RAPOR MODÜLÜ
// ============================================================================
const PLAYGROUP_STORAGE_KEY = "ulc_playgroup_v1";
const PG_USD_RATES_KEY = "ulc_monthly_usd_rates_v1";
const fxFetchInFlight = new Set();

const playgroupState = {
  students: [],
  weeks: {},
  selectedDate: localDateKey(new Date()),
};

const pgUiState = {
  reportFilter: "all",
};

function generatePgUuid() {
  if (typeof crypto !== "undefined" && typeof crypto.randomUUID === "function") {
    return crypto.randomUUID();
  }
  return "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx".replace(/[xy]/g, (c) => {
    const r = (Math.random() * 16) | 0;
    const v = c === "x" ? r : (r & 0x3) | 0x8;
    return v.toString(16);
  });
}

function isValidUuid(val) {
  return /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(String(val || ""));
}

function getSupabaseClientForPlaygroup() {
  if (store?.client) return store.client;
  if (store?.supabase) return store.supabase;
  const cfg = window.SUPABASE_CONFIG;
  if (window.supabase?.createClient && cfg?.url && cfg?.anonKey) {
    return window.supabase.createClient(cfg.url, cfg.anonKey);
  }
  return null;
}

function getPlaygroupTargetSchoolId() {
  if (isAdmin() && state.selectedSchool && state.selectedSchool !== "all") {
    return Number(state.selectedSchool);
  }
  if (state.schoolId != null && Number.isFinite(Number(state.schoolId))) {
    return Number(state.schoolId);
  }
  const firstStudentSchool = (state.students || []).find((s) => s.schoolId != null)?.schoolId;
  return firstStudentSchool != null ? Number(firstStudentSchool) : 1;
}

function getVisiblePlaygroupStudents() {
  const list = playgroupState.students || [];
  if (!isAdmin() || !state.selectedSchool || state.selectedSchool === "all") {
    return list;
  }
  const targetId = Number(state.selectedSchool);
  return list.filter((s) => Number(s.schoolId ?? targetId) === targetId);
}

function computeRowRemaining(item) {
  const amount = Number(item?.amount || 0);
  const paid = Number(item?.paidAmount ?? item?.paid_amount ?? 0);
  const coreRem = typeof installmentRemaining === "function" ? Number(installmentRemaining(item) || 0) : 0;
  const diffRem = Math.max(0, amount - paid);
  return coreRem > 0 ? coreRem : diffRem;
}

function buildMonthlyTuitionReport() {
  const monthMap = new Map();
  const visibleStudents = getVisibleStudents();
  const visibleReceipts = getVisibleReceipts();

  function ensureMonthBucket(key, label) {
    if (!monthMap.has(key)) {
      monthMap.set(key, {
        key,
        label,
        planned: 0,
        collectedFromInstallments: 0,
        collectedFromReceipts: 0,
        remaining: 0,
        items: [],
        unpaidByStudent: new Map(),
      });
    }
    return monthMap.get(key);
  }

  visibleStudents.forEach((student) => {
    (student.installments || []).forEach((item) => {
      const dueYear = Number(item.dueYear || item.due_year || currentYear);
      const rawMonthIdx = item.monthIndex ?? item.month_index;
      const monthIndex = Number.isFinite(Number(rawMonthIdx)) ? Number(rawMonthIdx) : 0;
      const key = dueYear * 12 + monthIndex;
      const monthLabel = `${item.month || monthNames[monthIndex] || ""} ${dueYear}`.trim();
      const bucket = ensureMonthBucket(key, monthLabel);

      const amount = Number(item.amount || 0);
      const paid = Number(item.paidAmount ?? item.paid_amount ?? 0);
      const rem = computeRowRemaining(item);
      const st = rem <= 0 ? "paid" : installmentStatus(item);

      bucket.planned += amount;
      bucket.collectedFromInstallments += paid;
      bucket.remaining += rem;

      bucket.items.push({
        studentId: student.id,
        studentName: student.name,
        typeLabel: installmentTypeLabel(item),
        amount,
        paid,
        remaining: rem,
        status: st,
        statusText: statusLabel(st),
      });

      if (rem > 0) {
        const prev = bucket.unpaidByStudent.get(student.id) || {
          studentId: student.id,
          name: student.name,
          remaining: 0,
        };
        prev.remaining += rem;
        bucket.unpaidByStudent.set(student.id, prev);
      }
    });
  });

  visibleReceipts.forEach((receipt) => {
    const items = Array.isArray(receipt.lineItems) && receipt.lineItems.length
      ? receipt.lineItems
      : [{
          month: receipt.month,
          dueYear: receipt.dueYear,
          amount: receipt.amount,
        }];

    items.forEach((line) => {
      if (line.type === "stationery" || String(line.period || "").toLocaleLowerCase("tr-TR").includes("kırtasiye")) return;
      const dueYear = Number(line.dueYear || receipt.dueYear || currentYear);
      let monthIndex = monthNames.findIndex((m) => m === line.month);
      if (monthIndex < 0 && receipt.month) {
        monthIndex = monthNames.findIndex((m) => m === receipt.month);
      }
      if (monthIndex < 0) monthIndex = 0;

      const key = dueYear * 12 + monthIndex;
      const monthLabel = `${line.month || receipt.month || monthNames[monthIndex] || ""} ${dueYear}`.trim();
      const bucket = ensureMonthBucket(key, monthLabel);
      bucket.collectedFromReceipts += Number(line.amount || 0);
    });
  });

  return [...monthMap.values()]
    .sort((a, b) => a.key - b.key)
    .map((bucket) => {
      const collected = bucket.collectedFromReceipts > 0
        ? bucket.collectedFromReceipts
        : bucket.collectedFromInstallments;
      const planned = Math.max(bucket.planned, collected + bucket.remaining);
      const ratio = planned > 0 ? Math.min(100, Math.round((collected / planned) * 100)) : (collected > 0 ? 100 : 0);
      const unpaidStudents = [...bucket.unpaidByStudent.values()].sort((a, b) =>
        a.name.localeCompare(b.name, "tr-TR")
      );
      const sortedItems = [...bucket.items].sort((a, b) =>
        a.studentName.localeCompare(b.studentName, "tr-TR") || a.typeLabel.localeCompare(b.typeLabel, "tr-TR")
      );

      return {
        key: bucket.key,
        label: bucket.label,
        planned,
        collected,
        remaining: bucket.remaining,
        ratio,
        items: sortedItems,
        unpaidStudents,
        unpaidCount: unpaidStudents.length,
      };
    });
}

function currentMonthKey() {
  const ref = parseLocalDate(state.businessDate) || new Date();
  return ref.getFullYear() * 12 + ref.getMonth();
}

function resolveReportFilterMode(filterSelect) {
  const rawVal = String(filterSelect?.value ?? pgUiState.reportFilter ?? "all").trim();
  const selectedText = String(filterSelect?.selectedOptions?.[0]?.textContent ?? "").trim().toLocaleLowerCase("tr-TR");
  const normVal = rawVal.toLocaleLowerCase("tr-TR");

  if (
    normVal === "up_to_current_unpaid" ||
    normVal.includes("bu aya kadar") ||
    selectedText.includes("bu aya kadar")
  ) {
    return { mode: "up_to_current_unpaid", label: filterSelect?.selectedOptions?.[0]?.textContent || "Bu aya kadar borcu kalanlar" };
  }

  if (
    normVal === "unpaid_only" ||
    normVal.includes("ödemesi kalan") ||
    normVal.includes("borcu kalan") ||
    selectedText.includes("ödemesi kalan") ||
    selectedText.includes("borcu kalan")
  ) {
    return { mode: "unpaid_only", label: filterSelect?.selectedOptions?.[0]?.textContent || "Ödemesi kalan aylar" };
  }

  if (
    normVal === "paid_only" ||
    normVal.includes("tamamlanan") ||
    selectedText.includes("tamamlanan")
  ) {
    return { mode: "paid_only", label: filterSelect?.selectedOptions?.[0]?.textContent || "Tamamlanan aylar" };
  }

  return { mode: "all", label: filterSelect?.selectedOptions?.[0]?.textContent || "Tüm aylar" };
}

function getFilteredMonthlyReportMonths() {
  const allMonths = buildMonthlyTuitionReport();
  const filterSelect = document.querySelector("#pgReportFilter");
  const { mode: filterVal, label: filterLabel } = resolveReportFilterMode(filterSelect);
  pgUiState.reportFilter = filterVal;
  const nowKey = currentMonthKey();

  const months = allMonths
    .map((m) => {
      if (filterVal === "up_to_current_unpaid") {
        if (m.key > nowKey) return null;
        const unpaidRows = m.items.filter((row) => Number(row.remaining || 0) > 0);
        if (!unpaidRows.length) return null;
        return { ...m, filteredItems: unpaidRows };
      }
      if (filterVal === "unpaid_only") {
        const unpaidRows = m.items.filter((row) => Number(row.remaining || 0) > 0);
        if (!unpaidRows.length) return null;
        return { ...m, filteredItems: unpaidRows };
      }
      if (filterVal === "paid_only") {
        const allPaid = m.items.length > 0 && m.items.every((row) => Number(row.remaining || 0) <= 0);
        if (!allPaid) return null;
        return { ...m, filteredItems: m.items };
      }
      return { ...m, filteredItems: m.items };
    })
    .filter(Boolean);

  return { allMonths, months, filterLabel, filterVal };
}

function loadMonthlyUsdRates() {
  try {
    const raw = JSON.parse(localStorage.getItem(PG_USD_RATES_KEY) || "null");
    return raw && typeof raw === "object" ? raw : {};
  } catch {
    return {};
  }
}

function saveMonthlyUsdRates(rates) {
  try {
    localStorage.setItem(PG_USD_RATES_KEY, JSON.stringify(rates || {}));
  } catch {
    // Depolama hatası yoksayılır
  }
}

function getMonthUsdRate(monthKey, ratesMap = loadMonthlyUsdRates()) {
  const val = Number(ratesMap?.[String(monthKey)]);
  return Number.isFinite(val) && val > 0 ? val : null;
}

function formatUsdRate(val) {
  if (!Number.isFinite(Number(val)) || Number(val) <= 0) return "—";
  return `${Number(val).toLocaleString("tr-TR", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} ₺`;
}

function formatUsdAmount(val) {
  if (!Number.isFinite(Number(val))) return "0,00 $";
  return `${Number(val).toLocaleString("tr-TR", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} $`;
}

function computeUsdRateDelta(monthRate, currentRate, remainingTl = 0) {
  if (!Number.isFinite(monthRate) || monthRate <= 0 || !Number.isFinite(currentRate) || currentRate <= 0) {
    return null;
  }
  const rateRatio = currentRate / monthRate;
  const pct = (rateRatio - 1) * 100;
  const rem = Math.max(0, Number(remainingTl || 0));
  const fxLossTl = rem * (rateRatio - 1);
  const usdLoss = fxLossTl / currentRate;
  return { pct, fxLossTl, usdLoss };
}

async function ensureMonthUsdRateFetched(monthKey) {
  if (typeof window.tahsilatApi?.fetchMonthlyUsdRate !== "function") return null;
  if (Number(monthKey) > currentMonthKey()) return null;
  const keyStr = String(monthKey);
  if (fxFetchInFlight.has(keyStr)) return null;

  const year = Math.floor(Number(monthKey) / 12);
  const monthIndex = ((Number(monthKey) % 12) + 12) % 12;
  if (!Number.isFinite(year) || !Number.isFinite(monthIndex)) return null;

  fxFetchInFlight.add(keyStr);
  try {
    const rate = await window.tahsilatApi.fetchMonthlyUsdRate({ year, monthIndex });
    if (Number.isFinite(Number(rate)) && Number(rate) > 0) {
      const rates = loadMonthlyUsdRates();
      if (Number(rates[keyStr]) !== Number(rate)) {
        rates[keyStr] = Number(rate);
        saveMonthlyUsdRates(rates);
        if (state.activeView === "pgReport") {
          renderPlaygroupMonthlyReport();
        }
      }
      return Number(rate);
    }
    return null;
  } finally {
    fxFetchInFlight.delete(keyStr);
  }
}

function editMonthUsdRate(monthKey, monthLabel) {
  const rates = loadMonthlyUsdRates();
  const currentVal = rates[String(monthKey)] ?? "";
  const input = window.prompt(`${monthLabel} için dolar kuru (TL cinsinden, örn: 42.50):`, currentVal);
  if (input === null) return;
  const parsed = Number(String(input).trim().replace(",", "."));
  if (!Number.isFinite(parsed) || parsed <= 0) {
    delete rates[String(monthKey)];
  } else {
    rates[String(monthKey)] = parsed;
  }
  saveMonthlyUsdRates(rates);
  renderPlaygroupMonthlyReport();
}

function buildMonthRateMeta(monthKey, monthLabel, usdRates, currentUsdRate, remainingTl = 0) {
  const monthUsdRate = getMonthUsdRate(monthKey, usdRates);
  const isFutureMonth = Number(monthKey) > currentMonthKey();

  if (!monthUsdRate && !isFutureMonth) {
    ensureMonthUsdRateFetched(monthKey);
  }

  const hasRemaining = Math.max(0, Number(remainingTl || 0)) > 0;
  const rateDelta = computeUsdRateDelta(monthUsdRate, currentUsdRate, remainingTl);
  const usdLossText = rateDelta && hasRemaining
    ? ` ${rateDelta.usdLoss < 0 ? "-" : ""}${formatUsdAmount(Math.abs(rateDelta.usdLoss))} dolar`
    : "";

  const rateInfoText = monthUsdRate
    ? rateDelta
      ? `Kur: ${formatUsdRate(monthUsdRate)} → ${formatUsdRate(currentUsdRate)} (${rateDelta.pct >= 0 ? "+" : ""}${rateDelta.pct.toLocaleString("tr-TR", { minimumFractionDigits: 1, maximumFractionDigits: 1 })}%)${usdLossText}`
      : `Ay Kuru: ${formatUsdRate(monthUsdRate)}`
    : isFutureMonth
      ? `Gelecek ay · Kur girilmedi`
      : `${monthLabel} kuru çekiliyor...`;

  const rateBadgeClass = rateDelta
    ? rateDelta.pct > 0
      ? "up"
      : rateDelta.pct < 0
        ? "down"
        : ""
    : "";

  return { monthUsdRate, rateDelta, rateInfoText, rateBadgeClass };
}

function isStationeryRow(row) {
  const t = String(row?.typeLabel || row?.type || "").trim().toLocaleLowerCase("tr-TR");
  return t === "kırtasiye" || t === "stationery";
}

function getStationeryRateKey(rows) {
  const withKey = (rows || []).find((r) => Number.isFinite(Number(r?.monthKey)));
  return withKey ? Number(withKey.monthKey) : currentMonthKey();
}

function getStationeryRateLabel(rows, fallbackKey) {
  const withLabel = (rows || []).find((r) => r?.monthLabel);
  if (withLabel?.monthLabel) return `Kırtasiye (${withLabel.monthLabel})`;
  const yr = Math.floor(Number(fallbackKey) / 12);
  const idx = ((Number(fallbackKey) % 12) + 12) % 12;
  return `Kırtasiye (${monthNames[idx]} ${yr})`;
}

function buildStationeryReportBlock(allMonths, filterVal) {
  const nowKey = currentMonthKey();
  const visibleStudents = getVisibleStudents();
  const visibleReceipts = getVisibleReceipts();

  const collectedTotal = visibleStudents.reduce((sum, student) => {
    return sum + (student.installments || [])
      .filter((item) => item.type === "stationery")
      .reduce((s, item) => s + Number(item.paidAmount || 0), 0);
  }, 0);

  const collectedFromReceipts = visibleReceipts.reduce((sum, receipt) => {
    const lines = Array.isArray(receipt.lineItems) && receipt.lineItems.length ? receipt.lineItems : [receipt];
    const lineSum = lines
      .filter((l) => l.type === "stationery" || String(l.period || "").toLocaleLowerCase("tr-TR").includes("kırtasiye"))
      .reduce((s, l) => s + Number(l.amount || 0), 0);
    return sum + lineSum;
  }, 0);

  const stationeryCollected = collectedFromReceipts > 0 ? collectedFromReceipts : collectedTotal;

  const collectedRows = [];
  allMonths.forEach((m) => {
    m.items.forEach((r) => {
      if (!isStationeryRow(r)) return;
      if (filterVal === "up_to_current_unpaid") {
        if (m.key <= nowKey && Number(r.remaining || 0) > 0) {
          collectedRows.push({ ...r, monthLabel: m.label, monthKey: m.key });
        }
      } else if (filterVal === "unpaid_only") {
        if (Number(r.remaining || 0) > 0) {
          collectedRows.push({ ...r, monthLabel: m.label, monthKey: m.key });
        }
      } else if (filterVal === "paid_only") {
        if (Number(r.remaining || 0) <= 0) {
          collectedRows.push({ ...r, monthLabel: m.label, monthKey: m.key });
        }
      } else {
        collectedRows.push({ ...r, monthLabel: m.label, monthKey: m.key });
      }
    });
  });

  const remaining = collectedRows.reduce((s, r) => s + Number(r.remaining || 0), 0);
  const amount = collectedRows.reduce((s, r) => s + Number(r.amount || 0), 0);
  const paid = collectedRows.reduce((s, r) => s + Number(r.paid || 0), 0);

  return {
    key: "stationery_top",
    label: "Kırtasiye",
    title: filterVal === "paid_only" ? "Kırtasiye - Tamamlanan Liste" : "Kırtasiye",
    collected: stationeryCollected,
    remaining,
    amount,
    paid,
    rows: collectedRows,
  };
}

function getReportViewData() {
  const { allMonths, months, filterLabel, filterVal } = getFilteredMonthlyReportMonths();
  const stationeryBlock = buildStationeryReportBlock(allMonths, filterVal);

  const monthlyWithoutStationery = months
    .map((m) => {
      const baseRows = m.filteredItems || m.items;
      const nonStationeryRows = baseRows.filter((r) => !isStationeryRow(r));
      const allNonStationery = m.items.filter((r) => !isStationeryRow(r));
      const rem = allNonStationery.reduce((s, r) => s + Number(r.remaining || 0), 0);
      const visibleRem = nonStationeryRows.reduce((s, r) => s + Number(r.remaining || 0), 0);

      if ((filterVal === "up_to_current_unpaid" || filterVal === "unpaid_only") && visibleRem <= 0) {
        return null;
      }
      if (filterVal === "paid_only") {
        const allPaid = allNonStationery.length > 0 && allNonStationery.every((r) => Number(r.remaining || 0) <= 0);
        if (!allPaid) return null;
      }

      return {
        ...m,
        remaining: rem,
        filteredItems: nonStationeryRows,
      };
    })
    .filter(Boolean);

  return {
    allMonths,
    months: monthlyWithoutStationery,
    stationeryBlock,
    filterLabel,
    filterVal,
  };
}

function renderPlaygroupMonthlyReport() {
  const summaryEl = document.querySelector("#pgReportSummary");
  const blocksEl = document.querySelector("#pgMonthlyReportBlocks");
  if (!summaryEl || !blocksEl) return;

  const { months, stationeryBlock, filterVal } = getReportViewData();

  const allVisibleRows = [
    ...stationeryBlock.rows,
    ...months.flatMap((m) => m.filteredItems || m.items),
  ];

  const totalPlanned = allVisibleRows.reduce((s, r) => s + Number(r.amount || 0), 0);
  const totalCollected =
    Number(stationeryBlock.collected || 0) +
    months.reduce((sum, m) => sum + Number(m.collected || 0), 0);
  const totalRemaining = allVisibleRows.reduce((s, r) => s + Number(r.remaining || 0), 0);
  const totalUnpaidRows = allVisibleRows.filter((r) => Number(r.remaining || 0) > 0).length;

  const usdRates = loadMonthlyUsdRates();
  const nowKey = currentMonthKey();
  const currentUsdRate = getMonthUsdRate(nowKey, usdRates);
  if (!currentUsdRate) {
    ensureMonthUsdRateFetched(nowKey);
  }

  summaryEl.innerHTML = `
    <div class="stat-card"><span>Planlanan Tutar</span><strong>${currency(totalPlanned)}</strong></div>
    <div class="stat-card"><span>Ay Bazlı Tahsilat</span><strong class="pos">${currency(totalCollected)}</strong></div>
    <div class="stat-card"><span>Kalan Borç</span><strong class="due">${currency(totalRemaining)}</strong></div>
    <div class="stat-card"><span>Ödenmeyen Kalem</span><strong>${totalUnpaidRows}</strong></div>
  `;

  const hasAnyContent = stationeryBlock.rows.length > 0 || months.length > 0;
  if (!hasAnyContent) {
    blocksEl.innerHTML = `
      <div class="empty">
        <strong>Raporlanacak kayıt bulunamadı</strong>
        <p>Seçili filtreye uygun aylık taksit veya kırtasiye kaydı bulunmuyor.</p>
      </div>`;
    return;
  }

  const renderBlockCard = ({
    titleText,
    collected,
    remaining,
    rows,
    monthKeyForRate = null,
    monthLabelForRate = "",
    showMonthColumn = false,
  }) => {
    const rowSumAmount = rows.reduce((s, r) => s + Number(r.amount || 0), 0);
    const rowSumPaid = rows.reduce((s, r) => s + Number(r.paid || 0), 0);
    const rowSumRemaining = rows.reduce((s, r) => s + Number(r.remaining || 0), 0);
    const hasRemaining = Number(remaining || 0) > 0;

    let rateButtonHtml = "";
    if (hasRemaining && monthKeyForRate !== null) {
      const { rateInfoText, rateBadgeClass } = buildMonthRateMeta(
        monthKeyForRate,
        monthLabelForRate,
        usdRates,
        currentUsdRate,
        remaining
      );
      rateButtonHtml = `
        <button class="pg-month-rate-tag ${rateBadgeClass}" type="button"
          data-pg-report-action="edit-rate" data-month-key="${monthKeyForRate}" data-month-label="${escapeHtml(monthLabelForRate)}"
          title="Bu dönem için dolar kurunu düzenle">
          ${escapeHtml(rateInfoText)}
        </button>`;
    }

    const bodyHtml = rows.length
      ? rows
          .map((r) => `
            <tr>
              <td>${escapeHtml(r.studentName)}</td>
              <td>${escapeHtml(showMonthColumn && r.monthLabel ? `${r.typeLabel} (${r.monthLabel})` : r.typeLabel)}</td>
              <td class="num">${currency(r.amount)}</td>
              <td class="num">${currency(r.paid)}</td>
              <td class="num"><strong>${currency(r.remaining)}</strong></td>
              <td class="pg-status-cell ${r.status}">${escapeHtml(r.statusText)}</td>
            </tr>`)
          .join("")
      : `<tr><td colspan="6" style="text-align:center;color:#526071;padding:14px;">Bu bölüm için gösterilecek kayıt bulunmuyor.</td></tr>`;

    return `
      <div class="pg-month-block">
        <div class="pg-month-block-head">
          <h3 class="pg-month-block-title">${escapeHtml(titleText)}</h3>
          <div class="pg-month-tags">
            <span class="pg-month-collected-tag">Tahsilat: ${currency(collected)}</span>
            <span class="pg-month-remaining-tag">Kalan Borç: ${currency(remaining)}</span>
            ${rateButtonHtml}
          </div>
        </div>
        <table class="pg-statement-table">
          <thead>
            <tr>
              <th>ÖĞRENCİ</th>
              <th>TÜR</th>
              <th class="num">TAKSİT</th>
              <th class="num">ÖDENEN</th>
              <th class="num">KALAN</th>
              <th class="center">DURUM</th>
            </tr>
          </thead>
          <tbody>${bodyHtml}</tbody>
          <tfoot>
            <tr>
              <td colspan="2">Toplam (${rows.length} kayıt)</td>
              <td class="num">${currency(rowSumAmount)}</td>
              <td class="num">${currency(rowSumPaid)}</td>
              <td class="num">${currency(rowSumRemaining)}</td>
              <td></td>
            </tr>
          </tfoot>
        </table>
      </div>`;
  };

  const stationeryRateKey = getStationeryRateKey(stationeryBlock.rows);
  const stationeryRateLabel = getStationeryRateLabel(stationeryBlock.rows, stationeryRateKey);

  const stationeryHtml = stationeryBlock.rows.length
    ? renderBlockCard({
        titleText: stationeryBlock.title,
        collected: stationeryBlock.collected,
        remaining: stationeryBlock.remaining,
        rows: stationeryBlock.rows,
        monthKeyForRate: stationeryRateKey,
        monthLabelForRate: stationeryRateLabel,
        showMonthColumn: true,
      })
    : "";

  const monthlyHtml = months
    .map((m) => {
      const visibleRows = m.filteredItems || m.items;
      const blockTitlePrefix = filterVal === "paid_only"
        ? "Tahsilatı Tamamlanan Liste"
        : "Ödenmeyen Taksit Listesi";

      return renderBlockCard({
        titleText: `${blockTitlePrefix} - ${m.label}`,
        collected: m.collected,
        remaining: m.remaining,
        rows: visibleRows,
        monthKeyForRate: m.key,
        monthLabelForRate: m.label,
        showMonthColumn: false,
      });
    })
    .join("");

  blocksEl.innerHTML = stationeryHtml + monthlyHtml;
}

function monthlyReportHtml(months, filterLabel) {
  const generatedAt = localDateLabel(new Date());
  const usdRates = loadMonthlyUsdRates();
  const nowKey = currentMonthKey();
  const currentUsdRate = getMonthUsdRate(nowKey, usdRates);

  const totalAmount = months.reduce(
    (sum, m) => sum + (m.filteredItems || m.items).reduce((s, r) => s + r.amount, 0),
    0
  );
  const totalPaid = months.reduce(
    (sum, m) => sum + (m.filteredItems || m.items).reduce((s, r) => s + r.paid, 0),
    0
  );
  const totalRemaining = months.reduce(
    (sum, m) => sum + (m.filteredItems || m.items).reduce((s, r) => s + r.remaining, 0),
    0
  );
  const totalCollected = months.reduce((sum, m) => sum + m.collected, 0);

  const blocksHtml = months
    .map((m) => {
      const visibleRows = m.filteredItems || m.items;
      const sumAmount = visibleRows.reduce((s, r) => s + r.amount, 0);
      const sumPaid = visibleRows.reduce((s, r) => s + r.paid, 0);
      const sumRemaining = visibleRows.reduce((s, r) => s + r.remaining, 0);
      const hasRemaining = Number(m.remaining || 0) > 0;
      const rateKey = m.rateKey ?? (m.key === "stationery_top" ? currentMonthKey() : m.key);
      const ratePillHtml = !m.skipRate && hasRemaining
        ? `<span class="rate-pill">${escapeHtml(buildMonthRateMeta(rateKey, m.label, usdRates, currentUsdRate, m.remaining).rateInfoText)}</span>`
        : "";
      const blockHeading = m.isStationery
        ? escapeHtml(m.label)
        : `Ödenmeyen Taksit Listesi - ${escapeHtml(m.label)}`;

      const rowsHtml = visibleRows
        .map(
          (r) => `
          <tr>
            <td>${escapeHtml(r.studentName)}</td>
            <td>${escapeHtml(r.typeLabel)}</td>
            <td class="num">${currency(r.amount)}</td>
            <td class="num">${currency(r.paid)}</td>
            <td class="num"><strong>${currency(r.remaining)}</strong></td>
            <td class="center status ${r.status}">${escapeHtml(r.statusText)}</td>
          </tr>`
        )
        .join("");

      return `
        <div class="block">
          <div class="block-head">
            <h3>${blockHeading}</h3>
            <div class="head-pills">
              <span class="collected-pill">Tahsilat: ${currency(m.collected)}</span>
              <span class="remaining-pill">Kalan Borç: ${currency(m.remaining)}</span>
              ${ratePillHtml}
            </div>
          </div>
          <table>
            <thead>
              <tr>
                <th>ÖĞRENCİ</th>
                <th>TÜR</th>
                <th class="num">TAKSİT</th>
                <th class="num">ÖDENEN</th>
                <th class="num">KALAN</th>
                <th class="center">DURUM</th>
              </tr>
            </thead>
            <tbody>${rowsHtml}</tbody>
            <tfoot>
              <tr>
                <td colspan="2">Toplam (${visibleRows.length} taksit)</td>
                <td class="num">${currency(sumAmount)}</td>
                <td class="num">${currency(sumPaid)}</td>
                <td class="num">${currency(sumRemaining)}</td>
                <td></td>
              </tr>
            </tfoot>
          </table>
        </div>`;
    })
    .join("");

  return `
    <!doctype html>
    <html lang="tr">
      <head>
        <meta charset="UTF-8">
        <title>Aylık Finansal ve Tahsilat Raporu</title>
        <style>
          @page { size: A4; margin: 12mm; }
* {
  -webkit-print-color-adjust: exact !important;
  print-color-adjust: exact !important;
  color-adjust: exact !important;
}
          body {
            margin: 0;
            color: #0f172a;
            font-family: Aptos, Arial, sans-serif;
            -webkit-print-color-adjust: exact;
            print-color-adjust: exact;
          }
          .doc-header { display: flex; justify-content: space-between; align-items: flex-end; gap: 16px; border-bottom: 2px solid #1b365d; padding-bottom: 10px; margin-bottom: 14px; }
          .doc-header h1 { margin: 0; font-size: 20px; color: #1b365d; }
          .doc-meta { font-size: 11px; color: #475569; margin-top: 3px; }
          .doc-right { text-align: right; font-size: 11px; color: #475569; }
          .kpis { display: grid; grid-template-columns: repeat(4, 1fr); gap: 8px; margin-bottom: 16px; }
          .kpi { border: 1px solid #cbd5e1; border-radius: 5px; padding: 8px 10px; background: #f8fafc !important; }
          .kpi span { display: block; font-size: 10px; color: #64748b; text-transform: uppercase; }
          .kpi strong { font-size: 13.5px; color: #0f172a; }
          .kpi.pos strong { color: #15803d; }
          .kpi.due strong { color: #b91c1c; }
          .block { margin-bottom: 18px; border: 1px solid #cbd5e1; page-break-inside: avoid; }
          .block-head { display: flex; justify-content: space-between; align-items: center; gap: 8px; padding: 7px 10px; background: #f1f5f9 !important; border-bottom: 1px solid #cbd5e1; }
          .block-head h3 { margin: 0; font-size: 13px; font-weight: 700; color: #1b365d; }
          .head-pills { display: flex; align-items: center; gap: 6px; flex-wrap: wrap; }
          .collected-pill { font-size: 11px; font-weight: 700; color: #15803d !important; background: #dcfce7 !important; padding: 3px 8px; border-radius: 4px; }
          .remaining-pill { font-size: 11px; font-weight: 700; color: #b91c1c !important; background: #fee2e2 !important; padding: 3px 8px; border-radius: 4px; }
          .rate-pill { font-size: 11px; font-weight: 700; color: #1e3a8a !important; background: #dbeafe !important; padding: 3px 8px; border-radius: 4px; }
          table { width: 100%; border-collapse: collapse; font-size: 11px; }
          th { background: #1b365d !important; color: #ffffff !important; font-weight: 600; padding: 6px 8px; text-align: left; border: 1px solid #1b365d; }
          td { padding: 6px 8px; border: 1px solid #cbd5e1; }
          tbody tr:nth-child(even) td { background: #f8fafc !important; }
          th.num, td.num { text-align: right; white-space: nowrap; }
          th.center, td.center { text-align: center; white-space: nowrap; width: 84px; }
          td.status.overdue { background: #f8d7da !important; color: #842029 !important; font-weight: 700; }
          td.status.open { background: #fff3cd !important; color: #664d03 !important; font-weight: 700; }
          td.status.paid { background: #d1e7dd !important; color: #0f5132 !important; font-weight: 700; }
          tfoot td { background: #e2e8f0 !important; font-weight: 700; border: 1px solid #cbd5e1; }
          tfoot td.num { text-align: right; }
        </style>
      </head>
      <body>
        <div class="doc-header">
          <div>
            <h1>Aylık Finansal ve Tahsilat Raporu</h1>
            <div class="doc-meta">Filtre: <strong>${escapeHtml(filterLabel)}</strong></div>
          </div>
          <div class="doc-right">
            <div>Düzenleme: <strong>${escapeHtml(generatedAt)}</strong></div>
            <div>${months.length} bölüm</div>
          </div>
        </div>

        <div class="kpis">
          <div class="kpi"><span>Taksit Tutarı</span><strong>${currency(totalAmount)}</strong></div>
          <div class="kpi pos"><span>Tahsilat</span><strong>${currency(totalCollected)}</strong></div>
          <div class="kpi"><span>Ödenen (Taksit)</span><strong>${currency(totalPaid)}</strong></div>
          <div class="kpi due"><span>Kalan Borç</span><strong>${currency(totalRemaining)}</strong></div>
        </div>

        ${blocksHtml}
      </body>
    </html>
  `;
}

async function buildMonthlyReportExcelBuffer(months, filterLabel) {
  if (!window.ExcelJS) return null;

  const wb = new window.ExcelJS.Workbook();
  const ws = wb.addWorksheet("Aylık Rapor");
  const usdRates = loadMonthlyUsdRates();
  const nowKey = currentMonthKey();
  const currentUsdRate = getMonthUsdRate(nowKey, usdRates);

  ws.columns = [
    { key: "student", width: 28 },
    { key: "type", width: 22 },
    { key: "amount", width: 16 },
    { key: "paid", width: 16 },
    { key: "remaining", width: 16 },
    { key: "status", width: 18 },
  ];

  const titleRow = ws.addRow(["Aylık Finansal ve Tahsilat Raporu", "", "", "", "", `Tarih: ${localDateLabel(new Date())}`]);
  ws.mergeCells(titleRow.number, 1, titleRow.number, 4);
  ws.mergeCells(titleRow.number, 5, titleRow.number, 6);
  titleRow.font = { bold: true, size: 13, color: { argb: "FF1B365D" } };
  titleRow.height = 24;

  const subRow = ws.addRow([`Filtre: ${filterLabel}`, "", "", "", "", `Bölüm Sayısı: ${months.length}`]);
  ws.mergeCells(subRow.number, 1, subRow.number, 4);
  ws.mergeCells(subRow.number, 5, subRow.number, 6);
  subRow.font = { italic: true, size: 10, color: { argb: "FF475569" } };
  ws.addRow([]);

  for (const m of months) {
    const visibleRows = m.filteredItems || m.items;
    const hasRemaining = Number(m.remaining || 0) > 0;
    const rateKey = m.rateKey ?? (m.key === "stationery_top" ? currentMonthKey() : m.key);
    const rateInfoText = !m.skipRate && hasRemaining
      ? buildMonthRateMeta(rateKey, m.label, usdRates, currentUsdRate, m.remaining).rateInfoText
      : "";
    const sectionTitle = m.isStationery ? m.label : `Ödenmeyen Taksit Listesi - ${m.label}`;

    const sectionRow = ws.addRow([
      sectionTitle,
      "",
      `Tahsilat: ${currency(m.collected)}`,
      `Kalan Borç: ${currency(m.remaining)}`,
      rateInfoText,
      "",
    ]);
    ws.mergeCells(sectionRow.number, 1, sectionRow.number, 2);
    ws.mergeCells(sectionRow.number, 5, sectionRow.number, 6);
    sectionRow.font = { bold: true, size: 10.5, color: { argb: "FF0F172A" } };
    sectionRow.getCell(1).fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFE2E8F0" } };
    sectionRow.getCell(3).alignment = { horizontal: "center", vertical: "middle" };
    sectionRow.getCell(3).font = { bold: true, size: 10, color: { argb: "FF15803D" } };
    sectionRow.getCell(3).fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFDCFCE7" } };
    sectionRow.getCell(4).alignment = { horizontal: "center", vertical: "middle" };
    sectionRow.getCell(4).font = { bold: true, size: 10, color: { argb: "FFB91C1C" } };
    sectionRow.getCell(4).fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFFEE2E2" } };
    if (rateInfoText) {
      sectionRow.getCell(5).alignment = { horizontal: "center", vertical: "middle" };
      sectionRow.getCell(5).font = { bold: true, size: 10, color: { argb: "FF1E3A8A" } };
      sectionRow.getCell(5).fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFDBEAFE" } };
    }
    sectionRow.height = 22;

    const headerRow = ws.addRow(["ÖĞRENCİ", "TÜR", "TAKSİT", "ÖDENEN", "KALAN", "DURUM"]);
    headerRow.font = { bold: true, size: 10, color: { argb: "FFFFFFFF" } };
    headerRow.height = 20;
    headerRow.eachCell((cell, colNumber) => {
      cell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FF1B365D" } };
      cell.alignment = {
        horizontal: colNumber >= 3 && colNumber <= 5 ? "right" : colNumber === 6 ? "center" : "left",
        vertical: "middle",
      };
      cell.border = {
        top: { style: "thin", color: { argb: "FF1B365D" } },
        bottom: { style: "thin", color: { argb: "FF1B365D" } },
        left: { style: "thin", color: { argb: "FF1B365D" } },
        right: { style: "thin", color: { argb: "FF1B365D" } },
      };
    });

    for (const r of visibleRows) {
      const dataRow = ws.addRow([
        r.studentName,
        r.typeLabel,
        Number(r.amount || 0),
        Number(r.paid || 0),
        Number(r.remaining || 0),
        r.statusText,
      ]);
      dataRow.font = { size: 10, color: { argb: "FF0F172A" } };
      dataRow.height = 19;

      [3, 4, 5].forEach((cIdx) => {
        dataRow.getCell(cIdx).numFmt = '#,##0" ₺"';
        dataRow.getCell(cIdx).alignment = { horizontal: "right", vertical: "middle" };
      });
      dataRow.getCell(5).font = { bold: true, size: 10, color: { argb: "FF0F172A" } };

      const statusCell = dataRow.getCell(6);
      statusCell.alignment = { horizontal: "center", vertical: "middle" };
      statusCell.font = { bold: true, size: 10 };
      if (r.status === "overdue") {
        statusCell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFF8D7DA" } };
        statusCell.font.color = { argb: "FF842029" };
      } else if (r.status === "open") {
        statusCell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFFFF3CD" } };
        statusCell.font.color = { argb: "FF664D03" };
      } else {
        statusCell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFD1E7DD" } };
        statusCell.font.color = { argb: "FF0F5132" };
      }

      dataRow.eachCell((cell) => {
        cell.border = {
          top: { style: "thin", color: { argb: "FFCBD5E1" } },
          bottom: { style: "thin", color: { argb: "FFCBD5E1" } },
          left: { style: "thin", color: { argb: "FFCBD5E1" } },
          right: { style: "thin", color: { argb: "FFCBD5E1" } },
        };
      });
    }

    const sumAmount = visibleRows.reduce((s, r) => s + r.amount, 0);
    const sumPaid = visibleRows.reduce((s, r) => s + r.paid, 0);
    const sumRemaining = visibleRows.reduce((s, r) => s + r.remaining, 0);

    const totalRow = ws.addRow([
      `Toplam (${visibleRows.length} taksit)`,
      "",
      Number(sumAmount || 0),
      Number(sumPaid || 0),
      Number(sumRemaining || 0),
      "",
    ]);
    ws.mergeCells(totalRow.number, 1, totalRow.number, 2);
    totalRow.font = { bold: true, size: 10, color: { argb: "FF0F172A" } };
    totalRow.height = 20;
    [3, 4, 5].forEach((cIdx) => {
      totalRow.getCell(cIdx).numFmt = '#,##0" ₺"';
      totalRow.getCell(cIdx).alignment = { horizontal: "right", vertical: "middle" };
    });
    totalRow.eachCell((cell) => {
      cell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFE2E8F0" } };
      cell.border = {
        top: { style: "thin", color: { argb: "FF94A3B8" } },
        bottom: { style: "medium", color: { argb: "FF475569" } },
        left: { style: "thin", color: { argb: "FFCBD5E1" } },
        right: { style: "thin", color: { argb: "FFCBD5E1" } },
      };
    });

    ws.addRow([]);
  }

  return wb.xlsx.writeBuffer();
}

async function exportMonthlyReportPdf() {
  const { months, stationeryBlock, filterLabel } = getReportViewData();
  const stationeryRateKey = getStationeryRateKey(stationeryBlock.rows);
  const combinedForHtml = [
    ...(stationeryBlock.rows.length
      ? [{
          key: "stationery_top",
          rateKey: stationeryRateKey,
          label: stationeryBlock.title,
          collected: stationeryBlock.collected,
          remaining: stationeryBlock.remaining,
          filteredItems: stationeryBlock.rows.map((r) => ({
            ...r,
            typeLabel: r.monthLabel ? `${r.typeLabel} (${r.monthLabel})` : r.typeLabel,
          })),
          items: [],
          isStationery: true,
        }]
      : []),
    ...months,
  ];
  const html = monthlyReportHtml(combinedForHtml, filterLabel);
  const fileName = `aylik-finansal-rapor-${localDateKey(new Date())}.pdf`;

  if (typeof window.tahsilatApi?.saveDailyPdf === "function") {
    const result = await window.tahsilatApi.saveDailyPdf({ html, fileName });
    if (result?.error) {
      await window.tahsilatApi?.notify?.({
        type: "error",
        title: "PDF kaydedilemedi",
        message: "Aylık rapor PDF'i oluşturulurken hata oluştu.",
        detail: result.error,
      });
    }
    return;
  }

  openPrintablePreviewModal(html, { title: "Aylık Finansal Rapor" });
}

async function exportMonthlyReportExcel() {
  const { months, stationeryBlock, filterLabel } = getReportViewData();
  const stationeryRateKey = getStationeryRateKey(stationeryBlock.rows);
  const combinedForExcel = [
    ...(stationeryBlock.rows.length
      ? [{
          key: "stationery_top",
          rateKey: stationeryRateKey,
          label: stationeryBlock.title,
          collected: stationeryBlock.collected,
          remaining: stationeryBlock.remaining,
          filteredItems: stationeryBlock.rows.map((r) => ({
            ...r,
            typeLabel: r.monthLabel ? `${r.typeLabel} (${r.monthLabel})` : r.typeLabel,
          })),
          items: [],
          isStationery: true,
        }]
      : []),
    ...months,
  ];
  const xlsxBuffer = await buildMonthlyReportExcelBuffer(combinedForExcel, filterLabel);

  if (xlsxBuffer) {
    const bytes = new Uint8Array(xlsxBuffer);
    let binary = "";
    for (let i = 0; i < bytes.length; i += 1) {
      binary += String.fromCharCode(bytes[i]);
    }
    const base64 = btoa(binary);

    if (typeof window.tahsilatApi?.saveBase64File === "function") {
      await window.tahsilatApi.saveBase64File({
        base64,
        fileName: `aylik-finansal-rapor-${localDateKey(new Date())}.xlsx`,
        title: "Aylık raporu Excel olarak kaydet",
        filters: [{ name: "Excel çalışma kitabı", extensions: ["xlsx"] }],
      });
      return;
    }

    const blob = new Blob([xlsxBuffer], {
      type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
    });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = `aylik-finansal-rapor-${localDateKey(new Date())}.xlsx`;
    document.body.appendChild(link);
    link.click();
    link.remove();
    URL.revokeObjectURL(url);
    return;
  }

  const usdRates = loadMonthlyUsdRates();
  const nowKey = currentMonthKey();
  const currentUsdRate = getMonthUsdRate(nowKey, usdRates);

  const rows = [
    ["Bölüm", "Tahsilat", "Kalan Borç", "Kur Durumu", "Öğrenci", "Tür", "Taksit", "Ödenen", "Kalan", "Durum"],
  ];
  combinedForExcel.forEach((m) => {
    const hasRemaining = Number(m.remaining || 0) > 0;
    const rateKey = m.rateKey ?? (m.key === "stationery_top" ? currentMonthKey() : m.key);
    const rateInfoText = !m.skipRate && hasRemaining
      ? buildMonthRateMeta(rateKey, m.label, usdRates, currentUsdRate, m.remaining).rateInfoText
      : "";
    (m.filteredItems || m.items).forEach((r) => {
      rows.push([
        m.label,
        m.collected,
        m.remaining,
        rateInfoText,
        r.studentName,
        r.typeLabel,
        r.amount,
        r.paid,
        r.remaining,
        r.statusText,
      ]);
    });
  });

  const csv = rows
    .map((row) =>
      row
        .map((cell) => {
          let value = String(cell ?? "");
          if (typeof cell === "string" && /^[\s]*[=+@-]/.test(value)) value = "'" + value;
          return `"${value.replaceAll('"', '""')}"`;
        })
        .join(";")
    )
    .join("\n");

  await window.tahsilatApi?.saveFile?.({
    content: `\ufeff${csv}`,
    fileName: `aylik-finansal-rapor-${localDateKey(new Date())}.csv`,
    title: "Aylık raporu kaydet",
    filters: [{ name: "Excel CSV", extensions: ["csv"] }],
  });
}

function getMondayKey(dateInput) {
  const date = parseLocalDate(dateInput) || new Date();
  const day = date.getDay();
  const diff = day === 0 ? -6 : 1 - day;
  const monday = new Date(date.getFullYear(), date.getMonth(), date.getDate() + diff);
  return localDateKey(monday);
}

function getWeekRangeLabel(mondayKey) {
  const start = parseLocalDate(mondayKey) || new Date();
  const end = new Date(start.getFullYear(), start.getMonth(), start.getDate() + 6);
  return `${localDateLabel(start)} – ${localDateLabel(end)}`;
}

function loadPlaygroupData() {
  try {
    const raw = JSON.parse(localStorage.getItem(PLAYGROUP_STORAGE_KEY) || "null");
    if (raw && typeof raw === "object") {
      playgroupState.students = Array.isArray(raw.students) ? raw.students : [];
      playgroupState.weeks = raw.weeks && typeof raw.weeks === "object" ? raw.weeks : {};
    }
  } catch {
    playgroupState.students = [];
    playgroupState.weeks = {};
  }
}

function savePlaygroupData() {
  try {
    localStorage.setItem(
      PLAYGROUP_STORAGE_KEY,
      JSON.stringify({
        students: playgroupState.students,
        weeks: playgroupState.weeks,
      })
    );
  } catch {
    // Depolama hatası yoksayılır
  }
}

async function syncPlaygroupFromSupabase({ migrateLocalIfEmpty = true } = {}) {
  const sb = getSupabaseClientForPlaygroup();
  if (!sb || store?.kind !== "supabase") {
    loadPlaygroupData();
    return;
  }

  const [{ data: stuRows, error: stuErr }, { data: weekRows, error: weekErr }] = await Promise.all([
    sb.from("playgroup_students").select("*").order("created_at", { ascending: false }),
    sb.from("playgroup_weeks").select("*"),
  ]);

  if (stuErr || weekErr) {
    loadPlaygroupData();
    return;
  }

  if (migrateLocalIfEmpty && (!stuRows || stuRows.length === 0)) {
    loadPlaygroupData();
    if (playgroupState.students.length > 0) {
      await pushLocalPlaygroupToSupabase(sb);
      return syncPlaygroupFromSupabase({ migrateLocalIfEmpty: false });
    }
  }

  playgroupState.students = (stuRows || []).map((row) => ({
    id: row.id,
    schoolId: row.school_id == null ? null : Number(row.school_id),
    name: row.name || "",
    parentInfo: row.parent_info || "",
    weeklyFee: Number(row.weekly_fee || 0),
  }));

  const weeksMap = {};
  (weekRows || []).forEach((row) => {
    const wk = String(row.week_key || "").slice(0, 10);
    if (!wk || !row.student_id) return;
    if (!weeksMap[wk]) weeksMap[wk] = {};
    weeksMap[wk][row.student_id] = {
      id: row.id,
      schoolId: row.school_id == null ? null : Number(row.school_id),
      attended: Boolean(row.attended),
      fee: Number(row.fee || 0),
      paid: Number(row.paid || 0),
      method: row.method || "",
      note: row.note || "",
      paidAt: row.paid_at || "",
      receiptNo: row.receipt_no || "",
    };
  });
  playgroupState.weeks = weeksMap;
  savePlaygroupData();
}

async function pushLocalPlaygroupToSupabase(sb) {
  const defaultSchoolId = getPlaygroupTargetSchoolId();
  const idMap = new Map();

  if (playgroupState.students.length) {
    const payload = playgroupState.students.map((s) => {
      const validId = isValidUuid(s.id) ? s.id : generatePgUuid();
      idMap.set(s.id, validId);
      return {
        id: validId,
        school_id: Number(s.schoolId ?? defaultSchoolId),
        name: s.name,
        parent_info: s.parentInfo || "",
        weekly_fee: Number(s.weeklyFee || 0),
      };
    });
    await sb.from("playgroup_students").upsert(payload, { onConflict: "id" });
  }

  const weekRows = [];
  Object.entries(playgroupState.weeks || {}).forEach(([wk, map]) => {
    Object.entries(map || {}).forEach(([studentId, rec]) => {
      const mappedStudentId = idMap.get(studentId) || (isValidUuid(studentId) ? studentId : null);
      if (!mappedStudentId) return;
      weekRows.push({
        school_id: Number(rec.schoolId ?? defaultSchoolId),
        student_id: mappedStudentId,
        week_key: wk,
        attended: Boolean(rec.attended),
        fee: Number(rec.fee || 0),
        paid: Number(rec.paid || 0),
        method: rec.method || "",
        note: rec.note || "",
        paid_at: rec.paidAt || "",
        receipt_no: rec.receiptNo || "",
      });
    });
  });
  if (weekRows.length) {
    await sb.from("playgroup_weeks").upsert(weekRows, { onConflict: "student_id,week_key" });
  }
}

async function upsertPlaygroupStudentDb(studentObj) {
  savePlaygroupData();
  const sb = getSupabaseClientForPlaygroup();
  if (!sb || store?.kind !== "supabase") return;
  const { error } = await sb.from("playgroup_students").upsert(
    {
      id: studentObj.id,
      school_id: Number(studentObj.schoolId ?? getPlaygroupTargetSchoolId()),
      name: studentObj.name,
      parent_info: studentObj.parentInfo || "",
      weekly_fee: Number(studentObj.weeklyFee || 0),
      updated_at: new Date().toISOString(),
    },
    { onConflict: "id" }
  );
  if (error) throw new Error(error.message);
}

async function deletePlaygroupStudentDb(studentId) {
  savePlaygroupData();
  const sb = getSupabaseClientForPlaygroup();
  if (!sb || store?.kind !== "supabase") return;
  const { error } = await sb.from("playgroup_students").delete().eq("id", studentId);
  if (error) throw new Error(error.message);
}

async function upsertPlaygroupWeekDb(weekKey, studentId, entry) {
  savePlaygroupData();
  const sb = getSupabaseClientForPlaygroup();
  if (!sb || store?.kind !== "supabase") return;
  const { error } = await sb.from("playgroup_weeks").upsert(
    {
      school_id: Number(entry.schoolId ?? getPlaygroupTargetSchoolId()),
      student_id: studentId,
      week_key: weekKey,
      attended: Boolean(entry.attended),
      fee: Number(entry.fee || 0),
      paid: Number(entry.paid || 0),
      method: entry.method || "",
      note: entry.note || "",
      paid_at: entry.paidAt || "",
      receipt_no: entry.receiptNo || "",
      updated_at: new Date().toISOString(),
    },
    { onConflict: "student_id,week_key" }
  );
  if (error) throw new Error(error.message);
}

function getWeekRecord(weekKey, studentId, student) {
  const weekMap = playgroupState.weeks[weekKey] || {};
  const existing = weekMap[studentId];
  if (existing) return existing;
  return {
    schoolId: student?.schoolId ?? getPlaygroupTargetSchoolId(),
    attended: false,
    paid: 0,
    fee: Number(student?.weeklyFee || 0),
    method: "",
    note: "",
    paidAt: "",
    receiptNo: "",
  };
}

function ensureWeekEntry(weekKey, studentId, student) {
  if (!playgroupState.weeks[weekKey]) playgroupState.weeks[weekKey] = {};
  if (!playgroupState.weeks[weekKey][studentId]) {
    playgroupState.weeks[weekKey][studentId] = {
      schoolId: student?.schoolId ?? getPlaygroupTargetSchoolId(),
      attended: false,
      paid: 0,
      fee: Number(student?.weeklyFee || 0),
      method: "",
      note: "",
      paidAt: "",
      receiptNo: "",
    };
  }
  return playgroupState.weeks[weekKey][studentId];
}

function nextPlaygroupReceiptNo(weekKey) {
  const year = String(weekKey || localDateKey(new Date())).slice(0, 4);
  const prefix = `OG-${year}-`;
  let maxSeq = 0;
  Object.values(playgroupState.weeks || {}).forEach((weekMap) => {
    Object.values(weekMap || {}).forEach((rec) => {
      const no = String(rec?.receiptNo || "");
      if (!no.startsWith(prefix)) return;
      const seq = Number(no.slice(prefix.length));
      if (Number.isFinite(seq) && seq > maxSeq) maxSeq = seq;
    });
  });
  return `${prefix}${String(maxSeq + 1).padStart(4, "0")}`;
}

function openPgStudentModal(existingStudent = null) {
  const modal = document.querySelector("#pgStudentModal");
  const form = document.querySelector("#pgStudentForm");
  if (!modal || !form) return;

  form.reset();
  document.querySelector("#pgStudentModalTitle").textContent = existingStudent
    ? "Oyun grubu öğrencisini düzenle"
    : "Oyun grubu öğrencisi ekle";
  document.querySelector("#pgStudentId").value = existingStudent?.id || "";
  document.querySelector("#pgStudentName").value = existingStudent?.name || "";
  document.querySelector("#pgStudentParent").value = existingStudent?.parentInfo || "";
  document.querySelector("#pgStudentFee").value = existingStudent?.weeklyFee
    ? Number(existingStudent.weeklyFee).toLocaleString("tr-TR", { maximumFractionDigits: 2 })
    : "";
  document.querySelector("#pgDeleteStudentBtn").hidden = !existingStudent;

  modal.showModal();
  document.querySelector("#pgStudentName")?.focus();
}

async function savePgStudent(event) {
  event.preventDefault();
  const id = document.querySelector("#pgStudentId").value;
  const name = document.querySelector("#pgStudentName").value.trim();
  const parentInfo = document.querySelector("#pgStudentParent").value.trim();
  const weeklyFee = parseMoney(document.querySelector("#pgStudentFee").value);

  if (!name) return;
  if (!Number.isFinite(weeklyFee) || weeklyFee < 0) {
    await window.tahsilatApi?.notify?.({
      type: "warning",
      title: "Geçersiz ücret",
      message: "Haftalık ücret sıfır veya pozitif bir sayı olmalı.",
    });
    return;
  }

  let targetStudent;
  if (id) {
    const existing = playgroupState.students.find((s) => s.id === id);
    if (existing) {
      existing.name = name;
      existing.parentInfo = parentInfo;
      existing.weeklyFee = weeklyFee;
      targetStudent = existing;
    }
  }
  if (!targetStudent) {
    targetStudent = {
      id: generatePgUuid(),
      schoolId: getPlaygroupTargetSchoolId(),
      name,
      parentInfo,
      weeklyFee,
    };
    playgroupState.students.unshift(targetStudent);
  }

  try {
    await upsertPlaygroupStudentDb(targetStudent);
  } catch (error) {
    await window.tahsilatApi?.notify?.({
      type: "error",
      title: "Kaydedilemedi",
      message: error.message || "Oyun grubu öğrencisi veritabanına yazılamadı.",
    });
    return;
  }

  document.querySelector("#pgStudentModal")?.close();
  renderMetrics();
  renderPlaygroup();
}

async function deletePgStudent() {
  const id = document.querySelector("#pgStudentId").value;
  const student = playgroupState.students.find((s) => s.id === id);
  if (!student) return;

  const approved = await window.tahsilatApi?.confirm?.({
    title: "Kaydı sil",
    message: `${student.name} oyun grubu listesinden silinsin mi?`,
    detail: "Haftalık katılım ve ödeme kayıtları da kaldırılır.",
    confirmLabel: "Sil",
    danger: true,
  });
  if (!approved) return;

  playgroupState.students = playgroupState.students.filter((s) => s.id !== id);
  Object.keys(playgroupState.weeks || {}).forEach((wk) => {
    if (playgroupState.weeks[wk]?.[id]) delete playgroupState.weeks[wk][id];
  });

  try {
    await deletePlaygroupStudentDb(id);
  } catch (error) {
    await window.tahsilatApi?.notify?.({
      type: "error",
      title: "Silinemedi",
      message: error.message || "Oyun grubu öğrencisi silinemedi.",
    });
    return;
  }

  document.querySelector("#pgStudentModal")?.close();
  renderMetrics();
  renderPlaygroup();
}

async function togglePlaygroupAttendance(weekKey, studentId, student) {
  const entry = ensureWeekEntry(weekKey, studentId, student);
  entry.attended = !entry.attended;
  if (!Number.isFinite(Number(entry.fee)) || Number(entry.fee) <= 0) {
    entry.fee = Number(student.weeklyFee || 0);
  }

  try {
    await upsertPlaygroupWeekDb(weekKey, studentId, entry);
  } catch (error) {
    entry.attended = !entry.attended;
    await window.tahsilatApi?.notify?.({
      type: "error",
      title: "Güncellenemedi",
      message: error.message || "Katılım durumu kaydedilemedi.",
    });
    return;
  }

  renderPlaygroup();
}

function openPgPaymentModal(weekKey, student) {
  const modal = document.querySelector("#pgPaymentModal");
  const form = document.querySelector("#pgPaymentForm");
  if (!modal || !form || !student) return;

  const rec = getWeekRecord(weekKey, student.id, student);
  const fee = Number(rec.fee ?? student.weeklyFee ?? 0);
  const alreadyPaid = Number(rec.paid || 0);
  const remaining = Math.max(fee - alreadyPaid, 0);
  const suggested = remaining > 0 ? remaining : fee;

  form.reset();
  document.querySelector("#pgPayStudentId").value = student.id;
  document.querySelector("#pgPayWeekKey").value = weekKey;
  document.querySelector("#pgPayAmount").value = suggested > 0
    ? suggested.toLocaleString("tr-TR", { maximumFractionDigits: 2 })
    : "";
  document.querySelector("#pgPayMethod").value = rec.method || "Nakit";
  document.querySelector("#pgPayNote").value = rec.note || "";

  document.querySelector("#pgPaymentSummary").innerHTML = `
    <strong>${escapeHtml(student.name)}</strong>
    <p>Hafta: ${escapeHtml(getWeekRangeLabel(weekKey))} · Veli: ${escapeHtml(student.parentInfo || "—")}</p>
    <div class="payment-balance-grid">
      <div><span>Haftalık ücret</span><strong>${currency(fee)}</strong></div>
      <div><span>Bu hafta ödenen</span><strong>${currency(alreadyPaid)}</strong></div>
    </div>
  `;

  modal.showModal();
  document.querySelector("#pgPayAmount")?.focus();
}

async function savePgPayment(event) {
  event.preventDefault();
  const studentId = document.querySelector("#pgPayStudentId").value;
  const weekKey = document.querySelector("#pgPayWeekKey").value || getMondayKey(playgroupState.selectedDate);
  const amount = parseMoney(document.querySelector("#pgPayAmount").value);
  const method = document.querySelector("#pgPayMethod").value || "Nakit";
  const note = document.querySelector("#pgPayNote").value.trim();

  if (!Number.isFinite(amount) || amount <= 0) {
    await window.tahsilatApi?.notify?.({
      type: "warning",
      title: "Geçersiz tutar",
      message: "Ödeme tutarı sıfırdan büyük olmalı.",
    });
    return;
  }

  const student = playgroupState.students.find((s) => s.id === studentId);
  if (!student) return;

  const entry = ensureWeekEntry(weekKey, student.id, student);
  const prevSnapshot = { ...entry };

  entry.attended = true;
  if (!Number.isFinite(Number(entry.fee)) || Number(entry.fee) <= 0) {
    entry.fee = Number(student.weeklyFee || 0);
  }
  entry.paid = Number(entry.paid || 0) + amount;
  entry.method = method;
  entry.note = note;
  entry.paidAt = localDateLabel(new Date());
  if (!entry.receiptNo) entry.receiptNo = nextPlaygroupReceiptNo(weekKey);

  try {
    await upsertPlaygroupWeekDb(weekKey, student.id, entry);
  } catch (error) {
    Object.assign(entry, prevSnapshot);
    await window.tahsilatApi?.notify?.({
      type: "error",
      title: "Ödeme kaydedilemedi",
      message: error.message || "Oyun grubu ödemesi veritabanına yazılamadı.",
    });
    return;
  }

  document.querySelector("#pgPaymentModal")?.close();
  renderPlaygroup();
  await savePlaygroupReceiptPdf(weekKey, student, { ...entry, lastPaymentAmount: amount });
}

function playgroupReceiptHtml(weekKey, student, rec) {
  const receiptNo = rec.receiptNo || nextPlaygroupReceiptNo(weekKey);
  const paidDate = rec.paidAt || localDateLabel(new Date());
  const fee = Number(rec.fee ?? student.weeklyFee ?? 0);
  const paid = Number(rec.paid || 0);
  const paidNow = Number(rec.lastPaymentAmount ?? paid);

  return `
    <!doctype html>
    <html lang="tr">
      <head>
        <meta charset="UTF-8">
        <title>${escapeHtml(receiptNo)}</title>
        <style>
          @page { size: A4; margin: 18mm; }
          body { margin: 0; color: #151922; font-family: Aptos, Arial, sans-serif; }
          .receipt { border: 1px solid #d8dde6; padding: 34px; }
          .top { display: flex; justify-content: space-between; gap: 24px; border-bottom: 2px solid #151922; padding-bottom: 22px; }
          h1 { margin: 0; font-size: 28px; }
          .number { text-align: right; color: #596273; }
          .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 18px; margin: 28px 0; }
          .box { border: 1px solid #d8dde6; padding: 16px; }
          span { display: block; color: #596273; font-size: 12px; margin-bottom: 5px; }
          strong { font-size: 17px; }
          .amount { background: #151922; color: white; padding: 20px; margin: 22px 0; }
          .amount span { color: #cfd6e4; }
          .amount strong { font-size: 28px; }
          .sign { margin-top: 64px; display: flex; justify-content: flex-end; }
          .sign div { width: 220px; border-top: 1px solid #151922; padding-top: 10px; text-align: center; }
        </style>
      </head>
      <body>
        <section class="receipt">
          <div class="top">
            <div>
              <h1>Tahsilat Makbuzu</h1>
              <p>Ödeme kaydı</p>
            </div>
            <div class="number">
              <p><strong>${escapeHtml(receiptNo)}</strong></p>
              <p>${escapeHtml(paidDate)}</p>
            </div>
          </div>
          <div class="grid">
            <div class="box"><span>Öğrenci</span><strong>${escapeHtml(student.name)}</strong></div>
            <div class="box"><span>Hafta</span><strong>${escapeHtml(getWeekRangeLabel(weekKey))}</strong></div>
            <div class="box"><span>Veli / Telefon</span><strong>${escapeHtml(student.parentInfo || "-")}</strong></div>
            <div class="box"><span>Ödeme yöntemi</span><strong>${escapeHtml(rec.method || "Nakit")}</strong></div>
            <div class="box"><span>Haftalık ücret / Toplam ödenen</span><strong>${currency(fee)} / ${currency(paid)}</strong></div>
            <div class="box"><span>Not</span><strong>${escapeHtml(rec.note || "-")}</strong></div>
          </div>
          <div class="amount"><span>Tahsil edilen tutar</span><strong>${currency(paidNow)}</strong></div>
          <div class="sign"><div>Yetkili imza</div></div>
        </section>
      </body>
    </html>
  `;
}

async function savePlaygroupReceiptPdf(weekKey, student, recOverride = null) {
  const rec = recOverride || getWeekRecord(weekKey, student.id, student);
  const baseName = fileSafeName(`${student.name}-oyun-grubu-${weekKey}`).toLocaleLowerCase("tr-TR");
  const html = playgroupReceiptHtml(weekKey, student, rec);

  if (typeof window.tahsilatApi?.saveReceiptPdf === "function") {
    const result = await window.tahsilatApi.saveReceiptPdf({ html, fileName: `${baseName}.pdf` });
    if (result?.error) {
      await window.tahsilatApi?.notify?.({
        type: "error",
        title: "Dekont kaydedilemedi",
        message: "PDF oluşturulurken hata oluştu.",
        detail: result.error,
      });
    }
    return;
  }

  openPrintablePreviewModal(html, { title: `${student.name} · Tahsilat Makbuzu` });
}

function renderPlaygroup() {
  const pgRowsEl = document.querySelector("#pgRows");
  const pgSummaryEl = document.querySelector("#pgWeekSummary");
  const pgDateEl = document.querySelector("#pgWeekDate");
  const visiblePgStudents = getVisiblePlaygroupStudents();

  if (els.navPlaygroupCount) {
    els.navPlaygroupCount.textContent = visiblePgStudents.length || "";
  }
  if (!pgRowsEl || !pgSummaryEl) return;

  const weekKey = getMondayKey(playgroupState.selectedDate);
  if (pgDateEl && pgDateEl.value !== playgroupState.selectedDate) {
    pgDateEl.value = playgroupState.selectedDate;
  }

  let attendedCount = 0;
  let paidCount = 0;
  let weekCollected = 0;

  visiblePgStudents.forEach((student) => {
    const rec = getWeekRecord(weekKey, student.id, student);
    if (rec.attended) attendedCount += 1;
    if (Number(rec.paid || 0) > 0) paidCount += 1;
    weekCollected += Number(rec.paid || 0);
  });

  pgSummaryEl.innerHTML = `
    <div class="stat-card"><span>Hafta</span><strong>${escapeHtml(getWeekRangeLabel(weekKey))}</strong></div>
    <div class="stat-card"><span>Gelen öğrenci</span><strong>${attendedCount} / ${visiblePgStudents.length}</strong></div>
    <div class="stat-card"><span>Ödeme alınan</span><strong>${paidCount}</strong></div>
    <div class="stat-card"><span>Haftalık tahsilat</span><strong>${currency(weekCollected)}</strong></div>
  `;

  if (!visiblePgStudents.length) {
    pgRowsEl.innerHTML = `
      <tr>
        <td colspan="7">
          <div class="empty">
            <strong>Henüz oyun grubu öğrencisi yok</strong>
            <p>Haftalık katılım ve ödeme takibi için oyun grubu öğrencisi ekleyin.</p>
          </div>
        </td>
      </tr>`;
    return;
  }

  pgRowsEl.innerHTML = visiblePgStudents
    .map((student) => {
      const rec = getWeekRecord(weekKey, student.id, student);
      const fee = Number(rec.fee ?? student.weeklyFee ?? 0);
      const paid = Number(rec.paid || 0);
      const isPaid = fee > 0 && paid >= fee;
      const statusText = !rec.attended ? "Gelmedi / Yok" : isPaid ? "Ödendi" : paid > 0 ? "Kısmi" : "Geldi · Ödenmedi";
      const statusClass = !rec.attended ? "muted" : isPaid ? "paid" : "open";

      return `
        <tr>
          <td>
            <div class="person">
              <strong>${escapeHtml(student.name)}</strong>
              <span>${escapeHtml(getWeekRangeLabel(weekKey))}</span>
            </div>
          </td>
          <td><span class="muted">${escapeHtml(student.parentInfo || "—")}</span></td>
          <td>
            <button class="small-button ${rec.attended ? "accent" : ""}" type="button"
              data-pg-action="toggle-attend" data-week="${weekKey}" data-id="${student.id}">
              ${rec.attended ? "Bu hafta geldi ✓" : "Gelmedi"}
            </button>
          </td>
          <td class="num"><span class="money">${currency(fee)}</span></td>
          <td class="num"><span class="money ${paid ? "" : "zero"}">${currency(paid)}</span></td>
          <td><span class="status ${statusClass}">${statusText}</span></td>
          <td class="actions-cell">
            <div class="row-actions">
              <button class="small-button accent" type="button"
                data-pg-action="pay" data-week="${weekKey}" data-id="${student.id}">Ödeme al</button>
              <button class="small-button" type="button"
                data-pg-action="edit" data-id="${student.id}">Düzenle</button>
              <button class="small-button" type="button"
                data-pg-action="receipt" data-week="${weekKey}" data-id="${student.id}" ${paid > 0 ? "" : "disabled"}>Dekont</button>
            </div>
          </td>
        </tr>`;
    })
    .join("");
}

function bindEvents() {
  document.querySelector("#openStudentModal")?.addEventListener("click", () => openStudentModal());
  document.querySelector("#openBulkPaymentModal")?.addEventListener("click", openBulkPaymentModal);
  document.querySelector("#closeStudentModal")?.addEventListener("click", () => els.studentModal?.close());
  document.querySelector("#cancelStudentBtn")?.addEventListener("click", () => els.studentModal?.close());
  document.querySelector("#closeMonthsModal")?.addEventListener("click", () => els.monthsModal?.close());
  document.querySelector("#closePaymentModal")?.addEventListener("click", () => els.paymentModal?.close());
  document.querySelector("#cancelPaymentBtn")?.addEventListener("click", () => els.paymentModal?.close());
  document.querySelector("#closeBulkPaymentModal")?.addEventListener("click", () => els.bulkPaymentModal?.close());
  document.querySelector("#cancelBulkPaymentBtn")?.addEventListener("click", () => els.bulkPaymentModal?.close());
  document.querySelector("#exportBtn")?.addEventListener("click", runAction(exportData));
  els.studentStatementPdfBtn?.addEventListener("click", exportStudentStatementPdf);
  document.querySelector("#dailyPdfBtn")?.addEventListener("click", exportDailyPdf);
  document.querySelector("#dailyExcelBtn")?.addEventListener("click", exportDailyExcel);
  els.closeDayBtn?.addEventListener("click", runAction(() => changeDayClosed(true), { write: true }));
  els.reopenDayBtn?.addEventListener("click", runAction(() => changeDayClosed(false), { write: true }));
  document.querySelector("#excelTemplateBtn")?.addEventListener("click", runAction(downloadStudentExcelTemplate));
  document.querySelector("#excelImportBtn")?.addEventListener("click", runAction(importStudentExcel, { write: true }));
  document.querySelector("#backupBtn")?.addEventListener("click", runAction(backupData));
  document.querySelector("#quickBackupBtn")?.addEventListener("click", runAction(backupData));
  document.querySelector("#mockDataBtn")?.addEventListener("click", runAction(loadMockData, { write: true }));
  document.querySelector("#restoreBtn")?.addEventListener("click", runAction(restoreData, { write: true }));
  els.studentForm?.addEventListener("submit", runAction(saveStudent, { write: true }));
  els.paymentForm?.addEventListener("submit", runAction(savePayment, { write: true }));
  els.bulkPaymentForm?.addEventListener("submit", runAction(saveBulkPayment, { write: true }));
  els.deleteStudentBtn?.addEventListener("click", runAction(deleteStudent, { write: true }));

  (els.adminSchoolFilter || document.querySelector("#adminSchoolFilter"))?.addEventListener("change", (event) => {
    if (!isAdmin()) {
      state.selectedSchool = "all";
      return;
    }
    state.selectedSchool = event.target.value || "all";
    state.openMonths = null;
    render();
    if (isAdmin()) renderBills();
  });

  document.body.addEventListener("click", (event) => {
    const rateBtn = event.target.closest("button[data-pg-report-action='edit-rate']");
    if (rateBtn) {
      editMonthUsdRate(Number(rateBtn.dataset.monthKey), rateBtn.dataset.monthLabel || "");
    }
  });

  els.searchInput?.addEventListener("input", (event) => {
    state.search = event.target.value;
    renderStudents();
    if (state.activeView === "vinov") renderVinovSection();
  });
  els.studentStatusFilter?.addEventListener("change", (event) => {
    state.studentStatusFilter = event.target.value;
    renderStudents();
  });
  els.dailyDate?.addEventListener("change", () => {
    renderDailyCollections();
    renderDayStatus();
  });

  els.paymentKindButtons?.forEach((button) => {
    button.addEventListener("click", () => {
      const student = state.students.find((item) => item.id === document.querySelector("#paymentStudentId")?.value);
      if (!student) return;
      const installment = findPaymentInstallment(student, button.dataset.paymentKind);
      if (!installment) return;
      renderPaymentKindButtons(student, button.dataset.paymentKind);
      renderPaymentSummary(student, installment);
      renderPaymentAvailability();
    });
  });

  els.bulkStudentId?.addEventListener("change", updateBulkPaymentSummary);
  document.querySelector("#bulkPaymentAmount")?.addEventListener("input", updateBulkPaymentSummary);

  [els.paymentStudentFilter, els.openOnlyFilter].forEach((control) => {
    control?.addEventListener("change", () => {
      state.openMonths = null;
      renderInstallments();
    });
  });

  document.body.addEventListener("click", (event) => {
    const target = event.target.closest("button[data-action]");
    if (!target) return;

    if (target.dataset.action === "edit-receipt") openReceiptEdit(target.dataset.id);
    if (target.dataset.action === "void-receipt") runAction(() => deleteReceipt(target.dataset.id), { write: true })(event);
    if (target.dataset.action === "edit") openStudentModal(state.students.find((student) => student.id === target.dataset.id));
    if (target.dataset.action === "months") openMonthsModal(target.dataset.id);
    if (target.dataset.action === "pay") openPaymentModal(target.dataset.id);
    if (target.dataset.action === "pay-installment") openPaymentModal(target.student, target.dataset.installment);
    if (target.dataset.action === "pdf-receipt") saveReceiptPdf(target.dataset.id);
    if (target.dataset.action === "unpaid-month-pdf") {
      event.preventDefault();
      exportUnpaidMonthPdf(Number(target.dataset.key));
    }
    if (target.dataset.action === "word-receipt") saveReceiptWord(target.dataset.id);
    if (target.dataset.action === "new-student") openStudentModal();
  });

  document.querySelectorAll(".nav-item").forEach((button) => {
    button.addEventListener("click", () => {
      if (button.dataset.view === "bills" && !isAdmin()) return;
      document.querySelectorAll(".nav-item").forEach((item) => item.classList.remove("active"));
      button.classList.add("active");
      document.querySelectorAll(".panel").forEach((panel) => panel.classList.add("hidden"));
      const targetPanel = document.querySelector(`#${button.dataset.view}View`);
      if (targetPanel) targetPanel.classList.remove("hidden");
      state.activeView = button.dataset.view;
      render();
    });
  });

  document.querySelector("#menuVinovBtn")?.addEventListener("click", () => {
    document.querySelectorAll(".nav-item").forEach((item) => item.classList.remove("active"));
    document.querySelectorAll(".panel").forEach((panel) => panel.classList.add("hidden"));
    const targetPanel = document.querySelector("#vinovView");
    if (targetPanel) targetPanel.classList.remove("hidden");
    state.activeView = "vinov";
    render();
  });

  els.dataMenu?.addEventListener("click", (event) => {
    if (event.target.closest(".menu-panel button")) els.dataMenu.open = false;
  });

  document.addEventListener("click", (event) => {
    if (els.dataMenu?.open && !event.target.closest("#dataMenu")) els.dataMenu.open = false;
  });

  ["#totalFee", "#installmentCount", "#startMonth"].forEach((selector) => {
    const node = document.querySelector(selector);
    node?.addEventListener("input", () => {
      updatePlanPreview();
      renderInstallmentEditor(null, { useExistingAmounts: false });
    });
    node?.addEventListener("change", () => {
      updatePlanPreview();
      renderInstallmentEditor(null, { useExistingAmounts: false });
    });
  });

  document.addEventListener("keydown", (event) => {
    const typing = ["INPUT", "SELECT", "TEXTAREA"].includes(event.target.tagName);
    const modalOpen = anyModalOpen();

    if (event.key === "/" && !typing && !modalOpen) {
      event.preventDefault();
      els.searchInput?.focus();
      els.searchInput?.select();
    }
    if (event.key === "Escape" && event.target === els.searchInput && els.searchInput?.value) {
      event.preventDefault();
      els.searchInput.value = "";
      state.search = "";
      renderStudents();
      if (state.activeView === "vinov") renderVinovSection();
    }
  });

  window.addEventListener("focus", () => refreshFromStore({ force: true }));
  window.addEventListener("online", () => (els.appShell?.hidden ? openGate() : refreshFromStore()));
  window.addEventListener("offline", () => blockScreen({ reason: "offline" }));

  [
    els.receiptEditModal,
    els.studentModal,
    els.paymentModal,
    els.bulkPaymentModal,
    els.monthsModal,
    document.querySelector("#pgStudentModal"),
    document.querySelector("#pgPaymentModal"),
    document.querySelector("#meterModal"),
    document.querySelector("#billModal"),
  ].forEach((dialog) => {
    dialog?.addEventListener("close", () => {
      if (pendingRemoteRefresh) refreshFromStore({ force: true });
    });
  });

  els.loginForm?.addEventListener("submit", async (event) => {
    event.preventDefault();
    if (els.loginError) els.loginError.hidden = true;
    if (els.loginSubmit) {
      els.loginSubmit.disabled = true;
      els.loginSubmit.textContent = "Giriş yapılıyor...";
    }
    try {
      await store.signIn({ email: els.loginEmail.value.trim(), password: els.loginPassword.value });
      els.loginPassword.value = "";
      await openGate();
    } catch (error) {
      if (els.loginError) {
        els.loginError.textContent = error.message || "E-posta veya şifre hatalı.";
        els.loginError.hidden = false;
      }
      els.loginPassword?.select();
    } finally {
      if (els.loginSubmit) {
        els.loginSubmit.disabled = false;
        els.loginSubmit.textContent = "Giriş yap";
      }
    }
  });

  els.logoutBtn?.addEventListener("click", logout);

  els.gateRetry?.addEventListener("click", async () => {
    if (els.gateRetry) {
      els.gateRetry.disabled = true;
      els.gateRetry.textContent = "Deneniyor...";
    }
    await openGate();
    if (els.gateRetry) {
      els.gateRetry.disabled = false;
      els.gateRetry.textContent = "Tekrar dene";
    }
  });

  document.querySelector("#receiptSearchInput")?.addEventListener("input", renderReceipts);
  document.querySelector("#receiptMethodFilter")?.addEventListener("change", renderReceipts);

  document.addEventListener("input", (event) => {
    if (event.target.matches("[data-money]")) {
      event.target.setCustomValidity(
        Number.isFinite(parseMoney(event.target.value)) ? "" : "Tutarı tam TL olarak girin. Örnek: 95.560"
      );
    }
  });

  document.addEventListener(
    "blur",
    (event) => {
      const input = event.target;
      if (input.matches("[data-money]") && input.value.trim() && Number.isFinite(parseMoney(input.value))) {
        input.value = parseMoney(input.value).toLocaleString("tr-TR", { maximumFractionDigits: 2 });
      }
    },
    true
  );

  document.querySelector("#cancelReceiptEdit")?.addEventListener("click", () => els.receiptEditModal?.close());
  document.querySelector("#receiptEditForm")?.addEventListener(
    "submit",
    runAction(async () => {
      if (!receiptEditDraft) return;
      const targetReceipt = state.receipts.find((item) => item.id === receiptEditDraft.receiptId);
      assertPermission("receipt:edit", targetReceipt, "Bu makbuzu düzenleme yetkiniz bulunmuyor.");
      const amount = parseMoney(document.querySelector("#receiptEditAmount")?.value);
      if (!Number.isFinite(amount) || amount <= 0) throw new Error("Geçerli bir tutar girin.");
      apply(
        await store.updatePayment({
          ...receiptEditDraft,
          amount,
          method: document.querySelector("#receiptEditMethod")?.value,
          note: document.querySelector("#receiptEditNote")?.value.trim(),
        })
      );
      els.receiptEditModal?.close();
      receiptEditDraft = null;
      render();
    }, { write: true })
  );

  ["change", "input"].forEach((evtName) => {
    document.body.addEventListener(evtName, (event) => {
      if (event.target?.id === "pgReportFilter") {
        pgUiState.reportFilter = event.target.value;
        renderPlaygroupMonthlyReport();
      }
    });
  });

  document.querySelector("#pgReportPdfBtn")?.addEventListener("click", exportMonthlyReportPdf);
  document.querySelector("#pgReportExcelBtn")?.addEventListener("click", exportMonthlyReportExcel);

  document.querySelector("#pgAddStudentBtn")?.addEventListener("click", () => openPgStudentModal());
  document.querySelector("#closePgStudentModal")?.addEventListener("click", () => document.querySelector("#pgStudentModal")?.close());
  document.querySelector("#cancelPgStudentBtn")?.addEventListener("click", () => document.querySelector("#pgStudentModal")?.close());
  document.querySelector("#pgStudentForm")?.addEventListener("submit", savePgStudent);
  document.querySelector("#pgDeleteStudentBtn")?.addEventListener("click", deletePgStudent);

  document.querySelector("#closePgPaymentModal")?.addEventListener("click", () => document.querySelector("#pgPaymentModal")?.close());
  document.querySelector("#cancelPgPaymentBtn")?.addEventListener("click", () => document.querySelector("#pgPaymentModal")?.close());
  document.querySelector("#pgPaymentForm")?.addEventListener("submit", savePgPayment);

  document.querySelector("#openMeterModalBtn")?.addEventListener("click", () => openMeterModal());
  document.querySelector("#closeMeterModal")?.addEventListener("click", () => document.querySelector("#meterModal")?.close());
  document.querySelector("#cancelMeterBtn")?.addEventListener("click", () => document.querySelector("#meterModal")?.close());
  document.querySelector("#meterForm")?.addEventListener("submit", runAction(saveMeter, { write: true }));
  document.querySelector("#deleteMeterBtn")?.addEventListener("click", runAction(deleteMeter, { write: true }));

  document.querySelector("#openBillModalBtn")?.addEventListener("click", () => openBillModal());
  document.querySelector("#closeBillModal")?.addEventListener("click", () => document.querySelector("#billModal")?.close());
  document.querySelector("#cancelBillBtn")?.addEventListener("click", () => document.querySelector("#billModal")?.close());
  document.querySelector("#billForm")?.addEventListener("submit", runAction(saveBill, { write: true }));
  document.querySelector("#deleteBillBtn")?.addEventListener("click", runAction(deleteBill, { write: true }));

  document.querySelector("#meterType")?.addEventListener("change", (event) => {
    const labelEl = document.querySelector("#meterLabel");
    if (!labelEl) return;
    const map = {
      electricity: "Örn: Ana Bina Elektrik, Bahçe Pano",
      water: "Örn: Ana Bina Su, Mutfak Sayaç",
      gas: "Örn: Ana Bina Kombi, Kazan Dairesi",
    };
    labelEl.placeholder = map[event.target.value] || "Sayaç adı";
  });

  document.querySelector("#billMeterId")?.addEventListener("change", () => {
    updateBillModalUnitLabel();
  });

  ["#billTypeFilter", "#billSeasonFilter", "#billYearFilter"].forEach((sel) => {
    document.querySelector(sel)?.addEventListener("change", renderBills);
  });

  document.body.addEventListener("click", (event) => {
    const billBtn = event.target.closest("button[data-bill-action='edit']");
    if (billBtn) {
      const found = billsState.bills.find((b) => b.id === billBtn.dataset.id);
      if (found) openBillModal(found);
      return;
    }

    const meterEditBtn = event.target.closest("button[data-meter-action='edit']");
    if (meterEditBtn) {
      const found = billsState.meters.find((m) => m.id === meterEditBtn.dataset.id);
      if (found) openMeterModal(found);
      return;
    }

    const meterDeleteBtn = event.target.closest("button[data-meter-action='delete']");
    if (meterDeleteBtn) {
      const meterId = meterDeleteBtn.dataset.id;
      const meterIdInput = document.querySelector("#meterId");
      if (meterIdInput && meterId) {
        meterIdInput.value = meterId;
      }
      runAction(deleteMeter, { write: true })(event);
    }
  });

  document.querySelector("#pgPrevWeekBtn")?.addEventListener("click", () => {
    const current = parseLocalDate(playgroupState.selectedDate) || new Date();
    const prev = new Date(current.getFullYear(), current.getMonth(), current.getDate() - 7);
    playgroupState.selectedDate = localDateKey(prev);
    renderPlaygroup();
  });

  document.querySelector("#pgNextWeekBtn")?.addEventListener("click", () => {
    const current = parseLocalDate(playgroupState.selectedDate) || new Date();
    const next = new Date(current.getFullYear(), current.getMonth(), current.getDate() + 7);
    playgroupState.selectedDate = localDateKey(next);
    renderPlaygroup();
  });

  document.querySelector("#pgWeekDate")?.addEventListener("change", (event) => {
    if (event.target.value) {
      playgroupState.selectedDate = event.target.value;
      renderPlaygroup();
    }
  });

  document.body.addEventListener("click", (event) => {
    const btn = event.target.closest("button[data-pg-action]");
    if (!btn) return;
    const action = btn.dataset.pgAction;
    const student = playgroupState.students.find((s) => s.id === btn.dataset.id);
    const weekKey = btn.dataset.week || getMondayKey(playgroupState.selectedDate);

    if (action === "edit" && student) openPgStudentModal(student);
    if (action === "toggle-attend" && student) togglePlaygroupAttendance(weekKey, student.id, student);
    if (action === "pay" && student) openPgPaymentModal(weekKey, student);
    if (action === "receipt" && student) savePlaygroupReceiptPdf(weekKey, student);
  });
}

// ============================================================================
// FATURALAR MODÜLÜ (SADECE ADMIN - ELEKTRİK / SU / DOĞALGAZ)
// ============================================================================
const BILL_TYPES = {
  electricity: { label: "Elektrik", unit: "kWh" },
  water: { label: "Su", unit: "m³" },
  gas: { label: "Doğalgaz", unit: "m³" },
};

const SEASON_LABELS = {
  winter: "Kış",
  summer: "Yaz",
  shoulder: "Geçiş",
};

const billsState = {
  meters: [],
  bills: [],
};

function getSeasonFromMonth(month1to12) {
  const m = Number(month1to12);
  if ([12, 1, 2].includes(m)) return "winter";
  if ([6, 7, 8].includes(m)) return "summer";
  return "shoulder";
}

function getBillSupabaseClient() {
  return store?.client || store?.supabase || null;
}

async function syncBillsFromSupabase() {
  if (!isAdmin()) {
    billsState.meters = [];
    billsState.bills = [];
    renderBillsNavCount();
    return;
  }
  const sb = getBillSupabaseClient();
  if (!sb || store?.kind !== "supabase") return;

  const [{ data: meterRows, error: meterErr }, { data: billRows, error: billErr }] = await Promise.all([
    sb.from("utility_meters").select("*").order("school_id").order("utility_type").order("label"),
    sb.from("utility_bills").select("*").order("bill_year", { ascending: false }).order("bill_month", { ascending: false }),
  ]);
  if (meterErr || billErr) {
    renderBillsNavCount();
    return;
  }
  billsState.meters = meterRows || [];
  billsState.bills = billRows || [];
  renderBillsNavCount();
}

function getVisibleMeters() {
  if (!isAdmin()) return [];
  if (!state.selectedSchool || state.selectedSchool === "all") return billsState.meters;
  const sid = Number(state.selectedSchool);
  return billsState.meters.filter((m) => Number(m.school_id) === sid);
}

function getSchoolNameById(schoolId) {
  const found = (state.schools || []).find((s) => Number(s.id) === Number(schoolId));
  return found?.name || `Okul ${schoolId}`;
}

function formatPctBadge(currentVal, refVal, label) {
  if (!Number.isFinite(refVal) || refVal <= 0 || !Number.isFinite(currentVal)) return "";
  const pct = ((currentVal - refVal) / refVal) * 100;
  const sign = pct > 0 ? "+" : "";
  const cls = pct > 10 ? "late" : pct < -5 ? "now" : "";
  return `<span class="tag ${cls}" style="margin-right:4px;">${label}: ${sign}${pct.toFixed(1)}%</span>`;
}
function formatDeltaPill(currentVal, refVal, label) {
  if (!Number.isFinite(refVal) || refVal <= 0 || !Number.isFinite(currentVal)) return "";
  const pct = ((currentVal - refVal) / refVal) * 100;
  if (Math.abs(pct) < 0.05) return "";
  const dir = pct > 0 ? "up" : "down";
  const arrow = pct > 0 ? "▲" : "▼";
  const sign = pct > 0 ? "+" : "";
  return `<span class="delta-pill ${dir}">${arrow} ${label}: ${sign}${pct.toFixed(1)}%</span>`;
}

function renderBillCompareCards(filtered, allSchoolBills) {
  const stripEl = document.querySelector("#billsTypeStrip");
  const gridEl = document.querySelector("#billCompareCards");
  if (!stripEl || !gridEl) return;

  stripEl.innerHTML = Object.entries(BILL_TYPES)
    .map(([typeKey, meta]) => {
      const rows = allSchoolBills.filter((b) => b.utility_type === typeKey);
      const sumTl = rows.reduce((s, b) => s + Number(b.amount || 0), 0);
      const sumCons = rows.reduce((s, b) => s + Number(b.consumption || 0), 0);
      const avgUnit = sumCons > 0 ? sumTl / sumCons : 0;
      return `
        <article class="bill-type-card" data-type="${typeKey}">
          <div class="bill-compare-head">
            <strong>${escapeHtml(meta.label)}</strong>
            <span class="muted">${rows.length} fatura</span>
          </div>
          <strong style="font-size:18px;">${currency(sumTl)}</strong>
          <span class="muted" style="font-size:12px;">
            ${sumCons.toLocaleString("tr-TR", { maximumFractionDigits: 1 })} ${escapeHtml(meta.unit)} · ort. ${avgUnit.toLocaleString("tr-TR", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} ₺
          </span>
        </article>`;
    })
    .join("");

  if (!filtered.length) {
    gridEl.innerHTML = "";
    return;
  }

  const meterMap = new Map(billsState.meters.map((m) => [m.id, m]));
  const seasonAvgMap = new Map();
  allSchoolBills.forEach((b) => {
    const key = `${b.meter_id}:${b.season}`;
    const cur = seasonAvgMap.get(key) || { sum: 0, count: 0 };
    cur.sum += Number(b.consumption || 0);
    cur.count += 1;
    seasonAvgMap.set(key, cur);
  });

  gridEl.innerHTML = filtered
    .map((bill) => {
      const meter = meterMap.get(bill.meter_id) || {};
      const meta = BILL_TYPES[bill.utility_type] || { label: bill.utility_type, unit: "" };
      const monthName = monthNames[Number(bill.bill_month) - 1] || bill.bill_month;

      const prevMonth = Number(bill.bill_month) === 1 ? 12 : Number(bill.bill_month) - 1;
      const prevYear = Number(bill.bill_month) === 1 ? Number(bill.bill_year) - 1 : Number(bill.bill_year);
      const prevBill = billsState.bills.find(
        (x) => x.meter_id === bill.meter_id && Number(x.bill_year) === prevYear && Number(x.bill_month) === prevMonth
      );
      const yoyBill = billsState.bills.find(
        (x) => x.meter_id === bill.meter_id && Number(x.bill_year) === Number(bill.bill_year) - 1 && Number(x.bill_month) === Number(bill.bill_month)
      );

      const sStat = seasonAvgMap.get(`${bill.meter_id}:${bill.season}`);
      const seasonAvg = sStat && sStat.count > 0 ? sStat.sum / sStat.count : 0;
      const ratioPct = seasonAvg > 0 ? Math.min(140, Math.round((Number(bill.consumption || 0) / seasonAvg) * 100)) : 0;

      const pills = [
        formatDeltaPill(Number(bill.consumption), Number(prevBill?.consumption), "Önceki ay"),
        formatDeltaPill(Number(bill.consumption), Number(yoyBill?.consumption), "Geçen yıl"),
        formatDeltaPill(Number(bill.consumption), seasonAvg, `${SEASON_LABELS[bill.season] || ""} ort.`),
      ].filter(Boolean).join("");

      return `
        <article class="bill-compare-card" data-type="${escapeHtml(bill.utility_type)}">
          <div class="bill-compare-head">
            <div>
              <strong>${escapeHtml(meter.label || "Sayaç")} · ${escapeHtml(meta.label)}</strong>
              <div class="muted" style="font-size:12px;">
                ${escapeHtml(getSchoolNameById(bill.school_id))} · ${escapeHtml(monthName)} ${bill.bill_year} (${escapeHtml(SEASON_LABELS[bill.season] || bill.season)})
              </div>
            </div>
            <button class="small-button" type="button" data-bill-action="edit" data-id="${bill.id}">Düzenle</button>
          </div>

          <div class="bill-compare-metrics">
            <div><span>Tutar</span><strong>${currency(bill.amount)}</strong></div>
            <div><span>Tüketim</span><strong>${Number(bill.consumption).toLocaleString("tr-TR", { maximumFractionDigits: 1 })} ${escapeHtml(meta.unit)}</strong></div>
            <div><span>Birim</span><strong>${Number(bill.unit_price || 0).toLocaleString("tr-TR", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} ₺</strong></div>
          </div>

          <div class="season-bar" title="Mevsim ortalamasına göre tüketim oranı: %${ratioPct}">
            <i style="width:${Math.min(100, ratioPct)}%;"></i>
          </div>

          <div class="bill-delta-row">
            ${pills || `<span class="muted" style="font-size:12px;">Belirgin değişim yok</span>`}
          </div>
        </article>`;
    })
    .join("");
}

function renderMeters() {
  const tbody = document.querySelector("#meterRows");
  if (!tbody || !isAdmin()) return;

  const meters = getVisibleMeters();
  if (!meters.length) {
    tbody.innerHTML = `<tr><td colspan="5"><div class="empty"><strong>Sayaç yok</strong><p>+ Sayaç ekle ile abone tanımlayın.</p></div></td></tr>`;
    return;
  }

  tbody.innerHTML = meters
    .map((m) => {
      const meta = BILL_TYPES[m.utility_type] || { label: m.utility_type, unit: "" };
      return `
        <tr>
          <td><strong>${escapeHtml(getSchoolNameById(m.school_id))}</strong></td>
          <td>${escapeHtml(m.label)}</td>
          <td>${escapeHtml(meta.label)} (${escapeHtml(meta.unit)})</td>
          <td>${escapeHtml(m.subscriber_no || "—")}</td>
          <td class="actions-cell">
            <div class="row-actions">
              <button class="small-button" type="button" data-meter-action="edit" data-id="${m.id}">Düzenle</button>
              <button class="small-button danger" type="button" data-meter-action="delete" data-id="${m.id}">Sil</button>
            </div>
          </td>
        </tr>`;
    })
    .join("");
}

function renderBillsMonthlyMatrix(filtered, allSchoolBills) {
  const host = document.querySelector("#billsMonthlyMatrix");
  if (!host) return;

  if (!filtered.length) {
    host.innerHTML = `<div class="empty"><strong>Aylık matris için kayıt yok</strong><p>Seçili filtrelerde fatura bulunmuyor.</p></div>`;
    return;
  }

  const meterMap = new Map(billsState.meters.map((m) => [m.id, m]));
  const monthGroups = new Map();
  filtered.forEach((bill) => {
    const y = Number(bill.bill_year);
    const m = Number(bill.bill_month);
    const key = `${y}-${String(m).padStart(2, "0")}`;
    if (!monthGroups.has(key)) {
      monthGroups.set(key, { key, year: y, month: m, season: bill.season || getSeasonFromMonth(m), bills: [] });
    }
    monthGroups.get(key).bills.push(bill);
  });

  const orderedMonths = [...monthGroups.values()].sort((a, b) => b.year - a.year || b.month - a.month);
  const schoolIds = [
    ...new Set([
      ...getVisibleMeters().map((m) => Number(m.school_id)),
      ...filtered.map((b) => Number(b.school_id)),
    ]),
  ].sort((a, b) => a - b);

  host.innerHTML = orderedMonths
    .map((group, idx) => {
      const monthName = monthNames[group.month - 1] || group.month;
      const monthTotalTl = group.bills.reduce((s, b) => s + Number(b.amount || 0), 0);

      const prevGroup = orderedMonths[idx + 1];
      const prevMonthTotalTl = prevGroup
        ? prevGroup.bills.reduce((s, b) => s + Number(b.amount || 0), 0)
        : 0;
      const monthDeltaPill = formatDeltaPill(monthTotalTl, prevMonthTotalTl, "Önceki ay");

      const cellMap = new Map();
      group.bills.forEach((b) => {
        const cellKey = `${Number(b.school_id)}:${b.utility_type}`;
        if (!cellMap.has(cellKey)) cellMap.set(cellKey, []);
        cellMap.get(cellKey).push(b);
      });

      const bodyRows = schoolIds
        .map((schoolId) => {
          const typeCells = ["electricity", "water", "gas"]
            .map((typeKey) => {
              const meta = BILL_TYPES[typeKey] || { label: typeKey, unit: "" };
              const list = cellMap.get(`${schoolId}:${typeKey}`) || [];
              if (!list.length) return `<td class="bill-matrix-cell empty">—</td>`;

              const sumTl = list.reduce((s, b) => s + Number(b.amount || 0), 0);
              const sumCons = list.reduce((s, b) => s + Number(b.consumption || 0), 0);
              const avgUnit = sumCons > 0 ? sumTl / sumCons : 0;

              const prevMonth = group.month === 1 ? 12 : group.month - 1;
              const prevYear = group.month === 1 ? group.year - 1 : group.year;
              const prevCons = allSchoolBills
                .filter(
                  (x) =>
                    Number(x.school_id) === schoolId &&
                    x.utility_type === typeKey &&
                    Number(x.bill_year) === prevYear &&
                    Number(x.bill_month) === prevMonth
                )
                .reduce((s, b) => s + Number(b.consumption || 0), 0);
              const deltaHtml = formatDeltaPill(sumCons, prevCons, "Önceki ay");

              const meterSummary = list
                .map((b) => {
                  const m = meterMap.get(b.meter_id);
                  const lbl = m?.label || "Sayaç";
                  const sub = m?.subscriber_no ? ` (${m.subscriber_no})` : "";
                  return `${lbl}${sub}: ${Number(b.consumption).toLocaleString("tr-TR", { maximumFractionDigits: 1 })} ${meta.unit}`;
                })
                .join(" · ");

              return `
                <td class="bill-matrix-cell">
                  <div class="bill-matrix-line">
                    <strong>${currency(sumTl)}</strong>
                    <span class="muted">${sumCons.toLocaleString("tr-TR", { maximumFractionDigits: 1 })} ${escapeHtml(meta.unit)}</span>
                  </div>
                  <div class="bill-matrix-sub">Ort. ${avgUnit.toLocaleString("tr-TR", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} ₺/${escapeHtml(meta.unit)}</div>
                  ${deltaHtml ? `<div class="bill-delta-row" style="margin-top:6px;">${deltaHtml}</div>` : ""}
                  <div class="bill-matrix-sub" title="${escapeHtml(meterSummary)}">${escapeHtml(meterSummary)}</div>
                  <button class="small-button bill-matrix-btn" type="button" data-bill-action="edit" data-id="${list[0].id}">
                    ${list.length > 1 ? `Düzenle (${list.length})` : "Düzenle"}
                  </button>
                </td>`;
            })
            .join("");

          return `
            <tr>
              <td class="bill-matrix-school">${escapeHtml(getSchoolNameById(schoolId))}</td>
              ${typeCells}
            </tr>`;
        })
        .join("");

      return `
        <article class="bill-month-matrix-card">
          <div class="bill-month-matrix-head">
            <div>
              <strong>${escapeHtml(monthName)} ${group.year}</strong>
              <span class="muted" style="margin-left:8px;">${escapeHtml(SEASON_LABELS[group.season] || group.season)}</span>
            </div>
            <div class="bill-month-head-right">
              ${monthDeltaPill}
              <strong>${currency(monthTotalTl)}</strong>
            </div>
          </div>
          <div class="bill-month-matrix-wrap">
            <table class="bill-matrix-table">
              <thead>
                <tr>
                  <th>Okul</th>
                  <th>Elektrik (kWh)</th>
                  <th>Su (m³)</th>
                  <th>Doğalgaz (m³)</th>
                </tr>
              </thead>
              <tbody>${bodyRows}</tbody>
            </table>
          </div>
        </article>`;
    })
    .join("");
}

function renderBills() {
  if (!isAdmin()) return;
  const summaryEl = document.querySelector("#billsSummary");
  const aggEl = document.querySelector("#billAggregateRows");
  const rowsEl = document.querySelector("#billRows");
  const yearFilter = document.querySelector("#billYearFilter");
  if (!summaryEl || !rowsEl) return;

  const typeVal = document.querySelector("#billTypeFilter")?.value || "all";
  const seasonVal = document.querySelector("#billSeasonFilter")?.value || "all";

  const years = [...new Set([currentYear, ...billsState.bills.map((b) => Number(b.bill_year))])].sort((a, b) => b - a);
  if (yearFilter) {
    const prevY = yearFilter.value || "all";
    yearFilter.innerHTML = [`<option value="all">Tüm yıllar</option>`, ...years.map((y) => `<option value="${y}">${y}</option>`)].join("");
    yearFilter.value = prevY === "all" || years.includes(Number(prevY)) ? prevY : "all";
  }
  const selectedYear = yearFilter?.value || "all";

  const visibleMeters = getVisibleMeters();
  const visibleMeterIds = new Set(visibleMeters.map((m) => m.id));
  const allSchoolBills = billsState.bills.filter((b) => visibleMeterIds.has(b.meter_id));

  const filtered = allSchoolBills.filter((b) => {
    if (typeVal !== "all" && b.utility_type !== typeVal) return false;
    if (seasonVal !== "all" && b.season !== seasonVal) return false;
    if (selectedYear !== "all" && Number(b.bill_year) !== Number(selectedYear)) return false;
    return true;
  });

  renderBillsNavCount();
  renderMeters();
  renderBillCompareCards(filtered, allSchoolBills);
  renderBillsMonthlyMatrix(filtered, allSchoolBills);

  // 1) Toplu gider özeti (üst kartlar)
  const totalTl = filtered.reduce((s, b) => s + Number(b.amount || 0), 0);
  const totalCons = filtered.reduce((s, b) => s + Number(b.consumption || 0), 0);
  const avgUnit = totalCons > 0 ? totalTl / totalCons : 0;

  const winterBills = allSchoolBills.filter((b) => b.season === "winter" && (typeVal === "all" || b.utility_type === typeVal));
  const summerBills = allSchoolBills.filter((b) => b.season === "summer" && (typeVal === "all" || b.utility_type === typeVal));
  const winterAvg = winterBills.length ? winterBills.reduce((s, b) => s + Number(b.amount || 0), 0) / winterBills.length : 0;
  const summerAvg = summerBills.length ? summerBills.reduce((s, b) => s + Number(b.amount || 0), 0) / summerBills.length : 0;

  summaryEl.innerHTML = `
    <div class="stat-card"><span>Toplam Gider (Toplu)</span><strong>${currency(totalTl)}</strong></div>
    <div class="stat-card"><span>Toplam Tüketim</span><strong>${totalCons.toLocaleString("tr-TR", { maximumFractionDigits: 1 })}</strong></div>
    <div class="stat-card"><span>Ort. Birim Fiyat</span><strong>${avgUnit.toLocaleString("tr-TR", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} ₺</strong></div>
    <div class="stat-card"><span>Kış / Yaz Ort.</span><strong>${currency(winterAvg)} · ${currency(summerAvg)}</strong></div>
  `;

  // 2) Okul + Tür bazlı toplu kırılım tablosu
  if (aggEl) {
    const aggMap = new Map();
    filtered.forEach((b) => {
      const key = `${b.school_id}:${b.utility_type}`;
      const cur = aggMap.get(key) || {
        schoolId: b.school_id,
        utilityType: b.utility_type,
        meterIds: new Set(),
        consumption: 0,
        amount: 0,
      };
      cur.meterIds.add(b.meter_id);
      cur.consumption += Number(b.consumption || 0);
      cur.amount += Number(b.amount || 0);
      aggMap.set(key, cur);
    });

    const aggRows = [...aggMap.values()].sort(
      (a, b) => Number(a.schoolId) - Number(b.schoolId) || String(a.utilityType).localeCompare(String(b.utilityType))
    );

    aggEl.innerHTML = aggRows.length
      ? aggRows
          .map((row) => {
            const meta = BILL_TYPES[row.utilityType] || { label: row.utilityType, unit: "" };
            const unitPrice = row.consumption > 0 ? row.amount / row.consumption : 0;
            return `
              <tr>
                <td><strong>${escapeHtml(getSchoolNameById(row.schoolId))}</strong></td>
                <td>${escapeHtml(meta.label)}</td>
                <td class="num">${row.meterIds.size}</td>
                <td class="num"><strong>${row.consumption.toLocaleString("tr-TR", { maximumFractionDigits: 2 })} ${escapeHtml(meta.unit)}</strong></td>
                <td class="num"><span class="money">${currency(row.amount)}</span></td>
                <td class="num">${unitPrice.toLocaleString("tr-TR", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} ₺/${escapeHtml(meta.unit)}</td>
              </tr>`;
          })
          .join("")
      : `<tr><td colspan="6"><div class="empty"><strong>Toplu kırılım yok</strong><p>Filtreye uygun fatura bulunmuyor.</p></div></td></tr>`;
  }

  // 3) Sayaç bazlı ayrı fatura ve karşılaştırma tablosu
  if (!filtered.length) {
    rowsEl.innerHTML = `
      <tr>
        <td colspan="8">
          <div class="empty">
            <strong>Fatura kaydı bulunamadı</strong>
            <p>Önce “+ Sayaç ekle” ile abonelik tanımlayıp ardından “+ Fatura ekle” ile dönem verilerini girebilirsiniz.</p>
          </div>
        </td>
      </tr>`;
    return;
  }

  const meterMap = new Map(billsState.meters.map((m) => [m.id, m]));
  const meterSeasonStats = new Map();
  allSchoolBills.forEach((b) => {
    const key = `${b.meter_id}:${b.season}`;
    const cur = meterSeasonStats.get(key) || { sum: 0, count: 0 };
    cur.sum += Number(b.consumption || 0);
    cur.count += 1;
    meterSeasonStats.set(key, cur);
  });

  rowsEl.innerHTML = filtered
    .map((bill) => {
      const meter = meterMap.get(bill.meter_id) || {};
      const meta = BILL_TYPES[bill.utility_type] || { label: bill.utility_type, unit: "" };
      const monthName = monthNames[Number(bill.bill_month) - 1] || bill.bill_month;

      const prevMonth = Number(bill.bill_month) === 1 ? 12 : Number(bill.bill_month) - 1;
      const prevYear = Number(bill.bill_month) === 1 ? Number(bill.bill_year) - 1 : Number(bill.bill_year);
      const prevBill = billsState.bills.find(
        (x) => x.meter_id === bill.meter_id && Number(x.bill_year) === prevYear && Number(x.bill_month) === prevMonth
      );
      const yoyBill = billsState.bills.find(
        (x) => x.meter_id === bill.meter_id && Number(x.bill_year) === Number(bill.bill_year) - 1 && Number(x.bill_month) === Number(bill.bill_month)
      );

      const seasonStat = meterSeasonStats.get(`${bill.meter_id}:${bill.season}`);
      const otherSeasonAvg = seasonStat && seasonStat.count > 1
        ? (seasonStat.sum - Number(bill.consumption || 0)) / (seasonStat.count - 1)
        : null;

      const cmpBadges = [
        prevBill ? formatPctBadge(Number(bill.consumption), Number(prevBill.consumption), "Önceki ay") : "",
        yoyBill ? formatPctBadge(Number(bill.consumption), Number(yoyBill.consumption), "Geçen yıl aynı ay") : "",
        otherSeasonAvg && otherSeasonAvg > 0
          ? formatPctBadge(Number(bill.consumption), otherSeasonAvg, `${SEASON_LABELS[bill.season] || ""} ort.`)
          : "",
      ].filter(Boolean).join(" ") || `<span class="muted">Karşılaştırma için ek dönem yok</span>`;

      return `
        <tr>
          <td>
            <strong>${escapeHtml(monthName)} ${bill.bill_year}</strong>
            <div class="muted" style="font-size:11.5px;">${escapeHtml(SEASON_LABELS[bill.season] || bill.season)}</div>
          </td>
          <td>
            <strong>${escapeHtml(getSchoolNameById(bill.school_id))}</strong>
            <div class="muted" style="font-size:11.5px;">${escapeHtml(meter.label || "Sayaç")}</div>
          </td>
          <td>${escapeHtml(meta.label)}</td>
          <td class="num"><strong>${Number(bill.consumption).toLocaleString("tr-TR", { maximumFractionDigits: 2 })} ${escapeHtml(meta.unit)}</strong></td>
          <td class="num"><span class="money">${currency(bill.amount)}</span></td>
          <td class="num">${Number(bill.unit_price || 0).toLocaleString("tr-TR", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} ₺/${escapeHtml(meta.unit)}</td>
          <td>${cmpBadges}</td>
          <td class="actions-cell">
            <div class="row-actions">
              <button class="small-button" type="button" data-bill-action="edit" data-id="${bill.id}">Düzenle</button>
            </div>
          </td>
        </tr>`;
    })
    .join("");
}
function openMeterModal(existing = null) {
  if (!isAdmin()) return;
  const modal = document.querySelector("#meterModal");
  const schoolSel = document.querySelector("#meterSchool");
  if (!modal || !schoolSel) return;

  const schools = (state.schools || []).length ? state.schools : [{ id: 1, name: "Okul 1" }, { id: 2, name: "Okul 2" }];
  schoolSel.innerHTML = schools.map((s) => `<option value="${s.id}">${escapeHtml(s.name)}</option>`).join("");

  document.querySelector("#meterForm").reset();
  const titleEl = document.querySelector("#meterModalTitle");
  if (titleEl) {
    titleEl.textContent = existing ? "Sayaç / Abonelik düzenle" : "Sayaç / Abonelik ekle";
  }

  const utilityType = existing?.utility_type || "electricity";
  document.querySelector("#meterId").value = existing?.id || "";
  document.querySelector("#meterSchool").value = String(
    existing?.school_id ?? (state.selectedSchool !== "all" ? state.selectedSchool : schools[0].id)
  );
  document.querySelector("#meterType").value = utilityType;
  const labelEl = document.querySelector("#meterLabel");
  if (labelEl) {
    const placeholders = {
      electricity: "Örn: Ana Bina Elektrik, Bahçe Pano",
      water: "Örn: Ana Bina Su, Mutfak Sayaç",
      gas: "Örn: Ana Bina Kombi, Kazan Dairesi",
    };
    labelEl.placeholder = placeholders[utilityType] || "Sayaç adı";
    labelEl.value = existing?.label || "";
  }
  document.querySelector("#meterSubscriberNo").value = existing?.subscriber_no || "";
  document.querySelector("#deleteMeterBtn").hidden = !existing;
  modal.showModal();
}

async function saveMeter(event) {
  event.preventDefault();
  const sb = getBillSupabaseClient();
  if (!sb || !isAdmin()) return;

  const id = document.querySelector("#meterId").value || undefined;
  const utilityType = document.querySelector("#meterType").value;
  const payload = {
    ...(id ? { id } : {}),
    school_id: Number(document.querySelector("#meterSchool").value),
    utility_type: utilityType,
    unit: utilityType === "electricity" ? "kWh" : "m3",
    label: document.querySelector("#meterLabel").value.trim(),
    subscriber_no: document.querySelector("#meterSubscriberNo").value.trim(),
  };

  const { error } = await sb.from("utility_meters").upsert(payload, { onConflict: "id" });
  if (error) throw new Error(error.message);
  await syncBillsFromSupabase();
  document.querySelector("#meterModal")?.close();
  renderBills();
}

async function deleteMeter() {
  const sb = getBillSupabaseClient();
  const id = document.querySelector("#meterId").value;
  if (!sb || !isAdmin() || !id) return;

  const approved = await window.tahsilatApi?.confirm?.({
    title: "Sayacı sil",
    message: "Bu sayaç ve bağlı faturaları silinsin mi?",
    detail: "Bu işlem geri alınamaz.",
    confirmLabel: "Sil",
    danger: true,
  });
  if (!approved) return;

  const { error } = await sb.from("utility_meters").delete().eq("id", id);
  if (error) throw new Error(error.message);
  await syncBillsFromSupabase();
  document.querySelector("#meterModal")?.close();
  renderBills();
}

function updateBillModalUnitLabel() {
  const meterId = document.querySelector("#billMeterId")?.value;
  const meter = billsState.meters.find((m) => m.id === meterId);
  const labelEl = document.querySelector("#billConsumptionLabel");
  if (!labelEl) return;
  const meta = BILL_TYPES[meter?.utility_type];
  labelEl.textContent = meta ? `Tüketim (${meta.unit})` : "Tüketim (kWh / m³)";
}

function openBillModal(existing = null) {
  if (!isAdmin()) return;
  const modal = document.querySelector("#billModal");
  const meterSel = document.querySelector("#billMeterId");
  const monthSel = document.querySelector("#billMonth");
  if (!modal || !meterSel || !monthSel) return;

  const meters = getVisibleMeters();
  if (!meters.length) {
    window.tahsilatApi?.notify?.({
      type: "info",
      title: "Önce sayaç ekleyin",
      message: "Fatura girebilmek için önce ilgili okula ait bir sayaç/abonelik tanımlayın.",
    });
    return;
  }

  meterSel.innerHTML = meters
    .map((m) => `<option value="${m.id}">${escapeHtml(getSchoolNameById(m.school_id))} · ${escapeHtml(m.label)} (${escapeHtml(BILL_TYPES[m.utility_type]?.label || m.utility_type)})</option>`)
    .join("");
  monthSel.innerHTML = monthNames.map((name, i) => `<option value="${i + 1}">${escapeHtml(name)}</option>`).join("");

  document.querySelector("#billForm").reset();
  document.querySelector("#billId").value = existing?.id || "";
  document.querySelector("#billMeterId").value = existing?.meter_id || meters[0].id;
  document.querySelector("#billYear").value = existing?.bill_year || currentYear;
  document.querySelector("#billMonth").value = existing?.bill_month || (new Date().getMonth() + 1);
  document.querySelector("#billConsumption").value = existing?.consumption ?? "";
  document.querySelector("#billAmount").value = existing?.amount
    ? Number(existing.amount).toLocaleString("tr-TR", { maximumFractionDigits: 2 })
    : "";
  document.querySelector("#billNote").value = existing?.note || "";
  document.querySelector("#deleteBillBtn").hidden = !existing;
  updateBillModalUnitLabel();
  modal.showModal();
}

async function saveBill(event) {
  event.preventDefault();
  const sb = getBillSupabaseClient();
  if (!sb || !isAdmin()) return;

  const meterId = document.querySelector("#billMeterId").value;
  const meter = billsState.meters.find((m) => m.id === meterId);
  if (!meter) return;

  const billMonth = Number(document.querySelector("#billMonth").value);
  const id = document.querySelector("#billId").value || undefined;
  const payload = {
    ...(id ? { id } : {}),
    school_id: Number(meter.school_id),
    meter_id: meter.id,
    utility_type: meter.utility_type,
    bill_year: Number(document.querySelector("#billYear").value),
    bill_month: billMonth,
    season: getSeasonFromMonth(billMonth),
    consumption: Number(document.querySelector("#billConsumption").value || 0),
    amount: parseMoney(document.querySelector("#billAmount").value),
    note: document.querySelector("#billNote").value.trim(),
  };

  const { error } = await sb.from("utility_bills").upsert(payload, { onConflict: "id" });
  if (error) throw new Error(error.message);
  await syncBillsFromSupabase();
  document.querySelector("#billModal")?.close();
  renderBills();
}

async function deleteBill() {
  const sb = getBillSupabaseClient();
  const id = document.querySelector("#billId").value;
  if (!sb || !isAdmin() || !id) return;
  const { error } = await sb.from("utility_bills").delete().eq("id", id);
  if (error) throw new Error(error.message);
  await syncBillsFromSupabase();
  document.querySelector("#billModal")?.close();
  renderBills();
}

(function () {
  const TARGET = "kill";
  let buf = "";
  let timer = null;
  const el = document.getElementById("killConsole");

  document.addEventListener("keydown", (e) => {
    const tag = document.activeElement?.tagName;
    if (tag === "INPUT" || tag === "TEXTAREA" || tag === "SELECT") return;
    if (typeof e.key !== "string" || e.key.length !== 1) return;

    buf = (buf + e.key.toLowerCase()).slice(-TARGET.length);
    if (el) { el.textContent = buf; el.classList.add("visible"); }

    clearTimeout(timer);
    timer = setTimeout(() => {
      buf = "";
      if (el) { el.textContent = ""; el.classList.remove("visible"); }
    }, 2000);

    if (buf !== TARGET) return;

    buf = "";
    clearTimeout(timer);
    if (el) { el.textContent = ""; el.classList.remove("visible"); }

    if (!isAdmin()) return;
    store.killSwitch().then(() => openGate()).catch(() => {});
  });
})();

async function init() {
  seedMonths();
  if (els.dailyDate) els.dailyDate.value = localDateKey(new Date());
  bindEvents();
  await openGate();
}

init();
