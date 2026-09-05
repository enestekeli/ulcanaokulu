# 1.5.0 - Gun Kapatma

## Davranis

- Gunluk Tahsilat ekraninda admin icin `Gunu kapat` ve `Yeniden ac` aksiyonlari eklendi.
- Kapanan tarihe yeni odeme eklenemez, mevcut odeme iptal edilemez veya degistirilemez. Duzeltme gerekiyorsa admin once gunu yeniden acar.
- Personel kapanis yapamaz ve yeniden acamaz; kapali gunleri raporda gorebilir.
- Gun kapanis durumu canli senkronla diger bilgisayarlara gider. Acik odeme pencereleri de kapali gun uyarisi alir ve kaydetme engellenir.

## Guvenlik

- Gun kilidi arayuzle sinirli degildir; `record_payment_once`, `void_payment`, `payments` ve `payment_lines` seviyesinde DB tarafinda da kontrol edilir.
- Ayni okul ve tarih icin advisory lock kullanilir. Kapanis ve odeme ayni anda gelirse biri bitmeden digeri yazamaz.
- `day_closures` tablosu RLS ile korunur. Client dogrudan yazamaz; sadece admin RPC uzerinden degistirebilir.

## Dagitim

Yeni DB kurulumu sirasi: CANLI_DB_SEMA.sql, OKUL_MIGRASYONU.sql, CANLI_IYILESTIRME.sql, GUN_KAPATMA.sql.

# 1.4.0 - Toplu Aktarim, Canli Senkron ve Guvenlik

## Davranis

- Excel dosyasi ayri worker'da okunur. En fazla 20 MB / 2.000 ogrenci kabul edilir; okuma 30 saniyeyle sinirlidir.
- Ogrenciler ve taksitleri iki toplu INSERT iceren tek RPC/transaction ile kaydedilir. Bir satir hataliysa tum aktarim geri alinir.
- Ag cevabi kaybolursa ayni islem anahtari tekrar kullanilir. Excel aktarimi ve odeme icin tekrar istek ikinci kayit olusturmaz. Anahtar istemcide yalnizca acik oturumun bellegindedir.
- Ekranda okuma, kaydetme ve yenileme durumu gorunur; yazma surerken ikinci kaydetme engellenir. Mevcut ad/veli telefonu eslesmelerinde mukerrer kayit uyarisi verilir.
- Tek bir tutarli DB goruntusu JSON olarak gelir; REST satir limiti nedeniyle eksik taksit/odeme olusmaz.
- Realtime bildirimiyle yenilenir. Bildirim aksarsa 3 saniyelik kontrol kullanilir; surum degismediyse kayitlar indirilmez veya tablolar yeniden cizilmez.
- Yalnizca aktif gorunum cizilir. Duzenleme taslagi yenilemede korunur; baska bilgisayarda degismis ogrenciyi eski planla kaydetme DB tarafinda reddedilir.
- Baglanti veya yetki kaybinda acik pencereler kapanir ve ekrandaki/bellekteki veri temizlenir. Baglanti hatasi sonrasi otomatik yeniden deneme vardir.

## Guvenlik

- Kullanici tarafindan verilen metadata ile admin rolu atanamaz. Rol ve okul atamasi DB yoneticisindedir.
- Okullar arasi profil okuma, odeme ve odeme iptali denetlenir. Anon rolunun PUBLIC'ten miras aldigi fonksiyon calistirma yetkileri kaldirildi.
- Kill yalnizca kapatir; tekrar acma sadece DB'den yapilir. Acik form varken de erisim kontrolu surer.
- Yeni makbuz numaralari okul kodu tasir; iki okul ayni makbuz numarasini uretemez. Eski makbuzlar degismez.
- Taksit/egitim/kirtasiye toplamlari ve odenmis alt sinirlar DB'de dogrulanir.
- Electron 44.2.0, sandbox, context isolation, izin/pencere engelleri, IPC kaynak kontrolu ve CSP kullanilir. PDF pencerelerinde JavaScript kapalidir.
- Canli DB'ye JSON/test verisiyle toplu geri yazma kapatildi. Yerel otomatik veri yedegi IPC'si kaldirildi. Kullanici tarafindan baslatilan disa aktarmalar korunur.
- CSV formulu olarak yorumlanabilecek metin hucreleri etkisizlestirilir.
- DB yedegi hem public hem app_private semasini ve erisim yetkilerini kapsar.

## Dagitim

1. Mevcut DB yedegini alin.
2. Okul migrasyonu uygulanmis DB'de CANLI_IYILESTIRME.sql calistirilir. Bu guncellemede canli DB'ye uygulandi.
3. Tum bilgisayarlarda 1.4.0 EXE kullanilmalidir. Eski odeme RPC'sinin istemciden dogrudan cagrilmasi kapatildi.

Yeni DB kurulumu sirasi: CANLI_DB_SEMA.sql, OKUL_MIGRASYONU.sql, CANLI_IYILESTIRME.sql.

## Dogrulama

- `npm test`: mevcut hesaplama testleri, canli depo regresyonlari ve gercek XLSX worker okuma.
- `npm run test:db:embedded`: izole PostgreSQL motorunda 101 ogrenci / 1.313 taksit, rollback, tekrar istek, eski duzenleme, okul izolasyonu, personel yetkisi ve kill.
- `npm audit`: guncelleme sonrasi bildirilen acik yok.
- Canli DB toplam 86 ogrenci / 923 taksit / 2 odeme korundu. Aktif listede 71 ogrenci / 771 taksit var; fark arsivlenen kayitlar.
- Iki bagimsiz canli oturumda gercek Realtime bildirimi alindi. Testte yaklasik 443 ms; bu sure ag ve sunucu kosullarina gore degisir.
- Electron/Playwright ile giris, tum gorunumler, taslagin korunmasi, sandbox ve cikista bellekteki verinin temizlenmesi dogrulandi.
- Paketlenmis uygulamada 101 satirlik XLSX worker okuma, PDF kaydetme ve acik form sirasinda erisim kaybi testleri gecti.
- Teslim edilen portable EXE'de giris ekrani bu bilgisayarda yaklasik 5,4 saniyede acildi; canli giris ve cikis dogrulandi. Diger bilgisayarlarin disk/antivirus kosullari farkli olabilir.

Basvurular: [Supabase fonksiyonlari](https://supabase.com/docs/guides/database/functions), [Realtime](https://supabase.com/docs/guides/realtime/postgres-changes), [Electron guvenligi](https://www.electronjs.org/docs/latest/tutorial/security).
