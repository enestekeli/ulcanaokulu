const { contextBridge, ipcRenderer } = require("electron");

contextBridge.exposeInMainWorld("tahsilatApi", {
  saveReceiptPdf: (payload) => ipcRenderer.invoke("receipt:save-pdf", payload),
  saveFile: (payload) => ipcRenderer.invoke("file:save", payload),
  openFile: (payload) => ipcRenderer.invoke("file:open", payload),
  autoBackup: (payload) => ipcRenderer.invoke("backup:auto", payload),
  revealBackups: () => ipcRenderer.invoke("backup:reveal"),
  confirm: (payload) => ipcRenderer.invoke("app:confirm", payload),
  notify: (payload) => ipcRenderer.invoke("app:notify", payload),
});
