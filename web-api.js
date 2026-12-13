(() => {
  if (window.tahsilatApi) return;

  const MAX_EXCEL_SIZE = 20 * 1024 * 1024;
  const FX_CACHE_STORAGE_KEY = "ulc_fx_usd_try_cache_v1";
  const FAILED_TTL_MS = 6 * 60 * 60 * 1000;

  function loadFxCache() {
    try {
      const raw = JSON.parse(localStorage.getItem(FX_CACHE_STORAGE_KEY) || "null");
      return raw && typeof raw === "object" ? raw : {};
    } catch {
      return {};
    }
  }

  function saveFxCache(cache) {
    try {
      localStorage.setItem(FX_CACHE_STORAGE_KEY, JSON.stringify(cache || {}));
    } catch {
      // Depolama kotası aşılırsa yoksay
    }
  }

  function formatYmd(date) {
    const y = date.getFullYear();
    const m = String(date.getMonth() + 1).padStart(2, "0");
    const d = String(date.getDate()).padStart(2, "0");
    return `${y}-${m}-${d}`;
  }

  function resolveLookupDate(year, monthIndex) {
    const now = new Date();
    const todayStr = formatYmd(now);
    const targetYear = Number(year);
    const targetMonth = Number(monthIndex);

    if (!Number.isFinite(targetYear) || !Number.isFinite(targetMonth)) {
      return { lookupDate: todayStr, isFuture: false, isCurrentMonth: true };
    }

    const isCurrentMonth = targetYear === now.getFullYear() && targetMonth === now.getMonth();
    if (isCurrentMonth) {
      return { lookupDate: todayStr, isFuture: false, isCurrentMonth: true };
    }

    // Ayın son günü (0-tabanlı ay)
    const lastDay = new Date(targetYear, targetMonth + 1, 0);
    const candidateStr = formatYmd(lastDay);

    if (candidateStr > todayStr) {
      return { lookupDate: todayStr, isFuture: true, isCurrentMonth: false };
    }

    return { lookupDate: candidateStr, isFuture: false, isCurrentMonth: false };
  }

  async function fetchUsdTryRateFromWeb({ year, monthIndex } = {}) {
    const targetYear = Number(year);
    const targetMonth = Number(monthIndex);
    if (!Number.isFinite(targetYear) || !Number.isFinite(targetMonth)) return null;

    const monthKey = `${targetYear}-${String(targetMonth + 1).padStart(2, "0")}`;
    const cache = loadFxCache();
    const todayKey = formatYmd(new Date());
    const { lookupDate, isFuture, isCurrentMonth } = resolveLookupDate(targetYear, targetMonth);

    // Gelecek aylar için dış API'ye istek atma
    if (isFuture) {
      return Number(cache[monthKey]?.rate) > 0 ? Number(cache[monthKey].rate) : null;
    }

    // Geçmiş aylar için önbellekteki kur sabit kalır
    if (!isCurrentMonth && Number(cache[monthKey]?.rate) > 0) {
      return Number(cache[monthKey].rate);
    }

    // Cari ay için aynı gün içinde çekilmişse tekrar istek atma
    if (isCurrentMonth && cache[monthKey]?.fetchedDay === todayKey && Number(cache[monthKey]?.rate) > 0) {
      return Number(cache[monthKey].rate);
    }

    // Son başarısız deneme TTL içindeyse tekrar istek atma
    const failedAt = Number(cache[monthKey]?.failedAt || 0);
    if (failedAt > 0 && Date.now() - failedAt < FAILED_TTL_MS) {
      return Number(cache[monthKey]?.rate) > 0 ? Number(cache[monthKey].rate) : null;
    }

    const sources = [
      {
        url: `https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@${lookupDate}/v1/currencies/usd.min.json`,
        extract: (data) => Number(data?.usd?.try),
      },
      {
        url: `https://api.frankfurter.dev/v1/${lookupDate}?base=USD&symbols=TRY`,
        extract: (data) => Number(data?.rates?.TRY),
      },
    ];

    for (const src of sources) {
      try {
        const response = await fetch(src.url, { cache: "no-store" });
        if (!response.ok) continue;
        const data = await response.json();
        const rate = src.extract(data);
        if (Number.isFinite(rate) && rate > 0) {
          cache[monthKey] = {
            rate,
            date: data?.date || lookupDate,
            fetchedDay: todayKey,
            failedAt: 0,
          };
          saveFxCache(cache);
          return rate;
        }
      } catch {
        // Sonraki kaynağa geç
      }
    }

    cache[monthKey] = {
      ...(cache[monthKey] || {}),
      failedAt: Date.now(),
    };
    saveFxCache(cache);
    return Number(cache[monthKey]?.rate) > 0 ? Number(cache[monthKey].rate) : null;
  }

  function safeFileName(value, fallback) {
    const raw = String(value || fallback || "dosya").trim();
    return raw.replace(/[\\/:*?"<>|]+/g, "-").replace(/\s+/g, " ").slice(0, 160) || fallback;
  }

  function extensionFromFilters(filters) {
    const first = Array.isArray(filters) ? filters[0] : null;
    const extension = first?.extensions?.[0];
    return extension ? `.${extension}` : "";
  }

  function downloadBlob(blob, fileName) {
    const link = document.createElement("a");
    const url = URL.createObjectURL(blob);
    link.href = url;
    link.download = safeFileName(fileName, "dosya");
    link.style.display = "none";
    document.body.appendChild(link);
    link.click();
    link.remove();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  }

  function openPrintWindow(html, title) {
    const printWindow = window.open("", "_blank", "width=900,height=700");
    if (!printWindow) throw new Error("Yazdırma penceresi açılamadı. Tarayıcı açılır pencereyi engellemiş olabilir.");
    printWindow.document.open();
    printWindow.document.write(html);
    printWindow.document.close();
    printWindow.document.title = title || "Yazdır";
    let printed = false;
    const printOnce = () => {
      if (printed) return;
      printed = true;
      try {
        printWindow.focus();
        printWindow.print();
      } catch {
        // Kullanıcı pencereyi kapattıysa ek işlem gerekmez.
      }
    };
    printWindow.addEventListener("load", printOnce, { once: true });
    setTimeout(printOnce, 300);
  }

  function pickFile({ accept } = {}) {
    return new Promise((resolve) => {
      const input = document.createElement("input");
      input.type = "file";
      input.accept = accept || "";
      input.style.display = "none";
      const finish = () => {
        resolve(input.files?.[0] || null);
        input.remove();
      };
      input.addEventListener("change", finish, { once: true });
      input.addEventListener("cancel", finish, { once: true });
      document.body.appendChild(input);
      input.click();
    });
  }

  function cellText(cell) {
    const value = cell?.value;
    if (value == null) return "";
    if (value instanceof Date) return value.toLocaleDateString("tr-TR");
    if (typeof value === "object") {
      if (Array.isArray(value.richText)) return value.richText.map(part => part.text).join("");
      if (value.result !== undefined) return value.result;
      return value.text || "";
    }
    return value;
  }

  function isStudentNameHeader(value) {
    const text = String(value ?? "").trim().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
      .replace(/ı/g, "i").replace(/İ/g, "I").toLowerCase().replace(/\s+/g, " ");
    return text === "ogrenci adi";
  }

  async function parseStudentExcel(file) {
    if (!window.ExcelJS?.Workbook) throw new Error("Excel kitaplığı yüklenemedi.");
    if (file.size > MAX_EXCEL_SIZE) throw new Error("Excel dosyası 20 MB'den küçük olmalı.");

    const workbook = new window.ExcelJS.Workbook();
    await workbook.xlsx.load(await file.arrayBuffer());
    const sheet = workbook.getWorksheet("Öğrenci Kayıt") || workbook.worksheets[0];
    if (!sheet) throw new Error("Excel dosyasında okunabilir sayfa bulunamadı.");

    let headerNumber = 0;
    for (let i = 1; i <= Math.min(sheet.rowCount, 20); i += 1) {
      sheet.getRow(i).eachCell(cell => {
        if (isStudentNameHeader(cellText(cell))) headerNumber ||= i;
      });
    }
    if (!headerNumber) throw new Error("Öğrenci Adı başlığı bulunamadı.");

    const headers = [];
    sheet.getRow(headerNumber).eachCell((cell, col) => {
      const header = String(cellText(cell)).trim();
      if (!header) return;
      if (headers.includes(header)) throw new Error("Excel dosyasında aynı başlık birden fazla kez var.");
      if (col > 50) throw new Error("Excel dosyasında çok fazla sütun var.");
      headers[col] = isStudentNameHeader(header) ? "Öğrenci Adı" : header;
    });

    const rows = [];
    sheet.eachRow((row, rowNumber) => {
      if (rowNumber <= headerNumber) return;
      const record = Object.create(null);
      record.__rowNumber = rowNumber;
      let hasValue = false;
      headers.forEach((header, col) => {
        if (["__proto__", "prototype", "constructor", "__rowNumber"].includes(header)) return;
        const value = cellText(row.getCell(col));
        if (String(value).length > 2000) throw new Error(`Satır ${rowNumber}: hücre çok uzun.`);
        if (String(value).trim()) hasValue = true;
        record[header] = value;
      });
      if (hasValue) rows.push(record);
      if (rows.length > 2000) throw new Error("Tek dosyada en fazla 2.000 öğrenci yüklenebilir.");
    });

    return { rows };
  }

  function addTitle(workbook, title, subtitle, range) {
    const worksheet = workbook.worksheets[0];
    worksheet.mergeCells(range.title);
    worksheet.mergeCells(range.subtitle);
    worksheet.getCell(range.titleCell).value = title;
    worksheet.getCell(range.subtitleCell).value = subtitle;
    worksheet.getCell(range.titleCell).font = { name: "Aptos Display", size: 20, bold: true, color: { argb: "FF172033" } };
    worksheet.getCell(range.subtitleCell).font = { name: "Aptos", size: 10, color: { argb: "FF5F6B7A" } };
  }

  async function saveWorkbook(workbook, fileName) {
    const buffer = await workbook.xlsx.writeBuffer();
    downloadBlob(
      new Blob([buffer], { type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" }),
      fileName
    );
  }

  async function createStudentTemplate() {
    if (!window.ExcelJS?.Workbook) throw new Error("Excel kitaplığı yüklenemedi.");
    const workbook = new window.ExcelJS.Workbook();
    workbook.creator = "Tahsilat Yönetimi";
    workbook.created = new Date();
    workbook.modified = new Date();

    const worksheet = workbook.addWorksheet("Öğrenci Kayıt", { pageSetup: { paperSize: 9, orientation: "landscape" } });
    addTitle(workbook, "Öğrenci Kayıt Şablonu", "Zorunlu alanlar: Öğrenci Adı, Toplam Tutar, İlk Taksit Ayı, Taksit Sayısı.", {
      title: "A1:I1",
      subtitle: "A2:I2",
      titleCell: "A1",
      subtitleCell: "A2",
    });
    worksheet.addRow([]);
    worksheet.addRow(["Öğrenci Adı", "Anne Adı", "Anne Telefon", "Baba Adı", "Baba Telefon", "Toplam Tutar", "Kırtasiye Tutarı", "İlk Taksit Ayı", "Taksit Sayısı"]);
    worksheet.columns = [
      { width: 24 },
      { width: 20 },
      { width: 18 },
      { width: 20 },
      { width: 18 },
      { width: 16, style: { numFmt: '#,##0 "TL"' } },
      { width: 16, style: { numFmt: '#,##0 "TL"' } },
      { width: 16 },
      { width: 14 },
    ];
    worksheet.getRow(4).eachCell((cell) => {
      cell.font = { name: "Aptos", size: 10, bold: true, color: { argb: "FFFFFFFF" } };
      cell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FF172033" } };
      cell.alignment = { vertical: "middle", horizontal: "center" };
    });

    const guide = workbook.addWorksheet("Kullanım");
    guide.columns = [{ width: 28 }, { width: 72 }];
    guide.addRows([
      ["Alan", "Açıklama"],
      ["Öğrenci Adı", "Zorunlu. İsim soyisim birlikte yazılabilir."],
      ["Toplam Tutar", "Zorunlu. Sadece sayı ya da TL formatı kabul edilir."],
      ["Kırtasiye Tutarı", "İsteğe bağlı. Boş bırakılırsa 0 kabul edilir."],
      ["İlk Taksit Ayı", "Zorunlu. Eylül veya 9 gibi yazabilirsiniz."],
      ["Taksit Sayısı", "Zorunlu. 1 ile 12 arasında tam sayı olmalı."],
    ]);

    await saveWorkbook(workbook, "ogrenci-kayit-sablonu.xlsx");
  }

  async function createDailyCollectionsWorkbook(report) {
    if (!window.ExcelJS?.Workbook) throw new Error("Excel kitaplığı yüklenemedi.");
    const workbook = new window.ExcelJS.Workbook();
    workbook.creator = "Tahsilat Yönetimi";
    workbook.created = new Date();
    workbook.modified = new Date();

    const worksheet = workbook.addWorksheet("Günlük Tahsilat", {
      pageSetup: { paperSize: 9, orientation: "landscape", fitToPage: true, fitToWidth: 1, fitToHeight: 0 },
    });
    addTitle(workbook, "Günlük Tahsilat Raporu", `Tarih: ${report.dateLabel || report.date || ""}`, {
      title: "A1:F1",
      subtitle: "A2:F2",
      titleCell: "A1",
      subtitleCell: "A2",
    });
    worksheet.addRow([]);
    worksheet.addRow(["Toplam", "Adet", "Nakit", "Havale/EFT", "Kredi kartı"]);
    worksheet.addRow([
      Number(report.totals?.total || 0),
      Number(report.totals?.count || 0),
      Number(report.totals?.cash || 0),
      Number(report.totals?.transfer || 0),
      Number(report.totals?.card || 0),
    ]);
    worksheet.addRow([]);
    worksheet.addRow(["Öğrenci", "Dönem", "Tutar", "Yöntem", "Veli telefonu", "Not"]);
    (report.rows || []).forEach((row) => {
      worksheet.addRow([
        row.studentName || "",
        row.period || "",
        Number(row.amount || 0),
        row.method || "",
        row.motherPhone || row.fatherPhone || "",
        row.note || "",
      ]);
    });
    worksheet.columns = [
      { width: 26 },
      { width: 18 },
      { width: 16, style: { numFmt: '#,##0 "TL"' } },
      { width: 16 },
      { width: 20 },
      { width: 32 },
    ];
    worksheet.getRow(7).eachCell((cell) => {
      cell.font = { name: "Aptos", size: 10, bold: true, color: { argb: "FFFFFFFF" } };
      cell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FF172033" } };
      cell.alignment = { vertical: "middle", horizontal: "center" };
    });

    await saveWorkbook(workbook, report.fileName || "gunluk-tahsilat.xlsx");
  }

  window.tahsilatApi = {
    platform: "web",

    async fetchMonthlyUsdRate(params) {
      return fetchUsdTryRateFromWeb(params);
    },

    async saveReceiptPdf({ html, fileName }) {
      try {
        openPrintWindow(html, fileName);
        return { canceled: false, filePath: "Tarayıcı yazdırma penceresi" };
      } catch (error) {
        return { canceled: false, error: error.message };
      }
    },

    async saveStudentStatementPdf({ html, fileName }) {
      try {
        openPrintWindow(html, fileName);
        return { canceled: false, filePath: "Tarayıcı yazdırma penceresi" };
      } catch (error) {
        return { canceled: false, error: error.message };
      }
    },

    async saveDailyPdf({ html, fileName }) {
      try {
        openPrintWindow(html, fileName);
        return { canceled: false, filePath: "Tarayıcı yazdırma penceresi" };
      } catch (error) {
        return { canceled: false, error: error.message };
      }
    },

    async saveUnpaidMonthPdf({ html, fileName }) {
      try {
        openPrintWindow(html, fileName);
        return { canceled: false, filePath: "Tarayıcı yazdırma penceresi" };
      } catch (error) {
        return { canceled: false, error: error.message };
      }
    },

    async saveDailyExcel(report) {
      try {
        await createDailyCollectionsWorkbook(report);
        return { canceled: false, filePath: safeFileName(report.fileName, "gunluk-tahsilat.xlsx") };
      } catch (error) {
        return { canceled: false, error: error.message };
      }
    },

    async saveFile({ content, fileName, filters }) {
      try {
        const name = safeFileName(fileName, `dosya${extensionFromFilters(filters)}`);
        downloadBlob(new Blob([content || ""], { type: "text/plain;charset=utf-8" }), name);
        return { canceled: false, filePath: name };
      } catch (error) {
        return { canceled: false, error: error.message };
      }
    },

    async openFile() {
      try {
        const file = await pickFile({ accept: ".json,application/json,text/json" });
        if (!file) return { canceled: true };
        return { canceled: false, filePath: file.name, content: await file.text() };
      } catch (error) {
        return { canceled: false, error: error.message };
      }
    },

    async saveStudentExcelTemplate() {
      try {
        await createStudentTemplate();
        return { canceled: false, filePath: "ogrenci-kayit-sablonu.xlsx" };
      } catch (error) {
        return { canceled: false, error: error.message };
      }
    },

    async openStudentExcel() {
      try {
        const file = await pickFile({ accept: ".xlsx,application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" });
        if (!file) return { canceled: true };
        const parsed = await parseStudentExcel(file);
        return { canceled: false, filePath: file.name, ...parsed };
      } catch (error) {
        return { canceled: false, error: error.message };
      }
    },

    async confirm({ title, message, detail, confirmLabel }) {
      const text = [title, message, detail, "", `${confirmLabel || "Devam et"}?`].filter(Boolean).join("\n");
      return window.confirm(text);
    },

    async notify({ title, message, detail }) {
      window.alert([title, message, detail].filter(Boolean).join("\n"));
    },
  };
})();
