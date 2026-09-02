# Test Plani

Gercek kullanima vermeden once su senaryolari 5-10 ornek ogrenciyle deneyin.

1. Ogrenci ekleme
   - Ogrenci adi, anne/baba telefonlari, toplam tutar, ilk ay ve taksit sayisi girilir.
   - Taksit plani dogru ay araliginda olusur.

0. Mock veri
   - `Veri > Mock veri yukle` secilir.
   - Uygulama 3 ogrenci ve 1 makbuz olusturur.
   - Bu veriler test icindir; gercek veri varsa once yedek alinmalidir.

2. Tek taksit odeme
   - Ogrenci listesinden `Odeme al` secilir.
   - Tutar kaydedilir.
   - PDF makbuz adi `isim-soyisim-ay-yil.pdf` formatinda gelir.

3. Toplu odeme
   - `Toplu odeme` acilir.
   - Bir ogrenci secilir ve birden fazla taksite yetecek tutar girilir.
   - Tutar en eski acik taksitten baslayarak dagilir.
   - Tek makbuzda dagitilan aylar satir satir gorunur.

4. Filtreler
   - Ogrenci listesinde `Tumu`, `Gecikenler`, `Borcu kalanlar`, `Tamamlananlar` secilir.
   - Liste yalnizca ilgili kayitlari gosterir.

5. Yedekleme
   - `Veri > Yedek al` ile manuel yedek olusturulur.
   - `Veri > Yedekten yukle` ile geri yukleme denenir.
   - `Veri > Otomatik yedek klasoru` klasoru acar.

6. Gecikme kurali
   - Vade ayi devam ederken taksit `Acik` kalir.
   - Vade ayi bittikten sonra odeme yoksa `Gecikti` olur.

7. Dagitim
   - Musteriye sadece `Tahsilat-Yonetimi-Portable.exe` gonderilir.
   - Windows uyarisinda `Ek bilgi > Yine de calistir` akisi denenir.
