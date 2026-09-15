const { app, BrowserWindow, Menu, dialog, ipcMain } = require("electron");
const { Worker } = require("node:worker_threads");
const { pathToFileURL } = require("node:url");
const fs = require("fs/promises");
const path = require("path");

const APP_URL = pathToFileURL(path.join(__dirname, "index.html")).href;
function newWorkbook() { return new (require("exceljs").Workbook)(); }

function handle(channel, action) {
  ipcMain.handle(channel, (event, payload) => {
    if (!event.senderFrame || event.senderFrame !== event.sender.mainFrame || event.senderFrame.url !== APP_URL) {
      throw new Error("Yetkisiz pencere.");
    }
    if (payload && (typeof payload !== "object" || JSON.stringify(payload).length > 10000000)) {
      throw new Error("Dosya isteği geçersiz veya çok büyük.");
    }
    if (payload?.fileName) payload.fileName = path.basename(payload.fileName);
    return action(event, payload);
  });
}

function readExcel(filePath) {
  return new Promise((resolve, reject) => {
    const worker = new Worker(path.join(__dirname, "excel-worker.js"), {
      workerData: { filePath }, resourceLimits: { maxOldGenerationSizeMb: 256 },
    });
    const timer = setTimeout(() => {
      worker.terminate();
      reject(new Error("Excel dosyası çok büyük veya bozuk. Daha küçük bir dosya deneyin."));
    }, 30000);
    worker.once("message", result => { clearTimeout(timer); worker.terminate(); resolve(result); });
    worker.once("error", error => { clearTimeout(timer); reject(error); });
    worker.once("exit", code => { clearTimeout(timer); if (code) reject(new Error("Excel dosyası okunamadı.")); });
  });
}

if (!app.requestSingleInstanceLock()) app.quit();
app.on("second-instance", () => {
  const window = BrowserWindow.getAllWindows()[0];
  if (window) { if (window.isMinimized()) window.restore(); window.focus(); }
});
app.on("web-contents-created", (_event, contents) => {
  contents.setWindowOpenHandler(() => ({ action: "deny" }));
  contents.on("will-navigate", event => event.preventDefault());
  contents.on("will-attach-webview", event => event.preventDefault());
  contents.session.setPermissionRequestHandler((_contents, _permission, callback) => callback(false));
  contents.session.setPermissionCheckHandler(() => false);
});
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

function createWindow() {
  const window = new BrowserWindow({
    width: 1360,
    height: 900,
    minWidth: 1120,
    minHeight: 700,
    backgroundColor: "#f4f6f9",
    title: "Tahsilat Yönetimi",
    icon: path.join(__dirname, "build", "icon.png"),
    autoHideMenuBar: true,
    webPreferences: {
      preload: path.join(__dirname, "preload.js"),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
      partition: "ulc-memory",
    },
  });

  Menu.setApplicationMenu(null);
  window.loadFile(path.join(__dirname, "index.html"));
}

app.whenReady().then(() => {
  createWindow();

  app.on("activate", () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on("window-all-closed", () => {
  if (process.platform !== "darwin") app.quit();
});

function styleStudentTemplate(worksheet) {
  worksheet.views = [{ state: "frozen", ySplit: 4, showGridLines: false }];
  worksheet.properties.defaultRowHeight = 24;
  worksheet.mergeCells("A1:I1");
  worksheet.mergeCells("A2:I2");
  worksheet.getCell("A1").value = "Öğrenci Kayıt Şablonu";
  worksheet.getCell("A2").value = "Zorunlu alanlar: Öğrenci Adı, Toplam Tutar, İlk Taksit Ayı, Taksit Sayısı. Kırtasiye tutarı boş bırakılırsa 0 kabul edilir.";

  worksheet.getCell("A1").font = { name: "Aptos Display", size: 20, bold: true, color: { argb: "FF172033" } };
  worksheet.getCell("A1").alignment = { vertical: "middle" };
  worksheet.getCell("A1").fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFF7F8FA" } };
  worksheet.getCell("A2").font = { name: "Aptos", size: 10, color: { argb: "FF5F6B7A" } };
  worksheet.getCell("A2").alignment = { vertical: "middle", wrapText: true };
  worksheet.getCell("A2").fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFF7F8FA" } };
  worksheet.getRow(1).height = 32;
  worksheet.getRow(2).height = 26;
  worksheet.getRow(3).height = 8;

  studentImportHeaders.forEach((header, index) => {
    worksheet.getCell(4, index + 1).value = header;
  });
  worksheet.getRow(4).height = 26;
  worksheet.getRow(4).eachCell((cell) => {
    cell.font = { name: "Aptos", size: 10, bold: true, color: { argb: "FFFFFFFF" } };
    cell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FF172033" } };
    cell.alignment = { vertical: "middle", horizontal: "center" };
    cell.border = { bottom: { style: "medium", color: { argb: "FFB7C1D0" } } };
  });

  worksheet.columns = [
    { width: 24 },
    { width: 20 },
    { width: 18 },
    { width: 20 },
    { width: 18 },
    { width: 16, style: { numFmt: '#,##0 "TL"' } },
    { width: 16 },
    { width: 16, style: { numFmt: '#,##0 "TL"' } },
    { width: 14 },
  ];
  worksheet.autoFilter = "A4:I4";

  for (let rowNumber = 5; rowNumber <= 204; rowNumber += 1) {
    const row = worksheet.getRow(rowNumber);
    worksheet.getCell(`F${rowNumber}`).numFmt = '#,##0 "TL"';
    worksheet.getCell(`G${rowNumber}`).numFmt = '#,##0 "TL"';
    worksheet.getCell(`H${rowNumber}`).dataValidation = {
      type: "list",
      allowBlank: false,
      formulae: ['"Ocak,Şubat,Mart,Nisan,Mayıs,Haziran,Temmuz,Ağustos,Eylül,Ekim,Kasım,Aralık"'],
    };
    worksheet.getCell(`I${rowNumber}`).dataValidation = {
      type: "whole",
      operator: "between",
      allowBlank: false,
      formulae: [1, 12],
      showErrorMessage: true,
      errorTitle: "Geçersiz taksit",
      error: "Taksit sayısı 1 ile 12 arasında olmalı.",
    };
  }

  for (let rowNumber = 5; rowNumber <= 34; rowNumber += 1) {
    const row = worksheet.getRow(rowNumber);
    row.height = 24;
    row.eachCell({ includeEmpty: true }, (cell) => {
      cell.font = { name: "Aptos", size: 10, color: { argb: "FF1F2937" } };
      cell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFFFFFFF" } };
      cell.border = { bottom: { style: "thin", color: { argb: "FFE1E5EC" } } };
      cell.alignment = { vertical: "middle" };
    });
  }
}

async function createStudentTemplate(filePath) {
  const workbook = newWorkbook();
  workbook.creator = "Tahsilat Yönetimi";
  workbook.created = new Date();
  workbook.modified = new Date();

  const worksheet = workbook.addWorksheet("Öğrenci Kayıt", { pageSetup: { paperSize: 9, orientation: "landscape" } });
  styleStudentTemplate(worksheet);

  const guide = workbook.addWorksheet("Kullanım");
  guide.columns = [{ width: 28 }, { width: 72 }];
  guide.addRows([
    ["Alan", "Açıklama"],
    ["Öğrenci Adı", "Zorunlu. İsim soyisim birlikte yazılabilir."],
    ["Toplam Tutar", "Zorunlu. Eğitim toplamı; sadece sayı ya da TL formatı kabul edilir."],
    ["Kırtasiye Tutarı", "İsteğe bağlı. Doluysa ödeme takibinde ayrıca Kırtasiye taksiti oluşur."],
    ["İlk Taksit Ayı", "Zorunlu. Eylül veya 9 gibi yazabilirsiniz."],
    ["Taksit Sayısı", "Zorunlu. 1 ile 12 arasında tam sayı olmalı."],
    ["Yükleme", "Dosyayı doldurduktan sonra uygulamada Veri > Dolu Excel yükle menüsünü kullanın."],
  ]);
  guide.getRow(1).eachCell((cell) => {
    cell.font = { name: "Aptos", bold: true, color: { argb: "FFFFFFFF" } };
    cell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FF172033" } };
  });
  guide.eachRow((row) => {
    row.eachCell((cell) => {
      cell.alignment = { vertical: "top", wrapText: true };
      cell.font = cell.font || { name: "Aptos", size: 10 };
    });
  });

  await workbook.xlsx.writeFile(filePath);
}

async function createDailyCollectionsWorkbook(filePath, report) {
  const workbook = newWorkbook();
  workbook.creator = "Tahsilat Yönetimi";
  workbook.created = new Date();
  workbook.modified = new Date();

  const worksheet = workbook.addWorksheet("Günlük Tahsilat", {
    pageSetup: { paperSize: 9, orientation: "landscape", fitToPage: true, fitToWidth: 1, fitToHeight: 0 },
  });

  worksheet.views = [{ state: "frozen", ySplit: 6, showGridLines: false }];
  worksheet.mergeCells("A1:F1");
  worksheet.mergeCells("A2:F2");
  worksheet.getCell("A1").value = "Günlük Tahsilat Raporu";
  worksheet.getCell("A2").value = `Tarih: ${report.dateLabel || report.date || ""}`;
  worksheet.getCell("A1").font = { name: "Aptos Display", size: 20, bold: true, color: { argb: "FF172033" } };
  worksheet.getCell("A2").font = { name: "Aptos", size: 11, color: { argb: "FF5F6B7A" } };
  worksheet.getRow(1).height = 30;
  worksheet.getRow(2).height = 22;

  const totals = report.totals || {};
  const summary = [
    ["Toplam tahsilat", Number(totals.total || 0)],
    ["Ödeme adedi", Number(totals.count || 0)],
    ["Nakit", Number(totals.cash || 0)],
    ["Havale/EFT", Number(totals.transfer || 0)],
    ["Kredi kartı", Number(totals.card || 0)],
  ];
  summary.forEach(([label, value], index) => {
    const labelCell = worksheet.getCell(4, index + 1);
    const valueCell = worksheet.getCell(5, index + 1);
    labelCell.value = label;
    valueCell.value = value;
    labelCell.font = { name: "Aptos", size: 10, color: { argb: "FF5F6B7A" } };
    valueCell.font = { name: "Aptos", size: 12, bold: true, color: { argb: "FF172033" } };
    valueCell.numFmt = index === 1 ? "0" : '#,##0 "TL"';
    [labelCell, valueCell].forEach((cell) => {
      cell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFF7F8FA" } };
      cell.border = { bottom: { style: "thin", color: { argb: "FFE1E5EC" } } };
    });
  });

  const headers = ["Öğrenci", "Dönem", "Tutar", "Yöntem", "Veli Telefonu", "Not"];
  headers.forEach((header, index) => {
    worksheet.getCell(7, index + 1).value = header;
  });
  worksheet.getRow(7).height = 26;
  worksheet.getRow(7).eachCell((cell) => {
    cell.font = { name: "Aptos", size: 10, bold: true, color: { argb: "FFFFFFFF" } };
    cell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FF172033" } };
    cell.alignment = { vertical: "middle", horizontal: "center" };
    cell.border = { bottom: { style: "medium", color: { argb: "FFB7C1D0" } } };
  });

  const rows = Array.isArray(report.rows) ? report.rows : [];
  rows.forEach((row) => {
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
  worksheet.autoFilter = "A7:F7";

  for (let rowNumber = 8; rowNumber <= Math.max(8, worksheet.rowCount); rowNumber += 1) {
    const row = worksheet.getRow(rowNumber);
    row.height = 24;
    row.eachCell({ includeEmpty: true }, (cell) => {
      cell.font = { name: "Aptos", size: 10, color: { argb: "FF1F2937" } };
      cell.border = { bottom: { style: "thin", color: { argb: "FFE1E5EC" } } };
      cell.alignment = { vertical: "middle", wrapText: true };
    });
  }

  await workbook.xlsx.writeFile(filePath);
}

handle("receipt:save-pdf", async (event, { html, fileName }) => {
  const parent = BrowserWindow.fromWebContents(event.sender);
  const result = await dialog.showSaveDialog(parent, {
    title: "Makbuzu PDF olarak kaydet",
    defaultPath: fileName,
    filters: [{ name: "PDF", extensions: ["pdf"] }],
  });

  if (result.canceled || !result.filePath) return { canceled: true };

  const pdfWindow = new BrowserWindow({
    show: false,
    webPreferences: {
      offscreen: true,
      sandbox: true, nodeIntegration: false, contextIsolation: true, javascript: false,
    },
  });

  try {
    await pdfWindow.loadURL(`data:text/html;charset=utf-8,${encodeURIComponent(html)}`);
    const data = await pdfWindow.webContents.printToPDF({
      printBackground: true,
      pageSize: "A4",
      margins: { top: 0.4, bottom: 0.4, left: 0.4, right: 0.4 },
      preferCSSPageSize: true,
    });
    await fs.writeFile(result.filePath, data);
    return { canceled: false, filePath: result.filePath };
  } catch (error) {
    return { canceled: false, error: error.message };
  } finally {
    pdfWindow.destroy();
  }
});

handle("student:save-statement-pdf", async (event, { html, fileName }) => {
  const parent = BrowserWindow.fromWebContents(event.sender);
  const result = await dialog.showSaveDialog(parent, {
    title: "Öğrenci ekstresini PDF olarak kaydet",
    defaultPath: fileName,
    filters: [{ name: "PDF", extensions: ["pdf"] }],
  });

  if (result.canceled || !result.filePath) return { canceled: true };

  const pdfWindow = new BrowserWindow({
    show: false,
    webPreferences: {
      offscreen: true,
      sandbox: true, nodeIntegration: false, contextIsolation: true, javascript: false,
    },
  });

  try {
    await pdfWindow.loadURL(`data:text/html;charset=utf-8,${encodeURIComponent(html)}`);
    const data = await pdfWindow.webContents.printToPDF({
      printBackground: true,
      pageSize: "A4",
      margins: { top: 0.4, bottom: 0.4, left: 0.4, right: 0.4 },
      preferCSSPageSize: true,
    });
    await fs.writeFile(result.filePath, data);
    return { canceled: false, filePath: result.filePath };
  } catch (error) {
    return { canceled: false, error: error.message };
  } finally {
    pdfWindow.destroy();
  }
});

handle("daily:save-pdf", async (event, { html, fileName }) => {
  const parent = BrowserWindow.fromWebContents(event.sender);
  const result = await dialog.showSaveDialog(parent, {
    title: "Günlük tahsilatı PDF olarak kaydet",
    defaultPath: fileName,
    filters: [{ name: "PDF", extensions: ["pdf"] }],
  });

  if (result.canceled || !result.filePath) return { canceled: true };

  const pdfWindow = new BrowserWindow({
    show: false,
    webPreferences: {
      offscreen: true,
      sandbox: true, nodeIntegration: false, contextIsolation: true, javascript: false,
    },
  });

  try {
    await pdfWindow.loadURL(`data:text/html;charset=utf-8,${encodeURIComponent(html)}`);
    const data = await pdfWindow.webContents.printToPDF({
      printBackground: true,
      pageSize: "A4",
      margins: { top: 0.4, bottom: 0.4, left: 0.4, right: 0.4 },
      preferCSSPageSize: true,
    });
    await fs.writeFile(result.filePath, data);
    return { canceled: false, filePath: result.filePath };
  } catch (error) {
    return { canceled: false, error: error.message };
  } finally {
    pdfWindow.destroy();
  }
});

handle("daily:save-excel", async (event, report) => {
  const parent = BrowserWindow.fromWebContents(event.sender);
  const result = await dialog.showSaveDialog(parent, {
    title: "Günlük tahsilatı Excel olarak kaydet",
    defaultPath: report.fileName || "gunluk-tahsilat.xlsx",
    filters: [{ name: "Excel çalışma kitabı", extensions: ["xlsx"] }],
  });

  if (result.canceled || !result.filePath) return { canceled: true };

  try {
    await createDailyCollectionsWorkbook(result.filePath, report);
    return { canceled: false, filePath: result.filePath };
  } catch (error) {
    return { canceled: false, error: error.message };
  }
});

handle("file:save", async (event, { content, fileName, title, filters }) => {
  const parent = BrowserWindow.fromWebContents(event.sender);
  const result = await dialog.showSaveDialog(parent, {
    title,
    defaultPath: fileName,
    filters,
  });

  if (result.canceled || !result.filePath) return { canceled: true };

  try {
    await fs.writeFile(result.filePath, content, "utf8");
    return { canceled: false, filePath: result.filePath };
  } catch (error) {
    return { canceled: false, error: error.message };
  }
});

handle("file:open", async (event, { title, filters }) => {
  const parent = BrowserWindow.fromWebContents(event.sender);
  const result = await dialog.showOpenDialog(parent, {
    title,
    filters,
    properties: ["openFile"],
  });

  if (result.canceled || !result.filePaths.length) return { canceled: true };

  try {
    const content = await fs.readFile(result.filePaths[0], "utf8");
    return { canceled: false, filePath: result.filePaths[0], content };
  } catch (error) {
    return { canceled: false, error: error.message };
  }
});

handle("excel:save-student-template", async (event) => {
  const parent = BrowserWindow.fromWebContents(event.sender);
  const result = await dialog.showSaveDialog(parent, {
    title: "Öğrenci kayıt Excel şablonunu kaydet",
    defaultPath: "ogrenci-kayit-sablonu.xlsx",
    filters: [{ name: "Excel çalışma kitabı", extensions: ["xlsx"] }],
  });

  if (result.canceled || !result.filePath) return { canceled: true };

  try {
    await createStudentTemplate(result.filePath);
    return { canceled: false, filePath: result.filePath };
  } catch (error) {
    return { canceled: false, error: error.message };
  }
});

handle("excel:open-students", async (event) => {
  const parent = BrowserWindow.fromWebContents(event.sender);
  const result = await dialog.showOpenDialog(parent, {
    title: "Dolu öğrenci Excel dosyasını seç",
    filters: [{ name: "Excel çalışma kitabı", extensions: ["xlsx"] }],
    properties: ["openFile"],
  });

  if (result.canceled || !result.filePaths.length) return { canceled: true };

  try {
    const filePath = result.filePaths[0];
    const stat = await fs.stat(filePath);
    if (stat.size > 20 * 1024 * 1024) throw new Error("Excel dosyası 20 MB'den küçük olmalı.");
    const parsed = await readExcel(filePath);
    return { canceled: false, filePath, ...parsed };
  } catch (error) {
    return { canceled: false, error: error.message };
  }
});

handle("app:confirm", async (event, { title, message, detail, confirmLabel, danger }) => {
  const parent = BrowserWindow.fromWebContents(event.sender);
  const result = await dialog.showMessageBox(parent, {
    type: danger ? "warning" : "question",
    buttons: [confirmLabel || "Devam et", "Vazgeç"],
    defaultId: danger ? 1 : 0,
    cancelId: 1,
    noLink: true,
    title: title || "Onay",
    message: message || "",
    detail,
  });
  return result.response === 0;
});

handle("app:notify", async (event, { type, title, message, detail }) => {
  const parent = BrowserWindow.fromWebContents(event.sender);
  await dialog.showMessageBox(parent, {
    type: type || "info",
    buttons: ["Tamam"],
    noLink: true,
    title: title || "Bilgi",
    message: message || "",
    detail,
  });
});
