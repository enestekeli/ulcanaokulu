# Tutar girişi ve tahsilat düzeltme

- Öğrenci toplamı, kırtasiye, taksit, tek/toplu tahsilat ve düzeltme alanları `95.560`, `96.000` veya düz rakam kabul eder. Alandan çıkıldığında binlik ayraç gösterilir. Veritabanındaki mevcut tam TL hassasiyeti korunur; eksik gruplama (`95.6`) ve kuruş reddedilir.
- Yöneticiler Makbuzlar ve Günlük Tahsilat ekranlarından tahsilat silebilir veya tutar, yöntem ve notu düzeltebilir.
- Silme eski makbuzu iptal eder; kalan borç ve günlük toplamlar güncellenir. Düzeltme eski makbuzu iptal edip aynı tarihte yeni numaralı makbuz oluşturur. Önceden dışa aktarılmış PDF/Word dosyaları değişmez; yeni makbuz yeniden indirilebilir.
- Kapalı gün yeniden açılmadan işlem yapılamaz. Eşzamanlı değişiklikte eski düzenleme reddedilir. Düzeltmenin herhangi bir adımı başarısızsa eski ödeme korunur.

## Kurulum

Canlı veritabanında mevcut `GUN_KAPATMA.sql` sonrasında `TAHSILAT_DUZELTME.sql` uygulanmalı, ardından güncellenen uygulama dağıtılmalıdır. Bu çalışma sırasında canlı veritabanına uygulanmadı ve yeni EXE oluşturulmadı.

## Doğrulama

Çekirdek, depo, eşleyici ve Excel testleri; ayrıca gömülü PostgreSQL testinde düzeltme, silme, geri alma, eski sürüm, kapalı gün, personel yetkisi ve okullar arası erişim kontrolleri doğrulandı. Gerçek kullanıcı oturumuyla görsel uçtan uca kontrol yapılmadı.
