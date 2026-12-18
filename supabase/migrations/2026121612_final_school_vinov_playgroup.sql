begin;
set local lock_timeout = '10s';

-- 1. Sirket cari tablosu (vendor_debts) varsa guvenli temizle
do $$
begin
  if to_regclass('public.vendor_debts') is not null then
    execute 'drop policy if exists vendor_debts_select on public.vendor_debts';
    execute 'drop policy if exists vendor_debts_write on public.vendor_debts';
    execute 'drop index if exists public.idx_vendor_debts_school';
    execute 'drop table if exists public.vendor_debts cascade';
  end if;
end
$$;

-- 2. Ogrencilerde Vinovlu bayragi
alter table public.students
  add column if not exists is_vinov boolean not null default false;

create index if not exists idx_students_school on public.students(school_id);

-- 3. sync_state: kullanicinin kendi okulunu (school_id) dondursun
create or replace function public.sync_state(p_revision text default null, p_data boolean default true)
returns jsonb language plpgsql stable security invoker set search_path = '' as $$
declare
  v_profile  public.profiles;
  v_revision text;
  v_result   jsonb;
begin
  if auth.uid() is null then
    return jsonb_build_object('needsLogin', true);
  end if;
  if not public.app_enabled() then
    return jsonb_build_object('reason', 'disabled');
  end if;

  select * into v_profile from public.profiles where id = auth.uid();
  if not coalesce(v_profile.active, false) or v_profile.school_id is null then
    return jsonb_build_object('reason', 'inactive');
  end if;

  v_revision := auth.uid()::text || ':' || public.sync_version();
  v_result := jsonb_build_object(
    'ok', true,
    'role', v_profile.role,
    'school_id', v_profile.school_id,
    'revision', v_revision
  );

  if not p_data or p_revision = v_revision then
    return v_result;
  end if;

  return v_result || jsonb_build_object('rows', jsonb_build_object(
    'students', coalesce((select jsonb_agg(s order by s.name, s.id) from public.students s), '[]'::jsonb),
    'installments', coalesce((select jsonb_agg(i order by i.id) from public.installments i), '[]'::jsonb),
    'payments', coalesce((select jsonb_agg(p order by p.created_at desc, p.id) from public.payments p), '[]'::jsonb),
    'paymentLines', coalesce((select jsonb_agg(l order by l.id) from public.payment_lines l), '[]'::jsonb)
  ));
end $$;
  select * into v_profile from public.profiles where id = auth.uid();
  if not coalesce(v_profile.active, false) or v_profile.school_id is null then
    return jsonb_build_object('reason', 'inactive');
  end if;

  v_revision := auth.uid()::text || ':' || public.sync_version();
  v_result := jsonb_build_object(
    'ok', true,
    'role', v_profile.role,
    'school_id', v_profile.school_id,
    'revision', v_revision
  );

  if not p_data or p_revision = v_revision then
    return v_result;
  end if;

  return v_result || jsonb_build_object('rows', jsonb_build_object(
    'students', coalesce((select jsonb_agg(s order by s.name, s.id) from public.students s), '[]'::jsonb),
    'installments', coalesce((select jsonb_agg(i order by i.id) from public.installments i), '[]'::jsonb),
    'payments', coalesce((select jsonb_agg(p order by p.created_at desc, p.id) from public.payments p), '[]'::jsonb),
    'paymentLines', coalesce((select jsonb_agg(l order by l.id) from public.payment_lines l), '[]'::jsonb)
  ));
end $$;

-- 4. save_student_graph: is_vinov ve admin icin coklu okul destegi
create or replace function public.save_student_graph(
  p_student jsonb,
  p_installments jsonb,
  p_expected_version bigint default null
)
returns void language plpgsql security invoker set search_path = '' as $$
declare
  s          public.students;
  v_id       uuid := (p_student->>'id')::uuid;
  v_existing public.students;
  v_vinov    boolean := coalesce(
    (p_student->>'is_vinov')::boolean,
    (p_student->>'isVinov')::boolean,
    (p_student->>'vinov')::boolean,
    false
  );
  v_school   smallint := coalesce(
    nullif(p_student->>'school_id', '')::smallint,
    nullif(p_student->>'schoolId', '')::smallint,
    (select public.current_school_id())
  );
begin
  if not public.is_admin() then
    raise exception 'Admin yetkisi gerekir' using errcode = '42501';
  end if;

  select * into s from jsonb_populate_record(null::public.students, p_student);

  if jsonb_typeof(p_installments) <> 'array' or jsonb_array_length(p_installments) not between 1 and 13 then
    raise exception 'Gecersiz taksit plani';
  end if;

  select * into v_existing from public.students where id = v_id for update;

  if found then
    if v_existing.archived_at is not null or p_expected_version is distinct from v_existing.version then
      raise exception 'Kayit baska bilgisayarda degisti. Kapatip yeniden acin.' using errcode = '40001';
    end if;
    update public.students
       set name = s.name,
           mother_name = s.mother_name,
           mother_phone = s.mother_phone,
           father_name = s.father_name,
           father_phone = s.father_phone,
           total_fee = s.total_fee,
           stationery_fee = s.stationery_fee,
           start_month = s.start_month,
           is_vinov = v_vinov,
           school_id = coalesce(v_school, v_existing.school_id),
           version = version + 1,
           updated_by = auth.uid()
     where id = v_id;
  else
    if p_expected_version is not null then
      raise exception 'Kayit bulunamadi';
    end if;
    insert into public.students (
      id, name, mother_name, mother_phone, father_name, father_phone,
      total_fee, stationery_fee, start_month, is_vinov, school_id, created_by
    )
    values (
      v_id, s.name, s.mother_name, s.mother_phone, s.father_name, s.father_phone,
      s.total_fee, s.stationery_fee, s.start_month, v_vinov, v_school, auth.uid()
    );
  end if;

  if exists (
    select 1
      from jsonb_to_recordset(p_installments) as x(id uuid, student_id uuid)
      left join public.installments i on i.id = x.id
     where x.student_id is distinct from v_id
        or (i.id is not null and i.student_id <> v_id)
  ) then
    raise exception 'Taksit baska ogrenciye ait' using errcode = '42501';
  end if;

  insert into public.installments (id, student_id, month_index, due_year, amount, type)
  select id, student_id, month_index, due_year, amount, type
    from jsonb_to_recordset(p_installments)
      as x(id uuid, student_id uuid, month_index smallint, due_year smallint, amount integer, type text)
  on conflict (id) do update
     set month_index = excluded.month_index,
         due_year = excluded.due_year,
         amount = excluded.amount,
         type = excluded.type;

  delete from public.installments
   where student_id = v_id
     and id not in (select (x->>'id')::uuid from jsonb_array_elements(p_installments) x);

  perform public.validate_student_plan(v_id);
end $$;

-- 5. import_students: is_vinov ve okul destegi
create or replace function public.import_students(p_request_id uuid, p_students jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_request app_private.requests;
  n         integer;
  v_school  smallint;
begin
  if auth.uid() is null or not public.is_admin() then
    raise exception 'Admin yetkisi gerekir' using errcode = '42501';
  end if;
  v_school := public.current_school_id();
  if v_school is null then
    raise exception 'Okul tanimli degil' using errcode = '42501';
  end if;
  if jsonb_typeof(p_students) <> 'array' or jsonb_array_length(p_students) not between 1 and 2000 then
    raise exception 'Tek dosyada 1-2000 ogrenci olmali';
  end if;
  if exists (
    select 1 from jsonb_array_elements(p_students) g
     where jsonb_typeof(g->'student') is distinct from 'object'
        or jsonb_typeof(g->'installments') is distinct from 'array'
  ) then
    raise exception 'Gecersiz Excel verisi';
  end if;

  insert into app_private.requests(id, user_id, kind, payload)
  values (p_request_id, auth.uid(), 'import', p_students)
  on conflict do nothing;

  select * into v_request from app_private.requests where id = p_request_id for update;
  if v_request.user_id <> auth.uid() or v_request.kind <> 'import' or v_request.payload <> p_students then
    raise exception 'Islem anahtari uyusmuyor' using errcode = '42501';
  end if;
  if v_request.result is not null then
    return v_request.result;
  end if;

  insert into public.students (
    id, name, mother_name, mother_phone, father_name, father_phone,
    total_fee, stationery_fee, start_month, is_vinov, school_id, created_by
  )
  select
    (s->>'id')::uuid,
    s->>'name',
    coalesce(s->>'mother_name', ''),
    coalesce(s->>'mother_phone', ''),
    coalesce(s->>'father_name', ''),
    coalesce(s->>'father_phone', ''),
    (s->>'total_fee')::integer,
    (s->>'stationery_fee')::integer,
    (s->>'start_month')::smallint,
    coalesce((s->>'is_vinov')::boolean, (s->>'isVinov')::boolean, false),
    coalesce(nullif(s->>'school_id', '')::smallint, v_school),
    auth.uid()
  from jsonb_array_elements(p_students) g
  cross join lateral (select g->'student' as s) q;

  insert into public.installments (id, student_id, month_index, due_year, amount, type)
  select
    (i->>'id')::uuid,
    (g->'student'->>'id')::uuid,
    (i->>'month_index')::smallint,
    (i->>'due_year')::smallint,
    (i->>'amount')::integer,
    i->>'type'
  from jsonb_array_elements(p_students) g
  cross join lateral jsonb_array_elements(g->'installments') i;

  if exists (
    select 1 from jsonb_array_elements(p_students) g
     where jsonb_array_length(g->'installments') not between 1 and 13
        or (select coalesce(sum((i->>'amount')::integer) filter (where i->>'type' = 'tuition'), 0) from jsonb_array_elements(g->'installments') i) <> (g->'student'->>'total_fee')::integer
        or (select coalesce(sum((i->>'amount')::integer) filter (where i->>'type' = 'stationery'), 0) from jsonb_array_elements(g->'installments') i) <> (g->'student'->>'stationery_fee')::integer
  ) then
    raise exception 'Excel taksit toplamlari gecersiz' using errcode = '23514';
  end if;

  n := jsonb_array_length(p_students);
  update app_private.requests set result = jsonb_build_object('count', n) where id = p_request_id;
  return jsonb_build_object('count', n);
end $$;

-- 6. record_payment ve record_payment_once: admin diger okullardaki ogrencilere de odeme alabilsin
create or replace function public.next_receipt_number_for_school(p_school_id smallint)
returns text language plpgsql security definer set search_path = '' as $$
declare
  v_year smallint := extract(year from current_date)::smallint;
  v_no   integer;
begin
  if auth.uid() is null or not public.can_use() or p_school_id is null then
    raise exception 'Yetkisiz' using errcode = '42501';
  end if;

  insert into public.receipt_counters (year, school_id, last_no)
  values (v_year, p_school_id, 1)
  on conflict (year, school_id) do update
    set last_no = public.receipt_counters.last_no + 1
  returning last_no into v_no;

  return 'MKB-' || v_year || '-O' || p_school_id || '-' || lpad(v_no::text, 4, '0');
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
language plpgsql security definer set search_path = '' as $$
declare
  v_total          integer;
  v_payment_id     uuid;
  v_receipt_no     text;
  v_line           jsonb;
  v_remaining      integer;
  v_bad            integer;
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

create or replace function public.record_payment_once(p_request_id uuid, p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  r        app_private.requests;
  v_result jsonb;
  v_id     uuid := (p_payload->>'p_student_id')::uuid;
begin
  if auth.uid() is null or not public.can_use() then
    raise exception 'Yetkisiz' using errcode = '42501';
  end if;

  if not exists (
    select 1 from public.students
     where id = v_id
       and archived_at is null
       and (public.is_admin() or school_id = public.current_school_id())
  ) then
    raise exception 'Ogrenciye erisim yok' using errcode = '42501';
  end if;

  insert into app_private.requests(id, user_id, kind, payload)
  values (p_request_id, auth.uid(), 'payment', p_payload)
  on conflict do nothing;

  select * into r from app_private.requests where id = p_request_id for update;
  if r.user_id <> auth.uid() or r.kind <> 'payment' or r.payload <> p_payload then
    raise exception 'Islem anahtari uyusmuyor' using errcode = '42501';
  end if;
  if r.result is not null then
    return r.result;
  end if;

  select to_jsonb(p) into v_result
  from public.record_payment(
    v_id,
    p_payload->>'p_method',
    p_payload->>'p_note',
    p_payload->'p_lines',
    coalesce(p_payload->'p_rebalance', '[]'::jsonb),
    coalesce((p_payload->>'p_paid_on')::date, current_date)
  ) p;

  perform public.validate_student_plan(v_id);
  update app_private.requests set result = v_result where id = p_request_id;
  return v_result;
end $$;

-- 7. validate_student_plan, void_payment ve correct_payment: admin tum okullarda calissin
create or replace function public.validate_student_plan(p_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  s public.students;
  t bigint;
  k bigint;
begin
  if not public.can_use() then
    raise exception 'Yetkisiz' using errcode = '42501';
  end if;

  select * into s
    from public.students
   where id = p_id
     and (public.is_admin() or school_id = public.current_school_id());

  if not found then
    raise exception 'Ogrenci bulunamadi' using errcode = '42501';
  end if;

  select coalesce(sum(amount) filter (where type = 'tuition'), 0),
         coalesce(sum(amount) filter (where type = 'stationery'), 0)
    into t, k
    from public.installments
   where student_id = p_id;

  if t <> s.total_fee or k <> s.stationery_fee then
    raise exception 'Taksit toplami egitim/kirtasiye ucretiyle uyusmuyor' using errcode = '23514';
  end if;

  if exists (select 1 from public.installment_state where student_id = p_id and paid_amount > amount) then
    raise exception 'Taksit tutari odenmis tutardan dusuk olamaz' using errcode = '23514';
  end if;
end $$;

create or replace function public.void_payment(p_payment_id uuid, p_reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_student uuid;
begin
  if auth.uid() is null or not public.is_admin() then
    raise exception 'Yetkisiz' using errcode = '42501';
  end if;

  select s.id into v_student
    from public.students s
    join public.payments p on p.student_id = s.id
   where p.id = p_payment_id
     and (public.is_admin() or s.school_id = public.current_school_id())
   for update of s;

  if v_student is null then
    raise exception 'Odeme bulunamadi' using errcode = '42501';
  end if;

  update public.payments
     set voided_at = now(),
         voided_by = auth.uid(),
         void_reason = coalesce(p_reason, '')
   where id = p_payment_id
     and voided_at is null;

  if not found then
    raise exception 'Odeme zaten iptal edilmis';
  end if;
end $$;

create or replace function public.correct_payment(
  p_payment_id uuid,
  p_expected_version bigint,
  p_payload jsonb
)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_student  uuid;
  v_school   smallint;
  v_day      date;
  v_version  bigint;
  v_result   jsonb;
begin
  if auth.uid() is null or not public.is_admin() then
    raise exception 'Yetkisiz' using errcode = '42501';
  end if;

  select s.id, s.school_id, p.paid_on
    into v_student, v_school, v_day
    from public.students s
    join public.payments p on p.student_id = s.id
   where p.id = p_payment_id
     and p.voided_at is null
     and s.archived_at is null
     and (public.is_admin() or s.school_id = public.current_school_id());

  if v_student is null then
    raise exception 'Tahsilat bulunamadi veya iptal edilmis';
  end if;

  perform app_private.assert_payment_day_open(v_school, v_day);

  select version into v_version
    from public.students
   where id = v_student
     for update;

  if p_expected_version is null or v_version <> p_expected_version then
    raise exception 'Kayit baska bilgisayarda degisti. Listeyi yenileyin.' using errcode = '40001';
  end if;

  if (p_payload->>'p_student_id')::uuid is distinct from v_student then
    raise exception 'Ogrenci degistirilemez';
  end if;

  perform public.void_payment(p_payment_id, 'Tahsilat duzeltildi; yeni makbuz olusturuldu');

  select jsonb_build_object('payment_id', p.payment_id, 'receipt_no', p.receipt_no)
    into v_result
    from public.record_payment(
      v_student,
      p_payload->>'p_method',
      coalesce(p_payload->>'p_note', ''),
      p_payload->'p_lines',
      coalesce(p_payload->'p_rebalance', '[]'::jsonb),
      v_day
    ) p;

  perform public.validate_student_plan(v_student);
  return v_result;
end $$;

-- 8. RLS politikalari: admin tum okullari gorebilsin ve yazabilsin
drop policy if exists students_read on public.students;
create policy students_read on public.students for select to authenticated
using ((select public.can_use()) and ((select public.is_admin()) or school_id = (select public.current_school_id())));

drop policy if exists students_admin_write on public.students;
create policy students_admin_write on public.students for all to authenticated
using ((select public.is_admin()) or ((select public.can_use()) and school_id = (select public.current_school_id())))
with check ((select public.is_admin()) or ((select public.can_use()) and school_id = (select public.current_school_id())));

drop policy if exists installments_read on public.installments;
create policy installments_read on public.installments for select to authenticated
using (
  (select public.can_use()) and (
    (select public.is_admin()) or exists (
      select 1 from public.students s
      where s.id = installments.student_id
        and s.school_id = (select public.current_school_id())
    )
  )
);

drop policy if exists installments_admin_write on public.installments;
create policy installments_admin_write on public.installments for all to authenticated
using (
  (select public.is_admin()) or exists (
    select 1 from public.students s
    where s.id = installments.student_id
      and s.school_id = (select public.current_school_id())
  )
)
with check (
  (select public.is_admin()) or exists (
    select 1 from public.students s
    where s.id = installments.student_id
      and s.school_id = (select public.current_school_id())
  )
);

drop policy if exists payments_read on public.payments;
create policy payments_read on public.payments for select to authenticated
using (
  (select public.can_use()) and (
    (select public.is_admin()) or exists (
      select 1 from public.students s
      where s.id = payments.student_id
        and s.school_id = (select public.current_school_id())
    )
  )
);

drop policy if exists payment_lines_read on public.payment_lines;
create policy payment_lines_read on public.payment_lines for select to authenticated
using (
  (select public.can_use()) and (
    (select public.is_admin()) or exists (
      select 1
      from public.payments p
      join public.students s on s.id = p.student_id
      where p.id = payment_lines.payment_id
        and s.school_id = (select public.current_school_id())
    )
  )
);

-- 9. Oyun grubu tablolarini ve RLS politikalarini guvence altina al
create table if not exists public.playgroup_students (
  id          uuid primary key default gen_random_uuid(),
  school_id   smallint not null references public.schools(id),
  name        text not null,
  parent_info text not null default '',
  weekly_fee  integer not null default 0 check (weekly_fee >= 0),
  created_by  uuid default auth.uid() references auth.users(id),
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

-- 10. Fonksiyon yetkileri ve PostgREST sema yenileme
revoke execute on all functions in schema public from public, anon;
revoke execute on function public.record_payment(uuid, text, text, jsonb, jsonb, date) from authenticated;
revoke execute on function public.next_receipt_number() from authenticated;
revoke execute on function public.next_receipt_number_for_school(smallint) from authenticated;

grant execute on function public.sync_version(),
  public.sync_state(text, boolean),
  public.validate_student_plan(uuid),
  public.save_student_graph(jsonb, jsonb, bigint),
  public.import_students(uuid, jsonb),
  public.record_payment_once(uuid, jsonb) to authenticated;

grant execute on function public.current_role_name(),
  public.current_school_id(),
  public.app_enabled(),
  public.can_use(),
  public.is_admin(),
  public.void_payment(uuid, text),
  public.correct_payment(uuid, bigint, jsonb) to authenticated;

notify pgrst, 'reload schema';
commit;
