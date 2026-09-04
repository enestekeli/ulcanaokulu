# Yedekleme ve Geri Yukleme

Supabase Free planda otomatik yedek yok. Bu depo kendi yedegini kendisi aliyor:
haftalik `pg_dump` -> ozel depoya commit. Geri yukleme de tek tik.

## Kurulum (bir kez)

1. Supabase panelinde **Project Settings > Database** altindan baglanti dizesini kopyalayin:

   ```
   postgresql://postgres:[SIFRE]@db.[ref].supabase.co:5432/postgres
   ```

   Dogrudan baglanti calismazsa ayni sayfadaki **Session pooler** dizesini kullanin.

2. GitHub'da **Settings > Secrets and variables > Actions > New repository secret**:

   | Ad | Deger |
   |---|---|
   | `SUPABASE_DB_URL` | yukaridaki baglanti dizesi |

3. **Actions** sekmesinden `DB yedek` is akisini bir kez elle calistirip dogrulayin.

## Haftalik yedek

`.github/workflows/db-backup.yml` her pazar 02:00 UTC (TR 05:00) calisir.
Actions sekmesinden **Run workflow** ile istediginiz zaman da tetikleyebilirsiniz.

Yedek `backups/db-YYYY-MM-DD.sql` olarak commit edilir. Dosya supheli derecede
kucukse veya icinde hic tablo tanimi yoksa is akisi hata verir ve commit etmez —
yani bozuk bir yedek saglam olanin uzerine yazmaz.

## Geri yukleme (tek tik)

**Actions > DB geri yukle > Run workflow**

| Alan | Aciklama |
|---|---|
| `backup_file` | Ornek: `db-2026-09-04.sql`. Bos birakirsaniz en yeni yedek kullanilir. |
| `confirm` | Tam olarak `GERI YUKLE` yazilmali. Yanlis yazarsaniz is akisi durur. |

Geri yukleme baslamadan once **mevcut halin yedegi alinir** ve calismanin
`geri-yukleme-oncesi` artifact'ina konur (30 gun saklanir). Yanlis yedegi
yuklediyseniz oradan geri donebilirsiniz.

## Yedekte olmayanlar

- **Kullanici hesaplari** (`auth.users`). Parola ozetleri depoya girmesin diye bilerek
  disarida birakildi. Yeni bir projeye gecerken 3-5 kullaniciyi elle acmak yeterli.
- `storage` semasi ve yuklenen dosyalar. Su an kullanilmiyor; kullanilmaya baslanirsa
  bu dosya guncellenmeli.

## Dikkat edilecekler

- **Depo ozel kalmali.** Yedekler ogrenci ve veli kisisel verisi iceriyor.
- GitHub, uzun sure hareketsiz kalan depolarda zamanlanmis is akislarini devre disi
  birakabiliyor. Haftalik commit bunu besliyor ama Actions sekmesine ara ara bakin.
- `pg_dump` surumu sunucudan eski olamaz. Is akisi `postgresql-client-17` kuruyor;
  Supabase daha yeni bir surume gecerse bu numarayi guncelleyin.
