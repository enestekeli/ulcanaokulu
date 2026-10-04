const { parentPort, workerData } = require("node:worker_threads");
const ExcelJS = require("exceljs");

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


// Başlık eşleşmesi büyük/küçük harf ve Türkçe karakter farkına takılmasın
// ("ÖĞRENCİ ADI", "Ogrenci adi" vb. da kabul edilir).
function isStudentNameHeader(value) {
  const text = String(value ?? "").trim().normalize("NFD").replace(/[̀-ͯ]/g, "")
    .replace(/ı/g, "i").replace(/İ/g, "I").toLowerCase().replace(/\s+/g, " ");
  return text === "ogrenci adi";
}
(async () => {
  const workbook = new ExcelJS.Workbook();
  await workbook.xlsx.readFile(workerData.filePath);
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
    // Gevşek eşleşen ad başlığı ("ÖĞRENCİ ADI" vb.) kanonik ada çevrilir; aksi
    // halde app-core'daki tr-TR küçük harf eşlemesi (I -> ı) satırı bulamıyordu.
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
  parentPort.postMessage({ rows });
})().catch(error => parentPort.postMessage({ error: error.message }));
