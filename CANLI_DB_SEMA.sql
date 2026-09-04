-- =============================================================================
-- Tahsilat Yonetimi - Supabase / PostgreSQL semasi
--
-- Kullanim: Supabase panelinde SQL Editor'e bu dosyanin tamamini yapistirip
-- calistirin. Tekrar calistirilabilir sekilde yazilmistir.
--
-- Tasarim notlari:
--  * Tutarlar tam sayi ve TL. Uygulama kurus kullanmiyor.
--  * Odenen tutar SAKLANMIYOR, payment_lines'tan turetiliyor (installment_state
--    gorunumu). Iki ayri yerde tutulursa er gec birbirini tutmaz.
--  * receipts ayri tablo degil: her odeme bire bir bir makbuz uretiyor, bu yuzden
--    makbuz numarasi payments uzerinde duruyor. Plan dosyasindan bilerek ayrildik.
--  * Silme yok: ogrenci arsivlenir, odeme iptal edilir. Makbuz numarasi geri
--    kullanilmaz.
--  * anon rolune hicbir yetki verilmiyor. Anon key exe'de olacak ama giris
--    yapmadan tek satir veri gelmiyor.
-- =============================================================================

-- ---------------------------------------------------------------- yardimcilar

create or replace function public.touch_updated_at()
returns trigger language plpgsql as $fn$
begin
  new.updated_at := now();
  return new;
end $fn$;

-- ------------------------------------------------------------------ tablolar

-- Supabase Auth kullanicisini uygulama roluyle eslestirir.
create table if not exists public.profiles (
  id         uuid primary key references auth.users (id) on delete cascade,
  full_name  text,
  role       text not null default 'personel' check (role in ('admin', 'personel')),
  active     boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.students (
  id             uuid primary key default gen_random_uuid(),
  name           text not null check (length(btrim(name)) > 0),
  mother_name    text not null default '',
  mother_phone   text not null default '',
  father_name    text not null default '',
  father_phone   text not null default '',
  total_fee      integer not null default 0 check (total_fee >= 0),
  stationery_fee integer not null default 0 check (stationery_fee >= 0),
  start_month    smallint not null default 8 check (start_month between 0 and 11),
  archived_at    timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  created_by     uuid references auth.users (id),
  updated_by     uuid references auth.users (id)
);

create table if not exists public.installments (
  id          uuid primary key default gen_random_uuid(),
  student_id  uuid not null references public.students (id) on delete cascade,
  month_index smallint not null check (month_index between 0 and 11),
  due_year    smallint not null check (due_year between 2000 and 2100),
  amount      integer not null check (amount >= 0),
  type        text not null default 'tuition' check (type in ('tuition', 'stationery')),
  note        text not null default '',
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- Para kaydi. Ogrenci silinse bile odeme kaydi silinmesin diye restrict.
create table if not exists public.payments (
  id          uuid primary key default gen_random_uuid(),
  student_id  uuid not null references public.students (id) on delete restrict,
  receipt_no  text not null unique,
  amount      integer not null check (amount > 0),
  method      text not null check (method in ('Nakit', 'Havale/EFT', 'Kredi kartı')),
  note        text not null default '',
  paid_on     date not null default current_date,
  voided_at   timestamptz,
  voided_by   uuid references auth.users (id),
  void_reason text,
  created_at  timestamptz not null default now(),
  created_by  uuid not null default auth.uid() references auth.users (id)
);

-- Bir odemenin hangi taksitlere ne kadar dagildigi. Makbuzda basilan satirlar.
create table if not exists public.payment_lines (
  id             uuid primary key default gen_random_uuid(),
  payment_id     uuid not null references public.payments (id) on delete cascade,
  installment_id uuid not null references public.installments (id) on delete restrict,
  amount         integer not null check (amount > 0)
);

-- Makbuz sayaci. Yila gore, yaris durumu olmadan artar.
create table if not exists public.receipt_counters (
  year    smallint primary key,
  last_no integer not null default 0
);

-- Uzaktan acma/kapama anahtari. Tek satir olmasi zorunlu.
create table if not exists public.app_control (
  id         smallint primary key default 1 check (id = 1),
  db_enabled boolean not null default true,
  -- Yonetici notu. Uygulama bunu kullaniciya GOSTERMEZ: engel sebebi ne olursa
  -- olsun ekranda ayni 'Baglanti yok' mesaji cikar, sebebi yalnizca kod ele verir.
  message    text not null default '',
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users (id)
);

insert into public.app_control (id, db_enabled) values (1, true)
on conflict (id) do nothing;

-- Basit anahtar/deger ayarlari (okul adi, makbuz basligi vb.).
create table if not exists public.settings (
  key        text primary key,
  value      jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users (id)
);

-- -------------------------------------------------------------- tetikleyiciler

drop trigger if exists trg_students_touch on public.students;
create trigger trg_students_touch before update on public.students
  for each row execute function public.touch_updated_at();

drop trigger if exists trg_installments_touch on public.installments;
create trigger trg_installments_touch before update on public.installments
  for each row execute function public.touch_updated_at();

drop trigger if exists trg_profiles_touch on public.profiles;
create trigger trg_profiles_touch before update on public.profiles
  for each row execute function public.touch_updated_at();

-- Panelden kullanici acildiginda profil satiri kendiliginden olussun; yoksa
-- kullanici giris yapar ama hicbir seye erisemez. Varsayilan rol personel;
-- admin yetkisini profiles tablosundan elle verin.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $fn$
begin
  insert into public.profiles (id, full_name, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.email),
    coalesce(new.raw_user_meta_data ->> 'role', 'personel')
  )
  on conflict (id) do nothing;
  return new;
end $fn$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- ------------------------------------------------------------------ indeksler

create index if not exists idx_installments_student on public.installments (student_id);
create index if not exists idx_installments_due     on public.installments (due_year, month_index);
create index if not exists idx_payments_student     on public.payments (student_id);
create index if not exists idx_payments_paid_on     on public.payments (paid_on);
create index if not exists idx_lines_payment        on public.payment_lines (payment_id);
create index if not exists idx_lines_installment    on public.payment_lines (installment_id);
create index if not exists idx_students_active      on public.students (archived_at) where archived_at is null;

-- ------------------------------------------------------------------- gorunum

-- Odenen/kalan burada turetilir; hicbir yerde saklanmaz.
-- security_invoker: sorgulayan kullanicinin RLS'i uygulanir. Bu olmadan gorunum
-- alttaki tablolarin RLS'ini bypass eder.
create or replace view public.installment_state
with (security_invoker = on) as
select
  i.id,
  i.student_id,
  i.month_index,
  i.due_year,
  i.amount,
  i.type,
  i.note,
  coalesce(pl.paid, 0)                         as paid_amount,
  greatest(i.amount - coalesce(pl.paid, 0), 0) as remaining
from public.installments i
left join (
  select l.installment_id, sum(l.amount) as paid
  from public.payment_lines l
  join public.payments p on p.id = l.payment_id and p.voided_at is null
  group by l.installment_id
) pl on pl.installment_id = i.id;

-- ------------------------------------------------------- yetki yardimcilari
-- Bunlar security definer: profiles uzerindeki RLS politikasi yine profiles'i
-- okursa sonsuz donguye girer. search_path sabitlenir.

create or replace function public.current_role_name()
returns text language sql stable security definer set search_path = public as $fn$
  select role from public.profiles where id = auth.uid() and active
$fn$;

create or replace function public.app_enabled()
returns boolean language sql stable security definer set search_path = public as $fn$
  select coalesce((select db_enabled from public.app_control where id = 1), false)
$fn$;

-- Veri islemleri icin tek kapi: sistem acik VE kullanici aktif bir profile sahip.
create or replace function public.can_use()
returns boolean language sql stable security definer set search_path = public as $fn$
  select public.app_enabled() and public.current_role_name() is not null
$fn$;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $fn$
  select public.app_enabled() and public.current_role_name() = 'admin'
$fn$;

-- --------------------------------------------------------- is fonksiyonlari

-- Makbuz numarasi. Istemcide max+1 hesaplanirsa iki kullanici ayni numarayi
-- uretir; burada tek satirlik atomik artirimla aliniyor.
create or replace function public.next_receipt_number()
returns text language plpgsql security definer set search_path = public as $fn$
declare
  v_year smallint := extract(year from current_date)::smallint;
  v_no   integer;
begin
  insert into public.receipt_counters (year, last_no)
  values (v_year, 1)
  on conflict (year) do update set last_no = receipt_counters.last_no + 1
  returning last_no into v_no;

  return 'MKB-' || v_year || '-' || lpad(v_no::text, 4, '0');
end $fn$;

-- Odeme kaydi + taksit yeniden dagitimi TEK islemde.
--
-- Dagitim ve yeniden dagitim hesabi istemcide (app-core.js, testli) yapilir;
-- burada yalnizca dogrulanip yazilir. Boylece mantik tek yerde kalir, ama yazma
-- atomik olur: bagli koparsa hicbiri yazilmaz.
--
--   p_lines     : [{"installment_id": "...", "amount": 1000}, ...]
--   p_rebalance : [{"installment_id": "...", "amount": 1000}, ...]  (opsiyonel)
create or replace function public.record_payment(
  p_student_id uuid,
  p_method     text,
  p_note       text,
  p_lines      jsonb,
  p_rebalance  jsonb default '[]'::jsonb,
  p_paid_on    date default current_date
)
returns table (payment_id uuid, receipt_no text)
language plpgsql security definer set search_path = public as $fn$
declare
  v_total      integer;
  v_payment_id uuid;
  v_receipt_no text;
  v_line       jsonb;
  v_remaining  integer;
  v_bad        integer;
begin
  if not public.can_use() then
    raise exception 'Sistem kapali veya kullanici yetkisiz' using errcode = '42501';
  end if;

  if p_lines is null or jsonb_array_length(p_lines) = 0 then
    raise exception 'Odeme satiri yok';
  end if;

  -- Ayni ogrenciye es zamanli iki odeme sirayla islensin.
  perform 1 from public.students
   where id = p_student_id and archived_at is null
   for update;
  if not found then
    raise exception 'Ogrenci bulunamadi veya arsivlenmis';
  end if;

  select sum((e ->> 'amount')::integer) into v_total
  from jsonb_array_elements(p_lines) e;

  if v_total is null or v_total <= 0 then
    raise exception 'Tutar sifirdan buyuk olmali';
  end if;

  -- Satirlarin bu ogrenciye ait taksitleri gostermesi sart.
  for v_line in select * from jsonb_array_elements(p_lines) loop
    select 1 into v_remaining
    from public.installments i
    where i.id = (v_line ->> 'installment_id')::uuid
      and i.student_id = p_student_id;

    if v_remaining is null then
      raise exception 'Taksit bulunamadi veya bu ogrenciye ait degil';
    end if;
  end loop;

  -- SIRA ONEMLI: once yeniden dagitim uygulanir, sonra dogrulanir.
  -- Uygulama tek bir taksite o taksitin tutarindan fazlasini yazabiliyor;
  -- bu durumda taksit buyuyor ve kalan aylar yeniden bolunuyor. Dogrulama
  -- dagitimdan once yapilirsa bu mesru odeme reddedilirdi.
  if p_rebalance is not null and jsonb_array_length(p_rebalance) > 0 then
    update public.installments i
       set amount = (e ->> 'amount')::integer
      from jsonb_array_elements(p_rebalance) e
     where i.id = (e ->> 'installment_id')::uuid
       and i.student_id = p_student_id;
  end if;

  v_receipt_no := public.next_receipt_number();

  insert into public.payments (student_id, receipt_no, amount, method, note, paid_on)
  values (p_student_id, v_receipt_no, v_total, p_method, coalesce(p_note, ''), p_paid_on)
  returning id into v_payment_id;

  insert into public.payment_lines (payment_id, installment_id, amount)
  select v_payment_id, (e ->> 'installment_id')::uuid, (e ->> 'amount')::integer
  from jsonb_array_elements(p_lines) e;

  -- Tek degismez kural, her sey uygulandiktan sonra: bir taksite odenen para
  -- o taksitin tutarini asamaz. Hem fazla odemeyi hem bozuk yeniden dagitimi
  -- yakalar. Ihlal varsa istemci bayat veriyle hesaplamis demektir.
  select count(*) into v_bad
  from public.installment_state s
  where s.student_id = p_student_id
    and s.paid_amount > s.amount;

  if v_bad > 0 then
    raise exception 'Odenen tutar taksit tutarini asiyor (% taksit). Ekrani yenileyip tekrar deneyin.', v_bad
      using errcode = '40001';
  end if;

  return query select v_payment_id, v_receipt_no;
end $fn$;

-- Odeme iptali. Silmiyoruz: makbuz numarasi kayitli kalsin, iz surulebilsin.
-- Iptalden sonra odenen tutarlar kendiliginden dusuyor (installment_state
-- voided_at is null filtreli). Taksit tutarlari geri hesaplanmaz; gerekiyorsa
-- plan elle duzeltilir.
create or replace function public.void_payment(p_payment_id uuid, p_reason text)
returns void language plpgsql security definer set search_path = public as $fn$
begin
  if not public.is_admin() then
    raise exception 'Odeme iptali icin admin yetkisi gerekir' using errcode = '42501';
  end if;

  update public.payments
     set voided_at = now(), voided_by = auth.uid(), void_reason = coalesce(p_reason, '')
   where id = p_payment_id and voided_at is null;

  if not found then
    raise exception 'Odeme bulunamadi veya zaten iptal edilmis';
  end if;
end $fn$;

-- ------------------------------------------------------------------- RLS

alter table public.profiles         enable row level security;
alter table public.students         enable row level security;
alter table public.installments     enable row level security;
alter table public.payments         enable row level security;
alter table public.payment_lines    enable row level security;
alter table public.receipt_counters enable row level security;
alter table public.app_control      enable row level security;
alter table public.settings         enable row level security;

-- profiles: iki ayri select policy. is_admin() -> can_use() zincirine bagimli tek
-- policy kullanilirsa, can_use() hata firlattiginda kullanici kendi profilini okuyamaz.
drop policy if exists profiles_self_read  on public.profiles;
drop policy if exists profiles_admin_read on public.profiles;
create policy profiles_self_read on public.profiles
  for select to authenticated using (id = auth.uid());
create policy profiles_admin_read on public.profiles
  for select to authenticated using (public.is_admin());

drop policy if exists profiles_admin_write on public.profiles;
create policy profiles_admin_write on public.profiles
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- app_control: kill switch kapaliyken de OKUNABILIR olmali. Uygulama boylece
-- "sistem kapatildi" ile "baglanti yok" durumlarini ayirt edebiliyor.
drop policy if exists app_control_read on public.app_control;
create policy app_control_read on public.app_control
  for select to authenticated using (true);

drop policy if exists app_control_admin_write on public.app_control;
create policy app_control_admin_write on public.app_control
  for update to authenticated using (public.is_admin()) with check (public.is_admin());

-- students: personel gorur, admin yazar.
drop policy if exists students_read on public.students;
create policy students_read on public.students
  for select to authenticated using (public.can_use());

drop policy if exists students_admin_write on public.students;
create policy students_admin_write on public.students
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- installments: personel gorur, admin yazar. Odeme sirasindaki guncellemeyi
-- record_payment (security definer) yapiyor, personelin yazma yetkisi gerekmez.
drop policy if exists installments_read on public.installments;
create policy installments_read on public.installments
  for select to authenticated using (public.can_use());

drop policy if exists installments_admin_write on public.installments;
create policy installments_admin_write on public.installments
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- payments / payment_lines: herkes okur. Yazma yalnizca record_payment
-- fonksiyonu uzerinden; dogrudan insert/update/delete politikasi YOK.
drop policy if exists payments_read on public.payments;
create policy payments_read on public.payments
  for select to authenticated using (public.can_use());

drop policy if exists payment_lines_read on public.payment_lines;
create policy payment_lines_read on public.payment_lines
  for select to authenticated using (public.can_use());

-- settings: herkes okur, admin yazar.
drop policy if exists settings_read on public.settings;
create policy settings_read on public.settings
  for select to authenticated using (public.can_use());

drop policy if exists settings_admin_write on public.settings;
create policy settings_admin_write on public.settings
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- receipt_counters: politikasi yok. RLS acik + politika yok = herkese kapali.
-- Yalnizca next_receipt_number (security definer) erisebilir.

-- ------------------------------------------------------------------ yetkiler
-- "Automatically expose new tables" kapali oldugu icin yetkiler acik acik
-- veriliyor. anon rolune hicbir sey verilmiyor.

revoke all on all tables    in schema public from anon, authenticated;
revoke all on all functions in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;

grant usage on schema public to authenticated;

grant select                         on public.profiles         to authenticated;
grant insert, update, delete         on public.profiles         to authenticated;
grant select, insert, update, delete on public.students         to authenticated;
grant select, insert, update, delete on public.installments     to authenticated;
grant select                         on public.payments         to authenticated;
grant select                         on public.payment_lines    to authenticated;
grant select, update                 on public.app_control      to authenticated;
grant select, insert, update, delete on public.settings         to authenticated;
grant select                         on public.installment_state to authenticated;

grant execute on function public.current_role_name()  to authenticated;
grant execute on function public.app_enabled()        to authenticated;
grant execute on function public.can_use()            to authenticated;
grant execute on function public.is_admin()           to authenticated;
grant execute on function public.record_payment(uuid, text, text, jsonb, jsonb, date) to authenticated;
grant execute on function public.void_payment(uuid, text) to authenticated;

-- next_receipt_number dogrudan cagrilmasin; yalnizca record_payment kullanir.
revoke execute on function public.next_receipt_number() from anon, authenticated;

-- Iki PC'nin birbirini anlik gormesi icin Supabase Realtime publication.
do $$
declare
  table_name text;
begin
  foreach table_name in array array['students', 'installments', 'payments', 'payment_lines', 'app_control', 'profiles']
  loop
    if not exists (
      select 1
        from pg_publication_tables
       where pubname = 'supabase_realtime'
         and schemaname = 'public'
         and tablename = table_name
    ) then
      execute format('alter publication supabase_realtime add table public.%I', table_name);
    end if;
  end loop;
end $$;

-- =============================================================================
-- KURULUMDAN SONRA
--
-- 1) Authentication > Users > Add user ile kendinizi ekleyin.
-- 2) Rolunuzu admin yapin:
--
--      update public.profiles set role = 'admin'
--       where id = (select id from auth.users where email = 'sizin@eposta.com');
--
-- 3) Kill switch:
--      update public.app_control set db_enabled = false where id = 1;  -- kapat
--      update public.app_control set db_enabled = true  where id = 1;  -- ac
--
-- 4) Tek kullanici kapatma:
--      update public.profiles set active = false where id = '...';
-- =============================================================================
