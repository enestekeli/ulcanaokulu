-- =============================================================================
-- Okul Izolasyon Migrasyonu
--
-- Bu dosyayi Supabase > SQL Editor'de bir kez calistirin.
-- CANLI_DB_SEMA.sql daha once calistirilmis olmali.
--
-- Ne yapiyor:
--   * Her ogrenci bir okula bagli (students.school_id)
--   * Her kullanici bir okula bagli (profiles.school_id)
--   * RLS: kullanici yalnizca kendi okulunun verisini gorur
--   * Makbuz sayaci okul bazli (iki okul birbirinin sirasini bozmaz)
-- =============================================================================

-- --------------------------------------------------------------- 1. okullar

create table if not exists public.schools (
  id   smallserial primary key,
  name text not null
);

-- Okul adlarini buradan degistirebilirsiniz.
insert into public.schools (id, name)
values (1, 'Okul 1'), (2, 'Okul 2')
on conflict (id) do update set name = excluded.name;

-- ------------------------------------------------------- 2. profillere okul

alter table public.profiles
  add column if not exists school_id smallint references public.schools(id);

-- ----------------------------------------------------- 3. ogrencilere okul

alter table public.students
  add column if not exists school_id smallint references public.schools(id);

-- Yeni ogrenci eklenince school_id otomatik set edilsin.
-- Uygulama bunu bilmek zorunda degil; RLS'e kirmizi hat cizer.
create or replace function public.set_student_school()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.school_id is null then
    select school_id into new.school_id
    from public.profiles where id = auth.uid();
  end if;
  if new.school_id is null then
    raise exception 'Kullanicinin okulu tanimli degil. profiles.school_id eksik.';
  end if;
  return new;
end $$;

drop trigger if exists trg_student_school on public.students;
create trigger trg_student_school
  before insert on public.students
  for each row execute function public.set_student_school();

-- ----------------------------------------------- 4. okul yardimci fonksiyonu

create or replace function public.current_school_id()
returns smallint language sql stable security definer set search_path = public as $$
  select school_id from public.profiles where id = auth.uid() and active = true
$$;

-- --------------------------------- 5. can_use: okul tanimli olmayan giremez

create or replace function public.can_use()
returns boolean language sql stable security definer set search_path = public as $$
  select public.app_enabled()
    and public.current_role_name() is not null
    and public.current_school_id() is not null
$$;

-- ---------------------------------- 6. makbuz sayaci: okul + yil kombinasyonu

-- Eski tek-yillik sayaci drop edip yeniden olusturuyoruz.
-- Canli sistemde veri kaybi olmasin diye once yedek aliyoruz.
create table if not exists public.receipt_counters_backup as
  select * from public.receipt_counters;

drop table if exists public.receipt_counters;

create table public.receipt_counters (
  year      smallint not null,
  school_id smallint not null references public.schools(id),
  last_no   integer  not null default 0,
  primary key (year, school_id)
);

-- RLS acik + politika yok = herkese kapali. Yalnizca next_receipt_number erisir.
alter table public.receipt_counters enable row level security;

-- ---------------------------------- 7. next_receipt_number: okul bazli sayac

create or replace function public.next_receipt_number()
returns text language plpgsql security definer set search_path = public as $$
declare
  v_year      smallint := extract(year from current_date)::smallint;
  v_school_id smallint;
  v_no        integer;
begin
  select school_id into v_school_id
  from public.profiles where id = auth.uid();

  if v_school_id is null then
    raise exception 'Kullanicinin okulu tanimli degil';
  end if;

  insert into public.receipt_counters (year, school_id, last_no)
  values (v_year, v_school_id, 1)
  on conflict (year, school_id) do update
    set last_no = receipt_counters.last_no + 1
  returning last_no into v_no;

  return 'MKB-' || v_year || '-' || lpad(v_no::text, 4, '0');
end $$;

-- --------------------------------- 8. record_payment: ogrenci okul kontrolu

create or replace function public.record_payment(
  p_student_id uuid,
  p_method     text,
  p_note       text,
  p_lines      jsonb,
  p_rebalance  jsonb default '[]'::jsonb,
  p_paid_on    date default current_date
)
returns table (payment_id uuid, receipt_no text)
language plpgsql security definer set search_path = public as $$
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

  -- Ogrenci hem var hem bu kullanicinin okuluna ait olmali.
  perform 1 from public.students
   where id = p_student_id
     and archived_at is null
     and school_id = public.current_school_id()
   for update;
  if not found then
    raise exception 'Ogrenci bulunamadi, arsivlenmis veya baska okula ait';
  end if;

  select sum((e ->> 'amount')::integer) into v_total
  from jsonb_array_elements(p_lines) e;

  if v_total is null or v_total <= 0 then
    raise exception 'Tutar sifirdan buyuk olmali';
  end if;

  for v_line in select * from jsonb_array_elements(p_lines) loop
    select 1 into v_remaining
    from public.installments i
    where i.id = (v_line ->> 'installment_id')::uuid
      and i.student_id = p_student_id;

    if v_remaining is null then
      raise exception 'Taksit bulunamadi veya bu ogrenciye ait degil';
    end if;
  end loop;

  -- Sira onemli: once yeniden dagitim, sonra dogrulama.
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

  select count(*) into v_bad
  from public.installment_state s
  where s.student_id = p_student_id
    and s.paid_amount > s.amount;

  if v_bad > 0 then
    raise exception 'Odenen tutar taksit tutarini asiyor (% taksit). Ekrani yenileyip tekrar deneyin.', v_bad
      using errcode = '40001';
  end if;

  return query select v_payment_id, v_receipt_no;
end $$;

-- ------------------------------------------------------ 9. RLS politikalari

-- students: yalnizca kendi okulunu gorur
drop policy if exists students_read       on public.students;
drop policy if exists students_admin_write on public.students;

create policy students_read on public.students
  for select to authenticated
  using (public.can_use() and school_id = public.current_school_id());

create policy students_admin_write on public.students
  for all to authenticated
  using  (public.is_admin() and school_id = public.current_school_id())
  with check (public.is_admin() and school_id = public.current_school_id());

-- installments: ogrencinin okulu uzerinden filtre
drop policy if exists installments_read        on public.installments;
drop policy if exists installments_admin_write on public.installments;

create policy installments_read on public.installments
  for select to authenticated
  using (
    public.can_use() and
    exists (
      select 1 from public.students s
      where s.id = installments.student_id
        and s.school_id = public.current_school_id()
    )
  );

create policy installments_admin_write on public.installments
  for all to authenticated
  using (
    public.is_admin() and
    exists (
      select 1 from public.students s
      where s.id = installments.student_id
        and s.school_id = public.current_school_id()
    )
  )
  with check (
    public.is_admin() and
    exists (
      select 1 from public.students s
      where s.id = installments.student_id
        and s.school_id = public.current_school_id()
    )
  );

-- payments: ogrencinin okulu uzerinden filtre
drop policy if exists payments_read on public.payments;

create policy payments_read on public.payments
  for select to authenticated
  using (
    public.can_use() and
    exists (
      select 1 from public.students s
      where s.id = payments.student_id
        and s.school_id = public.current_school_id()
    )
  );

-- payment_lines: payment uzerinden ogrenci okul kontrolu
drop policy if exists payment_lines_read on public.payment_lines;

create policy payment_lines_read on public.payment_lines
  for select to authenticated
  using (
    public.can_use() and
    exists (
      select 1
      from public.payments p
      join public.students s on s.id = p.student_id
      where p.id = payment_lines.payment_id
        and s.school_id = public.current_school_id()
    )
  );

-- schools: herkes okuyabilir (okul adi gorunumu icin)
alter table public.schools enable row level security;

drop policy if exists schools_read on public.schools;
create policy schools_read on public.schools
  for select to authenticated using (true);

grant select on public.schools to authenticated;
grant execute on function public.current_school_id() to authenticated;

-- profiles: is_admin() -> can_use() zincirine bagli tek policy yerine iki ayri policy.
-- "id = auth.uid()" can_use()'e bagimli degil; hata firlarsa kendi profilini okuyamaz.
drop policy if exists profiles_self_read  on public.profiles;
drop policy if exists profiles_admin_read on public.profiles;
drop policy if exists profiles_admin_write on public.profiles;

create policy profiles_self_read on public.profiles
  for select to authenticated
  using (id = auth.uid());

create policy profiles_admin_read on public.profiles
  for select to authenticated
  using (public.is_admin());

create policy profiles_admin_write on public.profiles
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- ============================================================= KURULUM NOTU
--
-- Her kullanici icin okul atamasini yapmayi unutmayin:
--
--   update public.profiles
--      set school_id = 1          -- 1 = Okul 1, 2 = Okul 2
--    where id = (select id from auth.users where email = 'kullanici@eposta.com');
--
-- Okul adini degistirmek icin:
--
--   update public.schools set name = 'Gercek Okul Adi' where id = 1;
--
-- =============================================================================
