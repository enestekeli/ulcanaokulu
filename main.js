const { app, BrowserWindow, Menu, dialog, ipcMain, shell } = require("electron");
const fs = require("fs/promises");
const path = require("path");

const AUTO_BACKUP_LIMIT = 14;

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
