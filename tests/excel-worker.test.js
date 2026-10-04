const assert = require('node:assert/strict');
const { test } = require('node:test');
const { Worker } = require('node:worker_threads');
const fs = require('node:fs/promises');
const os = require('node:os');
const path = require('node:path');
const ExcelJS = require('exceljs');
const core = require('../app-core');

function read(filePath) {
  return new Promise((resolve,reject)=>{
    const worker = new Worker(path.join(__dirname,'../excel-worker.js'),{workerData:{filePath}});
    worker.once('message',result=>{worker.terminate();resolve(result);});
    worker.once('error',reject);
  });
}
test('Excel worker reads 101 rows and stationery without blocking the caller', async () => {
  const dir = await fs.mkdtemp(path.join(os.tmpdir(),'ulc-worker-test-'));
  const filePath = path.join(dir,'students.xlsx');
  try {
    const book = new ExcelJS.Workbook();
    const sheet = book.addWorksheet('Students');
    sheet.addRow(core.studentImportHeaders);
    for(let i=0;i<101;i++) sheet.addRow([`Student ${i}`,'Mother','05321111111','Father','05331111111',12000,1000,'Eylül',12]);
    await book.xlsx.writeFile(filePath);
    let ticks=0;
    const timer=setInterval(()=>ticks++,1);
    const result=await read(filePath);
    clearInterval(timer);
    assert.equal(result.error,undefined);
    const normalized=core.normalizeStudentImportRows(result.rows,2026);
    assert.equal(normalized.students.length,101);
    assert.equal(normalized.errors.length,0);
    assert.equal(normalized.students[0].stationeryFee,1000);
    assert.ok(ticks>5);
    await fs.writeFile(filePath,'not an xlsx');
    assert.ok((await read(filePath)).error);
  } finally { await fs.unlink(filePath).catch(()=>{}); await fs.rmdir(dir); }
});

test('all-caps "ÖĞRENCİ ADI" header is detected and its names are read', async () => {
  const dir = await fs.mkdtemp(path.join(os.tmpdir(),'ulc-worker-caps-'));
  const filePath = path.join(dir,'caps.xlsx');
  try {
    for (const header of ['ÖĞRENCİ ADI','OGRENCI ADI','öğrenci adı']) {
      const book = new ExcelJS.Workbook();
      const sheet = book.addWorksheet('Students');
      sheet.addRow([header,...core.studentImportHeaders.slice(1)]);
      sheet.addRow(['Mina Kaya','Anne','0532','Baba','0533',12000,0,'Eylül',3]);
      await book.xlsx.writeFile(filePath);
      const result = await read(filePath);
      assert.equal(result.error,undefined,header);
      const normalized = core.normalizeStudentImportRows(result.rows,2026);
      assert.deepEqual(normalized.errors,[],header);
      assert.equal(normalized.students[0]?.name,'Mina Kaya',header);
    }
  } finally { await fs.unlink(filePath).catch(()=>{}); await fs.rmdir(dir); }
});
