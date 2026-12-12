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

function computeRowRemaining(item) {
  const amount = Number(item?.amount || 0);
  const paid = Number(item?.paidAmount ?? item?.paid_amount ?? 0);
  const coreRem = typeof installmentRemaining === "function" ? Number(installmentRemaining(item) || 0) : 0;
  const diffRem = Math.max(0, amount - paid);
  return coreRem > 0 ? coreRem : diffRem;
}

function buildMonthlyTuitionReport() {
  const monthMap = new Map();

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

  (state.students || []).forEach((student) => {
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

  (state.receipts || []).forEach((receipt) => {
    const items = Array.isArray(receipt.lineItems) && receipt.lineItems.length
      ? receipt.lineItems
      : [{
          month: receipt.month,
          dueYear: receipt.dueYear,
          amount: receipt.amount,
        }];

    items.forEach((line) => {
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

function computeUsdRateDelta(monthRate, currentRate) {
  if (!Number.isFinite(monthRate) || monthRate <= 0 || !Number.isFinite(currentRate) || currentRate <= 0) {
    return null;
  }
  const diffTl = currentRate - monthRate;
  const pct = ((currentRate - monthRate) / monthRate) * 100;
  return { diffTl, pct };
}

async function ensureMonthUsdRateFetched(monthKey) {
  if (typeof window.tahsilatApi?.fetchMonthlyUsdRate !== "function") return null;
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

function buildMonthRateMeta(monthKey, monthLabel, usdRates, currentUsdRate) {
  const monthUsdRate = getMonthUsdRate(monthKey, usdRates);
  if (!monthUsdRate) {
    ensureMonthUsdRateFetched(monthKey);
  }

  const rateDelta = computeUsdRateDelta(monthUsdRate, currentUsdRate);

  const rateInfoText = monthUsdRate
    ? rateDelta
      ? `Kur: ${formatUsdRate(monthUsdRate)} → ${formatUsdRate(currentUsdRate)} (${rateDelta.pct >= 0 ? "+" : ""}${rateDelta.pct.toLocaleString("tr-TR", { minimumFractionDigits: 1, maximumFractionDigits: 1 })}%)`
      : `Ay Kuru: ${formatUsdRate(monthUsdRate)}`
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

function renderPlaygroupMonthlyReport() {
  const summaryEl = document.querySelector("#pgReportSummary");
  const blocksEl = document.querySelector("#pgMonthlyReportBlocks");
  if (!summaryEl || !blocksEl) return;

  const { allMonths, months, filterVal } = getFilteredMonthlyReportMonths();
  const activeScopeMonths = filterVal === "all" ? allMonths : months;

  const totalPlanned = activeScopeMonths.reduce(
    (sum, m) => sum + (m.filteredItems || m.items).reduce((s, r) => s + Number(r.amount || 0), 0),
    0
  );
  const totalCollected = activeScopeMonths.reduce((sum, m) => sum + Number(m.collected || 0), 0);
  const totalRemaining = activeScopeMonths.reduce(
    (sum, m) => sum + (m.filteredItems || m.items).reduce((s, r) => s + Number(r.remaining || 0), 0),
    0
  );
  const totalUnpaidRows = activeScopeMonths.reduce(
    (sum, m) => sum + (m.filteredItems || m.items).filter((r) => Number(r.remaining || 0) > 0).length,
    0
  );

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

  if (!months.length) {
    blocksEl.innerHTML = `
      <div class="empty">
        <strong>Raporlanacak kayıt bulunamadı</strong>
        <p>Seçili filtreye uygun aylık taksit kaydı bulunmuyor.</p>
      </div>`;
    return;
  }

  blocksEl.innerHTML = months
    .map((m) => {
      const visibleRows = m.filteredItems || m.items;
      const rowSumAmount = visibleRows.reduce((s, r) => s + Number(r.amount || 0), 0);
      const rowSumPaid = visibleRows.reduce((s, r) => s + Number(r.paid || 0), 0);
      const rowSumRemaining = visibleRows.reduce((s, r) => s + Number(r.remaining || 0), 0);
      const { rateInfoText, rateBadgeClass } = buildMonthRateMeta(m.key, m.label, usdRates, currentUsdRate);

      const blockTitlePrefix = filterVal === "paid_only"
        ? "Tahsilatı Tamamlanan Liste"
        : "Ödenmeyen Taksit Listesi";

      const bodyHtml = visibleRows.length
        ? visibleRows
            .map((r) => `
              <tr>
                <td>${escapeHtml(r.studentName)}</td>
                <td>${escapeHtml(r.typeLabel)}</td>
                <td class="num">${currency(r.amount)}</td>
                <td class="num">${currency(r.paid)}</td>
                <td class="num"><strong>${currency(r.remaining)}</strong></td>
                <td class="pg-status-cell ${r.status}">${escapeHtml(r.statusText)}</td>
              </tr>`)
            .join("")
        : `<tr><td colspan="6" style="text-align:center;color:#526071;padding:14px;">Bu ay için gösterilecek kayıt bulunmuyor.</td></tr>`;

      return `
        <div class="pg-month-block">
          <div class="pg-month-block-head">
            <h3 class="pg-month-block-title">${escapeHtml(blockTitlePrefix)} - ${escapeHtml(m.label)}</h3>
            <div class="pg-month-tags">
              <span class="pg-month-collected-tag">Ay Tahsilatı: ${currency(m.collected)}</span>
              <span class="pg-month-remaining-tag">Kalan Borç: ${currency(m.remaining)}</span>
              <button class="pg-month-rate-tag ${rateBadgeClass}" type="button"
                data-pg-report-action="edit-rate" data-month-key="${m.key}" data-month-label="${escapeHtml(m.label)}"
                title="Bu ayın dolar kurunu düzenle">
                ${escapeHtml(rateInfoText)}
              </button>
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
                <td colspan="2">Toplam (${visibleRows.length} taksit)</td>
                <td class="num">${currency(rowSumAmount)}</td>
                <td class="num">${currency(rowSumPaid)}</td>
                <td class="num">${currency(rowSumRemaining)}</td>
                <td></td>
              </tr>
            </tfoot>
          </table>
        </div>`;
    })
    .join("");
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
      const { rateInfoText } = buildMonthRateMeta(m.key, m.label, usdRates, currentUsdRate);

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
            <h3>Ödenmeyen Taksit Listesi - ${escapeHtml(m.label)}</h3>
            <div class="head-pills">
              <span class="collected-pill">Ay Tahsilatı: ${currency(m.collected)}</span>
              <span class="remaining-pill">Kalan Borç: ${currency(m.remaining)}</span>
              <span class="rate-pill">${escapeHtml(rateInfoText)}</span>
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
          body { margin: 0; color: #0f172a; font-family: Aptos, Arial, sans-serif; }
          .doc-header { display: flex; justify-content: space-between; align-items: flex-end; gap: 16px; border-bottom: 2px solid #1b365d; padding-bottom: 10px; margin-bottom: 14px; }
          .doc-header h1 { margin: 0; font-size: 20px; color: #1b365d; }
          .doc-meta { font-size: 11px; color: #475569; margin-top: 3px; }
          .doc-right { text-align: right; font-size: 11px; color: #475569; }
          .kpis { display: grid; grid-template-columns: repeat(4, 1fr); gap: 8px; margin-bottom: 16px; }
          .kpi { border: 1px solid #cbd5e1; border-radius: 5px; padding: 8px 10px; background: #f8fafc; }
          .kpi span { display: block; font-size: 10px; color: #64748b; text-transform: uppercase; }
          .kpi strong { font-size: 13.5px; color: #0f172a; }
          .kpi.pos strong { color: #15803d; }
          .kpi.due strong { color: #b91c1c; }
          .block { margin-bottom: 18px; border: 1px solid #cbd5e1; page-break-inside: avoid; }
          .block-head { display: flex; justify-content: space-between; align-items: center; gap: 8px; padding: 7px 10px; background: #f1f5f9; border-bottom: 1px solid #cbd5e1; }
          .block-head h3 { margin: 0; font-size: 13px; font-weight: 700; color: #1b365d; }
          .head-pills { display: flex; align-items: center; gap: 6px; flex-wrap: wrap; }
          .collected-pill { font-size: 11px; font-weight: 700; color: #15803d; background: #dcfce7; padding: 3px 8px; border-radius: 4px; }
          .remaining-pill { font-size: 11px; font-weight: 700; color: #b91c1c; background: #fee2e2; padding: 3px 8px; border-radius: 4px; }
          .rate-pill { font-size: 11px; font-weight: 700; color: #1e3a8a; background: #dbeafe; padding: 3px 8px; border-radius: 4px; }
          table { width: 100%; border-collapse: collapse; font-size: 11px; }
          th { background: #1b365d; color: #ffffff; font-weight: 600; padding: 6px 8px; text-align: left; border: 1px solid #1b365d; }
          td { padding: 6px 8px; border: 1px solid #cbd5e1; }
          tbody tr:nth-child(even) td { background: #f8fafc; }
          th.num, td.num { text-align: right; white-space: nowrap; }
          th.center, td.center { text-align: center; white-space: nowrap; width: 84px; }
          td.status.overdue { background: #f8d7da; color: #842029; font-weight: 700; }
          td.status.open { background: #fff3cd; color: #664d03; font-weight: 700; }
          td.status.paid { background: #d1e7dd; color: #0f5132; font-weight: 700; }
          tfoot td { background: #e2e8f0; font-weight: 700; border: 1px solid #cbd5e1; }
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
            <div>${months.length} ay</div>
          </div>
        </div>

        <div class="kpis">
          <div class="kpi"><span>Taksit Tutarı</span><strong>${currency(totalAmount)}</strong></div>
          <div class="kpi pos"><span>Ay Tahsilatı</span><strong>${currency(totalCollected)}</strong></div>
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
    { key: "type", width: 14 },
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

  const subRow = ws.addRow([`Filtre: ${filterLabel}`, "", "", "", "", `Ay Sayısı: ${months.length}`]);
  ws.mergeCells(subRow.number, 1, subRow.number, 4);
  ws.mergeCells(subRow.number, 5, subRow.number, 6);
  subRow.font = { italic: true, size: 10, color: { argb: "FF475569" } };
  ws.addRow([]);

  for (const m of months) {
    const visibleRows = m.filteredItems || m.items;
    const { rateInfoText } = buildMonthRateMeta(m.key, m.label, usdRates, currentUsdRate);

    const sectionRow = ws.addRow([
      `Ödenmeyen Taksit Listesi - ${m.label}`,
      "",
      `Ay Tahsilatı: ${currency(m.collected)}`,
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
    sectionRow.getCell(5).alignment = { horizontal: "center", vertical: "middle" };
    sectionRow.getCell(5).font = { bold: true, size: 10, color: { argb: "FF1E3A8A" } };
    sectionRow.getCell(5).fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFDBEAFE" } };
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
  const { months, filterLabel } = getFilteredMonthlyReportMonths();
  const html = monthlyReportHtml(months, filterLabel);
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

  const win = window.open("", "_blank");
  if (win) {
    win.document.write(html);
    win.document.close();
    win.focus();
    win.print();
  }
}

async function exportMonthlyReportExcel() {
  const { months, filterLabel } = getFilteredMonthlyReportMonths();
  const xlsxBuffer = await buildMonthlyReportExcelBuffer(months, filterLabel);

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
    ["Ay", "Ay Tahsilatı", "Kalan Borç", "Kur Durumu", "Öğrenci", "Tür", "Taksit", "Ödenen", "Kalan", "Durum"],
  ];
  months.forEach((m) => {
    const { rateInfoText } = buildMonthRateMeta(m.key, m.label, usdRates, currentUsdRate);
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
