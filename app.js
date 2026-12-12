<!doctype html>
<html lang="tr">
  <head>
    <meta charset="UTF-8" />
    <meta http-equiv="Content-Security-Policy" content="default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self' https://gzghsqpycxybxqblmaly.supabase.co wss://gzghsqpycxybxqblmaly.supabase.co https://api.frankfurter.app https://api.frankfurter.dev; object-src 'none'; base-uri 'none'; form-action 'none'; frame-src 'none'" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Tahsilat Yönetimi</title>
    <link rel="icon" href="build/icon.png" />
    <link rel="stylesheet" href="styles.css" />
  </head>
  <body>
    <div id="killConsole" class="kill-console"></div>
    <div class="gate" id="gate" hidden>
      <div class="gate-card">
        <div class="gate-brand">
          <div class="brand-mark">UL</div>
          <div>
            <strong>Tahsilat Yönetimi</strong>
            <span>Anaokulu</span>
          </div>
        </div>

        <form class="gate-form" id="loginForm" autocomplete="on">
          <label>
            E-posta
            <input id="loginEmail" type="email" required autocomplete="username" placeholder="ad@ornek.com" />
          </label>
          <label>
            Şifre
            <input id="loginPassword" type="password" required autocomplete="current-password" />
          </label>
          <p class="gate-error" id="loginError" hidden></p>
          <button class="primary-button" type="submit" id="loginSubmit">Giriş yap</button>
        </form>

        <div class="gate-blocked" id="gateBlocked" hidden>
          <div class="gate-icon" aria-hidden="true">
            <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9" /><path d="M12 8v5" /><circle cx="12" cy="16.5" r="1.1" /></svg>
          </div>
          <strong id="gateTitle">Bağlantı yok</strong>
          <p id="gateDetail"></p>
          <button class="ghost-button" type="button" id="gateRetry">Tekrar dene</button>
        </div>
      </div>
    </div>

    <div class="app-shell" id="appShell" hidden>
      <aside class="sidebar">
        <div class="brand">
          <div class="brand-mark">UL</div>
          <div class="brand-text">
            <strong>Tahsilat</strong>
            <span>Anaokulu</span>
          </div>
        </div>

        <nav class="nav">
          <button class="nav-item active" type="button" data-view="students">
            <span class="nav-label">
              <svg class="nav-icon" viewBox="0 0 20 20" aria-hidden="true"><circle cx="10" cy="6.5" r="3" /><path d="M4.5 16.5c.8-2.8 2.8-4.2 5.5-4.2s4.7 1.4 5.5 4.2" /></svg>
              Öğrenciler
            </span>
            <em class="nav-count" id="navStudents"></em>
          </button>
          <button class="nav-item" type="button" data-view="payments">
            <span class="nav-label">
              <svg class="nav-icon" viewBox="0 0 20 20" aria-hidden="true"><rect x="3" y="4.5" width="14" height="12" rx="2" /><path d="M3 8.5h14M6.5 3v3M13.5 3v3" /></svg>
              Ödeme Takibi
            </span>
            <em class="nav-count alert" id="navOverdue"></em>
          </button>
          <button class="nav-item" type="button" data-view="daily">
            <span class="nav-label">
              <svg class="nav-icon" viewBox="0 0 20 20" aria-hidden="true"><circle cx="10" cy="10" r="7" /><path d="M10 6v4l2.8 1.8" /></svg>
              Günlük Tahsilat
            </span>
            <em class="nav-count" id="navDaily"></em>
          </button>
          <button class="nav-item" type="button" data-view="receipts">
            <span class="nav-label">
              <svg class="nav-icon" viewBox="0 0 20 20" aria-hidden="true"><path d="M5 3.5h10v13l-2.5-1.5-2.5 1.5-2.5-1.5L5 16.5v-13z" /><path d="M7.5 7.5h5M7.5 10.5h3.5" /></svg>
              Makbuzlar
            </span>
            <em class="nav-count" id="navReceipts"></em>
          </button>
          <button class="nav-item" type="button" data-view="playgroup" id="navPlaygroup">
            <span class="nav-label">
              <svg class="nav-icon" viewBox="0 0 20 20" aria-hidden="true"><circle cx="7" cy="7" r="2.5" /><circle cx="13" cy="7" r="2.5" /><path d="M3.5 16c.6-2.2 2-3.3 3.5-3.3s2.9 1.1 3.5 3.3M10 16c.5-1.9 1.7-2.8 3-2.8s2.5.9 3 2.8" /></svg>
              Oyun Grubu
            </span>
            <em class="nav-count" id="navPlaygroupCount"></em>
          </button>
          <button class="nav-item" type="button" data-view="pgReport" id="navPgReport">
            <span class="nav-label">
              <svg class="nav-icon" viewBox="0 0 20 20" aria-hidden="true"><path d="M4 15V9M10 15V5M16 15v-4M3 16.5h14" /></svg>
              Rapor
            </span>
            <em class="nav-count" id="navPgReportCount"></em>
          </button>
        </nav>

        <div class="sidebar-footer">
          <div class="save-state">
            <i></i>
            <div>
              <strong>Canlı DB aktif</strong>
              <span id="savedCount">0 öğrenci</span>
            </div>
          </div>
          <button class="logout-button" type="button" id="logoutBtn">Çıkış yap</button>
        </div>
      </aside>

      <main class="workspace">
        <header class="topbar">
          <div class="topbar-text">
            <h1>Tahsilat Yönetimi</h1>
            <p id="periodLabel">Cari dönem</p>
          </div>
          <div class="actions">
            <details class="menu" id="dataMenu">
              <summary class="ghost-button">
                Veri
                <svg viewBox="0 0 10 6" aria-hidden="true"><path d="M1 1l4 4 4-4" /></svg>
              </summary>
              <div class="menu-panel">
                <button type="button" id="exportBtn">Excel listesi indir</button>
                <button type="button" id="excelTemplateBtn">Boş Excel şablonu indir</button>
                <button type="button" id="excelImportBtn">Dolu Excel yükle</button>
                <button type="button" id="backupBtn">JSON dışa aktar</button>
                <button type="button" id="mockDataBtn" hidden>Mock veri yükle</button>
                <button type="button" id="restoreBtn" hidden>JSON'dan yükle</button>
                <hr />
                <button type="button" id="backupFolderLink" hidden>Yerel yedek klasörü</button>
              </div>
            </details>
            <button class="ghost-button" type="button" id="openBulkPaymentModal">Toplu ödeme</button>
            <button class="primary-button" type="button" id="openStudentModal">+ Öğrenci ekle</button>
          </div>
        </header>
        <div id="operationStatus" class="operation-status" role="status" aria-live="polite" hidden>
          <progress aria-label="İşlem sürüyor"></progress><span></span>
        </div>

        <section class="summary" aria-label="Özet">
          <div class="summary-figures">
            <div class="figure">
              <span>Toplam alacak</span>
              <strong id="totalAmount">0</strong>
            </div>
            <div class="figure">
              <span>Tahsil edilen</span>
              <strong id="paidAmount" class="pos">0</strong>
            </div>
            <div class="figure">
              <span>Kalan</span>
              <strong id="remainingAmount">0</strong>
            </div>
            <div class="figure figure-alert" id="overdueFigure">
              <span>Geciken taksit</span>
              <strong id="overdueCount">0</strong>
            </div>
          </div>
          <div class="summary-progress">
            <div class="bar"><i id="collectionBar" style="width: 0%"></i></div>
            <span id="collectionLabel">Tahsilat oranı %0</span>
          </div>
        </section>

        <section class="backup-strip" aria-label="Yedek durumu">
          <div>
            <strong>Veri yedekleme</strong>
            <span id="backupStatus">GitHub DB yedeği aktiftir. Buradaki buton yalnızca anlık JSON indirir.</span>
          </div>
          <button class="small-button" type="button" id="quickBackupBtn">JSON indir</button>
        </section>

        <section class="panel" id="studentsView">
          <div class="panel-header">
            <div>
              <h2>Öğrenci Listesi</h2>
              <p>Veli iletişim bilgileri, taksit ilerlemesi ve bakiye.</p>
            </div>
            <label class="search">
              <svg viewBox="0 0 16 16" aria-hidden="true">
                <circle cx="7" cy="7" r="4.5" />
                <path d="M10.5 10.5L14 14" />
              </svg>
              <input id="searchInput" type="search" placeholder="Öğrenci, veli veya telefon ara" />
              <kbd>/</kbd>
            </label>
            <label class="field-inline">
              <span>Durum</span>
              <select id="studentStatusFilter" aria-label="Öğrenci durum filtresi">
                <option value="all">Tümü</option>
                <option value="overdue">Gecikenler</option>
                <option value="open">Borcu kalanlar</option>
                <option value="paid">Tamamlananlar</option>
              </select>
            </label>
          </div>

          <div class="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>Öğrenci</th>
                  <th>Anne</th>
                  <th>Baba</th>
                  <th class="col-progress">İlerleme</th>
                  <th class="num">Ödenen</th>
                  <th class="num">Eğitim kalan</th>
                  <th class="num">Kırtasiye kalan</th>
                  <th>Durum</th>
                  <th aria-label="İşlemler"></th>
                </tr>
              </thead>
              <tbody id="studentRows"></tbody>
            </table>
          </div>
        </section>

        <section class="panel hidden" id="paymentsView">
          <div class="panel-header">
            <div>
              <h2>Ödeme Takibi</h2>
              <p>Vade ayına göre gruplanmış taksitler.</p>
            </div>
            <div class="panel-tools">
              <label class="toggle">
                <input type="checkbox" id="openOnlyFilter" checked />
                <span>Sadece açık taksitler</span>
              </label>
              <label class="field-inline">
                <span>Öğrenci</span>
                <select id="paymentStudentFilter" aria-label="Öğrenci filtrele"></select>
              </label>
              <button class="small-button" type="button" id="studentStatementPdfBtn" disabled>Ekstre PDF</button>
            </div>
          </div>
          <div class="installments" id="installmentList"></div>
        </section>

        <section class="panel hidden" id="dailyView">
          <div class="panel-header">
            <div>
              <h2>Günlük Tahsilat</h2>
              <p>Seçilen günde alınan ödemeler ve toplam tahsilat.</p>
            </div>
            <div class="panel-tools">
              <label class="field-inline">
                <span>Tarih</span>
                <input id="dailyDate" type="date" />
              </label>
              <button class="small-button" type="button" id="dailyPdfBtn">PDF</button>
              <button class="small-button" type="button" id="dailyExcelBtn">Excel</button>
            </div>
          </div>
          <div class="day-closing" aria-live="polite">
            <div class="day-closing-info">
              <strong id="dayStatus">Gün açık</strong>
              <span id="dayStatusDetail"></span>
            </div>
            <div class="day-closing-actions">
              <button class="small-button" type="button" id="closeDayBtn" hidden>Günü kapat</button>
              <button class="small-button" type="button" id="reopenDayBtn" hidden>Yeniden aç</button>
            </div>
          </div>
          <div class="daily-summary" aria-label="Günlük tahsilat özeti">
            <div>
              <span>Toplam tahsilat</span>
              <strong id="dailyTotal">0 ₺</strong>
            </div>
            <div>
              <span>Ödeme adedi</span>
              <strong id="dailyCount">0</strong>
            </div>
            <div>
              <span>Nakit</span>
              <strong id="dailyCash">0 ₺</strong>
            </div>
            <div>
              <span>Havale/EFT</span>
              <strong id="dailyTransfer">0 ₺</strong>
            </div>
            <div>
              <span>Kredi kartı</span>
              <strong id="dailyCard">0 ₺</strong>
            </div>
          </div>
          <div class="daily-collections" id="dailyCollectionList"></div>
        </section>

        <section class="panel hidden" id="receiptsView">
          <div class="panel-header">
            <div>
              <h2>Makbuzlar</h2>
              <p>Kesilen makbuzlar; PDF veya Word olarak yeniden alınabilir.</p>
            </div>
            <div class="panel-tools">
              <label class="search">
                <svg viewBox="0 0 16 16" aria-hidden="true">
                  <circle cx="7" cy="7" r="4.5" />
                  <path d="M10.5 10.5L14 14" />
                </svg>
                <input id="receiptSearchInput" type="search" placeholder="Makbuz no veya öğrenci ara" />
              </label>
              <label class="field-inline">
                <span>Yöntem</span>
                <select id="receiptMethodFilter" aria-label="Ödeme yöntemi filtresi">
                  <option value="all">Tümü</option>
                  <option value="Nakit">Nakit</option>
                  <option value="Havale/EFT">Havale/EFT</option>
                  <option value="Kredi kartı">Kredi kartı</option>
                </select>
              </label>
            </div>
          </div>
          <div class="receipts" id="receiptList"></div>
        </section>

        <section class="panel hidden" id="playgroupView" aria-label="Oyun Grubu">
          <div class="panel-header">
            <div>
              <h2>Oyun Grubu</h2>
              <p>Haftalık katılım ve tahsilat takibi (anaokulu taksitlerinden bağımsız)</p>
            </div>
            <div class="panel-tools">
              <button class="small-button" type="button" id="pgPrevWeekBtn">← Önceki hafta</button>
              <input type="date" id="pgWeekDate" aria-label="Hafta tarihi" />
              <button class="small-button" type="button" id="pgNextWeekBtn">Sonraki hafta →</button>
              <button class="primary-button" type="button" id="pgAddStudentBtn">+ Oyun grubu öğrencisi</button>
            </div>
          </div>

          <div class="summary-strip" id="pgWeekSummary"></div>

          <div class="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>Öğrenci</th>
                  <th>Veli / Telefon</th>
                  <th>Hafta durumu</th>
                  <th class="num">Haftalık ücret</th>
                  <th class="num">Bu hafta ödenen</th>
                  <th>Durum</th>
                  <th aria-label="İşlemler"></th>
                </tr>
              </thead>
              <tbody id="pgRows"></tbody>
            </table>
          </div>
        </section>

        <section class="panel hidden" id="pgReportView" aria-label="Rapor">
          <div class="panel-header">
            <div>
              <h2>Aylık Finansal ve Tahsilat Raporu</h2>
              <p>Ay ay ödenmeyen taksitler, kalan borçlar, durumlar ve aylık toplam tahsilat.</p>
            </div>
            <div class="panel-tools">
              <label class="field-inline">
                <span>Durum</span>
                <select id="pgReportFilter" aria-label="Rapor filtresi">
                  <option value="all">Tüm aylar</option>
                  <option value="up_to_current_unpaid">Bu aya kadar borcu kalanlar</option>
                  <option value="unpaid_only">Ödemesi kalan aylar</option>
                  <option value="paid_only">Tamamlanan aylar</option>
                </select>
              </label>
              <button class="small-button" type="button" id="pgReportPdfBtn">PDF</button>
              <button class="small-button" type="button" id="pgReportExcelBtn">Excel</button>
            </div>
          </div>

          <div class="summary-strip" id="pgReportSummary"></div>

          <div id="pgMonthlyReportBlocks" class="pg-statement-stack"></div>
        </section>
      </main>
    </div>

    <dialog id="studentModal">
      <form method="dialog" class="modal-card" id="studentForm">
        <div class="modal-header">
          <div>
            <h2 id="modalTitle">Öğrenci ekle</h2>
            <p>Toplam tutar taksitlere eşit bölünür, artan kuruş ilk taksitlere eklenir.</p>
          </div>
          <button class="icon-button" type="button" id="closeStudentModal" aria-label="Kapat">&times;</button>
        </div>

        <input type="hidden" id="studentId" />

        <fieldset>
          <legend>Öğrenci</legend>
          <div class="form-grid">
            <label>
              Öğrenci adı
              <input id="studentName" required placeholder="Ad Soyad" autocomplete="off" />
            </label>
            <label>
              Toplam tutar
              <div class="input-affix">
                <input id="totalFee" required type="text" inputmode="decimal" data-money placeholder="120.000" />
                <span>₺</span>
              </div>
            </label>
            <label>
              Kırtasiye tutarı
              <div class="input-affix">
                <input id="stationeryFee" type="text" inputmode="decimal" data-money placeholder="0" />
                <span>₺</span>
              </div>
            </label>
          </div>
        </fieldset>

        <fieldset>
          <legend>Veli iletişim</legend>
          <div class="form-grid">
            <label>
              Anne adı
              <input id="motherName" placeholder="Ad Soyad" autocomplete="off" />
            </label>
            <label>
              Anne telefon
              <input id="motherPhone" placeholder="05xx xxx xx xx" autocomplete="off" />
            </label>
            <label>
              Baba adı
              <input id="fatherName" placeholder="Ad Soyad" autocomplete="off" />
            </label>
            <label>
              Baba telefon
              <input id="fatherPhone" placeholder="05xx xxx xx xx" autocomplete="off" />
            </label>
          </div>
        </fieldset>

        <fieldset>
          <legend>Taksit planı</legend>
          <div class="form-grid">
            <label>
              İlk taksit ayı
              <select id="startMonth"></select>
            </label>
            <label>
              Taksit sayısı
              <input id="installmentCount" required type="number" min="1" max="12" value="9" />
            </label>
          </div>
          <p class="plan-preview" id="planPreview"></p>
          <div class="installment-editor" id="installmentEditor"></div>
        </fieldset>

        <div class="modal-actions">
          <button class="danger-button" type="button" id="deleteStudentBtn">Öğrenciyi sil</button>
          <div>
            <button class="ghost-button" type="button" id="cancelStudentBtn">Vazgeç</button>
            <button class="primary-button" type="submit">Kaydet</button>
          </div>
        </div>
      </form>
    </dialog>

    <dialog id="monthsModal">
      <div class="modal-card months-modal">
        <div class="modal-header">
          <div>
            <h2 id="monthsTitle">Kalan aylar</h2>
            <p id="monthsSubtitle"></p>
          </div>
          <button class="icon-button" type="button" id="closeMonthsModal" aria-label="Kapat">&times;</button>
        </div>
        <div class="months-list" id="monthsList"></div>
      </div>
    </dialog>

    <dialog id="bulkPaymentModal">
      <form method="dialog" class="modal-card compact" id="bulkPaymentForm">
        <div class="modal-header">
          <div>
            <h2>Toplu ödeme</h2>
            <p>Girilen tutar en eski açık taksitten başlayarak dağıtılır.</p>
          </div>
          <button class="icon-button" type="button" id="closeBulkPaymentModal" aria-label="Kapat">&times;</button>
        </div>

        <label>
          Öğrenci
          <select id="bulkStudentId" required></select>
        </label>
        <p class="payment-day-notice" role="status" hidden>Gün kapalı. Yeni ödeme alınamaz.</p>
        <div class="payment-summary" id="bulkPaymentSummary"></div>
        <label>
          Ödenen toplam tutar
          <div class="input-affix">
            <input id="bulkPaymentAmount" required type="text" inputmode="decimal" data-money />
            <span>₺</span>
          </div>
        </label>
        <label>
          Ödeme yöntemi
          <select id="bulkPaymentMethod">
            <option>Nakit</option>
            <option>Havale/EFT</option>
            <option>Kredi kartı</option>
          </select>
        </label>
        <label>
          Not
          <input id="bulkPaymentNote" placeholder="İsteğe bağlı" autocomplete="off" />
        </label>

        <div class="modal-actions end">
          <button class="ghost-button" type="button" id="cancelBulkPaymentBtn">Vazgeç</button>
          <button class="primary-button" type="submit">Toplu ödemeyi kaydet</button>
        </div>
      </form>
    </dialog>

    <dialog id="paymentModal">
      <form method="dialog" class="modal-card compact" id="paymentForm">
        <div class="modal-header">
          <div>
            <h2>Ödeme al</h2>
            <p>Kaydettiğinizde makbuz otomatik oluşturulur.</p>
          </div>
          <button class="icon-button" type="button" id="closePaymentModal" aria-label="Kapat">&times;</button>
        </div>

        <input type="hidden" id="paymentStudentId" />
        <input type="hidden" id="paymentInstallmentId" />
        <div class="payment-kind" aria-label="Ödeme türü">
          <button class="active" type="button" data-payment-kind="tuition">Eğitim</button>
          <button type="button" data-payment-kind="stationery">Kırtasiye</button>
        </div>
        <p class="payment-day-notice" role="status" hidden>Gün kapalı. Yeni ödeme alınamaz.</p>
        <div class="payment-summary" id="paymentSummary"></div>

        <label>
          Ödenen tutar
          <div class="input-affix">
            <input id="paymentAmount" required type="text" inputmode="decimal" data-money />
            <span>₺</span>
          </div>
        </label>
        <label>
          Ödeme yöntemi
          <select id="paymentMethod">
            <option>Nakit</option>
            <option>Havale/EFT</option>
            <option>Kredi kartı</option>
          </select>
        </label>
        <label>
          Not
          <input id="paymentNote" placeholder="İsteğe bağlı" autocomplete="off" />
        </label>

        <div class="modal-actions end">
          <button class="ghost-button" type="button" id="cancelPaymentBtn">Vazgeç</button>
          <button class="primary-button" type="submit">Ödemeyi kaydet</button>
        </div>
      </form>
    </dialog>

    <dialog id="receiptEditModal">
      <form class="modal-card compact" id="receiptEditForm">
        <div class="modal-header">
          <div>
            <h2>Tahsilatı düzenle</h2>
            <p>Eski makbuz iptal edilir, aynı tahsilat tarihine yeni makbuz oluşturulur.</p>
          </div>
        </div>
        <div class="payment-summary" id="receiptEditSummary"></div>
        <label>
          Tutar
          <div class="input-affix">
            <input id="receiptEditAmount" required type="text" inputmode="decimal" data-money />
            <span>₺</span>
          </div>
        </label>
        <label>
          Yöntem
          <select id="receiptEditMethod">
            <option>Nakit</option>
            <option>Havale/EFT</option>
            <option>Kredi kartı</option>
          </select>
        </label>
        <label>
          Not
          <input id="receiptEditNote" placeholder="İsteğe bağlı" autocomplete="off" />
        </label>
        <div class="modal-actions end">
          <button class="ghost-button" type="button" id="cancelReceiptEdit">Vazgeç</button>
          <button class="primary-button" type="submit">Düzeltmeyi kaydet</button>
        </div>
      </form>
    </dialog>

    <dialog id="pgStudentModal">
      <form method="dialog" class="modal-card compact" id="pgStudentForm">
        <div class="modal-header">
          <div>
            <h2 id="pgStudentModalTitle">Oyun grubu öğrencisi</h2>
            <p>Haftalık katılım ve tahsilat kaydı için öğrenci bilgileri.</p>
          </div>
          <button class="icon-button" type="button" id="closePgStudentModal" aria-label="Kapat">&times;</button>
        </div>

        <input type="hidden" id="pgStudentId" />
        <label>
          Öğrenci adı soyadı
          <input id="pgStudentName" required placeholder="Ad Soyad" autocomplete="off" />
        </label>
        <label>
          Veli adı / telefon
          <input id="pgStudentParent" placeholder="Örn: Ayşe Kaya · 05xx xxx xx xx" autocomplete="off" />
        </label>
        <label>
          Haftalık ücret
          <div class="input-affix">
            <input id="pgStudentFee" required type="text" inputmode="decimal" data-money placeholder="2.500" />
            <span>₺</span>
          </div>
        </label>

        <div class="modal-actions">
          <button class="danger-button" type="button" id="pgDeleteStudentBtn">Kaydı sil</button>
          <div>
            <button class="ghost-button" type="button" id="cancelPgStudentBtn">Vazgeç</button>
            <button class="primary-button" type="submit">Kaydet</button>
          </div>
        </div>
      </form>
    </dialog>

    <dialog id="pgPaymentModal">
      <form method="dialog" class="modal-card compact" id="pgPaymentForm">
        <div class="modal-header">
          <div>
            <h2>Haftalık ödeme al</h2>
            <p>Kaydettiğinizde oyun grubu dekontu hazırlanır.</p>
          </div>
          <button class="icon-button" type="button" id="closePgPaymentModal" aria-label="Kapat">&times;</button>
        </div>

        <input type="hidden" id="pgPayStudentId" />
        <input type="hidden" id="pgPayWeekKey" />
        <div class="payment-summary" id="pgPaymentSummary"></div>

        <label>
          Ödenen tutar
          <div class="input-affix">
            <input id="pgPayAmount" required type="text" inputmode="decimal" data-money />
            <span>₺</span>
          </div>
        </label>
        <label>
          Ödeme yöntemi
          <select id="pgPayMethod">
            <option>Nakit</option>
            <option>Havale/EFT</option>
            <option>Kredi kartı</option>
          </select>
        </label>
        <label>
          Not
          <input id="pgPayNote" placeholder="İsteğe bağlı" autocomplete="off" />
        </label>

        <div class="modal-actions end">
          <button class="ghost-button" type="button" id="cancelPgPaymentBtn">Vazgeç</button>
          <button class="primary-button" type="submit">Ödemeyi kaydet ve dekont al</button>
        </div>
      </form>
    </dialog>

    <script src="node_modules/@supabase/supabase-js/dist/umd/supabase.js"></script>
    <script src="node_modules/exceljs/dist/exceljs.min.js"></script>
    <script src="supabase-config.js"></script>
    <script src="web-api.js"></script>
    <script src="app-core.js"></script>
    <script src="data-mapper.js"></script>
    <script src="data-store.js"></script>
    <script src="app.js"></script>
  </body>
</html>
