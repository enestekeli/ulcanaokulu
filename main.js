const { app, BrowserWindow, Menu, dialog, ipcMain, shell } = require("electron");
const ExcelJS = require("exceljs");
const fs = require("fs/promises");
const path = require("path");

const AUTO_BACKUP_LIMIT = 14;
const studentImportHeaders = [
  "Öğrenci Adı",
  "Anne Adı",
  "Anne Telefon",
  "Baba Adı",
  "Baba Telefon",
  "Toplam Tutar",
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

function backupDir() {
  return path.join(app.getPath("userData"), "backups");
}

function cellText(cell) {
  const value = cell?.value;
  if (value === null || value === undefined) return "";
  if (value instanceof Date) return value.toLocaleDateString("tr-TR");
  if (typeof value === "object") {
    if (Array.isArray(value.richText)) return value.richText.map((part) => part.text).join("");
    if (value.text) return value.text;
    if (value.result !== undefined) return value.result;
    if (value.hyperlink && value.text) return value.text;
  }
  return value;
}

function styleStudentTemplate(worksheet) {
  worksheet.views = [{ state: "frozen", ySplit: 4, showGridLines: false }];
  worksheet.properties.defaultRowHeight = 24;
  worksheet.mergeCells("A1:H1");
  worksheet.mergeCells("A2:H2");
  worksheet.getCell("A1").value = "Öğrenci Kayıt Şablonu";
  worksheet.getCell("A2").value = "Zorunlu alanlar: Öğrenci Adı, Toplam Tutar, İlk Taksit Ayı, Taksit Sayısı. Ay için Eylül veya 9 yazabilirsiniz.";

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
    { width: 14 },
  ];
  worksheet.autoFilter = "A4:H4";

  for (let rowNumber = 5; rowNumber <= 204; rowNumber += 1) {
    const row = worksheet.getRow(rowNumber);
    worksheet.getCell(`F${rowNumber}`).numFmt = '#,##0 "TL"';
    worksheet.getCell(`G${rowNumber}`).dataValidation = {
      type: "list",
      allowBlank: false,
      formulae: ['"Ocak,Şubat,Mart,Nisan,Mayıs,Haziran,Temmuz,Ağustos,Eylül,Ekim,Kasım,Aralık"'],
    };
    worksheet.getCell(`H${rowNumber}`).dataValidation = {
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
  const workbook = new ExcelJS.Workbook();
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
    ["Toplam Tutar", "Zorunlu. Sadece sayı ya da TL formatı kabul edilir."],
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

function findHeaderRow(worksheet) {
  for (let rowNumber = 1; rowNumber <= Math.min(worksheet.rowCount, 20); rowNumber += 1) {
    const values = worksheet.getRow(rowNumber).values.map((value) => String(value || "").trim());
    if (values.some((value) => value === "Öğrenci Adı" || value === "Ogrenci Adi")) return rowNumber;
  }
  return 1;
}

ipcMain.handle("receipt:save-pdf", async (event, { html, fileName }) => {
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

ipcMain.handle("file:save", async (event, { content, fileName, title, filters }) => {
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

ipcMain.handle("file:open", async (event, { title, filters }) => {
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

ipcMain.handle("excel:save-student-template", async (event) => {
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

ipcMain.handle("excel:open-students", async (event) => {
  const parent = BrowserWindow.fromWebContents(event.sender);
  const result = await dialog.showOpenDialog(parent, {
    title: "Dolu öğrenci Excel dosyasını seç",
    filters: [{ name: "Excel çalışma kitabı", extensions: ["xlsx"] }],
    properties: ["openFile"],
  });

  if (result.canceled || !result.filePaths.length) return { canceled: true };

  try {
    const workbook = new ExcelJS.Workbook();
    await workbook.xlsx.readFile(result.filePaths[0]);
    const worksheet = workbook.getWorksheet("Öğrenci Kayıt") || workbook.worksheets[0];
    if (!worksheet) throw new Error("Excel dosyasında okunabilir sayfa bulunamadı.");

    const headerRowNumber = findHeaderRow(worksheet);
    const headerRow = worksheet.getRow(headerRowNumber);
    const headers = [];
    headerRow.eachCell({ includeEmpty: true }, (cell, columnNumber) => {
      headers[columnNumber] = String(cellText(cell) || "").trim();
    });

    const rows = [];
    worksheet.eachRow((row, rowNumber) => {
      if (rowNumber <= headerRowNumber) return;
      const record = { __rowNumber: rowNumber };
      let hasValue = false;
      headers.forEach((header, columnNumber) => {
        if (!header) return;
        const value = cellText(row.getCell(columnNumber));
        if (String(value ?? "").trim() !== "") hasValue = true;
        record[header] = value;
      });
      if (hasValue) rows.push(record);
    });

    return { canceled: false, filePath: result.filePaths[0], rows };
  } catch (error) {
    return { canceled: false, error: error.message };
  }
});

// Her veri değişikliğinde sessiz anlık yedek: localStorage silinse bile
// kayıtlar userData/backups altında kalır.
ipcMain.handle("backup:auto", async (event, { content }) => {
  const dir = backupDir();
  try {
    await fs.mkdir(dir, { recursive: true });
    await fs.writeFile(path.join(dir, "son-yedek.json"), content, "utf8");

    const stamp = new Date().toISOString().slice(0, 10);
    await fs.writeFile(path.join(dir, `yedek-${stamp}.json`), content, "utf8");

    const daily = (await fs.readdir(dir)).filter((name) => name.startsWith("yedek-")).sort();
    for (const stale of daily.slice(0, Math.max(daily.length - AUTO_BACKUP_LIMIT, 0))) {
      await fs.unlink(path.join(dir, stale));
    }
    return { ok: true, dir };
  } catch (error) {
    return { ok: false, error: error.message };
  }
});

ipcMain.handle("backup:reveal", async () => {
  const dir = backupDir();
  await fs.mkdir(dir, { recursive: true });
  await shell.openPath(dir);
  return { dir };
});

ipcMain.handle("app:confirm", async (event, { title, message, detail, confirmLabel, danger }) => {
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

ipcMain.handle("app:notify", async (event, { type, title, message, detail }) => {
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
