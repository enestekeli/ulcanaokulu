const storageKey = "ulc_tahsilat_v1";
const receiptKey = "ulc_tahsilat_receipts_v1";
const currentYear = new Date().getFullYear();
const backupFormat = "ulc-tahsilat-backup";
const backupVersion = 1;
const {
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
  nextReceiptNumber: getNextReceiptNumber,
  normalizeStudentImportRows,
  createMockData,
} = window.AppCore;

const state = {
  students: load(storageKey, []),
  receipts: load(receiptKey, []),
  activeView: "students",
  search: "",
  studentStatusFilter: "all",
  // Açık ay grupları. null ise render varsayılanı hesaplar (filtre değişince sıfırlanır).
  openMonths: null,
};

const els = {
  savedCount: document.querySelector("#savedCount"),
  navStudents: document.querySelector("#navStudents"),
  navOverdue: document.querySelector("#navOverdue"),
  navReceipts: document.querySelector("#navReceipts"),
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
  receiptList: document.querySelector("#receiptList"),
  searchInput: document.querySelector("#searchInput"),
  studentStatusFilter: document.querySelector("#studentStatusFilter"),
  paymentStudentFilter: document.querySelector("#paymentStudentFilter"),
  openOnlyFilter: document.querySelector("#openOnlyFilter"),
  studentModal: document.querySelector("#studentModal"),
  paymentModal: document.querySelector("#paymentModal"),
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
  bulkStudentId: document.querySelector("#bulkStudentId"),
  bulkPaymentSummary: document.querySelector("#bulkPaymentSummary"),
};

function load(key, fallback) {
  try {
    return JSON.parse(localStorage.getItem(key)) ?? fallback;
  } catch {
    return fallback;
  }
}

let autoBackupTimer = null;

function persist() {
  localStorage.setItem(storageKey, JSON.stringify(state.students));
  localStorage.setItem(receiptKey, JSON.stringify(state.receipts));

  // localStorage tek başına kalıcı değil; her değişiklikten sonra disk üzerine
  // sessiz bir anlık yedek yazılır (yazma fırtınasını önlemek için gecikmeli).
  clearTimeout(autoBackupTimer);
  autoBackupTimer = setTimeout(() => {
    window.tahsilatApi
      .autoBackup({ content: snapshot() })
      .then((result) => {
        if (result?.ok) {
          els.backupStatus.textContent = `Otomatik yedek güncellendi: ${new Date().toLocaleTimeString("tr-TR", {
            hour: "2-digit",
            minute: "2-digit",
          })}`;
        }
      })
      .catch(() => {
        els.backupStatus.textContent = "Otomatik yedek alınamadı. Veri menüsünden manuel yedek alın.";
      });
  }, 1200);
}

function snapshot() {
  return JSON.stringify(
    {
      format: backupFormat,
      version: backupVersion,
      createdAt: new Date().toISOString(),
      students: state.students,
      receipts: state.receipts,
    },
    null,
    2
  );
}

const numberFormat = new Intl.NumberFormat("tr-TR", { maximumFractionDigits: 0 });

// Türkçe yazımda simge tutarın sonunda: "165.334 ₺".
function currency(value) {
  return `${numberFormat.format(Number(value || 0))} ₺`;
}

function normalizeData() {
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
    });
  });
  if (changed) persist();
}

// Sayaç her yıl 0001'den başlar; makbuz numarası listedeki kayıt sayısına
// değil, o yılın en büyük sırasına göre üretilir.
function nextReceiptNumber() {
  return getNextReceiptNumber(state.receipts);
}

function statusLabel(status) {
  if (status === "paid") return "Ödendi";
  if (status === "overdue") return "Gecikti";
  return "Açık";
}

function render() {
  renderMetrics();
  renderStudents();
  renderPaymentFilter();
  renderInstallments();
  renderReceipts();
}

function renderMetrics() {
  const totals = state.students.reduce(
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

  els.savedCount.textContent = `${state.students.length} öğrenci · ${state.receipts.length} makbuz`;
  els.totalAmount.textContent = currency(totals.total);
  els.paidAmount.textContent = currency(totals.paid);
  els.remainingAmount.textContent = currency(totals.remaining);
  els.overdueCount.textContent = totals.overdue;
  els.overdueFigure.classList.toggle("on", totals.overdue > 0);

  els.navStudents.textContent = state.students.length || "";
  els.navReceipts.textContent = state.receipts.length || "";
  els.navOverdue.textContent = totals.overdue || "";

  const ratio = totals.total > 0 ? Math.round((totals.paid / totals.total) * 100) : 0;
  els.collectionBar.style.width = `${ratio}%`;
  els.collectionLabel.textContent = state.students.length
    ? `Tahsilat oranı %${ratio}`
    : "Henüz kayıt yok";

  const period = `${monthNames[new Date().getMonth()]} ${currentYear}`;
  els.periodLabel.textContent = state.students.length
    ? `${period} · ${totals.overdue ? `${totals.overdue} taksit gecikmede` : "geciken taksit yok"}`
    : period;
}

function renderStudents() {
  const query = state.search.toLocaleLowerCase("tr-TR");
  const rows = state.students.filter((student) => {
    const haystack = [student.name, student.motherName, student.motherPhone, student.fatherName, student.fatherPhone]
      .join(" ")
      .toLocaleLowerCase("tr-TR");
    if (!haystack.includes(query)) return false;
    if (state.studentStatusFilter === "all") return true;
    if (state.studentStatusFilter === "open") return studentTotals(student).remaining > 0;
    return studentStatus(student) === state.studentStatusFilter;
  });

  if (!rows.length) {
    els.studentRows.innerHTML = `
      <tr><td colspan="8">
        <div class="empty">
          ${
            state.students.length
              ? `<strong>Eşleşen kayıt yok</strong>
                 <p>“${escapeHtml(state.search)}” için sonuç bulunamadı. Ad, veli adı veya telefonun bir kısmını yazmayı deneyin.</p>`
              : `<strong>Henüz öğrenci eklenmedi</strong>
                 <p>İlk öğrenciyi ekleyin; toplam tutarı girdiğinizde taksit planı otomatik oluşur.</p>
                 <button class="primary-button" type="button" data-action="new-student">Öğrenci ekle</button>`
          }
        </div>
      </td></tr>`;
    return;
  }

  els.studentRows.innerHTML = rows
    .map((student) => {
      const totals = studentTotals(student);
      const openInstallments = unpaidInstallments(student);
      const status = studentStatus(student);
      const hasOverdue = status === "overdue";

      const count = student.installments.length;
      const paidCount = count - openInstallments.length;
      const ratio = totals.total > 0 ? Math.round((totals.paid / totals.total) * 100) : 0;
      const tone = status === "paid" ? "done" : hasOverdue ? "late" : "";

      return `
        <tr class="${hasOverdue ? "is-overdue" : ""}">
          <td class="col-name">
            <button class="person person-link" type="button" data-action="months" data-id="${student.id}"
              title="${escapeHtml(student.name)} — taksit aylarını aç">
              <strong>${escapeHtml(student.name)}</strong>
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
          <td class="num"><span class="money ${totals.remaining ? "due" : "zero"}">${currency(totals.remaining)}</span></td>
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
}

function openMonthsModal(studentId) {
  const student = state.students.find((item) => item.id === studentId);
  if (!student) return;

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
                <strong>${escapeHtml(item.month)} ${item.dueYear}</strong>
                <span class="status ${status}">${statusLabel(status)}</span>
              </div>
              <div class="month-amount">${currency(remaining)}</div>
              <button class="small-button accent" type="button" data-action="pay-installment" data-student="${student.id}" data-installment="${item.id}">Ödeme al</button>
            </article>
          `;
        })
        .join("")
    : `<div class="empty"><strong>Kalan taksit yok</strong><p>Bu öğrencinin tüm taksitleri tahsil edilmiş.</p></div>`;

  els.monthsModal.showModal();
}

function renderPaymentFilter() {
  const previous = els.paymentStudentFilter.value;
  els.paymentStudentFilter.innerHTML = [
    `<option value="all">Tüm öğrenciler</option>`,
    ...state.students.map((student) => `<option value="${student.id}">${escapeHtml(student.name)}</option>`),
  ].join("");
  const stillExists = previous && state.students.some((student) => student.id === previous);
  els.paymentStudentFilter.value = stillExists ? previous : "all";
  renderBulkStudentOptions();
}

function renderBulkStudentOptions() {
  if (!els.bulkStudentId) return;
  const previous = els.bulkStudentId.value;
  const payable = state.students.filter((student) => studentTotals(student).remaining > 0);
  els.bulkStudentId.innerHTML = payable.length
    ? payable.map((student) => `<option value="${student.id}">${escapeHtml(student.name)}</option>`).join("")
    : `<option value="">Borcu kalan öğrenci yok</option>`;
  els.bulkStudentId.value = payable.some((student) => student.id === previous) ? previous : payable[0]?.id || "";
}

// Taksitler vade ayına göre gruplanır: ofiste iş bu sırayla yürüyor,
// "bu ay kim ödemedi" sorusu tek bakışta yanıtlanabilmeli.
function renderInstallments() {
  const filter = els.paymentStudentFilter.value || "all";
  const openOnly = els.openOnlyFilter.checked;
  const groups = new Map();
  let totalRows = 0;

  state.students.forEach((student) => {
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
          openOnly && state.students.length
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

  // Varsayılan: liste kısaysa (tek öğrenci filtresi gibi) hepsi açık, uzunsa
  // hepsi kapalı — ekranda yalnızca ay dizini kalır. Kullanıcının açtığı/kapattığı
  // aylar sonraki render'larda korunur, ödeme aldıktan sonra liste kapanmaz.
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
}

function renderReceipts() {
  if (!state.receipts.length) {
    els.receiptList.innerHTML = `
      <div class="empty">
        <strong>Henüz makbuz kesilmedi</strong>
        <p>Bir taksite ödeme aldığınızda makbuz otomatik oluşur ve burada listelenir.</p>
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
    state.receipts
      .map(
        (receipt) => `
        <div class="row receipt-row">
          <div class="cell"><strong class="receipt-number">${escapeHtml(receipt.number)}</strong></div>
          <div class="cell"><strong>${escapeHtml(receipt.studentName)}</strong></div>
          <div class="cell"><div class="value muted">${escapeHtml(
            receipt.period || `${receipt.month} ${String(receipt.dueYear ?? "")}`
          )}</div></div>
          <div class="cell right"><div class="value">${currency(receipt.amount)}</div></div>
          <div class="cell"><div class="value muted">${escapeHtml(receipt.method || "—")}</div></div>
          <div class="cell right"><div class="value muted">${escapeHtml(receipt.date)}</div></div>
          <div class="cell right">
            <div class="row-actions">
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
  els.studentForm.reset();
  document.querySelector("#studentId").value = student?.id || "";
  document.querySelector("#studentName").value = student?.name || "";
  document.querySelector("#totalFee").value = student?.totalFee || "";
  document.querySelector("#motherName").value = student?.motherName || "";
  document.querySelector("#motherPhone").value = student?.motherPhone || "";
  document.querySelector("#fatherName").value = student?.fatherName || "";
  document.querySelector("#fatherPhone").value = student?.fatherPhone || "";
  document.querySelector("#startMonth").value = student?.startMonth ?? 9;
  document.querySelector("#installmentCount").value = student?.installments?.length || 9;
  els.modalTitle.textContent = student ? "Öğrenciyi düzenle" : "Öğrenci ekle";
  els.deleteStudentBtn.hidden = !student;
  updatePlanPreview();
  els.studentModal.showModal();
  document.querySelector("#studentName").focus();
}

async function saveStudent(event) {
  event.preventDefault();
  const id = document.querySelector("#studentId").value || uid("stu");
  const current = state.students.find((student) => student.id === id);
  const totalFee = Number(document.querySelector("#totalFee").value);
  const startMonth = Number(document.querySelector("#startMonth").value);
  const installmentCount = Number(document.querySelector("#installmentCount").value);

  const keepInstallments = Boolean(
    current &&
      current.totalFee === totalFee &&
      current.installments.length === installmentCount &&
      current.startMonth === startMonth
  );

  if (current && !keepInstallments) {
    const paid = studentTotals(current).paid;
    if (paid > 0) {
      const approved = await window.tahsilatApi.confirm({
        title: "Taksit planı yenilenecek",
        message: `${current.name} için taksit planı sıfırdan kurulacak.`,
        detail: `Toplam tutar, taksit sayısı veya başlangıç ayı değiştiği için plan yeniden üretilir. Taksitlere işlenmiş ${currency(
          paid
        )} tutarındaki ödeme kaydı silinir; kesilmiş makbuzlar Makbuzlar listesinde kalır.`,
        confirmLabel: "Planı yenile",
        danger: true,
      });
      if (!approved) return;
    }
  }

  const student = {
    id,
    name: document.querySelector("#studentName").value.trim(),
    motherName: document.querySelector("#motherName").value.trim(),
    motherPhone: document.querySelector("#motherPhone").value.trim(),
    fatherName: document.querySelector("#fatherName").value.trim(),
    fatherPhone: document.querySelector("#fatherPhone").value.trim(),
    totalFee,
    startMonth,
    installments: keepInstallments ? current.installments : buildInstallments(totalFee, startMonth, installmentCount),
  };

  const index = state.students.findIndex((item) => item.id === id);
  if (index >= 0) state.students[index] = student;
  else state.students.unshift(student);

  persist();
  els.studentModal.close();
  render();
}

async function deleteStudent() {
  const id = document.querySelector("#studentId").value;
  const student = state.students.find((item) => item.id === id);
  if (!student) return;

  const totals = studentTotals(student);
  const approved = await window.tahsilatApi.confirm({
    title: "Öğrenci silinecek",
    message: `${student.name} kalıcı olarak silinsin mi?`,
    detail: `${student.installments.length} taksit ve bu taksitlere işlenmiş ${currency(
      totals.paid
    )} tutarındaki ödeme kaydı birlikte silinir. Bu işlem geri alınamaz; kesilmiş makbuzlar Makbuzlar listesinde kalır.`,
    confirmLabel: "Sil",
    danger: true,
  });
  if (!approved) return;

  state.students = state.students.filter((item) => item.id !== id);
  persist();
  els.studentModal.close();
  render();
}

function openPaymentModal(studentId, installmentId) {
  const student = state.students.find((item) => item.id === studentId);
  if (!student) return;

  const installment = installmentId
    ? student.installments.find((item) => item.id === installmentId)
    : student.installments.find((item) => installmentStatus(item) !== "paid");
  if (!installment) return;
  if (els.monthsModal?.open) els.monthsModal.close();

  const remaining = installmentRemaining(installment);
  document.querySelector("#paymentStudentId").value = student.id;
  document.querySelector("#paymentInstallmentId").value = installment.id;
  const amountInput = document.querySelector("#paymentAmount");
  amountInput.value = remaining;
  amountInput.max = remaining;
  document.querySelector("#paymentMethod").value = "Nakit";
  document.querySelector("#paymentNote").value = "";
  els.paymentSummary.innerHTML = `
    <strong>${escapeHtml(student.name)}</strong>
    <p>${escapeHtml(installment.month)} ${installment.dueYear} taksiti: ${currency(installment.amount)} / kalan ${currency(remaining)}</p>
  `;
  els.paymentModal.showModal();
}

async function savePayment(event) {
  event.preventDefault();
  const student = state.students.find((item) => item.id === document.querySelector("#paymentStudentId").value);
  const installment = student?.installments.find((item) => item.id === document.querySelector("#paymentInstallmentId").value);
  if (!student || !installment) return;

  const remaining = installmentRemaining(installment);
  const entered = Number(document.querySelector("#paymentAmount").value);

  if (!Number.isFinite(entered) || entered <= 0) return;

  // Taksite yazılan tutar kalan bakiyeyle sınırlı; makbuz da bu tutarı
  // göstermeli, yoksa makbuz gerçekte tahsil edilenden fazlasını belgeler.
  if (entered > remaining) {
    await window.tahsilatApi.notify({
      type: "warning",
      title: "Tutar taksit bakiyesini aşıyor",
      message: `Bu taksitin kalan bakiyesi ${currency(remaining)}.`,
      detail: `Girilen ${currency(
        entered
      )} kaydedilemez. Tutarı bakiyeye düşürüp tekrar deneyin; kalan ödemeyi diğer taksitlere ayrı ayrı işleyebilirsiniz.`,
    });
    return;
  }

  const amount = entered;
  installment.paidAmount = Number(installment.paidAmount || 0) + amount;
  installment.paidAt = new Date().toLocaleDateString("tr-TR");
  installment.method = document.querySelector("#paymentMethod").value;
  installment.note = document.querySelector("#paymentNote").value.trim();

  const receipt = {
    id: uid("rec"),
    number: nextReceiptNumber(),
    studentName: student.name,
    month: installment.month,
    dueYear: installment.dueYear,
    period: installmentLabel(installment),
    amount,
    method: installment.method,
    note: installment.note,
    date: new Date().toLocaleDateString("tr-TR"),
    lineItems: [{ month: installment.month, dueYear: installment.dueYear, amount }],
  };
  state.receipts.unshift(receipt);

  persist();
  els.paymentModal.close();
  render();
  saveReceiptPdf(receipt.id);
}

function openBulkPaymentModal() {
  renderBulkStudentOptions();
  els.bulkPaymentForm.reset();
  document.querySelector("#bulkPaymentMethod").value = "Nakit";
  updateBulkPaymentSummary();
  els.bulkPaymentModal.showModal();
}

function updateBulkPaymentSummary() {
  const student = state.students.find((item) => item.id === els.bulkStudentId.value);
  const amountInput = document.querySelector("#bulkPaymentAmount");
  if (!student) {
    els.bulkPaymentSummary.innerHTML = `<strong>Ödeme alınacak öğrenci yok</strong><p>Borcu kalan öğrenci eklenince toplu ödeme yapılabilir.</p>`;
    amountInput.value = "";
    amountInput.max = "";
    return;
  }

  const totals = studentTotals(student);
  const open = unpaidInstallments(student);
  amountInput.max = totals.remaining;
  if (!amountInput.value) amountInput.value = totals.remaining;
  const entered = Number(amountInput.value || 0);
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
}

async function saveBulkPayment(event) {
  event.preventDefault();
  const student = state.students.find((item) => item.id === els.bulkStudentId.value);
  if (!student) return;

  const totals = studentTotals(student);
  const entered = Number(document.querySelector("#bulkPaymentAmount").value);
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

  const distribution = buildPaymentDistribution(student, entered);
  if (!distribution.length) return;

  const method = document.querySelector("#bulkPaymentMethod").value;
  const note = document.querySelector("#bulkPaymentNote").value.trim();
  distribution.forEach(({ item, amount }) => {
    item.paidAmount = Number(item.paidAmount || 0) + amount;
    item.paidAt = new Date().toLocaleDateString("tr-TR");
    item.method = method;
    item.note = note;
  });

  const first = distribution[0].item;
  const last = distribution[distribution.length - 1].item;
  const receipt = {
    id: uid("rec"),
    number: nextReceiptNumber(),
    studentName: student.name,
    month: first.month,
    dueYear: first.dueYear,
    period: distribution.length === 1 ? installmentLabel(first) : `${installmentLabel(first)} - ${installmentLabel(last)}`,
    amount: entered,
    method,
    note,
    date: new Date().toLocaleDateString("tr-TR"),
    lineItems: distribution.map(({ item, amount }) => ({
      month: item.month,
      dueYear: item.dueYear,
      amount,
    })),
  };
  state.receipts.unshift(receipt);

  persist();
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
                    `<tr><td>${escapeHtml(line.month)} ${escapeHtml(line.dueYear || "")}</td><td>${currency(line.amount)}</td></tr>`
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

async function exportData() {
  const rows = [
    ["Öğrenci", "Anne", "Anne Telefon", "Baba", "Baba Telefon", "Toplam", "Ödenen", "Kalan", "Taksit Sayısı"],
    ...state.students.map((student) => {
      const totals = studentTotals(student);
      return [
        student.name,
        student.motherName,
        student.motherPhone,
        student.fatherName,
        student.fatherPhone,
        totals.total,
        totals.paid,
        totals.remaining,
        student.installments.length,
      ];
    }),
  ];
  const csv = rows.map((row) => row.map((cell) => `"${String(cell ?? "").replaceAll('"', '""')}"`).join(";")).join("\n");
  await window.tahsilatApi.saveFile({
    content: `\ufeff${csv}`,
    fileName: `tahsilat-listesi-${new Date().toISOString().slice(0, 10)}.csv`,
    title: "Excel listesini kaydet",
    filters: [{ name: "Excel CSV", extensions: ["csv"] }],
  });
}

async function downloadStudentExcelTemplate() {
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
  const file = await window.tahsilatApi.openStudentExcel();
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

  const { students, errors } = normalizeStudentImportRows(file.rows, currentYear);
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

  const approved = await window.tahsilatApi.confirm({
    title: "Excel içe aktarımı",
    message: `${students.length} öğrenci mevcut listeye eklenecek.`,
    detail: "Bu işlem mevcut kayıtları silmez. Hatalı veya mükerrer öğrenci varsa yükleme sonrası listeden düzenleyebilirsiniz.",
    confirmLabel: "İçe aktar",
  });
  if (!approved) return;

  state.students = [...students, ...state.students];
  state.studentStatusFilter = "all";
  els.studentStatusFilter.value = "all";
  normalizeData();
  persist();
  render();

  await window.tahsilatApi.notify({
    title: "Excel içe aktarıldı",
    message: `${students.length} öğrenci ve taksit planları eklendi.`,
    detail: file.filePath,
  });
}

async function backupData() {
  const result = await window.tahsilatApi.saveFile({
    content: snapshot(),
    fileName: `tahsilat-yedek-${new Date().toISOString().slice(0, 10)}.json`,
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

  state.students = data.students;
  state.receipts = data.receipts;
  normalizeData();
  persist();
  render();

  await window.tahsilatApi.notify({
    title: "Geri yükleme tamam",
    message: `${state.students.length} öğrenci ve ${state.receipts.length} makbuz yüklendi.`,
  });
}

async function loadMockData() {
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
  state.students = mock.students;
  state.receipts = mock.receipts;
  state.studentStatusFilter = "all";
  els.studentStatusFilter.value = "all";
  state.openMonths = null;
  normalizeData();
  persist();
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
  document.querySelector("#startMonth").innerHTML = monthNames
    .map((month, index) => `<option value="${index}" ${index === 9 ? "selected" : ""}>${month}</option>`)
    .join("");
}

document.querySelector("#openStudentModal").addEventListener("click", () => openStudentModal());
document.querySelector("#openBulkPaymentModal").addEventListener("click", openBulkPaymentModal);
document.querySelector("#closeStudentModal").addEventListener("click", () => els.studentModal.close());
document.querySelector("#cancelStudentBtn").addEventListener("click", () => els.studentModal.close());
document.querySelector("#closeMonthsModal").addEventListener("click", () => els.monthsModal.close());
document.querySelector("#closePaymentModal").addEventListener("click", () => els.paymentModal.close());
document.querySelector("#cancelPaymentBtn").addEventListener("click", () => els.paymentModal.close());
document.querySelector("#closeBulkPaymentModal").addEventListener("click", () => els.bulkPaymentModal.close());
document.querySelector("#cancelBulkPaymentBtn").addEventListener("click", () => els.bulkPaymentModal.close());
document.querySelector("#exportBtn").addEventListener("click", exportData);
document.querySelector("#excelTemplateBtn").addEventListener("click", downloadStudentExcelTemplate);
document.querySelector("#excelImportBtn").addEventListener("click", importStudentExcel);
document.querySelector("#backupBtn").addEventListener("click", backupData);
document.querySelector("#quickBackupBtn").addEventListener("click", backupData);
document.querySelector("#mockDataBtn").addEventListener("click", loadMockData);
document.querySelector("#restoreBtn").addEventListener("click", restoreData);
document.querySelector("#backupFolderLink").addEventListener("click", () => window.tahsilatApi.revealBackups());
els.studentForm.addEventListener("submit", saveStudent);
els.paymentForm.addEventListener("submit", savePayment);
els.bulkPaymentForm.addEventListener("submit", saveBulkPayment);
els.deleteStudentBtn.addEventListener("click", deleteStudent);
els.searchInput.addEventListener("input", (event) => {
  state.search = event.target.value;
  renderStudents();
});
els.studentStatusFilter.addEventListener("change", (event) => {
  state.studentStatusFilter = event.target.value;
  renderStudents();
});
els.bulkStudentId.addEventListener("change", updateBulkPaymentSummary);
document.querySelector("#bulkPaymentAmount").addEventListener("input", updateBulkPaymentSummary);
// Filtre değişince açık ay seçimi sıfırlanır; yeni listeye göre varsayılan hesaplanır.
[els.paymentStudentFilter, els.openOnlyFilter].forEach((control) => {
  control.addEventListener("change", () => {
    state.openMonths = null;
    renderInstallments();
  });
});

document.body.addEventListener("click", (event) => {
  const target = event.target.closest("button[data-action]");
  if (!target) return;

  if (target.dataset.action === "edit") {
    openStudentModal(state.students.find((student) => student.id === target.dataset.id));
  }
  if (target.dataset.action === "months") {
    openMonthsModal(target.dataset.id);
  }
  if (target.dataset.action === "pay") {
    openPaymentModal(target.dataset.id);
  }
  if (target.dataset.action === "pay-installment") {
    openPaymentModal(target.dataset.student, target.dataset.installment);
  }
  if (target.dataset.action === "pdf-receipt") {
    saveReceiptPdf(target.dataset.id);
  }
  if (target.dataset.action === "word-receipt") {
    saveReceiptWord(target.dataset.id);
  }
  if (target.dataset.action === "new-student") {
    openStudentModal();
  }
});

document.querySelectorAll(".nav-item").forEach((button) => {
  button.addEventListener("click", () => {
    document.querySelectorAll(".nav-item").forEach((item) => item.classList.remove("active"));
    button.classList.add("active");
    document.querySelectorAll(".panel").forEach((panel) => panel.classList.add("hidden"));
    document.querySelector(`#${button.dataset.view}View`).classList.remove("hidden");
    state.activeView = button.dataset.view;
  });
});

// Veri menüsü: seçimden sonra ve dışarı tıklamada kapanır.
els.dataMenu.addEventListener("click", (event) => {
  if (event.target.closest(".menu-panel button")) els.dataMenu.open = false;
});

document.addEventListener("click", (event) => {
  if (els.dataMenu.open && !event.target.closest("#dataMenu")) els.dataMenu.open = false;
});

// Taksit planı önizlemesi: kaydetmeden önce aylık tutar görünsün.
function updatePlanPreview() {
  const total = Number(document.querySelector("#totalFee").value);
  const count = Number(document.querySelector("#installmentCount").value);
  const startMonth = Number(document.querySelector("#startMonth").value);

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

["#totalFee", "#installmentCount", "#startMonth"].forEach((selector) => {
  document.querySelector(selector).addEventListener("input", updatePlanPreview);
  document.querySelector(selector).addEventListener("change", updatePlanPreview);
});

document.addEventListener("keydown", (event) => {
  const typing = ["INPUT", "SELECT", "TEXTAREA"].includes(event.target.tagName);
  const modalOpen = [els.studentModal, els.paymentModal, els.monthsModal].some((dialog) => dialog.open);

  // "/" aramaya odaklanır, Escape arama kutusunu temizler.
  if (event.key === "/" && !typing && !modalOpen) {
    event.preventDefault();
    els.searchInput.focus();
    els.searchInput.select();
  }
  if (event.key === "Escape" && event.target === els.searchInput && els.searchInput.value) {
    event.preventDefault();
    els.searchInput.value = "";
    state.search = "";
    renderStudents();
  }
});

normalizeData();
seedMonths();
render();
