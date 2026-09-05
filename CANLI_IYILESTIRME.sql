-- CANLI_DB_SEMA.sql ve OKUL_MIGRASYONU.sql sonrasinda uygulanir.
-- Mevcut kayitlari koruyan, tekrar calistirilabilir iyilestirme.
begin;
set local lock_timeout = '10s';

create schema if not exists app_private;
revoke all on schema app_private from public, anon, authenticated;

create table if not exists app_private.sync_revision (
  id integer primary key check (id = 1),
  version bigint not null default 1
);
insert into app_private.sync_revision (id) values (1) on conflict do nothing;
create table if not exists app_private.requests (
  id uuid primary key,
  user_id uuid not null,
  kind text not null,
  payload jsonb not null,
  result jsonb,
  created_at timestamptz not null default now()
);
alter table app_private.sync_revision enable row level security;
alter table app_private.requests enable row level security;

alter table public.students add column if not exists version bigint not null default 0;
create or replace function app_private.version_student()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.version := old.version + 1;
  return new;
end $$;
drop trigger if exists trg_version_student on public.students;
create trigger trg_version_student before update on public.students
for each row execute function app_private.version_student();
create or replace function app_private.bump_revision()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  update app_private.sync_revision set version = version + 1 where id = 1;
  return null;
end $$;
create or replace function app_private.bump_student()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if TG_OP <> 'INSERT' then
    update public.students set version = version + 1 where id = old.student_id;
  end if;
  if TG_OP = 'INSERT' or (TG_OP = 'UPDATE' and new.student_id <> old.student_id) then
    update public.students set version = version + 1 where id = new.student_id;
  end if;
  return null;
end $$;
do $$
declare t text;
begin
  foreach t in array array['students','installments','payments','payment_lines','profiles','app_control','settings'] loop
    execute format('drop trigger if exists trg_sync_revision on public.%I', t);
    execute format('create trigger trg_sync_revision after insert or update or delete on public.%I for each statement execute function app_private.bump_revision()', t);
  end loop;
  foreach t in array array['installments','payments'] loop
    execute format('drop trigger if exists trg_student_version on public.%I', t);
    execute format('create trigger trg_student_version after insert or update or delete on public.%I for each row execute function app_private.bump_student()', t);
  end loop;
end $$;

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  -- Rol ve okul atamasi yalnizca DB yoneticisinden gelir.
  insert into public.profiles (id, full_name, role)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', new.email), 'personel')
  on conflict (id) do nothing;
  return new;
end $$;

-- Bir okul yoneticisi diger okulun profillerini okuyamaz veya kendine okul atayamaz.
drop policy if exists profiles_admin_read on public.profiles;
create policy profiles_admin_read on public.profiles for select to authenticated
using ((select public.is_admin()) and school_id = (select public.current_school_id()));
drop policy if exists profiles_admin_write on public.profiles;
revoke insert, update, delete on public.profiles from authenticated;

-- Eski politika WITH CHECK is_admin() oldugundan kill de reddedilebiliyordu.
drop policy if exists app_control_admin_write on public.app_control;
create policy app_control_admin_write on public.app_control for update to authenticated
using ((select public.is_admin()))
with check (db_enabled = false and (select public.current_role_name()) = 'admin');
revoke update on public.app_control from authenticated;
grant update (db_enabled) on public.app_control to authenticated;

create or replace function public.sync_version()
returns text language sql stable security definer set search_path = '' as $$
  select case when auth.uid() is not null then version::text end
  from app_private.sync_revision where id = 1
$$;

-- STABLE: dort tablo ve surum ayni MVCC goruntusunden okunur.
-- JSON sonucu REST'in 1000 satir kesintisine ugramaz; RLS aynen uygulanir.
create or replace function public.sync_state(p_revision text default null, p_data boolean default true)
returns jsonb language plpgsql stable security invoker set search_path = '' as $$
declare v_profile public.profiles; v_revision text; v_result jsonb;
begin
  if auth.uid() is null then return jsonb_build_object('needsLogin',true); end if;
  if not public.app_enabled() then return jsonb_build_object('reason','disabled'); end if;
  select * into v_profile from public.profiles where id = auth.uid();
  if not coalesce(v_profile.active,false) or v_profile.school_id is null then
    return jsonb_build_object('reason','inactive');
  end if;
  v_revision := auth.uid()::text || ':' || public.sync_version();
  v_result := jsonb_build_object('ok',true,'role',v_profile.role,'revision',v_revision);
  if not p_data or p_revision = v_revision then return v_result; end if;
  return v_result || jsonb_build_object('rows', jsonb_build_object(
    'students', coalesce((select jsonb_agg(s order by s.name,s.id) from public.students s),'[]'::jsonb),
    'installments', coalesce((select jsonb_agg(i order by i.id) from public.installments i),'[]'::jsonb),
    'payments', coalesce((select jsonb_agg(p order by p.created_at desc,p.id) from public.payments p),'[]'::jsonb),
    'paymentLines', coalesce((select jsonb_agg(l order by l.id) from public.payment_lines l),'[]'::jsonb)
  ));
end $$;

-- Istemciden gelen planin toplamlarini ve odeme alt sinirlarini sunucu da denetler.
create or replace function public.validate_student_plan(p_id uuid)
returns void language plpgsql security invoker set search_path = '' as $$
declare s public.students; t bigint; k bigint;
begin
  if not public.can_use() then raise exception 'Yetkisiz' using errcode='42501'; end if;
  select * into s from public.students where id=p_id;
  if not found then raise exception 'Ogrenci bulunamadi' using errcode='42501'; end if;
  select coalesce(sum(amount) filter(where type='tuition'),0),
         coalesce(sum(amount) filter(where type='stationery'),0) into t,k
  from public.installments where student_id=p_id;
  if t <> s.total_fee or k <> s.stationery_fee then
    raise exception 'Taksit toplami egitim/kirtasiye ucretiyle uyusmuyor' using errcode='23514';
  end if;
  if exists(select 1 from public.installment_state where student_id=p_id and paid_amount>amount) then
    raise exception 'Taksit tutari odenmis tutardan dusuk olamaz' using errcode='23514';
  end if;
end $$;

create or replace function public.save_student_graph(p_student jsonb, p_installments jsonb, p_expected_version bigint default null)
returns void language plpgsql security invoker set search_path = '' as $$
declare s public.students; v_id uuid := (p_student->>'id')::uuid; v_existing public.students;
begin
  if not public.is_admin() then raise exception 'Admin yetkisi gerekir' using errcode='42501'; end if;
  select * into s from jsonb_populate_record(null::public.students,p_student);
  if jsonb_typeof(p_installments) <> 'array' or jsonb_array_length(p_installments) not between 1 and 13 then
    raise exception 'Gecersiz taksit plani';
  end if;
  select * into v_existing from public.students where id=v_id for update;
  if found then
    if v_existing.archived_at is not null or p_expected_version is distinct from v_existing.version then
      raise exception 'Kayit baska bilgisayarda degisti. Kapatip yeniden acin.' using errcode='40001';
    end if;
    update public.students set name=s.name,mother_name=s.mother_name,mother_phone=s.mother_phone,
      father_name=s.father_name,father_phone=s.father_phone,total_fee=s.total_fee,
      stationery_fee=s.stationery_fee,start_month=s.start_month,version=version+1,updated_by=auth.uid()
    where id=v_id;
  else
    if p_expected_version is not null then raise exception 'Kayit bulunamadi'; end if;
    insert into public.students (id,name,mother_name,mother_phone,father_name,father_phone,total_fee,stationery_fee,start_month,created_by)
    values(v_id,s.name,s.mother_name,s.mother_phone,s.father_name,s.father_phone,s.total_fee,s.stationery_fee,s.start_month,auth.uid());
  end if;
  if exists(select 1 from jsonb_to_recordset(p_installments) as x(id uuid,student_id uuid)
    left join public.installments i on i.id=x.id
    where x.student_id is distinct from v_id or (i.id is not null and i.student_id<>v_id)) then
    raise exception 'Taksit baska ogrenciye ait' using errcode='42501';
  end if;
  insert into public.installments(id,student_id,month_index,due_year,amount,type)
  select id,student_id,month_index,due_year,amount,type from jsonb_to_recordset(p_installments)
    as x(id uuid,student_id uuid,month_index smallint,due_year smallint,amount integer,type text)
  on conflict (id) do update set month_index=excluded.month_index,due_year=excluded.due_year,amount=excluded.amount,type=excluded.type;
  -- Odeme bagli eski taksit varsa FK hatasi tum islemi geri alir.
  delete from public.installments where student_id=v_id
    and id not in (select (x->>'id')::uuid from jsonb_array_elements(p_installments) x);
  perform public.validate_student_plan(v_id);
end $$;

create or replace function public.import_students(p_request_id uuid, p_students jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_request app_private.requests; n integer; v_school smallint;
begin
  if auth.uid() is null or not public.is_admin() then raise exception 'Admin yetkisi gerekir' using errcode='42501'; end if;
  v_school := public.current_school_id();
  if v_school is null then raise exception 'Okul tanimli degil' using errcode='42501'; end if;
  if jsonb_typeof(p_students) <> 'array' or jsonb_array_length(p_students) not between 1 and 2000 then
    raise exception 'Tek dosyada 1-2000 ogrenci olmali';
  end if;
  if exists(select 1 from jsonb_array_elements(p_students) g where
    jsonb_typeof(g->'student') is distinct from 'object' or
    jsonb_typeof(g->'installments') is distinct from 'array') then
    raise exception 'Gecersiz Excel verisi';
  end if;
  insert into app_private.requests(id,user_id,kind,payload)
    values(p_request_id,auth.uid(),'import',p_students) on conflict do nothing;
  select * into v_request from app_private.requests where id=p_request_id for update;
  if v_request.user_id<>auth.uid() or v_request.kind<>'import' or v_request.payload<>p_students then
    raise exception 'Islem anahtari uyusmuyor' using errcode='42501';
  end if;
  if v_request.result is not null then return v_request.result; end if;
  -- Iki toplu INSERT: ogrenci basina ag turu yok, hata olursa tamami rollback.
  insert into public.students(id,name,mother_name,mother_phone,father_name,father_phone,total_fee,stationery_fee,start_month,school_id,created_by)
  select (s->>'id')::uuid,s->>'name',coalesce(s->>'mother_name',''),coalesce(s->>'mother_phone',''),
    coalesce(s->>'father_name',''),coalesce(s->>'father_phone',''),(s->>'total_fee')::integer,
    (s->>'stationery_fee')::integer,(s->>'start_month')::smallint,v_school,auth.uid()
  from jsonb_array_elements(p_students) g cross join lateral (select g->'student' as s) q;
  insert into public.installments(id,student_id,month_index,due_year,amount,type)
  select (i->>'id')::uuid,(g->'student'->>'id')::uuid,(i->>'month_index')::smallint,
    (i->>'due_year')::smallint,(i->>'amount')::integer,i->>'type'
  from jsonb_array_elements(p_students) g cross join lateral jsonb_array_elements(g->'installments') i;
  if exists(select 1 from jsonb_array_elements(p_students) g
    where jsonb_array_length(g->'installments') not between 1 and 13
      or (select coalesce(sum((i->>'amount')::integer) filter(where i->>'type'='tuition'),0) from jsonb_array_elements(g->'installments') i) <> (g->'student'->>'total_fee')::integer
      or (select coalesce(sum((i->>'amount')::integer) filter(where i->>'type'='stationery'),0) from jsonb_array_elements(g->'installments') i) <> (g->'student'->>'stationery_fee')::integer) then
    raise exception 'Excel taksit toplamlari gecersiz' using errcode='23514';
  end if;
  n := jsonb_array_length(p_students);
  update app_private.requests set result=jsonb_build_object('count',n) where id=p_request_id;
  return jsonb_build_object('count',n);
end $$;

-- Mevcut makbuzlara dokunmadan yeni numaralari okula gore benzersiz yapar.
create or replace function public.next_receipt_number()
returns text language plpgsql security definer set search_path = '' as $$
declare y smallint := extract(year from current_date); s smallint := public.current_school_id(); n integer;
begin
  if auth.uid() is null or not public.can_use() or s is null then raise exception 'Yetkisiz' using errcode='42501'; end if;
  insert into public.receipt_counters(year,school_id,last_no) values(y,s,1)
  on conflict(year,school_id) do update set last_no=public.receipt_counters.last_no+1 returning last_no into n;
  return 'MKB-'||y||'-O'||s||'-'||lpad(n::text,4,'0');
end $$;

create or replace function public.record_payment_once(p_request_id uuid, p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare r app_private.requests; v_result jsonb; v_id uuid := (p_payload->>'p_student_id')::uuid;
begin
  if auth.uid() is null or not public.can_use() then raise exception 'Yetkisiz' using errcode='42501'; end if;
  if not exists(select 1 from public.students where id=v_id and school_id=public.current_school_id() and archived_at is null) then
    raise exception 'Ogrenciye erisim yok' using errcode='42501';
  end if;
  insert into app_private.requests(id,user_id,kind,payload) values(p_request_id,auth.uid(),'payment',p_payload) on conflict do nothing;
  select * into r from app_private.requests where id=p_request_id for update;
  if r.user_id<>auth.uid() or r.kind<>'payment' or r.payload<>p_payload then raise exception 'Islem anahtari uyusmuyor' using errcode='42501'; end if;
  if r.result is not null then return r.result; end if;
  select to_jsonb(p) into v_result from public.record_payment(v_id,p_payload->>'p_method',p_payload->>'p_note',
    p_payload->'p_lines',coalesce(p_payload->'p_rebalance','[]'::jsonb),coalesce((p_payload->>'p_paid_on')::date,current_date)) p;
  perform public.validate_student_plan(v_id);
  update app_private.requests set result=v_result where id=p_request_id;
  return v_result;
end $$;

create or replace function public.void_payment(p_payment_id uuid,p_reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_student uuid;
begin
  if auth.uid() is null or not public.is_admin() then raise exception 'Yetkisiz' using errcode='42501'; end if;
  select s.id into v_student from public.students s join public.payments p on p.student_id=s.id
    where p.id=p_payment_id and s.school_id=public.current_school_id() for update of s;
  if v_student is null then raise exception 'Odeme bulunamadi' using errcode='42501'; end if;
  update public.payments set voided_at=now(),voided_by=auth.uid(),void_reason=coalesce(p_reason,'')
    where id=p_payment_id and voided_at is null;
  if not found then raise exception 'Odeme zaten iptal edilmis'; end if;
end $$;

-- PUBLIC'ten miras gelen EXECUTE, yalniz anon'dan revoke edilerek kapanmaz.
revoke execute on all functions in schema public from public, anon;
revoke all on all functions in schema app_private from public, anon, authenticated;
revoke all on all tables in schema app_private from public, anon, authenticated;
revoke execute on function public.record_payment(uuid,text,text,jsonb,jsonb,date) from authenticated;
revoke execute on function public.next_receipt_number() from authenticated;
grant execute on function public.sync_version(),public.sync_state(text,boolean),public.validate_student_plan(uuid),
  public.save_student_graph(jsonb,jsonb,bigint),public.import_students(uuid,jsonb),public.record_payment_once(uuid,jsonb) to authenticated;
grant execute on function public.current_role_name(),public.current_school_id(),public.app_enabled(),public.can_use(),public.is_admin(),public.void_payment(uuid,text) to authenticated;
grant usage on schema public to authenticated;
revoke all on public.students,public.installments,public.payments,public.payment_lines,public.profiles,public.app_control,public.settings,public.schools,public.receipt_counters,public.receipt_counters_backup from anon;
grant select on public.profiles,public.app_control,public.schools,public.payments,public.payment_lines,public.installment_state to authenticated;
grant select,insert,update,delete on public.students,public.installments,public.settings to authenticated;

-- Satir basina ayni rol sorgusunu tekrarlamak yerine statement basina hesapla.
drop policy if exists students_read on public.students;
create policy students_read on public.students for select to authenticated
using ((select public.can_use()) and school_id=(select public.current_school_id()));
drop policy if exists students_admin_write on public.students;
create policy students_admin_write on public.students for all to authenticated
using ((select public.is_admin()) and school_id=(select public.current_school_id()))
with check ((select public.is_admin()) and school_id=(select public.current_school_id()));
create index if not exists idx_students_school on public.students(school_id);

notify pgrst, 'reload schema';
commit;
