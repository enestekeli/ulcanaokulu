# Canli DB ve Yetki Plani

Bu dosya guncel durumu anlatir. Ilk taslaktan sapilan yerler ve sapma gerekceleri
asagida isaretlidir; karar yeniden tartisilacaksa gerekceyi okumadan degistirmeyin.

**Durum:** sema, veri katmani, yedekleme ve giris kapisi hazir ve testli.
Kalan tek is `SupabaseStore` (ag katmani), o da canli proje bekliyor.

## Kararlar

| Konu | Karar | Gerekce |
|---|---|---|
| Veritabani | Supabase Free (PostgreSQL) | Kendi kullanimimiz, ucretsiz yeterli |
| Bolge | Frankfurt | Turkiye'ye en yakin, sonradan degistirilemez |
| Auth | Supabase Auth | Hazir geliyor; kendi backend'imizi yazmaktan kacindik |
| Uyuma | Dogal kullanim + harici ping (hata bildirimli) | Donem icinde zaten uyumaz; risk yalnizca tatil |
| Yedek | `pg_dump` -> ozel GitHub deposu | Free planda otomatik yedek yok, kendi yedegimizi aliyoruz |
| Lokal onbellek | Yok, canli DB tek kaynak | Kill switch'in gercekten kesmesi icin |
| Tasima | Gerekmiyor | Test asamasindaki veri lokal ve atilabilir |

Supabase projesi acilirken: **signup kapatilmali.** Anon key exe'de olacak;
signup acik kalirsa exe'yi eline geciren herkes kendine hesap acar. Kullanicilar
panelden elle eklenir, varsayilan rol `personel`, admin elle verilir.

## Roller

`admin` ogrenci ekler/duzenler/arsivler, odeme alir, odeme iptal eder, kullanici
yonetir, kill switch'i cevirir. `personel` ogrenci listesini gorur ve odeme alir;
ogrenci yazamaz, odeme iptal edemez.

## Tablolar

```text
profiles         auth kullanicisi -> rol, aktiflik
students         ogrenci + egitim/kirtasiye ucreti (silme yok, archived_at)
installments     taksitler (tutar; odenen SAKLANMAZ)
payments         para kaydi + makbuz numarasi + odemeyi alan
payment_lines    odemenin taksitlere dagilimi (makbuz satirlari)
receipt_counters yila gore makbuz sayaci
app_control      kill switch (tek satir)
settings         anahtar/deger ayarlar
```

Gorunum: `installment_state` — taksit + `paid_amount` + `remaining`.
`security_invoker` acik, yoksa gorunum alttaki tablolarin RLS'ini bypass ederdi.

### Ilk taslaktan sapmalar

**`receipts` ayri tablo degil.** Her odeme bire bir bir makbuz uretiyor, bu yuzden
makbuz numarasi `payments` uzerinde. Iki tablo olsaydi "makbuzsuz odeme" ve
"odemesiz makbuz" diye bir hata sinifi dogardi.

**Odenen tutar saklanmiyor.** `payment_lines`'tan turetiliyor. Iki ayri yerde
tutulan ayni sayi er gec birbirini tutmaz.

**Kimlikler UUID.** Uygulama `uid()` ile UUID uretiyor; `ins_1234_abc` bicimi
`uuid` sutununa yazilamazdi.

## Is fonksiyonlari

**`next_receipt_number()`** — sayac tablosuyla atomik. Istemcide `max + 1`
hesaplanirsa iki kullanici ayni numarayi uretir; mali belgede kabul edilemez.

**`record_payment(student, method, note, lines, rebalance)`** — odeme ve taksit
yeniden dagitimi tek transaction. Dagitim hesabi `app-core.js`'te (testli) kalir,
fonksiyon yalnizca dogrulayip yazar; mantik SQL'de tekrarlanmaz.

> **Sira onemli:** once yeniden dagitim uygulanir, sonra dogrulanir. Uygulama tek
> bir taksite o taksitin tutarindan fazlasini yazabiliyor (taksit buyur, kalan
> aylar bolunur). Dogrulama once yapilirsa bu mesru odeme reddediliyordu.

Tek degismez kural: **odenen tutar taksit tutarini asamaz.** "Taksitler toplami =
egitim ucreti" kurali konulamaz, cunku taksit duzenleyici farkli toplama izin
veriyor (yalnizca uyari gosteriyor, engellemiyor).

**`void_payment(id, reason)`** — silme yok, iptal var. Makbuz numarasi kayitli
kalir. Iptal sonrasi odenen tutarlar kendiliginden duser; taksit tutarlari geri
hesaplanmaz, gerekiyorsa plan elle duzeltilir.

## Guvenlik

`anon` rolune **sifir yetki**. Anon key exe'de olacak ama giris yapmadan tek satir
veri gelmiyor. Proje acilirken "Automatically expose new tables" kapali olmali;
yetkiler `grant` ile acik acik veriliyor, RLS ikinci katman.

`payments` tablosuna dogrudan yazma politikasi yok. Tek yol `record_payment`.

## Kill switch ve kullanici kapatma

```sql
update public.app_control set db_enabled = false where id = 1;   -- kapat
update public.profiles set active = false where id = '...';      -- tek kullanici
```

**Sebep kullaniciya soylenmez.** Uc engel de ayni ekrani gosterir, ayirt edici tek
sey kod:

```text
Baglanti yok · Kod 1   aga/sunucuya ulasilamiyor
Baglanti yok · Kod 2   sistem kapali
Baglanti yok · Kod 3   kullanici pasif
```

Ofis kodu telefonda okur, yonetici sebebi anlar; ekrandaki kisi anlamaz.
Bu yuzden `app_control` kapaliyken de **okunabilir** kalmali — uygulamanin hangi
kodu gosterecegini bilmesi gerekiyor. (Ilk taslakta ekranda "Sistem yonetici
tarafindan kapatildi" yaziyordu; kilitlenen kisiye durumu birebir anlatiyordu.)

## Uygulama katmanlari

```text
app-core.js     saf hesap: taksit uretimi, dagitim, durum, Excel dogrulama
data-mapper.js  DB satiri <-> uygulama nesnesi
data-store.js   tek veri kapisi (LocalStore | SupabaseStore)
app.js          arayuz; localStorage veya Supabase bilmiyor
```

`app.js` her yazmadan sonra `apply()` ile ekrandaki kopyayi depodan tazeliyor;
ekran ile depo ayrisamiyor.

## Kalan is

`SupabaseStore` — `data-store.js`'teki arayuzu uygulayacak:
`getSession`, `signIn`, `load`, `saveStudents`, `saveStudent`, `removeStudent`,
`addStudents`, `replaceAll`, `recordPayment`, `snapshot`.

Eslesme hazir ve testli; kalan yalnizca `supabase-js` cagrilari ve oturum yonetimi.
`app.js`'e dokunulmayacak.

## Kurulum sirasi

1. Supabase projesi (Frankfurt, Free), signup kapali
2. `CANLI_DB_SEMA.sql` SQL Editor'de calistirilir
3. Kullanici eklenir, `profiles.role = 'admin'` yapilir
4. `SUPABASE_DB_URL` GitHub Secrets'a eklenir, `DB yedek` bir kez elle calistirilir
5. Harici ping kurulur (cron-job.org, hata bildirimi acik)
6. `SupabaseStore` yazilir ve baglanir
7. Yeni portable exe alinir

## Testler

```bash
npm test        # 47 JS testi (cekirdek, depo, eslesme)
npm run test:db # 38 SQL testi (mantik, guvenlik, uctan uca) - Docker gerekir
```

`tests/db/04-roundtrip.js` en degerli olani: uygulama nesnesi -> gercek Postgres ->
`record_payment` -> geri okuma -> uygulama nesnesi zinciri, sonuc LocalStore ile
karsilastiriliyor. Sutun adi ve RPC imza hatalari ancak burada yakalanir.

## Ucretliye gecis

Free planin gercek siniri boyut degil (bu veri 500 MB'a asla yaklasmaz):

- **Duraklama** — bir haftalik hareketsizlikte proje duruyor, elle kaldirmak gerekiyor
- **Yedekleme** — otomatik yedek yok; bu yuzden kendi yedegimizi aliyoruz

Yedekleme disiplini agir gelmeye baslarsa Pro (~$25/ay) dusunulur.
