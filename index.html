<!doctype html>
<html lang="tr">
  <head>
    <meta charset="UTF-8" />
    <meta http-equiv="Content-Security-Policy" content="default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self' https://gzghsqpycxybxqblmaly.supabase.co wss://gzghsqpycxybxqblmaly.supabase.co https://api.frankfurter.app https://api.frankfurter.dev; object-src 'none'; base-uri 'none'; form-action 'none'; frame-src 'self' blob: data:" />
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
          <button class="nav-item" type="button" data-view="bills" id="navBills" hidden>
            <span class="nav-label">
              <svg class="nav-icon" viewBox="0 0 20 20" aria-hidden="true"><path d="M11 2L4.5 11H10l-1 7 6.5-9H10l1-7z" /></svg>
              Faturalar
            </span>
            <em class="nav-count" id="navBillsCount"></em>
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
            <label class="field-inline" id="adminSchoolFilterWrap" hidden>
              <span>Okul</span>
              <select id="adminSchoolFilter" aria-label="Okul filtresi">
                <option value="all">Tüm okullar</option>
              </select>
            </label>
            <details class="menu" id="dataMenu">
              <summary class="ghost-button">
                Veri
                <svg viewBox="0 0 10 6" aria-hidden="true"><path d="M1 1l4 4 4-4" /></svg>
              </summary>
              <div class="menu-panel">
                <button type="button" data-view="vinov" id="menuVinovBtn">Vinovlu öğrenciler</button>
                <button type="button" id="openBulkPaymentModal">Toplu ödeme</button>
                <hr />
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

        <section class="panel hidden" id="vinovView" aria-label="Vinovlu Öğrenciler">
          <div class="panel-header">
            <div>
              <h2>Vinovlu Öğrenciler</h2>
              <p>Vinov ile takip edilen öğrencilerin bakiye ve taksit özeti.</p>
            </div>
          </div>

          <div class="summary-strip" id="vinovSummary"></div>

          <div class="table-wrap">
            <table class="pg-statement-table">
              <thead>
                <tr>
                  <th>ÖĞRENCİ</th>
                  <th>VELİ İLETİŞİM</th>
                  <th class="num">TOPLAM</th>
                  <th class="num">ÖDENEN</th>
                  <th class="num">KALAN</th>
                  <th class="center">DURUM</th>
                  <th>İŞLEM</th>
                </tr>
              </thead>
              <tbody id="vinovRows"></tbody>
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

        <section class="panel hidden" id="billsView" aria-label="Faturalar">
          <div class="panel-header">
            <div>
              <h2>Elektrik, Su ve Doğalgaz Faturaları</h2>
              <p>Sayaçlar ayrı girilir ve karşılaştırılır; gider özeti ve okul/tür kırılımı toplu görünür.</p>
            </div>
            <div class="panel-tools">
              <label class="field-inline">
                <span>Tür</span>
                <select id="billTypeFilter" aria-label="Fatura türü">
                  <option value="all">Tümü</option>
                  <option value="electricity">Elektrik (kWh)</option>
                  <option value="water">Su (m³)</option>
                  <option value="gas">Doğalgaz (m³)</option>
                </select>
              </label>
              <label class="field-inline">
                <span>Mevsim</span>
                <select id="billSeasonFilter" aria-label="Mevsim filtresi">
                  <option value="all">Tümü</option>
                  <option value="winter">Kış (Ara–Şub)</option>
                  <option value="summer">Yaz (Haz–Ağu)</option>
                  <option value="shoulder">Geçiş (Diğer)</option>
                </select>
              </label>
              <label class="field-inline">
                <span>Yıl</span>
                <select id="billYearFilter" aria-label="Yıl filtresi"></select>
              </label>
              <button class="ghost-button" type="button" id="openMeterModalBtn">+ Sayaç ekle</button>
              <button class="primary-button" type="button" id="openBillModalBtn">+ Fatura ekle</button>
            </div>
          </div>

          <div class="summary-strip" id="billsSummary"></div>

          <h3 class="bills-section-title">Toplu Gider Özeti (Okul + Tür)</h3>
          <div class="table-wrap" style="margin-bottom: 18px;">
            <table>
              <thead>
                <tr>
                  <th>Okul</th>
                  <th>Tür</th>
                  <th class="num">Sayaç Adedi</th>
                  <th class="num">Toplam Tüketim</th>
                  <th class="num">Toplam Gider</th>
                  <th class="num">Ort. Birim Fiyat</th>
                </tr>
              </thead>
              <tbody id="billAggregateRows"></tbody>
            </table>
          </div>

          <h3 class="bills-section-title">Sayaç Bazlı Fatura ve Karşılaştırma</h3>
          <div class="table-wrap" style="margin-bottom: 18px;">
            <table>
              <thead>
                <tr>
                  <th>Dönem / Mevsim</th>
                  <th>Okul / Sayaç</th>
                  <th>Tür</th>
                  <th class="num">Tüketim</th>
                  <th class="num">Tutar</th>
                  <th class="num">Birim Fiyat</th>
                  <th>Sayaç Karşılaştırması (Önceki Ay / Geçen Yıl / Mevsim Ort.)</th>
                  <th aria-label="İşlemler"></th>
                </tr>
              </thead>
              <tbody id="billRows"></tbody>
            </table>
          </div>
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
            <label id="studentSchoolFieldWrap" hidden>
              Okul / Şube
              <select id="studentSchool">
                <option value="1">Okul 1</option>
                <option value="2">Okul 2</option>
              </select>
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
            <label class="toggle" style="align-self: end; min-height: 34px;">
              <input type="checkbox" id="studentIsVinov" />
              <span>Vinovlu öğrenci</span>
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

    <dialog id="meterModal">
      <form method="dialog" class="modal-card compact" id="meterForm">
        <div class="modal-header">
          <div>
            <h2 id="meterModalTitle">Sayaç / Abonelik ekle</h2>
            <p>Aynı okulda birden fazla elektrik, su veya doğalgaz sayacı tanımlayabilirsiniz.</p>
          </div>
          <button class="icon-button" type="button" id="closeMeterModal" aria-label="Kapat">&times;</button>
        </div>

        <input type="hidden" id="meterId" />
        <label>
          Okul / Şube
          <select id="meterSchool" required></select>
        </label>
        <label>
          Fatura türü
          <select id="meterType" required>
            <option value="electricity">Elektrik (kWh)</option>
            <option value="water">Su (m³)</option>
            <option value="gas">Doğalgaz (m³)</option>
          </select>
        </label>
        <label>
          Sayaç / Abonelik adı
          <input id="meterLabel" required placeholder="Örn: Ana Bina Kombi, Bahçe Su" autocomplete="off" />
        </label>
        <label>
          Abone no (isteğe bağlı)
          <input id="meterSubscriberNo" placeholder="Örn: 123456789" autocomplete="off" />
        </label>

        <div class="modal-actions">
          <button class="danger-button" type="button" id="deleteMeterBtn" hidden>Sayacı sil</button>
          <div>
            <button class="ghost-button" type="button" id="cancelMeterBtn">Vazgeç</button>
            <button class="primary-button" type="submit">Kaydet</button>
          </div>
        </div>
      </form>
    </dialog>

    <dialog id="billModal">
      <form method="dialog" class="modal-card compact" id="billForm">
        <div class="modal-header">
          <div>
            <h2 id="billModalTitle">Fatura ekle</h2>
            <p>Dönem ayına göre yaz/kış mevsimi otomatik atanır, birim fiyat hesaplanır.</p>
          </div>
          <button class="icon-button" type="button" id="closeBillModal" aria-label="Kapat">&times;</button>
        </div>

        <input type="hidden" id="billId" />
        <label>
          Sayaç / Abonelik
          <select id="billMeterId" required></select>
        </label>
        <div class="form-grid">
          <label>
            Yıl
            <input id="billYear" type="number" min="2020" max="2100" required />
          </label>
          <label>
            Ay
            <select id="billMonth" required></select>
          </label>
        </div>
        <div class="form-grid">
          <label>
            <span id="billConsumptionLabel">Tüketim (kWh / m³)</span>
            <input id="billConsumption" type="number" step="0.01" min="0" required placeholder="0" />
          </label>
          <label>
            Fatura tutarı (₺)
            <div class="input-affix">
              <input id="billAmount" required type="text" inputmode="decimal" data-money placeholder="0" />
              <span>₺</span>
            </div>
          </label>
        </div>
        <label>
          Not (isteğe bağlı)
          <input id="billNote" placeholder="Örn: Kombi bakımı sonrası, soğuk hava dalgası" autocomplete="off" />
        </label>

        <div class="modal-actions">
          <button class="danger-button" type="button" id="deleteBillBtn" hidden>Faturayı sil</button>
          <div>
            <button class="ghost-button" type="button" id="cancelBillBtn">Vazgeç</button>
            <button class="primary-button" type="submit">Kaydet</button>
          </div>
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
    <script>
      (function () {
        if (!window.ExcelJS?.Workbook) return;

        function parseMonthLabelKey(label) {
          const months = [
            "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran",
            "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık",
          ];
          const parts = String(label || "").trim().split(/\s+/);
          const year = Number(parts[parts.length - 1]);
          const monthName = parts.slice(0, -1).join(" ");
          const monthIdx = months.findIndex((m) => m.toLocaleLowerCase("tr-TR") === monthName.toLocaleLowerCase("tr-TR"));
          if (!Number.isFinite(year) || monthIdx < 0) return null;
          return { year, monthIdx, key: year * 12 + monthIdx };
        }

        function parseMoneyText(text) {
          const normalized = String(text || "")
            .replace(/[^\d.,-]/g, "")
            .replace(/\.(?=\d{3}(?:\D|$))/g, "")
            .replace(",", ".");
          const num = Number(normalized);
          return Number.isFinite(num) ? num : 0;
        }

        function collectReportBlocksFromDom() {
          const blocks = [...document.querySelectorAll("#pgMonthlyReportBlocks .pg-month-block")];
          const usdRates = JSON.parse(localStorage.getItem("ulc_monthly_usd_rates_v1") || "{}") || {};
          const now = new Date();
          const nowKey = now.getFullYear() * 12 + now.getMonth();
          const currentRate = Number(usdRates[String(nowKey)] || 0) || null;

          return blocks.map((block) => {
            const titleText = block.querySelector(".pg-month-block-title")?.textContent?.trim() || "Aylık Rapor";
            const monthLabel = titleText.includes(" - ") ? titleText.split(" - ").slice(1).join(" - ").trim() : titleText;
            const parsedKey = parseMonthLabelKey(monthLabel);
            const collectedText = block.querySelector(".pg-month-collected-tag")?.textContent || "";
            const remainingText = block.querySelector(".pg-month-remaining-tag")?.textContent || "";
            const collected = parseMoneyText(collectedText.split(":").slice(1).join(":"));
            const remaining = parseMoneyText(remainingText.split(":").slice(1).join(":"));

            let rateText = block.querySelector(".pg-month-rate-tag")?.textContent?.trim() || "";
            if (parsedKey && Number(usdRates[String(parsedKey.key)]) > 0) {
              const mRate = Number(usdRates[String(parsedKey.key)]);
              if (currentRate && currentRate > 0) {
                const pct = ((currentRate - mRate) / mRate) * 100;
                rateText = `Kur: ${mRate.toFixed(2)} ₺ → ${currentRate.toFixed(2)} ₺ (${pct >= 0 ? "+" : ""}${pct.toFixed(1)}%)`;
              } else {
                rateText = `Ay Kuru: ${mRate.toFixed(2)} ₺`;
              }
            }

            const rows = [...block.querySelectorAll("tbody tr")].map((tr) => {
              const cells = [...tr.querySelectorAll("td")];
              if (cells.length < 6) return null;
              return {
                studentName: cells[0].textContent.trim(),
                typeLabel: cells[1].textContent.trim(),
                amount: parseMoneyText(cells[2].textContent),
                paid: parseMoneyText(cells[3].textContent),
                remaining: parseMoneyText(cells[4].textContent),
                statusText: cells[5].textContent.trim(),
                statusClass: cells[5].className || "",
              };
            }).filter(Boolean);

            return {
              titleText,
              monthLabel,
              collected,
              remaining,
              rateText,
              rows,
            };
          });
        }

        async function downloadStyledMonthlyReportXlsx() {
          const blocks = collectReportBlocksFromDom();
          if (!blocks.length) return;

          const wb = new window.ExcelJS.Workbook();
          wb.creator = "Tahsilat Yönetimi";
          wb.created = new Date();

          const ws = wb.addWorksheet("Aylık Finansal Rapor", {
            pageSetup: { paperSize: 9, orientation: "landscape", fitToPage: true, fitToWidth: 1, fitToHeight: 0 },
          });

          ws.columns = [
            { key: "student", width: 28 },
            { key: "type", width: 14 },
            { key: "amount", width: 16 },
            { key: "paid", width: 16 },
            { key: "remaining", width: 16 },
            { key: "status", width: 24 },
          ];

          const filterSelect = document.querySelector("#pgReportFilter");
          const filterLabel = filterSelect?.selectedOptions?.[0]?.textContent?.trim() || "Tüm aylar";
          const todayLabel = new Date().toLocaleDateString("tr-TR");

          const titleRow = ws.addRow(["Aylık Finansal ve Tahsilat Raporu", "", "", "", "", `Tarih: ${todayLabel}`]);
          ws.mergeCells(titleRow.number, 1, titleRow.number, 4);
          ws.mergeCells(titleRow.number, 5, titleRow.number, 6);
          titleRow.font = { name: "Aptos", bold: true, size: 14, color: { argb: "FF1B365D" } };
          titleRow.getCell(6).alignment = { horizontal: "right", vertical: "middle" };
          titleRow.height = 24;

          const subRow = ws.addRow([`Filtre: ${filterLabel}`, "", "", "", "", `Ay Sayısı: ${blocks.length}`]);
          ws.mergeCells(subRow.number, 1, subRow.number, 4);
          ws.mergeCells(subRow.number, 5, subRow.number, 6);
          subRow.font = { name: "Aptos", italic: true, size: 10, color: { argb: "FF475569" } };
          subRow.getCell(6).alignment = { horizontal: "right", vertical: "middle" };
          ws.addRow([]);

          for (const b of blocks) {
            const secRow = ws.addRow([
              b.titleText,
              "",
              `Ay Tahsilatı: ${b.collected.toLocaleString("tr-TR")} ₺`,
              `Kalan Borç: ${b.remaining.toLocaleString("tr-TR")} ₺`,
              b.rateText,
              "",
            ]);
            ws.mergeCells(secRow.number, 1, secRow.number, 2);
            ws.mergeCells(secRow.number, 5, secRow.number, 6);
            secRow.font = { name: "Aptos", bold: true, size: 10.5, color: { argb: "FF0F172A" } };
            secRow.getCell(1).fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFE2E8F0" } };
            secRow.getCell(3).alignment = { horizontal: "center", vertical: "middle" };
            secRow.getCell(3).font = { name: "Aptos", bold: true, size: 10, color: { argb: "FF15803D" } };
            secRow.getCell(3).fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFDCFCE7" } };
            secRow.getCell(4).alignment = { horizontal: "center", vertical: "middle" };
            secRow.getCell(4).font = { name: "Aptos", bold: true, size: 10, color: { argb: "FFB91C1C" } };
            secRow.getCell(4).fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFFEE2E2" } };
            secRow.getCell(5).alignment = { horizontal: "center", vertical: "middle" };
            secRow.getCell(5).font = { name: "Aptos", bold: true, size: 10, color: { argb: "FF1E3A8A" } };
            secRow.getCell(5).fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFDBEAFE" } };
            secRow.height = 22;

            const hdrRow = ws.addRow(["ÖĞRENCİ", "TÜR", "TAKSİT", "ÖDENEN", "KALAN", "DURUM"]);
            hdrRow.font = { name: "Aptos", bold: true, size: 10, color: { argb: "FFFFFFFF" } };
            hdrRow.height = 20;
            hdrRow.eachCell((cell, colNumber) => {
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

            for (const r of b.rows) {
              const dr = ws.addRow([r.studentName, r.typeLabel, r.amount, r.paid, r.remaining, r.statusText]);
              dr.font = { name: "Aptos", size: 10, color: { argb: "FF0F172A" } };
              dr.height = 19;

              [3, 4, 5].forEach((cIdx) => {
                dr.getCell(cIdx).numFmt = '#,##0" ₺"';
                dr.getCell(cIdx).alignment = { horizontal: "right", vertical: "middle" };
              });
              dr.getCell(5).font = { name: "Aptos", bold: true, size: 10, color: { argb: "FF0F172A" } };

              const stCell = dr.getCell(6);
              stCell.alignment = { horizontal: "center", vertical: "middle" };
              stCell.font = { name: "Aptos", bold: true, size: 10 };
              if (r.statusClass.includes("overdue")) {
                stCell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFF8D7DA" } };
                stCell.font.color = { argb: "FF842029" };
              } else if (r.statusClass.includes("open")) {
                stCell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFFFF3CD" } };
                stCell.font.color = { argb: "FF664D03" };
              } else {
                stCell.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFD1E7DD" } };
                stCell.font.color = { argb: "FF0F5132" };
              }

              dr.eachCell((cell) => {
                cell.border = {
                  top: { style: "thin", color: { argb: "FFCBD5E1" } },
                  bottom: { style: "thin", color: { argb: "FFCBD5E1" } },
                  left: { style: "thin", color: { argb: "FFCBD5E1" } },
                  right: { style: "thin", color: { argb: "FFCBD5E1" } },
                };
              });
            }

            const sumAmt = b.rows.reduce((s, r) => s + r.amount, 0);
            const sumPaid = b.rows.reduce((s, r) => s + r.paid, 0);
            const sumRem = b.rows.reduce((s, r) => s + r.remaining, 0);

            const totRow = ws.addRow([`Toplam (${b.rows.length} taksit)`, "", sumAmt, sumPaid, sumRem, ""]);
            ws.mergeCells(totRow.number, 1, totRow.number, 2);
            totRow.font = { name: "Aptos", bold: true, size: 10, color: { argb: "FF0F172A" } };
            totRow.height = 20;
            [3, 4, 5].forEach((cIdx) => {
              totRow.getCell(cIdx).numFmt = '#,##0" ₺"';
              totRow.getCell(cIdx).alignment = { horizontal: "right", vertical: "middle" };
            });
            totRow.eachCell((cell) => {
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

          const buffer = await wb.xlsx.writeBuffer();
          const blob = new Blob([buffer], {
            type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
          });
          const url = URL.createObjectURL(blob);
          const link = document.createElement("a");
          link.href = url;
          link.download = `aylik-finansal-rapor-${new Date().toISOString().slice(0, 10)}.xlsx`;
          document.body.appendChild(link);
          link.click();
          link.remove();
          setTimeout(() => URL.revokeObjectURL(url), 1000);
        }

        document.addEventListener("click", (event) => {
          const excelBtn = event.target.closest("#pgReportExcelBtn");
          if (!excelBtn) return;
          if (document.querySelectorAll("#pgMonthlyReportBlocks .pg-month-block").length) {
            event.preventDefault();
            event.stopImmediatePropagation();
            downloadStyledMonthlyReportXlsx();
          }
        }, true);
      })();
    </script>
  </body>
</html>
