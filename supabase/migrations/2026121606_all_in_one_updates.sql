begin;
set local lock_timeout = '10s';

-- 1. Vinovlu ogrenci kolonu
alter table public.students
  add column if not exists is_vinov boolean not null default false;

-- 2. Admin icin tum okullari okuma/yazma RLS politikalari
drop policy if exists students_read       on public.students;
drop policy if exists students_admin_write on public.students;

create policy students_read on public.students
  for select to authenticated
  using (
    public.can_use() and (
      public.is_admin() or school_id = public.current_school_id()
    )
  );

create policy students_admin_write on public.students
  for all to authenticated
  using (
    public.is_admin() or (
      public.can_use() and school_id = public.current_school_id()
    )
  )
  with check (
    public.is_admin() or (
      public.can_use() and school_id = public.current_school_id()
    )
  );

drop policy if exists installments_read        on public.installments;
drop policy if exists installments_admin_write on public.installments;

create policy installments_read on public.installments
  for select to authenticated
  using (
    public.can_use() and (
      public.is_admin() or exists (
        select 1 from public.students s
        where s.id = installments.student_id
          and s.school_id = public.current_school_id()
      )
    )
  );

create policy installments_admin_write on public.installments
  for all to authenticated
  using (
    public.is_admin() or exists (
      select 1 from public.students s
      where s.id = installments.student_id
        and s.school_id = public.current_school_id()
    )
  )
  with check (
    public.is_admin() or exists (
      select 1 from public.students s
      where s.id = installments.student_id
        and s.school_id = public.current_school_id()
    )
  );

drop policy if exists payments_read on public.payments;
create policy payments_read on public.payments
  for select to authenticated
  using (
    public.can_use() and (
      public.is_admin() or exists (
        select 1 from public.students s
        where s.id = payments.student_id
          and s.school_id = public.current_school_id()
      )
    )
  );

drop policy if exists payment_lines_read on public.payment_lines;
create policy payment_lines_read on public.payment_lines
  for select to authenticated
  using (
    public.can_use() and (
      public.is_admin() or exists (
        select 1
        from public.payments p
        join public.students s on s.id = p.student_id
        where p.id = payment_lines.payment_id
          and s.school_id = public.current_school_id()
      )
    )
  );

-- 3. Diger okuldan odeme alabilme (admin ogrencinin kendi okulu uzerinden islem yapar)
create or replace function public.next_receipt_number_for_school(p_school_id smallint)
returns text language plpgsql security definer set search_path = public as $$
declare
  v_year smallint := extract(year from current_date)::smallint;
  v_no   integer;
begin
  if p_school_id is null then
    raise exception 'Ogrencinin okulu tanimli degil';
  end if;

  insert into public.receipt_counters (year, school_id, last_no)
  values (v_year, p_school_id, 1)
  on conflict (year, school_id) do update
    set last_no = receipt_counters.last_no + 1
  returning last_no into v_no;

  return 'MKB-' || v_year || '-' || lpad(v_no::text, 4, '0');
end $$;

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
  v_total         integer;
  v_payment_id    uuid;
  v_receipt_no    text;
  v_line          jsonb;
  v_remaining     integer;
  v_bad           integer;
  v_student_school smallint;
begin
  if not public.can_use() then
    raise exception 'Sistem kapali veya kullanici yetkisiz' using errcode = '42501';
  end if;

  if p_lines is null or jsonb_array_length(p_lines) = 0 then
    raise exception 'Odeme satiri yok';
  end if;

  select school_id into v_student_school
  from public.students
  where id = p_student_id
    and archived_at is null
    and (public.is_admin() or school_id = public.current_school_id())
  for update;

  if not found then
    raise exception 'Ogrenci bulunamadi, arsivlenmis veya yetkiniz disinda';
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

  if p_rebalance is not null and jsonb_array_length(p_rebalance) > 0 then
    update public.installments i
       set amount = (e ->> 'amount')::integer
      from jsonb_array_elements(p_rebalance) e
     where i.id = (e ->> 'installment_id')::uuid
       and i.student_id = p_student_id;
  end if;

  v_receipt_no := public.next_receipt_number_for_school(v_student_school);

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

-- 4. Sirketlere olan cari borclar tablosu
create table if not exists public.vendor_debts (
  id          uuid primary key default gen_random_uuid(),
  school_id   smallint references public.schools(id),
  vendor_name text not null,
  description text not null default '',
  due_date    date,
  amount      integer not null check (amount >= 0),
  paid_amount integer not null default 0 check (paid_amount >= 0),
  note        text not null default '',
  created_by  uuid,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create index if not exists idx_vendor_debts_school on public.vendor_debts(school_id);
alter table public.vendor_debts enable row level security;

drop policy if exists vendor_debts_select on public.vendor_debts;
create policy vendor_debts_select on public.vendor_debts
  for select to authenticated
  using (
    public.can_use() and (
      public.is_admin() or school_id = public.current_school_id()
    )
  );

drop policy if exists vendor_debts_write on public.vendor_debts;
create policy vendor_debts_write on public.vendor_debts
  for all to authenticated
  using (
    public.can_use() and (
      public.is_admin() or school_id = public.current_school_id()
    )
  )
  with check (
    public.can_use() and (
      public.is_admin() or school_id = public.current_school_id()
    )
  );

grant select, insert, update, delete on public.vendor_debts to authenticated;

-- 5. Oyun grubu ogrencileri ve haftalik kayitlari
create table if not exists public.playgroup_students (
  id          uuid primary key default gen_random_uuid(),
  school_id   smallint not null references public.schools(id),
  name        text not null,
  parent_info text not null default '',
  weekly_fee  integer not null default 0 check (weekly_fee >= 0),
  created_by  uuid,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create index if not exists idx_playgroup_students_school
  on public.playgroup_students(school_id);

create table if not exists public.playgroup_weeks (
  id          uuid primary key default gen_random_uuid(),
  school_id   smallint not null references public.schools(id),
  student_id  uuid not null references public.playgroup_students(id) on delete cascade,
  week_key    date not null,
  attended    boolean not null default false,
  fee         integer not null default 0 check (fee >= 0),
  paid        integer not null default 0 check (paid >= 0),
  method      text not null default '',
  note        text not null default '',
  paid_at     text not null default '',
  receipt_no  text not null default '',
  updated_at  timestamptz not null default now(),
  unique (student_id, week_key)
);

create index if not exists idx_playgroup_weeks_school_week
  on public.playgroup_weeks(school_id, week_key);

alter table public.playgroup_students enable row level security;
alter table public.playgroup_weeks enable row level security;

drop policy if exists playgroup_students_select on public.playgroup_students;
create policy playgroup_students_select on public.playgroup_students
  for select to authenticated
  using (
    public.can_use() and (
      public.is_admin() or school_id = public.current_school_id()
    )
  );

drop policy if exists playgroup_students_write on public.playgroup_students;
create policy playgroup_students_write on public.playgroup_students
  for all to authenticated
  using (
    public.can_use() and (
      public.is_admin() or school_id = public.current_school_id()
    )
  )
  with check (
    public.can_use() and (
      public.is_admin() or school_id = public.current_school_id()
    )
  );

drop policy if exists playgroup_weeks_select on public.playgroup_weeks;
create policy playgroup_weeks_select on public.playgroup_weeks
  for select to authenticated
  using (
    public.can_use() and (
      public.is_admin() or school_id = public.current_school_id()
    )
  );

drop policy if exists playgroup_weeks_write on public.playgroup_weeks;
create policy playgroup_weeks_write on public.playgroup_weeks
  for all to authenticated
  using (
    public.can_use() and (
      public.is_admin() or school_id = public.current_school_id()
    )
  )
  with check (
    public.can_use() and (
      public.is_admin() or school_id = public.current_school_id()
    )
  );

grant select, insert, update, delete on public.playgroup_students, public.playgroup_weeks to authenticated;

notify pgrst, 'reload schema';
commit;
