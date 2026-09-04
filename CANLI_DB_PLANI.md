# Canli DB ve Yetki Plani

## Karar

Uygulama Electron olarak kalacak. Canli veri tarafi icin Supabase kullanilacak. Supabase'in icinde PostgreSQL oldugu icin secilen asil veritabani PostgreSQL olacak.

Bu karar mevcut exe dagitimini bozmadan admin/personel girisi, canli DB, yetki kontrolu ve uzaktan erisim kapatma ihtiyacini karsilar.

## Temel Mimari

```text
Electron exe
  -> Supabase Auth ile kullanici girisi
  -> Supabase PostgreSQL
  -> RLS policy / DB fonksiyonlari
  -> ogrenci, taksit, odeme, fis ve rapor verileri
```

Exe icine veritabani sifresi gomulmeyecek. Kullanici sadece kendi kullanici adi ve sifresiyle giris yapacak. Yetki kontrolu uygulama arayuzunde degil, veritabani tarafinda zorunlu olacak.

## Roller

Ilk etapta iki rol yeterli:

```text
admin
personel
```

Admin:
- Ogrenci ekler, duzenler, siler.
- Odeme alir.
- Gunluk tahsilat ve genel raporlari alir.
- Kullanici aktif/pasif yapabilir.
- Sistem kill switch durumunu DB panelinden yonetebilir.

Personel:
- Ogrenci listesi gorur.
- Odeme alir.
- Fis/PDF/Excel ciktilarini yetkisi dahilinde alir.
- Kritik ayarlari ve kullanici yonetimini yapamaz.

## Ana Tablolar

```text
profiles
students
installments
payments
receipts
app_control
settings
```

`profiles`:
- Supabase Auth kullanicisini uygulama rolune baglar.
- `role` alaninda `admin` veya `personel` tutulur.
- `active` alaninda kullanicinin aktif olup olmadigi tutulur.

`students`:
- Ogrenci temel bilgileri.
- Egitim ucreti.
- Kirtasiye ucreti.
- Kayit bilgileri.

`installments`:
- Egitim taksitleri.
- Kirtasiye taksiti.
- Taksit ay/yil, tutar, odenen, kalan ve tip bilgisi.

`payments`:
- Alinan odeme kayitlari.
- Odeme tipi: egitim veya kirtasiye.
- Odeme yontemi: nakit, EFT, kart vb.
- Odeme alan kullanici.

`receipts`:
- Fis/print/PDF icin odeme satirlari.
- Gunluk tahsilat raporlarina kaynak olur.

`app_control`:
- Sistemin uzaktan acik/kapali durumunu tutar.

## Kill Switch

Istenen sistem offline mod degil, uzaktan erisim kesme sistemidir.

DB tarafinda tek bir kontrol kaydi olacak:

```text
app_control.db_enabled = true
```

Bu deger `false` yapildiginda:
- Exe login olsa bile veri okuyamaz.
- Ogrenci listesi acilmaz.
- Odeme alinamaz.
- Rapor alinamaz.
- Program kopyalansa bile canli DB'den veri cekemez.

Sistem sadece DB tarafindan tekrar acilir:

```sql
update app_control
set db_enabled = true
where id = 1;
```

Kapatmak icin:

```sql
update app_control
set db_enabled = false
where id = 1;
```

Bu kontrol sadece uygulama kodunda yapilmayacak. PostgreSQL RLS policy veya security definer fonksiyonlariyla DB seviyesinde zorlanacak.

## Kullanici Bazli Kapatma

Komple sistemi kapatmaya ek olarak tek kullanici da pasife alinabilecek:

```text
profiles.active = false
```

Bu durumda sadece ilgili kullanici veri okuyamaz/yazamaz. Diger kullanicilar calismaya devam eder.

## Guvenlik Kurallari

- Exe icinde servis role key veya DB sifresi bulunmayacak.
- Personel sadece kendi yetkisi kadar veri okuyup yazacak.
- Admin islemleri role kontrolu ile sinirlanacak.
- Odeme kayitlarinda odemeyi alan kullanici tutulacak.
- Silme islemleri mumkunse hard delete yerine pasife alma olarak tasarlanacak.
- Kritik islemler icin `created_at`, `updated_at`, `created_by`, `updated_by` alanlari tutulacak.

## Electron Tarafi

Electron uygulamasina giris ekrani eklenecek:

```text
Kullanici adi / e-posta
Sifre
Giris yap
```

Giris basarili olunca:
- Kullanici profili cekilecek.
- `active` kontrol edilecek.
- `app_control.db_enabled` kontrol edilecek.
- Yetkiye gore arayuz acilacak.

DB kapaliysa kullaniciya net mesaj gosterilecek:

```text
Sistem yonetici tarafindan gecici olarak kapatildi.
```

## Veri Katmani

Mevcut uygulamadaki lokal veri mantigi canli DB'ye tasinirken veri islemleri tek katmanda toplanacak:

```text
dataStore
  auth
  students
  installments
  payments
  reports
```

Bu sayede arayuz kodu dogrudan Supabase sorgularina dagilmaz. Ileride API eklemek veya DB yapisini degistirmek daha kolay olur.

## Uygulama Sirasi

1. Supabase projesi acilir.
2. Auth aktif edilir.
3. PostgreSQL tabloları olusturulur.
4. `profiles` ve roller kurulur.
5. `app_control` kill switch tablosu eklenir.
6. RLS policy'leri yazilir.
7. Electron giris ekrani eklenir.
8. Mevcut ogrenci/taksit/odeme islemleri Supabase'e baglanir.
9. Rapor, PDF ve Excel ciktilari canli veriden calisir hale getirilir.
10. Admin/personel yetkileri test edilir.
11. Kill switch test edilir.
12. Yeni portable exe alinir.

## Gecis Notu

Baslangicta Supabase Free plan yeterli olur. Ucretliye gecis ogrenci sayisindan cok DB boyutu, backup ihtiyaci, production guvenilirligi ve performans ihtiyacina gore degerlendirilir.

Free plan sinirina yaklasmadan once DB boyutu duzenli kontrol edilmelidir. Pratik esik:

```text
300-400 MB database size -> Pro plana gecis planlanir
500 MB database size -> Free plan siniri
```
