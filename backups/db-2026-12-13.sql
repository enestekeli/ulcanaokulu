--
-- PostgreSQL database dump
--

\restrict imRUd6bm8sO3d8eTkSHp5uHdZmxnSP1ZgO0eYv6q602EvNnSYL4IJlqfgacXZgf

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.12 (Ubuntu 17.12-1.pgdg26.04+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP POLICY IF EXISTS students_read ON public.students;
DROP POLICY IF EXISTS students_admin_write ON public.students;
DROP POLICY IF EXISTS settings_read ON public.settings;
DROP POLICY IF EXISTS settings_admin_write ON public.settings;
DROP POLICY IF EXISTS schools_read ON public.schools;
DROP POLICY IF EXISTS profiles_self_read ON public.profiles;
DROP POLICY IF EXISTS profiles_admin_read ON public.profiles;
DROP POLICY IF EXISTS payments_read ON public.payments;
DROP POLICY IF EXISTS payment_lines_read ON public.payment_lines;
DROP POLICY IF EXISTS installments_read ON public.installments;
DROP POLICY IF EXISTS installments_admin_write ON public.installments;
DROP POLICY IF EXISTS day_closures_read ON public.day_closures;
DROP POLICY IF EXISTS app_control_read ON public.app_control;
DROP POLICY IF EXISTS app_control_admin_write ON public.app_control;
ALTER TABLE IF EXISTS ONLY public.students DROP CONSTRAINT IF EXISTS students_updated_by_fkey;
ALTER TABLE IF EXISTS ONLY public.students DROP CONSTRAINT IF EXISTS students_school_id_fkey;
ALTER TABLE IF EXISTS ONLY public.students DROP CONSTRAINT IF EXISTS students_created_by_fkey;
ALTER TABLE IF EXISTS ONLY public.settings DROP CONSTRAINT IF EXISTS settings_updated_by_fkey;
ALTER TABLE IF EXISTS ONLY public.receipt_counters DROP CONSTRAINT IF EXISTS receipt_counters_school_id_fkey;
ALTER TABLE IF EXISTS ONLY public.profiles DROP CONSTRAINT IF EXISTS profiles_school_id_fkey;
ALTER TABLE IF EXISTS ONLY public.profiles DROP CONSTRAINT IF EXISTS profiles_id_fkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_voided_by_fkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_student_id_fkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_created_by_fkey;
ALTER TABLE IF EXISTS ONLY public.payment_lines DROP CONSTRAINT IF EXISTS payment_lines_payment_id_fkey;
ALTER TABLE IF EXISTS ONLY public.payment_lines DROP CONSTRAINT IF EXISTS payment_lines_installment_id_fkey;
ALTER TABLE IF EXISTS ONLY public.installments DROP CONSTRAINT IF EXISTS installments_student_id_fkey;
ALTER TABLE IF EXISTS ONLY public.day_closures DROP CONSTRAINT IF EXISTS day_closures_school_id_fkey;
ALTER TABLE IF EXISTS ONLY public.day_closures DROP CONSTRAINT IF EXISTS day_closures_reopened_by_fkey;
ALTER TABLE IF EXISTS ONLY public.day_closures DROP CONSTRAINT IF EXISTS day_closures_closed_by_fkey;
ALTER TABLE IF EXISTS ONLY public.app_control DROP CONSTRAINT IF EXISTS app_control_updated_by_fkey;
DROP TRIGGER IF EXISTS trg_version_student ON public.students;
DROP TRIGGER IF EXISTS trg_sync_revision ON public.students;
DROP TRIGGER IF EXISTS trg_sync_revision ON public.settings;
DROP TRIGGER IF EXISTS trg_sync_revision ON public.profiles;
DROP TRIGGER IF EXISTS trg_sync_revision ON public.payments;
DROP TRIGGER IF EXISTS trg_sync_revision ON public.payment_lines;
DROP TRIGGER IF EXISTS trg_sync_revision ON public.installments;
DROP TRIGGER IF EXISTS trg_sync_revision ON public.day_closures;
DROP TRIGGER IF EXISTS trg_sync_revision ON public.app_control;
DROP TRIGGER IF EXISTS trg_students_touch ON public.students;
DROP TRIGGER IF EXISTS trg_student_version ON public.payments;
DROP TRIGGER IF EXISTS trg_student_version ON public.installments;
DROP TRIGGER IF EXISTS trg_student_school ON public.students;
DROP TRIGGER IF EXISTS trg_profiles_touch ON public.profiles;
DROP TRIGGER IF EXISTS trg_installments_touch ON public.installments;
DROP TRIGGER IF EXISTS trg_guard_payment_line_day ON public.payment_lines;
DROP TRIGGER IF EXISTS trg_guard_payment_day ON public.payments;
DROP INDEX IF EXISTS public.idx_students_school;
DROP INDEX IF EXISTS public.idx_students_active;
DROP INDEX IF EXISTS public.idx_payments_student;
DROP INDEX IF EXISTS public.idx_payments_paid_on;
DROP INDEX IF EXISTS public.idx_lines_payment;
DROP INDEX IF EXISTS public.idx_lines_installment;
DROP INDEX IF EXISTS public.idx_installments_student;
DROP INDEX IF EXISTS public.idx_installments_due;
ALTER TABLE IF EXISTS ONLY public.students DROP CONSTRAINT IF EXISTS students_pkey;
ALTER TABLE IF EXISTS ONLY public.settings DROP CONSTRAINT IF EXISTS settings_pkey;
ALTER TABLE IF EXISTS ONLY public.schools DROP CONSTRAINT IF EXISTS schools_pkey;
ALTER TABLE IF EXISTS ONLY public.receipt_counters DROP CONSTRAINT IF EXISTS receipt_counters_pkey;
ALTER TABLE IF EXISTS ONLY public.profiles DROP CONSTRAINT IF EXISTS profiles_pkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_receipt_no_key;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_pkey;
ALTER TABLE IF EXISTS ONLY public.payment_lines DROP CONSTRAINT IF EXISTS payment_lines_pkey;
ALTER TABLE IF EXISTS ONLY public.installments DROP CONSTRAINT IF EXISTS installments_pkey;
ALTER TABLE IF EXISTS ONLY public.day_closures DROP CONSTRAINT IF EXISTS day_closures_pkey;
ALTER TABLE IF EXISTS ONLY public.app_control DROP CONSTRAINT IF EXISTS app_control_pkey;
ALTER TABLE IF EXISTS ONLY app_private.sync_revision DROP CONSTRAINT IF EXISTS sync_revision_pkey;
ALTER TABLE IF EXISTS ONLY app_private.requests DROP CONSTRAINT IF EXISTS requests_pkey;
ALTER TABLE IF EXISTS public.schools ALTER COLUMN id DROP DEFAULT;
DROP TABLE IF EXISTS public.students;
DROP TABLE IF EXISTS public.settings;
DROP SEQUENCE IF EXISTS public.schools_id_seq;
DROP TABLE IF EXISTS public.schools;
DROP TABLE IF EXISTS public.receipt_counters_backup;
DROP TABLE IF EXISTS public.receipt_counters;
DROP TABLE IF EXISTS public.profiles;
DROP VIEW IF EXISTS public.installment_state;
DROP TABLE IF EXISTS public.payments;
DROP TABLE IF EXISTS public.payment_lines;
DROP TABLE IF EXISTS public.installments;
DROP TABLE IF EXISTS public.day_closures;
DROP TABLE IF EXISTS public.app_control;
DROP TABLE IF EXISTS app_private.sync_revision;
DROP TABLE IF EXISTS app_private.requests;
DROP FUNCTION IF EXISTS public.void_payment(p_payment_id uuid, p_reason text);
DROP FUNCTION IF EXISTS public.validate_student_plan(p_id uuid);
DROP FUNCTION IF EXISTS public.touch_updated_at();
DROP FUNCTION IF EXISTS public.sync_version();
DROP FUNCTION IF EXISTS public.sync_state(p_revision text, p_data boolean);
DROP FUNCTION IF EXISTS public.set_student_school();
DROP FUNCTION IF EXISTS public.set_day_closed(p_day date, p_closed boolean, p_expected_version bigint);
DROP FUNCTION IF EXISTS public.save_student_graph(p_student jsonb, p_installments jsonb, p_expected_version bigint);
DROP FUNCTION IF EXISTS public.rls_auto_enable();
DROP FUNCTION IF EXISTS public.record_payment_once(p_request_id uuid, p_payload jsonb);
DROP FUNCTION IF EXISTS public.record_payment(p_student_id uuid, p_method text, p_note text, p_lines jsonb, p_rebalance jsonb, p_paid_on date);
DROP FUNCTION IF EXISTS public.next_receipt_number();
DROP FUNCTION IF EXISTS public.is_admin();
DROP FUNCTION IF EXISTS public.import_students(p_request_id uuid, p_students jsonb);
DROP FUNCTION IF EXISTS public.handle_new_user();
DROP FUNCTION IF EXISTS public.current_school_id();
DROP FUNCTION IF EXISTS public.current_role_name();
DROP FUNCTION IF EXISTS public.correct_payment(p_payment_id uuid, p_expected_version bigint, p_payload jsonb);
DROP FUNCTION IF EXISTS public.can_use();
DROP FUNCTION IF EXISTS public.archive_student(p_student_id uuid);
DROP FUNCTION IF EXISTS public.app_enabled();
DROP FUNCTION IF EXISTS app_private.version_student();
DROP FUNCTION IF EXISTS app_private.lock_payment_day(p_school smallint, p_day date);
DROP FUNCTION IF EXISTS app_private.guard_payment_line_day();
DROP FUNCTION IF EXISTS app_private.guard_payment_day();
DROP FUNCTION IF EXISTS app_private.bump_student();
DROP FUNCTION IF EXISTS app_private.bump_revision();
DROP FUNCTION IF EXISTS app_private.assert_payment_day_open(p_school smallint, p_day date);
DROP SCHEMA IF EXISTS public;
DROP SCHEMA IF EXISTS app_private;
--
-- Name: app_private; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA app_private;


--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- Name: assert_payment_day_open(smallint, date); Type: FUNCTION; Schema: app_private; Owner: -
--

CREATE FUNCTION app_private.assert_payment_day_open(p_school smallint, p_day date) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  perform app_private.lock_payment_day(p_school,p_day);
  if exists(select 1 from public.day_closures where school_id=p_school and day=p_day and closed) then
    raise exception 'Gun kapali. Once yonetici gunu yeniden acmali.' using errcode='PDC01';
  end if;
end $$;


--
-- Name: bump_revision(); Type: FUNCTION; Schema: app_private; Owner: -
--

CREATE FUNCTION app_private.bump_revision() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  update app_private.sync_revision set version = version + 1 where id = 1;
  return null;
end $$;


--
-- Name: bump_student(); Type: FUNCTION; Schema: app_private; Owner: -
--

CREATE FUNCTION app_private.bump_student() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  if TG_OP <> 'INSERT' then
    update public.students set version = version + 1 where id = old.student_id;
  end if;
  if TG_OP = 'INSERT' or (TG_OP = 'UPDATE' and new.student_id <> old.student_id) then
    update public.students set version = version + 1 where id = new.student_id;
  end if;
  return null;
end $$;


--
-- Name: guard_payment_day(); Type: FUNCTION; Schema: app_private; Owner: -
--

CREATE FUNCTION app_private.guard_payment_day() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare school smallint;
begin
  if TG_OP <> 'INSERT' then
    select school_id into school from public.students where id=old.student_id;
    perform app_private.assert_payment_day_open(school,old.paid_on);
  end if;
  if TG_OP <> 'DELETE' then
    select school_id into school from public.students where id=new.student_id;
    perform app_private.assert_payment_day_open(school,new.paid_on);
    return new;
  end if;
  return old;
end $$;


--
-- Name: guard_payment_line_day(); Type: FUNCTION; Schema: app_private; Owner: -
--

CREATE FUNCTION app_private.guard_payment_line_day() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare school smallint; payment_day date;
begin
  if TG_OP <> 'INSERT' then
    select s.school_id,p.paid_on into school,payment_day from public.payments p
      join public.students s on s.id=p.student_id where p.id=old.payment_id;
    -- Parent DELETE zaten guard_payment_day tarafindan kontrol edildi.
    if found then perform app_private.assert_payment_day_open(school,payment_day); end if;
  end if;
  if TG_OP <> 'DELETE' then
    select s.school_id,p.paid_on into school,payment_day from public.payments p
      join public.students s on s.id=p.student_id where p.id=new.payment_id;
    if found then perform app_private.assert_payment_day_open(school,payment_day); end if;
    return new;
  end if;
  return old;
end $$;


--
-- Name: lock_payment_day(smallint, date); Type: FUNCTION; Schema: app_private; Owner: -
--

CREATE FUNCTION app_private.lock_payment_day(p_school smallint, p_day date) RETURNS void
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
begin
  if p_school is null or p_day is null then raise exception 'Gecersiz odeme gunu'; end if;
  perform pg_catalog.pg_advisory_xact_lock(634000 + p_school::integer, p_day - date '2000-01-01');
end $$;


--
-- Name: version_student(); Type: FUNCTION; Schema: app_private; Owner: -
--

CREATE FUNCTION app_private.version_student() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
begin
  new.version := old.version + 1;
  return new;
end $$;


--
-- Name: app_enabled(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.app_enabled() RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select coalesce((select db_enabled from public.app_control where id = 1), false)
$$;


--
-- Name: archive_student(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.archive_student(p_student_id uuid) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare
  v_school smallint := public.current_school_id();
begin
  if auth.uid() is null or not public.can_use() or v_school is null then
    raise exception 'Yetkisiz' using errcode='42501';
  end if;

  update public.students
     set archived_at = coalesce(archived_at, now()),
         updated_by = auth.uid(),
         version = version + 1
   where id = p_student_id
     and school_id = v_school
     and archived_at is null;

  if not found then
    raise exception 'Ogrenci bulunamadi veya zaten arsivlenmis' using errcode='42501';
  end if;
end $$;


--
-- Name: can_use(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.can_use() RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select public.app_enabled()
    and public.current_role_name() is not null
    and public.current_school_id() is not null
$$;


--
-- Name: correct_payment(uuid, bigint, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.correct_payment(p_payment_id uuid, p_expected_version bigint, p_payload jsonb) RETURNS jsonb
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare v_student uuid; v_day date; v_version bigint; v_result jsonb;
begin
  if auth.uid() is null or not public.is_admin() then raise exception 'Yetkisiz' using errcode='42501'; end if;
  select s.id,p.paid_on into v_student,v_day from public.students s join public.payments p on p.student_id=s.id
    where p.id=p_payment_id and p.voided_at is null and s.archived_at is null and s.school_id=public.current_school_id();
  if v_student is null then raise exception 'Tahsilat bulunamadi veya iptal edilmis'; end if;
  perform app_private.assert_payment_day_open(public.current_school_id(),v_day);
  select version into v_version from public.students where id=v_student for update;
  if p_expected_version is null or v_version <> p_expected_version then raise exception 'Kayit baska bilgisayarda degisti. Listeyi yenileyin.' using errcode='40001'; end if;
  if (p_payload->>'p_student_id')::uuid is distinct from v_student then raise exception 'Ogrenci degistirilemez'; end if;
  perform public.void_payment(p_payment_id,'Tahsilat duzeltildi; yeni makbuz olusturuldu');
  select jsonb_build_object('payment_id',p.payment_id,'receipt_no',p.receipt_no) into v_result
    from public.record_payment(v_student,p_payload->>'p_method',coalesce(p_payload->>'p_note',''),
      p_payload->'p_lines',coalesce(p_payload->'p_rebalance','[]'::jsonb),v_day) p;
  perform public.validate_student_plan(v_student);
  return v_result;
end $$;


--
-- Name: current_role_name(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.current_role_name() RETURNS text
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select role from public.profiles where id = auth.uid() and active
$$;


--
-- Name: current_school_id(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.current_school_id() RETURNS smallint
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select school_id from public.profiles where id = auth.uid() and active = true
$$;


--
-- Name: handle_new_user(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.handle_new_user() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
begin
  -- Rol ve okul atamasi yalnizca DB yoneticisinden gelir.
  insert into public.profiles (id, full_name, role)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', new.email), 'personel')
  on conflict (id) do nothing;
  return new;
end $$;


--
-- Name: import_students(uuid, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.import_students(p_request_id uuid, p_students jsonb) RETURNS jsonb
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare
  v_request app_private.requests;
  n integer;
  v_school smallint := public.current_school_id();
begin
  if auth.uid() is null or not public.can_use() or v_school is null then
    raise exception 'Yetkisiz' using errcode='42501';
  end if;

  if jsonb_typeof(p_students) <> 'array' or jsonb_array_length(p_students) not between 1 and 2000 then
    raise exception 'Tek dosyada 1-2000 ogrenci olmali';
  end if;

  if exists(select 1 from jsonb_array_elements(p_students) g where
    jsonb_typeof(g->'student') is distinct from 'object' or
    jsonb_typeof(g->'installments') is distinct from 'array') then
    raise exception 'Gecersiz Excel verisi';
  end if;

  insert into app_private.requests(id,user_id,kind,payload)
    values(p_request_id,auth.uid(),'import',p_students)
  on conflict do nothing;

  select * into v_request from app_private.requests where id=p_request_id for update;
  if v_request.user_id<>auth.uid() or v_request.kind<>'import' or v_request.payload<>p_students then
    raise exception 'Islem anahtari uyusmuyor' using errcode='42501';
  end if;

  if v_request.result is not null then
    return v_request.result;
  end if;

  insert into public.students(id,name,mother_name,mother_phone,father_name,father_phone,total_fee,stationery_fee,start_month,school_id,created_by)
  select (s->>'id')::uuid,
         s->>'name',
         coalesce(s->>'mother_name',''),
         coalesce(s->>'mother_phone',''),
         coalesce(s->>'father_name',''),
         coalesce(s->>'father_phone',''),
         (s->>'total_fee')::integer,
         (s->>'stationery_fee')::integer,
         (s->>'start_month')::smallint,
         v_school,
         auth.uid()
    from jsonb_array_elements(p_students) g
    cross join lateral (select g->'student' as s) q;

  insert into public.installments(id,student_id,month_index,due_year,amount,type)
  select (i->>'id')::uuid,
         (g->'student'->>'id')::uuid,
         (i->>'month_index')::smallint,
         (i->>'due_year')::smallint,
         (i->>'amount')::integer,
         i->>'type'
    from jsonb_array_elements(p_students) g
    cross join lateral jsonb_array_elements(g->'installments') i;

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


--
-- Name: is_admin(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.is_admin() RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select public.app_enabled() and public.current_role_name() = 'admin'
$$;


--
-- Name: next_receipt_number(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.next_receipt_number() RETURNS text
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare y smallint := extract(year from current_date); s smallint := public.current_school_id(); n integer;
begin
  if auth.uid() is null or not public.can_use() or s is null then raise exception 'Yetkisiz' using errcode='42501'; end if;
  insert into public.receipt_counters(year,school_id,last_no) values(y,s,1)
  on conflict(year,school_id) do update set last_no=public.receipt_counters.last_no+1 returning last_no into n;
  return 'MKB-'||y||'-O'||s||'-'||lpad(n::text,4,'0');
end $$;


--
-- Name: record_payment(uuid, text, text, jsonb, jsonb, date); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.record_payment(p_student_id uuid, p_method text, p_note text, p_lines jsonb, p_rebalance jsonb DEFAULT '[]'::jsonb, p_paid_on date DEFAULT CURRENT_DATE) RETURNS TABLE(payment_id uuid, receipt_no text)
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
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


--
-- Name: record_payment_once(uuid, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.record_payment_once(p_request_id uuid, p_payload jsonb) RETURNS jsonb
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare r app_private.requests; v_result jsonb; v_id uuid := (p_payload->>'p_student_id')::uuid;
  v_day date := coalesce((p_payload->>'p_paid_on')::date,(statement_timestamp() at time zone 'Europe/Istanbul')::date);
begin
  if auth.uid() is null or not public.can_use() then raise exception 'Yetkisiz' using errcode='42501'; end if;
  if not exists(select 1 from public.students where id=v_id and school_id=public.current_school_id() and archived_at is null) then
    raise exception 'Ogrenciye erisim yok' using errcode='42501';
  end if;
  insert into app_private.requests(id,user_id,kind,payload) values(p_request_id,auth.uid(),'payment',p_payload) on conflict do nothing;
  select * into r from app_private.requests where id=p_request_id for update;
  if r.user_id<>auth.uid() or r.kind<>'payment' or r.payload<>p_payload then raise exception 'Islem anahtari uyusmuyor' using errcode='42501'; end if;
  -- Cevabi kaybolan, zaten kayitli odemenin makbuzu kapali gunde de alinabilir.
  if r.result is not null then return r.result; end if;
  perform app_private.assert_payment_day_open(public.current_school_id(),v_day);
  select to_jsonb(p) into v_result from public.record_payment(v_id,p_payload->>'p_method',p_payload->>'p_note',
    p_payload->'p_lines',coalesce(p_payload->'p_rebalance','[]'::jsonb),v_day) p;
  perform public.validate_student_plan(v_id);
  update app_private.requests set result=v_result where id=p_request_id;
  return v_result;
end $$;


--
-- Name: rls_auto_enable(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.rls_auto_enable() RETURNS event_trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
  cmd record;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        EXECUTE format('alter table if exists %s enable row level security', cmd.object_identity);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$$;


--
-- Name: save_student_graph(jsonb, jsonb, bigint); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.save_student_graph(p_student jsonb, p_installments jsonb, p_expected_version bigint DEFAULT NULL::bigint) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare
  s public.students;
  v_id uuid := (p_student->>'id')::uuid;
  v_existing public.students;
  v_school smallint := public.current_school_id();
begin
  if auth.uid() is null or not public.can_use() or v_school is null then
    raise exception 'Yetkisiz' using errcode='42501';
  end if;

  select * into s from jsonb_populate_record(null::public.students,p_student);
  if jsonb_typeof(p_installments) <> 'array' or jsonb_array_length(p_installments) not between 1 and 13 then
    raise exception 'Gecersiz taksit plani';
  end if;

  if exists(select 1 from public.students where id=v_id and school_id<>v_school) then
    raise exception 'Yetkisiz' using errcode='42501';
  end if;

  select * into v_existing from public.students where id=v_id and school_id=v_school for update;
  if found then
    if v_existing.archived_at is not null or p_expected_version is distinct from v_existing.version then
      raise exception 'Kayit baska bilgisayarda degisti. Kapatip yeniden acin.' using errcode='40001';
    end if;
    update public.students
       set name=s.name,
           mother_name=s.mother_name,
           mother_phone=s.mother_phone,
           father_name=s.father_name,
           father_phone=s.father_phone,
           total_fee=s.total_fee,
           stationery_fee=s.stationery_fee,
           start_month=s.start_month,
           version=version+1,
           updated_by=auth.uid()
     where id=v_id and school_id=v_school;
  else
    if p_expected_version is not null then raise exception 'Kayit bulunamadi'; end if;
    insert into public.students (id,name,mother_name,mother_phone,father_name,father_phone,total_fee,stationery_fee,start_month,school_id,created_by)
    values(v_id,s.name,s.mother_name,s.mother_phone,s.father_name,s.father_phone,s.total_fee,s.stationery_fee,s.start_month,v_school,auth.uid());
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

  delete from public.installments where student_id=v_id
    and id not in (select (x->>'id')::uuid from jsonb_array_elements(p_installments) x);

  perform public.validate_student_plan(v_id);
end $$;


--
-- Name: set_day_closed(date, boolean, bigint); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.set_day_closed(p_day date, p_closed boolean, p_expected_version bigint DEFAULT 0) RETURNS jsonb
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare s smallint := public.current_school_id(); r public.day_closures; actor text;
begin
  if auth.uid() is null or not public.is_admin() or s is null then
    raise exception 'Gun kapatma/acma icin admin yetkisi gerekir' using errcode='42501';
  end if;
  if p_day is null or p_closed is null or p_day > (statement_timestamp() at time zone 'Europe/Istanbul')::date then
    raise exception 'Gelecekteki gun kapatilamaz' using errcode='22023';
  end if;
  perform app_private.lock_payment_day(s,p_day);
  select * into r from public.day_closures where school_id=s and day=p_day;
  if coalesce(r.closed,false)=p_closed then return to_jsonb(r); end if;
  if p_expected_version is distinct from coalesce(r.version,0) then
    raise exception 'Gun durumu baska bilgisayarda degisti' using errcode='40001';
  end if;
  select coalesce(full_name,'Admin') into actor from public.profiles where id=auth.uid();
  insert into public.day_closures(school_id,day,closed,closed_at,closed_by,closed_by_name)
    values(s,p_day,true,clock_timestamp(),auth.uid(),actor)
  on conflict(school_id,day) do update set
    closed=p_closed,version=day_closures.version+1,
    closed_at=case when p_closed then clock_timestamp() else day_closures.closed_at end,
    closed_by=case when p_closed then auth.uid() else day_closures.closed_by end,
    closed_by_name=case when p_closed then actor else day_closures.closed_by_name end,
    reopened_at=case when not p_closed then clock_timestamp() else day_closures.reopened_at end,
    reopened_by=case when not p_closed then auth.uid() else day_closures.reopened_by end
  returning * into r;
  return to_jsonb(r);
end $$;


--
-- Name: set_student_school(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.set_student_school() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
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


--
-- Name: sync_state(text, boolean); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sync_state(p_revision text DEFAULT NULL::text, p_data boolean DEFAULT true) RETURNS jsonb
    LANGUAGE plpgsql STABLE
    SET search_path TO ''
    AS $$
declare v_profile public.profiles; v_revision text; v_result jsonb;
begin
  if auth.uid() is null then return jsonb_build_object('needsLogin',true); end if;
  if not public.app_enabled() then return jsonb_build_object('reason','disabled'); end if;
  select * into v_profile from public.profiles where id=auth.uid();
  if not coalesce(v_profile.active,false) or v_profile.school_id is null then return jsonb_build_object('reason','inactive'); end if;
  v_revision := auth.uid()::text || ':' || public.sync_version();
  v_result := jsonb_build_object('ok',true,'role',v_profile.role,'revision',v_revision,
    'businessDate',(statement_timestamp() at time zone 'Europe/Istanbul')::date);
  if not p_data or p_revision=v_revision then return v_result; end if;
  return v_result || jsonb_build_object('rows',jsonb_build_object(
    'students',coalesce((select jsonb_agg(s order by s.name,s.id) from public.students s),'[]'::jsonb),
    'installments',coalesce((select jsonb_agg(i order by i.id) from public.installments i),'[]'::jsonb),
    'payments',coalesce((select jsonb_agg(p order by p.created_at desc,p.id) from public.payments p),'[]'::jsonb),
    'paymentLines',coalesce((select jsonb_agg(l order by l.id) from public.payment_lines l),'[]'::jsonb),
    'dayClosures',coalesce((select jsonb_agg(d order by d.day) from public.day_closures d),'[]'::jsonb)
  ));
end $$;


--
-- Name: sync_version(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sync_version() RETURNS text
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO ''
    AS $$
  select case when auth.uid() is not null then version::text end
  from app_private.sync_revision where id = 1
$$;


--
-- Name: touch_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.touch_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
  new.updated_at := now();
  return new;
end $$;


--
-- Name: validate_student_plan(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_student_plan(p_id uuid) RETURNS void
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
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


--
-- Name: void_payment(uuid, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.void_payment(p_payment_id uuid, p_reason text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $$
declare v_student uuid; v_day date;
begin
  if auth.uid() is null or not public.is_admin() then raise exception 'Yetkisiz' using errcode='42501'; end if;
  select s.id,p.paid_on into v_student,v_day from public.students s join public.payments p on p.student_id=s.id
    where p.id=p_payment_id and s.school_id=public.current_school_id();
  if v_student is null then raise exception 'Odeme bulunamadi' using errcode='42501'; end if;
  perform app_private.assert_payment_day_open(public.current_school_id(),v_day);
  perform 1 from public.students where id=v_student for update;
  update public.payments set voided_at=now(),voided_by=auth.uid(),void_reason=coalesce(p_reason,'')
    where id=p_payment_id and voided_at is null;
  if not found then raise exception 'Odeme zaten iptal edilmis'; end if;
end $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: requests; Type: TABLE; Schema: app_private; Owner: -
--

CREATE TABLE app_private.requests (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    kind text NOT NULL,
    payload jsonb NOT NULL,
    result jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: sync_revision; Type: TABLE; Schema: app_private; Owner: -
--

CREATE TABLE app_private.sync_revision (
    id integer NOT NULL,
    version bigint DEFAULT 1 NOT NULL,
    CONSTRAINT sync_revision_id_check CHECK ((id = 1))
);


--
-- Name: app_control; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.app_control (
    id smallint DEFAULT 1 NOT NULL,
    db_enabled boolean DEFAULT true NOT NULL,
    message text DEFAULT ''::text NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by uuid,
    CONSTRAINT app_control_id_check CHECK ((id = 1))
);


--
-- Name: day_closures; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.day_closures (
    school_id smallint NOT NULL,
    day date NOT NULL,
    closed boolean DEFAULT false NOT NULL,
    version bigint DEFAULT 1 NOT NULL,
    closed_at timestamp with time zone,
    closed_by uuid,
    closed_by_name text,
    reopened_at timestamp with time zone,
    reopened_by uuid
);


--
-- Name: installments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.installments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    student_id uuid NOT NULL,
    month_index smallint NOT NULL,
    due_year smallint NOT NULL,
    amount integer NOT NULL,
    type text DEFAULT 'tuition'::text NOT NULL,
    note text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT installments_amount_check CHECK ((amount >= 0)),
    CONSTRAINT installments_due_year_check CHECK (((due_year >= 2000) AND (due_year <= 2100))),
    CONSTRAINT installments_month_index_check CHECK (((month_index >= 0) AND (month_index <= 11))),
    CONSTRAINT installments_type_check CHECK ((type = ANY (ARRAY['tuition'::text, 'stationery'::text])))
);


--
-- Name: payment_lines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_lines (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    payment_id uuid NOT NULL,
    installment_id uuid NOT NULL,
    amount integer NOT NULL,
    CONSTRAINT payment_lines_amount_check CHECK ((amount > 0))
);


--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    student_id uuid NOT NULL,
    receipt_no text NOT NULL,
    amount integer NOT NULL,
    method text NOT NULL,
    note text DEFAULT ''::text NOT NULL,
    paid_on date DEFAULT CURRENT_DATE NOT NULL,
    voided_at timestamp with time zone,
    voided_by uuid,
    void_reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by uuid DEFAULT auth.uid() NOT NULL,
    CONSTRAINT payments_amount_check CHECK ((amount > 0)),
    CONSTRAINT payments_method_check CHECK ((method = ANY (ARRAY['Nakit'::text, 'Havale/EFT'::text, 'Kredi kartı'::text])))
);


--
-- Name: installment_state; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.installment_state WITH (security_invoker='on') AS
 SELECT i.id,
    i.student_id,
    i.month_index,
    i.due_year,
    i.amount,
    i.type,
    i.note,
    COALESCE(pl.paid, (0)::bigint) AS paid_amount,
    GREATEST((i.amount - COALESCE(pl.paid, (0)::bigint)), (0)::bigint) AS remaining
   FROM (public.installments i
     LEFT JOIN ( SELECT l.installment_id,
            sum(l.amount) AS paid
           FROM (public.payment_lines l
             JOIN public.payments p ON (((p.id = l.payment_id) AND (p.voided_at IS NULL))))
          GROUP BY l.installment_id) pl ON ((pl.installment_id = i.id)));


--
-- Name: profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profiles (
    id uuid NOT NULL,
    full_name text,
    role text DEFAULT 'personel'::text NOT NULL,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    school_id smallint,
    CONSTRAINT profiles_role_check CHECK ((role = ANY (ARRAY['admin'::text, 'personel'::text])))
);


--
-- Name: receipt_counters; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.receipt_counters (
    year smallint NOT NULL,
    school_id smallint NOT NULL,
    last_no integer DEFAULT 0 NOT NULL
);


--
-- Name: receipt_counters_backup; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.receipt_counters_backup (
    year smallint,
    last_no integer
);


--
-- Name: schools; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schools (
    id smallint NOT NULL,
    name text NOT NULL
);


--
-- Name: schools_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.schools_id_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: schools_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.schools_id_seq OWNED BY public.schools.id;


--
-- Name: settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.settings (
    key text NOT NULL,
    value jsonb DEFAULT '{}'::jsonb NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by uuid
);


--
-- Name: students; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.students (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    mother_name text DEFAULT ''::text NOT NULL,
    mother_phone text DEFAULT ''::text NOT NULL,
    father_name text DEFAULT ''::text NOT NULL,
    father_phone text DEFAULT ''::text NOT NULL,
    total_fee integer DEFAULT 0 NOT NULL,
    stationery_fee integer DEFAULT 0 NOT NULL,
    start_month smallint DEFAULT 8 NOT NULL,
    archived_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by uuid,
    updated_by uuid,
    school_id smallint,
    version bigint DEFAULT 0 NOT NULL,
    CONSTRAINT students_name_check CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT students_start_month_check CHECK (((start_month >= 0) AND (start_month <= 11))),
    CONSTRAINT students_stationery_fee_check CHECK ((stationery_fee >= 0)),
    CONSTRAINT students_total_fee_check CHECK ((total_fee >= 0))
);


--
-- Name: schools id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schools ALTER COLUMN id SET DEFAULT nextval('public.schools_id_seq'::regclass);


--
-- Data for Name: requests; Type: TABLE DATA; Schema: app_private; Owner: -
--

COPY app_private.requests (id, user_id, kind, payload, result, created_at) FROM stdin;
ae421d56-27a8-4159-b914-a61b963b4c78	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ağustos öncesi", "p_lines": [{"amount": 16100, "installment_id": "c189540f-1fc0-4f38-bfcf-fa045ee1348c"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48"}	{"payment_id": "9a0df7e6-7001-437d-8fc7-ccf930c7454b", "receipt_no": "MKB-2026-O2-0003"}	2026-09-05 15:17:02.576898+00
fb09ae6c-d692-4114-b8d2-1d6ad9750656	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 23000, "installment_id": "0cafec87-a718-4d99-936a-fd508163c6ef"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "e85e7f7f-1def-4285-8988-fbf8bf7f5146"}	{"payment_id": "51f73b66-7274-42c0-b66c-769a11ca7f68", "receipt_no": "MKB-2026-O2-0004"}	2026-09-05 15:17:39.005544+00
fc450757-2bf8-4bad-a920-a56681ec3f22	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 11500, "installment_id": "4cd2cefc-8027-4738-917e-f185d2752b57"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "9e6c7b72-866a-4112-aa81-d46c33c924af"}	{"payment_id": "a1627892-d172-4ae4-9f9d-fd8d7a79c1ad", "receipt_no": "MKB-2026-O2-0005"}	2026-09-05 15:19:35.977118+00
aceadad4-be17-4ed4-b8d9-91580789b3ce	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 23000, "installment_id": "d37e4254-492e-4bcf-828d-b42347819dfe"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "6de624ee-13ce-4017-9974-d10eeddbe0c9"}	{"payment_id": "7152d589-d33c-4969-a06e-1c3522e6afc1", "receipt_no": "MKB-2026-O2-0006"}	2026-09-05 15:20:04.463282+00
d96f0e25-2781-4244-aaa1-e9234d543ec1	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 6000, "installment_id": "f3bdc02c-590c-426f-a563-1b011b5bd836"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "e8ed4e76-d11d-48ed-b23d-69fa4e1f1031"}	{"payment_id": "0df118c9-ee1b-41aa-8bb3-fb7e19152c91", "receipt_no": "MKB-2026-O2-0007"}	2026-09-05 15:22:02.621431+00
7caf8fa9-910a-439f-b736-148d53e81f7b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 23000, "installment_id": "d9b6e3d7-f057-4836-b687-eb4bc31be14c"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "51d06f92-b878-41b8-91fb-6e645c42aae9"}	{"payment_id": "8ff5ee66-638e-4f37-8db0-e7a50f4c2f90", "receipt_no": "MKB-2026-O2-0008"}	2026-09-05 15:22:20.885555+00
07dc0154-af12-4f2d-aec0-c0d812f810bb	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 23000, "installment_id": "adbb20d1-d9cd-481a-97eb-b9faa1292783"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9"}	{"payment_id": "30898ed2-682b-401c-b126-9e60ca489423", "receipt_no": "MKB-2026-O2-0009"}	2026-09-05 15:22:48.835051+00
0b316a16-af40-4025-877b-407ac83d2b13	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 13000, "installment_id": "081bff46-34af-4c41-8418-8959de1eaf1c"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "ab10bbdd-890e-44c0-abfe-86f9534c46bf"}	{"payment_id": "989f9618-32e9-4461-b8c4-8ee30a53f1ae", "receipt_no": "MKB-2026-O2-0010"}	2026-09-05 15:23:13.100712+00
debcb1e2-546b-4ea2-9f7b-7bb8a0a437e0	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 16100, "installment_id": "ec058089-3fe0-4e67-a263-a4c9a5333bde"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "3dd8b9e3-2ece-49f6-b479-6e57d05d45cc"}	{"payment_id": "f060a57c-4386-4b95-9f29-651a0903c70b", "receipt_no": "MKB-2026-O2-0011"}	2026-09-05 15:23:27.570856+00
38a62265-d68c-47ec-ad0c-583ec98234c3	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 23000, "installment_id": "0fe68e2d-d262-493e-a269-968e0789534d"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "53436d14-e337-463e-af78-280914b287f5"}	{"payment_id": "c588c76b-51f2-43fa-bb27-4a6697533216", "receipt_no": "MKB-2026-O2-0012"}	2026-09-05 15:23:41.664323+00
5591c403-a720-49aa-a7e0-b1a239124fbf	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 6000, "installment_id": "bbcfec85-562e-451d-87b6-475012cc33ac"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "fda0d310-9183-4c6c-904d-ff5bba6793fc"}	{"payment_id": "eb54bfd2-ce89-4471-a27e-c47201855741", "receipt_no": "MKB-2026-O2-0013"}	2026-09-05 15:23:58.594142+00
b5b180c4-b273-4437-aa65-7727e0c6c905	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 12000, "installment_id": "82c1d31c-4478-43cf-a36a-5487c2e5b006"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "c68b7ea1-24d2-430a-8f12-f5fce33a36fc"}	{"payment_id": "8e2427fe-bc2a-40e8-b5ba-be040d9d0e41", "receipt_no": "MKB-2026-O2-0014"}	2026-09-05 15:24:37.984034+00
88355a82-04ee-4960-bc62-d4c746aef7d2	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 11500, "installment_id": "7191d475-b70e-40a5-bca9-89d6493a554a"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "8be32c92-92cd-487e-9075-e7190b0c15ef"}	{"payment_id": "b49e47d1-580d-46be-b18c-37a982b9857c", "receipt_no": "MKB-2026-O2-0015"}	2026-09-05 15:24:58.692631+00
44820dcb-24b2-4aac-9d02-6cbb7dda2cfe	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 12000, "installment_id": "08470e38-7d9d-48b9-8a95-f81d70520983"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3"}	{"payment_id": "8ce4020c-c757-45a1-b1e8-5ed4a14808bb", "receipt_no": "MKB-2026-O2-0016"}	2026-09-05 15:25:24.387648+00
8292531e-f683-4b3e-8642-7927b6914e3f	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 23000, "installment_id": "1a279c91-3dea-4f84-86b4-80308c3141be"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "60614cac-4e0e-4901-9b0c-fc9669fc1367"}	{"payment_id": "d2dd4f7b-65ba-49ab-a90f-40143a434eed", "receipt_no": "MKB-2026-O2-0017"}	2026-09-05 15:25:53.297841+00
19b15a04-dc0a-4b04-af6a-60768dc9cb57	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 23000, "installment_id": "91eb7c4f-54a1-4df7-b675-5df9b0be6df9"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "87c4c0c7-c177-4185-853d-c50eb808b8a2"}	{"payment_id": "2881ed28-12ff-4495-90a9-964f65b2eb87", "receipt_no": "MKB-2026-O2-0018"}	2026-09-05 15:26:02.524489+00
85918e6a-2c05-44eb-9387-45da805044e0	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 23000, "installment_id": "3718ad7d-bd8e-4cd5-901a-ccec23f586b6"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "888bafa8-04ef-4fe1-bd35-1641e3617464"}	{"payment_id": "cfd00b22-b250-4483-859f-954332da8aea", "receipt_no": "MKB-2026-O2-0019"}	2026-09-05 15:26:09.035023+00
2651e24f-7889-44e5-9f4e-c0839e037fb1	dca43f71-f24f-42e0-999b-6edd03615e32	import	[{"student": {"id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "name": "YUSUF KENAN İLHAN", "total_fee": 186200, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "8c9aaaaa-a79f-4511-a33a-234abc8dea32", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "month_index": 8}, {"id": "79e81ecb-d152-4c9a-b4d5-21b6ba279eba", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "month_index": 9}, {"id": "a1401771-dcc3-4252-8b9e-1666de9e2001", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "month_index": 10}, {"id": "4e2b84ae-c092-4dab-a3df-f15382054f37", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "month_index": 11}, {"id": "1c9c6efc-c891-4b44-b246-d6cea8d4b797", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "month_index": 0}, {"id": "74af1a87-1ce2-4671-a1e1-92bf7b66b813", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "month_index": 1}, {"id": "37d99a58-2560-4b08-af0c-66947d35e0b5", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "month_index": 2}, {"id": "e1912801-33d0-4303-8ec5-ace9f6d40c36", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "month_index": 3}, {"id": "e567b275-88bc-4822-a61a-5f10ed4b7d9e", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "month_index": 4}, {"id": "26ee0dda-71d4-487c-99e7-6376129be50a", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "month_index": 5}, {"id": "90367f31-16d4-4360-9838-5009224248d2", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661", "month_index": 8}]}, {"student": {"id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "name": "ALİ KEMAL ÜNSAL", "total_fee": 58800, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 14350}, "installments": [{"id": "5563ac04-40e9-4ddb-83db-fa8ae9b66493", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "month_index": 8}, {"id": "d8e264ce-2c70-4190-884f-487dacad596a", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "month_index": 9}, {"id": "b22640b9-2cf2-499a-9070-f0687600933f", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "month_index": 10}, {"id": "5d6779ea-3e9c-466a-bebb-dc32d4a3bfc2", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "month_index": 11}, {"id": "6c1a1fc4-20bf-4032-9712-e141b46f84be", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "month_index": 0}, {"id": "6d557e0f-2d64-492d-b7d4-b8176e6c28a6", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "month_index": 1}, {"id": "2429cc15-a5d7-411a-8851-567e48444a9e", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "month_index": 2}, {"id": "5deacee2-7c2e-4b56-8a60-eaa2bd170e9e", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "month_index": 3}, {"id": "f39c1d38-cb12-4693-a43f-6f32ab7d1595", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "month_index": 4}, {"id": "01347982-482e-4935-8582-7e7d21b29d52", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "month_index": 5}, {"id": "ca25fd7b-1433-4263-a279-b188fc01a923", "type": "stationery", "amount": 14350, "due_year": 2026, "student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51", "month_index": 8}]}, {"student": {"id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "name": "ALİHAN GÖK", "total_fee": 186200, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "2a5c91ff-888c-4147-bec8-49415725e16c", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "month_index": 8}, {"id": "61f3990a-91c8-4273-bd34-0c5f4a73a9e4", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "month_index": 9}, {"id": "4d9ebcce-fb5c-44da-9906-dfec4d0db765", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "month_index": 10}, {"id": "caa0f8a9-bf40-4aaa-a0d7-f5dbb70c11fd", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "month_index": 11}, {"id": "88a982e6-9ada-4053-8488-2632b640d467", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "month_index": 0}, {"id": "9f68ffc8-8069-4cab-815f-b203eb7acdd5", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "month_index": 1}, {"id": "fa8cc342-4086-4d69-b519-4e33446e3122", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "month_index": 2}, {"id": "12073937-e325-49bb-b1c9-aed948dc2ce7", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "month_index": 3}, {"id": "eb9ed826-d627-456c-9a8c-9fa3b960f50a", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "month_index": 4}, {"id": "a2d61a82-69d9-4b43-835d-414e0adeaaae", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "month_index": 5}, {"id": "32a0b134-d278-4e7b-9456-9cedb01a0356", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53", "month_index": 8}]}, {"student": {"id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "name": "FARUK HİLMİ GÖKBUNAR", "total_fee": 58800, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 14350}, "installments": [{"id": "eefe5656-76cc-4c12-bbb5-6b8b4ef17e89", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "month_index": 8}, {"id": "353cffae-e23a-4e3e-b85b-3ef439273082", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "month_index": 9}, {"id": "afdfad1d-8cc0-41e2-ab78-620e01b757f7", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "month_index": 10}, {"id": "7d8d804b-c2a8-4b9c-9856-d62a9aa37590", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "month_index": 11}, {"id": "1ca1d683-f7ae-4b40-bc26-ddfbea02af2d", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "month_index": 0}, {"id": "8d362149-07b9-4bde-8053-08767ae3bd07", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "month_index": 1}, {"id": "b841ff15-0c47-494a-b25a-90d16816ff6d", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "month_index": 2}, {"id": "a2246e28-38d9-4636-9762-14f0c7181178", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "month_index": 3}, {"id": "94e060dd-a52a-449f-928b-950aeb5780bb", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "month_index": 4}, {"id": "4168261b-78c1-4d35-b187-e3886c156d0e", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "month_index": 5}, {"id": "30edc022-5679-4378-95f4-f70ccee4858c", "type": "stationery", "amount": 14350, "due_year": 2026, "student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd", "month_index": 8}]}, {"student": {"id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "name": "HASAN TUNA SAÇIKARA", "total_fee": 58800, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 14350}, "installments": [{"id": "293d453a-d345-47b3-9780-f9db970fa88e", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "month_index": 8}, {"id": "8cd54a00-4378-4c5f-a626-2bf820883041", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "month_index": 9}, {"id": "3a3c551e-ca8a-4096-959e-7680bde7ab2b", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "month_index": 10}, {"id": "0cecd8db-f5c1-407d-a8fb-5bd41067a6f6", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "month_index": 11}, {"id": "d46f39f6-d321-4241-863b-86c2612a2843", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "month_index": 0}, {"id": "5b91e709-6547-4980-b6b0-f71af52e4843", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "month_index": 1}, {"id": "510089fa-a01b-48fa-a56c-bb15eb557b83", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "month_index": 2}, {"id": "f184b9d4-0e80-4a49-b034-daf2debd469b", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "month_index": 3}, {"id": "ccddc79d-e388-4b04-b8ba-3ece7fc5048d", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "month_index": 4}, {"id": "96efbf54-3ce0-4f8d-8210-4c9ebae01e73", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "month_index": 5}, {"id": "4745250f-6eb2-4f76-84ec-941c8e0f44ce", "type": "stationery", "amount": 14350, "due_year": 2026, "student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247", "month_index": 8}]}, {"student": {"id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "name": "MURAT CAN YAVUZ", "total_fee": 186200, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "b653d2d4-29b5-4088-b335-b6a2e61774f9", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "month_index": 8}, {"id": "b7704c6b-05ba-424b-8a67-452240a3c8b6", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "month_index": 9}, {"id": "5d7bf44b-73cd-487d-a6e1-967924646a50", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "month_index": 10}, {"id": "74d702e7-45cd-4936-8c95-982af21c4395", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "month_index": 11}, {"id": "401e3cf6-9422-4d2f-925b-8b8878ce78a9", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "month_index": 0}, {"id": "249333d0-95f9-4418-add3-6146730e0598", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "month_index": 1}, {"id": "fff3337d-4ede-4ff2-ad1a-33ceb14544ab", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "month_index": 2}, {"id": "de24f25d-74f3-4eff-966a-36a92c8f0c03", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "month_index": 3}, {"id": "ac86a0bc-f7b2-4b0c-8f4d-9748c19afd5b", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "month_index": 4}, {"id": "80331e87-7c0e-42df-b6d0-796633d36363", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "month_index": 5}, {"id": "05612910-33ef-450f-93d2-c0932e6c336b", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf", "month_index": 8}]}, {"student": {"id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "name": "EREN ASAF AKYOL", "total_fee": 210000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "9783c01c-82bc-4c09-93f4-9bbb1c827be2", "type": "tuition", "amount": 21000, "due_year": 2026, "student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "month_index": 8}, {"id": "ca60d7d0-f774-441e-922f-a5440d6d3aa1", "type": "tuition", "amount": 21000, "due_year": 2026, "student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "month_index": 9}, {"id": "8c076735-0e5e-4bdb-97a7-114078219d02", "type": "tuition", "amount": 21000, "due_year": 2026, "student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "month_index": 10}, {"id": "cdfa78fc-df99-4a85-a033-8101e71a76ef", "type": "tuition", "amount": 21000, "due_year": 2026, "student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "month_index": 11}, {"id": "f105d8b6-f7f8-4a64-9f02-55a0366efdb3", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "month_index": 0}, {"id": "03f6b9c4-34c5-43b2-8437-dd33425611f9", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "month_index": 1}, {"id": "96327406-8dbb-4644-8bc7-fbfec245f6b4", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "month_index": 2}, {"id": "b29d301e-ab58-4609-9b35-fd9be7f80284", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "month_index": 3}, {"id": "91ad397c-22f8-4e50-a8a0-da21b9075c3f", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "month_index": 4}, {"id": "45a44242-9ce8-4c71-bfd9-60e79083c66d", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "month_index": 5}, {"id": "faa81ceb-bc2a-4c1a-a807-0fcb45a956cc", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20", "month_index": 8}]}, {"student": {"id": "47578f5f-4362-4af4-b445-92c18c416a5c", "name": "LEYLA ERTEN", "total_fee": 186200, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "689f0477-0cab-4c68-af1d-f7205079c2a4", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "47578f5f-4362-4af4-b445-92c18c416a5c", "month_index": 8}, {"id": "ce2159b5-c945-428e-806b-10f13ed2dd25", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "47578f5f-4362-4af4-b445-92c18c416a5c", "month_index": 9}, {"id": "aadac3dc-bea3-4994-a5f3-8b7f09fae73a", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "47578f5f-4362-4af4-b445-92c18c416a5c", "month_index": 10}, {"id": "c692aeee-78b5-4f73-89f0-d10f37eb5693", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "47578f5f-4362-4af4-b445-92c18c416a5c", "month_index": 11}, {"id": "352072c4-2dec-4aa4-a373-04350fddd791", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "47578f5f-4362-4af4-b445-92c18c416a5c", "month_index": 0}, {"id": "4bea9c06-a18a-4e32-a6a1-eb6a911028ee", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "47578f5f-4362-4af4-b445-92c18c416a5c", "month_index": 1}, {"id": "d794066d-3169-44b6-bb99-fe982081a322", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "47578f5f-4362-4af4-b445-92c18c416a5c", "month_index": 2}, {"id": "b422807a-70f0-45f5-9d72-8136365f6a44", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "47578f5f-4362-4af4-b445-92c18c416a5c", "month_index": 3}, {"id": "45ce0ce6-d084-435d-bcd5-0396fb51435b", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "47578f5f-4362-4af4-b445-92c18c416a5c", "month_index": 4}, {"id": "077c53cb-fb20-40cf-be6b-eef820f59e55", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "47578f5f-4362-4af4-b445-92c18c416a5c", "month_index": 5}, {"id": "39fb752b-8c99-491e-ba77-87b1f557f2c8", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "47578f5f-4362-4af4-b445-92c18c416a5c", "month_index": 8}]}, {"student": {"id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "name": "AMİNE SERRA BOZTEPE", "total_fee": 176400, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "9e213fb5-e421-4eef-bb50-759c9cb3188b", "type": "tuition", "amount": 17640, "due_year": 2026, "student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "month_index": 8}, {"id": "db20790f-0374-46f2-bafe-467e0d683ab3", "type": "tuition", "amount": 17640, "due_year": 2026, "student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "month_index": 9}, {"id": "ca562797-0589-43f5-b182-242c24918346", "type": "tuition", "amount": 17640, "due_year": 2026, "student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "month_index": 10}, {"id": "49bd6fa1-495d-408c-8ab6-5875b7edb8bd", "type": "tuition", "amount": 17640, "due_year": 2026, "student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "month_index": 11}, {"id": "b5e1646f-a0e8-4771-9f78-09fb0b1139ac", "type": "tuition", "amount": 17640, "due_year": 2027, "student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "month_index": 0}, {"id": "90e68172-2fe6-4163-ae38-9d1f33416062", "type": "tuition", "amount": 17640, "due_year": 2027, "student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "month_index": 1}, {"id": "0779273e-591e-40a5-8964-156dfc371288", "type": "tuition", "amount": 17640, "due_year": 2027, "student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "month_index": 2}, {"id": "e524f528-1e46-4004-af5a-506bf5d179ec", "type": "tuition", "amount": 17640, "due_year": 2027, "student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "month_index": 3}, {"id": "282ac7f1-aefc-42f0-8b1d-e7617ea0df5c", "type": "tuition", "amount": 17640, "due_year": 2027, "student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "month_index": 4}, {"id": "0675b009-c373-46d9-8a0f-0e4735920853", "type": "tuition", "amount": 17640, "due_year": 2027, "student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "month_index": 5}, {"id": "8a64a35d-9f66-40db-aa0e-77015901868d", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7", "month_index": 8}]}, {"student": {"id": "77054410-bff0-4d0c-af21-dab690de16b4", "name": "AYŞE GÜLDEREN KARAER", "total_fee": 58800, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 14350}, "installments": [{"id": "258f302d-88fc-4e9c-9c84-d63723ba77a5", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "77054410-bff0-4d0c-af21-dab690de16b4", "month_index": 8}, {"id": "5b9b1170-b9ce-4cf5-aa16-663a4f8680a4", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "77054410-bff0-4d0c-af21-dab690de16b4", "month_index": 9}, {"id": "d0a900ca-d537-4d47-becf-23833c3800f6", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "77054410-bff0-4d0c-af21-dab690de16b4", "month_index": 10}, {"id": "f1c5caef-d9cf-43f0-ae0c-8a3c3fda8023", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "77054410-bff0-4d0c-af21-dab690de16b4", "month_index": 11}, {"id": "ef20587a-bdcd-4d5a-96d6-7d3a19edca5e", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "77054410-bff0-4d0c-af21-dab690de16b4", "month_index": 0}, {"id": "30cec0c2-a55c-452e-88d6-66cbf93ac61e", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "77054410-bff0-4d0c-af21-dab690de16b4", "month_index": 1}, {"id": "5125c75d-0f57-40fc-ad27-efcc58e32680", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "77054410-bff0-4d0c-af21-dab690de16b4", "month_index": 2}, {"id": "04e76faf-96da-43c3-b445-103cbba61173", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "77054410-bff0-4d0c-af21-dab690de16b4", "month_index": 3}, {"id": "e0b10ffa-cae5-4057-9893-8a9e55d21525", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "77054410-bff0-4d0c-af21-dab690de16b4", "month_index": 4}, {"id": "d6d504d7-f60f-4122-a9ea-747542107653", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "77054410-bff0-4d0c-af21-dab690de16b4", "month_index": 5}, {"id": "62eb15ff-83d9-4753-adfd-c6e2cc747508", "type": "stationery", "amount": 14350, "due_year": 2026, "student_id": "77054410-bff0-4d0c-af21-dab690de16b4", "month_index": 8}]}, {"student": {"id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "name": "ALİ TUNA YILDIRIM", "total_fee": 186200, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "c84dc705-6272-422b-9b7c-37a58dff5bae", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "month_index": 8}, {"id": "a8491e61-6c87-46d6-bc5c-61157a508e37", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "month_index": 9}, {"id": "4544d1e1-9bb4-4201-8633-64340eaa1c99", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "month_index": 10}, {"id": "011735a3-9bbb-4183-8074-842f2fcd34b3", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "month_index": 11}, {"id": "09c741db-01df-490d-8fe7-1e38a3df2c84", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "month_index": 0}, {"id": "cac208c5-6e95-4f7e-8326-9e436d33eff4", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "month_index": 1}, {"id": "68bb0304-c267-44ef-a02a-9799f1b81fcd", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "month_index": 2}, {"id": "ef7af522-f8d0-4041-a303-e49d054e5c80", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "month_index": 3}, {"id": "d3ce9924-23bf-4dbc-9d5c-b52ebd8cfb67", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "month_index": 4}, {"id": "0d465655-5094-4174-b50e-af0a6f222a36", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "month_index": 5}, {"id": "6b316f18-0802-4220-86fe-eebd735e7356", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97", "month_index": 8}]}, {"student": {"id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "name": "ZÜMRA ARSLAN", "total_fee": 190000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "d084d6b5-1e67-42f2-a7f6-2f913a0f4df5", "type": "tuition", "amount": 19000, "due_year": 2026, "student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "month_index": 8}, {"id": "97a05d31-d11b-42da-9e90-322abe955b8c", "type": "tuition", "amount": 19000, "due_year": 2026, "student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "month_index": 9}, {"id": "babda9cf-11b1-4431-b556-3650f16fd8f3", "type": "tuition", "amount": 19000, "due_year": 2026, "student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "month_index": 10}, {"id": "3ca439a3-20d3-4353-9937-81a69efa6a2c", "type": "tuition", "amount": 19000, "due_year": 2026, "student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "month_index": 11}, {"id": "c18d87f5-bdf3-4d64-9759-d20daa723d74", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "month_index": 0}, {"id": "c65dc302-b852-482b-b984-0dedfd8e126f", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "month_index": 1}, {"id": "5f0f0fad-2dc2-4d1a-98ae-a74db7635226", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "month_index": 2}, {"id": "92c6d015-61c6-4c5f-8ca7-175318ff4693", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "month_index": 3}, {"id": "e2d94e0a-c187-433e-80b2-d3612a8e6637", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "month_index": 4}, {"id": "0a3bdd72-776d-4541-826c-de81cccbbc11", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "month_index": 5}, {"id": "ee8155d7-df75-4886-9a12-f05caf181280", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4", "month_index": 8}]}, {"student": {"id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "name": "ZEYNEP KOÇKAN", "total_fee": 186200, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "176322e9-69ca-4840-94b2-0fa5ccde9f26", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "month_index": 8}, {"id": "aa946cb3-d055-44d0-8c5a-3aafdb5b2224", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "month_index": 9}, {"id": "bd936c1d-937d-4141-aa97-a7ce9a6dc834", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "month_index": 10}, {"id": "eb05c19d-8026-4b95-a8a3-918da041ed0c", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "month_index": 11}, {"id": "cdbd3942-d057-4fd8-85cb-30962cead364", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "month_index": 0}, {"id": "32a161cf-08cb-43e9-a7e2-a4cc189d8823", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "month_index": 1}, {"id": "a5b683b4-3875-46ca-9bc4-419a59c2acc2", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "month_index": 2}, {"id": "08a62583-6f1f-4347-86bd-3e0744d105ec", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "month_index": 3}, {"id": "c78ea2a8-ced2-471a-b866-0771a62d525e", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "month_index": 4}, {"id": "5acd6f6b-3c94-4640-935a-f25b3e0f9024", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "month_index": 5}, {"id": "5f8b04cd-e446-47b0-82a6-e3725cd6b85a", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45", "month_index": 8}]}, {"student": {"id": "902205cf-820f-46db-ac33-e3949d352771", "name": "DEFNE ÇORAK", "total_fee": 147000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "c7e83d28-42d7-4b22-9229-60c9541c27dc", "type": "tuition", "amount": 14700, "due_year": 2026, "student_id": "902205cf-820f-46db-ac33-e3949d352771", "month_index": 8}, {"id": "ffd732e1-b56f-43ad-ab3f-fc27ed942c24", "type": "tuition", "amount": 14700, "due_year": 2026, "student_id": "902205cf-820f-46db-ac33-e3949d352771", "month_index": 9}, {"id": "deefb9da-92d1-4605-8003-1b9036329720", "type": "tuition", "amount": 14700, "due_year": 2026, "student_id": "902205cf-820f-46db-ac33-e3949d352771", "month_index": 10}, {"id": "be150e4d-e7ec-4b64-b22e-293006a99681", "type": "tuition", "amount": 14700, "due_year": 2026, "student_id": "902205cf-820f-46db-ac33-e3949d352771", "month_index": 11}, {"id": "6887741c-e8da-45a7-ab7a-73cc70c947bd", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "902205cf-820f-46db-ac33-e3949d352771", "month_index": 0}, {"id": "5cd8abb4-d4ab-4d2f-8447-dc5cb9f5d2f3", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "902205cf-820f-46db-ac33-e3949d352771", "month_index": 1}, {"id": "add68dd4-c052-48e4-a6e0-d4177217a74d", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "902205cf-820f-46db-ac33-e3949d352771", "month_index": 2}, {"id": "40291a68-a8fc-4bb6-b5a0-419c813a603c", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "902205cf-820f-46db-ac33-e3949d352771", "month_index": 3}, {"id": "800749cd-2cb2-4ff4-a401-18269458354d", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "902205cf-820f-46db-ac33-e3949d352771", "month_index": 4}, {"id": "9cf28494-6cc6-4d88-8567-1d9e1d7b6fbc", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "902205cf-820f-46db-ac33-e3949d352771", "month_index": 5}, {"id": "566266ba-509b-4b5f-8e6e-a202fceecadd", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "902205cf-820f-46db-ac33-e3949d352771", "month_index": 8}]}, {"student": {"id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "name": "ECRİN LİNA KARAN", "total_fee": 58800, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 14350}, "installments": [{"id": "211be7c9-53b5-43cd-a557-c0802f7df525", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "month_index": 8}, {"id": "77ca58a3-7bb8-4c38-b250-fa12ff5b23c3", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "month_index": 9}, {"id": "44362609-ebac-4519-a018-4825185f9bb5", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "month_index": 10}, {"id": "e545f50c-1ae2-49e7-8e6f-04bd48068432", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "month_index": 11}, {"id": "85478af0-fee6-46bb-8009-2be65564d6d4", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "month_index": 0}, {"id": "9bbbe8c9-d4a2-4af1-b2ee-d48deeeee121", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "month_index": 1}, {"id": "d548ddfe-0d78-4d32-9ba1-cd509ff79fa1", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "month_index": 2}, {"id": "3c02f87e-b107-459f-8ca6-606145cfd3c1", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "month_index": 3}, {"id": "a3d159b2-01bf-452c-8da3-4ff73fb43c4b", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "month_index": 4}, {"id": "1e517ddb-cbd0-4731-a2be-d5d82158965c", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "month_index": 5}, {"id": "0146e23d-a2d4-4871-920a-76682098b1c3", "type": "stationery", "amount": 14350, "due_year": 2026, "student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c", "month_index": 8}]}, {"student": {"id": "3e631836-51c5-4de7-97bd-364a3a12224a", "name": "ELİF ECE YOLERİ", "total_fee": 186200, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "7b4cc89c-39bd-4be0-94e2-81eea53e60c0", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "3e631836-51c5-4de7-97bd-364a3a12224a", "month_index": 8}, {"id": "10708949-697b-40a9-bcaa-0c5580881336", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "3e631836-51c5-4de7-97bd-364a3a12224a", "month_index": 9}, {"id": "7609cf14-6676-466f-82f6-2dabc36ae911", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "3e631836-51c5-4de7-97bd-364a3a12224a", "month_index": 10}, {"id": "d13be986-f847-4c26-8115-5b942016d509", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "3e631836-51c5-4de7-97bd-364a3a12224a", "month_index": 11}, {"id": "61e702e9-e4c1-4fed-9f1d-435f1fab487e", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "3e631836-51c5-4de7-97bd-364a3a12224a", "month_index": 0}, {"id": "fc28d557-3fa9-4e73-8569-a79570ece87e", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "3e631836-51c5-4de7-97bd-364a3a12224a", "month_index": 1}, {"id": "57d45654-4714-41cc-a8f3-b9a8868ae951", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "3e631836-51c5-4de7-97bd-364a3a12224a", "month_index": 2}, {"id": "bb9a0c09-8aa4-415f-b02e-898a1b84216d", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "3e631836-51c5-4de7-97bd-364a3a12224a", "month_index": 3}, {"id": "f2015ab2-69d7-4358-acc3-26ed872796e0", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "3e631836-51c5-4de7-97bd-364a3a12224a", "month_index": 4}, {"id": "01e1708b-3dfa-4d48-9018-3041de1ed2b3", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "3e631836-51c5-4de7-97bd-364a3a12224a", "month_index": 5}, {"id": "c77d150e-e9c8-4d76-839f-2bb8731dfed1", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "3e631836-51c5-4de7-97bd-364a3a12224a", "month_index": 8}]}, {"student": {"id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "name": "HÜMANUR FAZLIOĞLU", "total_fee": 140000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "29858834-ebea-4db7-9e93-60a7db212014", "type": "tuition", "amount": 14000, "due_year": 2026, "student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "month_index": 8}, {"id": "95356fcd-5e46-465b-8c63-77f018ec761b", "type": "tuition", "amount": 14000, "due_year": 2026, "student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "month_index": 9}, {"id": "37948ad5-a129-43e2-87ee-c5feb738a1c1", "type": "tuition", "amount": 14000, "due_year": 2026, "student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "month_index": 10}, {"id": "bc8c7af9-40b6-4404-ba84-8adddf99df78", "type": "tuition", "amount": 14000, "due_year": 2026, "student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "month_index": 11}, {"id": "5e40f047-e6fd-4e3f-b913-378772adf720", "type": "tuition", "amount": 14000, "due_year": 2027, "student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "month_index": 0}, {"id": "c6a38876-774f-4898-963d-77ee50b020ae", "type": "tuition", "amount": 14000, "due_year": 2027, "student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "month_index": 1}, {"id": "9dfc657c-8824-48f1-8e8b-71664bb8d84f", "type": "tuition", "amount": 14000, "due_year": 2027, "student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "month_index": 2}, {"id": "d974aa89-88c3-42ab-9de5-6ba425f66077", "type": "tuition", "amount": 14000, "due_year": 2027, "student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "month_index": 3}, {"id": "fb955824-ae02-4a9b-b0e9-e078d3aa92c4", "type": "tuition", "amount": 14000, "due_year": 2027, "student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "month_index": 4}, {"id": "26bc4f3f-2407-4686-bb4b-c3b6984a222f", "type": "tuition", "amount": 14000, "due_year": 2027, "student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "month_index": 5}, {"id": "eca5505c-fdc5-427a-ba9c-fa862b6f9d93", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea", "month_index": 8}]}, {"student": {"id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "name": "FATİH SELİM BİLİCAN", "total_fee": 160000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "a02eea72-03c8-44d5-beb7-2b8615a1380a", "type": "tuition", "amount": 16000, "due_year": 2026, "student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "month_index": 8}, {"id": "a4f57dac-d56c-4beb-940b-a0c7056a041f", "type": "tuition", "amount": 16000, "due_year": 2026, "student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "month_index": 9}, {"id": "50b80fb3-64e2-4c31-b4f0-ec137e471b08", "type": "tuition", "amount": 16000, "due_year": 2026, "student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "month_index": 10}, {"id": "704d9377-bde2-498a-930a-604312c2f057", "type": "tuition", "amount": 16000, "due_year": 2026, "student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "month_index": 11}, {"id": "01f0588a-8096-4b6f-8cda-613ca2f7d4c5", "type": "tuition", "amount": 16000, "due_year": 2027, "student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "month_index": 0}, {"id": "76ac1f56-3bd5-402c-a7d3-20b0010b3eb1", "type": "tuition", "amount": 16000, "due_year": 2027, "student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "month_index": 1}, {"id": "9552bf92-70a8-442e-80a5-4cf398b52966", "type": "tuition", "amount": 16000, "due_year": 2027, "student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "month_index": 2}, {"id": "d7c3e281-77ff-4d03-91fe-e0d9a487a531", "type": "tuition", "amount": 16000, "due_year": 2027, "student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "month_index": 3}, {"id": "c3cf5fa2-2050-45b2-9c47-d1feed8b0351", "type": "tuition", "amount": 16000, "due_year": 2027, "student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "month_index": 4}, {"id": "8e24b1d3-df74-4e54-9934-8490a57508a2", "type": "tuition", "amount": 16000, "due_year": 2027, "student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "month_index": 5}, {"id": "4432d944-fa52-42d5-964f-bb576487ea72", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec", "month_index": 8}]}, {"student": {"id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "name": "RAMAZAN EYMEN AKSU", "total_fee": 180000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "cca27a8b-774f-40f8-9057-4266130d11b5", "type": "tuition", "amount": 18000, "due_year": 2026, "student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "month_index": 8}, {"id": "d1963ea1-4420-4e78-9b83-dc7527606e25", "type": "tuition", "amount": 18000, "due_year": 2026, "student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "month_index": 9}, {"id": "99bfb887-037e-4ffc-9a9c-fe8c238fda04", "type": "tuition", "amount": 18000, "due_year": 2026, "student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "month_index": 10}, {"id": "6bce5077-ace3-4caa-8063-49c42f9ce384", "type": "tuition", "amount": 18000, "due_year": 2026, "student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "month_index": 11}, {"id": "9585faa7-3d2c-4b17-8b67-1312d617fdda", "type": "tuition", "amount": 18000, "due_year": 2027, "student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "month_index": 0}, {"id": "0358b511-beaf-44bc-a7b7-4d5d294873b2", "type": "tuition", "amount": 18000, "due_year": 2027, "student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "month_index": 1}, {"id": "614a1a19-0279-448a-b853-db7cb96d35b0", "type": "tuition", "amount": 18000, "due_year": 2027, "student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "month_index": 2}, {"id": "8d4ddb5b-188f-43ae-b2d2-4abb6a339fbb", "type": "tuition", "amount": 18000, "due_year": 2027, "student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "month_index": 3}, {"id": "cab93e42-c702-42d4-bc3e-9ed80f23b553", "type": "tuition", "amount": 18000, "due_year": 2027, "student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "month_index": 4}, {"id": "2e2f6c4a-7e1a-41f7-8391-421e19fb6bf6", "type": "tuition", "amount": 18000, "due_year": 2027, "student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "month_index": 5}, {"id": "19d65a20-6165-4cb7-9744-b1d3336c95b4", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257", "month_index": 8}]}, {"student": {"id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "name": "SELİMHAN ÖZPINAR", "total_fee": 58800, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 14350}, "installments": [{"id": "58bd2900-5397-48b1-8cad-41b00f1206f0", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "month_index": 8}, {"id": "d06f8f1b-a904-4bf6-b7f0-bd1d930f51bd", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "month_index": 9}, {"id": "a6cfaadc-2121-4b72-9cac-b2c0fb39aeed", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "month_index": 10}, {"id": "9be1f046-ea3f-47b4-8db9-581136ba63aa", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "month_index": 11}, {"id": "7303d3af-42f0-455d-b24c-5134525c67b8", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "month_index": 0}, {"id": "73cb7f18-b961-4d48-93d1-01eb207b9db0", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "month_index": 1}, {"id": "0324a382-b632-4433-b733-f0083c99509f", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "month_index": 2}, {"id": "8b90c5b9-0c49-4c6f-8140-a9820120fc80", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "month_index": 3}, {"id": "bfc8d135-457f-466c-83a7-e7a0fd1e7648", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "month_index": 4}, {"id": "4bbb05a3-39d6-4a35-94a0-ec5a00fe76bc", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "month_index": 5}, {"id": "95c16162-5985-4c83-be78-3d53c9f25fdf", "type": "stationery", "amount": 14350, "due_year": 2026, "student_id": "11b85357-3ae9-434f-99f0-b1dbb10655f3", "month_index": 8}]}, {"student": {"id": "59765618-dba6-41d7-837e-03d8f5786570", "name": "AHMET SELİM ÜNAL", "total_fee": 58800, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 14350}, "installments": [{"id": "bf104ac2-56d7-46c8-a9c6-c198a6da8299", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "59765618-dba6-41d7-837e-03d8f5786570", "month_index": 8}, {"id": "97d7dbbe-9bfa-46bd-9e42-8a482fee7b55", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "59765618-dba6-41d7-837e-03d8f5786570", "month_index": 9}, {"id": "61a9f149-a6fc-4d1b-aebe-c478ddc32959", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "59765618-dba6-41d7-837e-03d8f5786570", "month_index": 10}, {"id": "fa654b2e-7307-4479-a133-8e6b5dafff43", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "59765618-dba6-41d7-837e-03d8f5786570", "month_index": 11}, {"id": "af4a93e4-f09d-4d7e-844b-e5e6ee68dfc9", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "59765618-dba6-41d7-837e-03d8f5786570", "month_index": 0}, {"id": "44428340-3893-4093-9cfc-7eff41073ca7", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "59765618-dba6-41d7-837e-03d8f5786570", "month_index": 1}, {"id": "60816f79-dc86-467b-9042-bc4aa85ac021", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "59765618-dba6-41d7-837e-03d8f5786570", "month_index": 2}, {"id": "6e85573e-7e0e-42d9-a8d5-e1030bab1a0f", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "59765618-dba6-41d7-837e-03d8f5786570", "month_index": 3}, {"id": "3a6f7d88-5dc0-448a-a00c-7a73bcc896f0", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "59765618-dba6-41d7-837e-03d8f5786570", "month_index": 4}, {"id": "35f149f2-5b51-48b4-8680-f4aab8fdf9b5", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "59765618-dba6-41d7-837e-03d8f5786570", "month_index": 5}, {"id": "a6a596f9-7c80-4415-a388-b457ff2dd66f", "type": "stationery", "amount": 14350, "due_year": 2026, "student_id": "59765618-dba6-41d7-837e-03d8f5786570", "month_index": 8}]}, {"student": {"id": "727ef462-56bf-4891-8706-4b1820e46600", "name": "AHSEN UÇARKUŞ", "total_fee": 205000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "3149c29b-5869-4414-8725-ab673c4d2fe4", "type": "tuition", "amount": 20500, "due_year": 2026, "student_id": "727ef462-56bf-4891-8706-4b1820e46600", "month_index": 8}, {"id": "be18bbc4-d36d-45df-ab80-deda9f7af064", "type": "tuition", "amount": 20500, "due_year": 2026, "student_id": "727ef462-56bf-4891-8706-4b1820e46600", "month_index": 9}, {"id": "0d058be9-f323-4334-9ee0-36b49a09739f", "type": "tuition", "amount": 20500, "due_year": 2026, "student_id": "727ef462-56bf-4891-8706-4b1820e46600", "month_index": 10}, {"id": "67895e7b-960f-4fb7-9081-b87344f0038c", "type": "tuition", "amount": 20500, "due_year": 2026, "student_id": "727ef462-56bf-4891-8706-4b1820e46600", "month_index": 11}, {"id": "f17ad782-74d5-42e6-af48-200fefe66e36", "type": "tuition", "amount": 20500, "due_year": 2027, "student_id": "727ef462-56bf-4891-8706-4b1820e46600", "month_index": 0}, {"id": "321c695c-9c4a-4268-94d8-8b31a27aef6b", "type": "tuition", "amount": 20500, "due_year": 2027, "student_id": "727ef462-56bf-4891-8706-4b1820e46600", "month_index": 1}, {"id": "fdb43c72-142a-478d-9b21-247736f26a92", "type": "tuition", "amount": 20500, "due_year": 2027, "student_id": "727ef462-56bf-4891-8706-4b1820e46600", "month_index": 2}, {"id": "04d23c63-e535-480f-9faf-8ef22e91d436", "type": "tuition", "amount": 20500, "due_year": 2027, "student_id": "727ef462-56bf-4891-8706-4b1820e46600", "month_index": 3}, {"id": "4afb5de3-9ddf-47b9-9062-f983dfe9a119", "type": "tuition", "amount": 20500, "due_year": 2027, "student_id": "727ef462-56bf-4891-8706-4b1820e46600", "month_index": 4}, {"id": "e95af4d0-1cae-4d30-91e2-a5f2e5e24e89", "type": "tuition", "amount": 20500, "due_year": 2027, "student_id": "727ef462-56bf-4891-8706-4b1820e46600", "month_index": 5}, {"id": "0d0c5268-94bd-4340-85b1-6e916d468c67", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "727ef462-56bf-4891-8706-4b1820e46600", "month_index": 8}]}, {"student": {"id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "name": "DEFNE ÇAKMAK", "total_fee": 186200, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "5041cb53-994a-4725-bf51-735478a2b15d", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "month_index": 8}, {"id": "8769f12a-4c7a-4c11-9ca7-528d4faaf675", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "month_index": 9}, {"id": "fd5f1214-25d5-4502-ba99-159cf52e0acc", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "month_index": 10}, {"id": "18310901-ae5e-4a7f-90e6-1840dbdb8e43", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "month_index": 11}, {"id": "6a3d30a9-aea5-458e-aca4-364c9cfb884a", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "month_index": 0}, {"id": "19d049eb-fd5f-46e4-90d9-d08e66908a51", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "month_index": 1}, {"id": "5d9a254c-0b0b-438b-88d7-ba7ce61dcecd", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "month_index": 2}, {"id": "4ea43b11-0c66-48ea-a25e-a8ced1fd944a", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "month_index": 3}, {"id": "9ea6832d-c2a0-4289-86b6-0c39423592e7", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "month_index": 4}, {"id": "feb544e6-099b-4c5a-9670-674ff6535aa4", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "month_index": 5}, {"id": "e630831e-87fb-4141-9872-57be1ae1c2ae", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633", "month_index": 8}]}, {"student": {"id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "name": "EVA SAYIN", "total_fee": 210000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "06a15cb8-89d8-41c9-979d-c39ad3f7b9e0", "type": "tuition", "amount": 21000, "due_year": 2026, "student_id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "month_index": 8}, {"id": "fad612b6-90a3-48b3-8b89-cf1dde3a61c1", "type": "tuition", "amount": 21000, "due_year": 2026, "student_id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "month_index": 9}, {"id": "3739cc57-3c8b-478e-8184-f35c1d3a9b3f", "type": "tuition", "amount": 21000, "due_year": 2026, "student_id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "month_index": 10}, {"id": "34213a66-abf9-4c4b-824e-238742975916", "type": "tuition", "amount": 21000, "due_year": 2026, "student_id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "month_index": 11}, {"id": "6a1fbc6b-a3e9-4c30-9790-d6ed5b7b855f", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "month_index": 0}, {"id": "4150ce42-bb22-4682-8130-45dba5af4a75", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "month_index": 1}, {"id": "a6a6c292-6415-40fd-9f52-146943189d3c", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "month_index": 2}, {"id": "70f90379-48db-46f5-a8ce-0faae8aac07f", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "month_index": 3}, {"id": "31e9e63e-3c5d-44b3-93b4-76703e21d135", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "month_index": 4}, {"id": "234fa742-dad9-4dce-bd38-cc797827e1db", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "month_index": 5}, {"id": "39763338-33c2-4d5a-9a22-53100a525d4c", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "656c3637-a7ca-4377-aac5-791f7f3187f6", "month_index": 8}]}, {"student": {"id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "name": "FERİHA ZEYNEP DEMİRAĞ", "total_fee": 58800, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 14350}, "installments": [{"id": "d41fe332-1140-4184-9939-1737d5a34adf", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "month_index": 8}, {"id": "1b285032-288e-4d90-ad75-d032a6c4b145", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "month_index": 9}, {"id": "de9da291-9186-4d48-9df9-04d162ad63fe", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "month_index": 10}, {"id": "f0cc8c78-82c4-406a-9007-986ef01f9344", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "month_index": 11}, {"id": "ddc4dc26-2ed0-44ce-8399-9da309cc9913", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "month_index": 0}, {"id": "64557782-c2ca-45c7-98ff-07d1c21ce3bb", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "month_index": 1}, {"id": "379a86dd-548c-4272-9fa4-dd0ebad9f45f", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "month_index": 2}, {"id": "ca0a0a8b-e070-4d95-bfa0-6b273ef406cc", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "month_index": 3}, {"id": "7a3a7fa7-3ca0-48e0-961d-c711730cd809", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "month_index": 4}, {"id": "75a3536d-9576-4949-a83e-14b1681b5609", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "month_index": 5}, {"id": "56087e78-33cf-4548-a6ac-9764bf6e3a35", "type": "stationery", "amount": 14350, "due_year": 2026, "student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8", "month_index": 8}]}, {"student": {"id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "name": "NEHİR İPEK YONCA", "total_fee": 150000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "1d176867-a93b-45bb-a82a-a3cee4acc822", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "month_index": 8}, {"id": "4fb547ec-d862-42e1-ade9-0f0b584303f3", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "month_index": 9}, {"id": "a091615b-060d-4475-a0e9-3d9afc408999", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "month_index": 10}, {"id": "0fc80f4f-7057-4b50-997e-3fd2bfed75b9", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "month_index": 11}, {"id": "50d34b98-e535-42c5-907f-8fe702663aff", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "month_index": 0}, {"id": "68460901-26b1-413f-b0c7-f04055230026", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "month_index": 1}, {"id": "5ee0d2c1-b634-48d1-a956-11ea348dacc6", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "month_index": 2}, {"id": "13ab089b-8e0c-45dd-a476-ed7b14cfe2d8", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "month_index": 3}, {"id": "6d901070-0848-4022-995b-e49a5cf93c43", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "month_index": 4}, {"id": "d4176803-f5fd-4b50-bde8-b66ec025ef0f", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "month_index": 5}, {"id": "77218145-d941-4926-b12b-af8718c20176", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "ea0b2527-174f-43ec-a15a-de07d37a88ff", "month_index": 8}]}, {"student": {"id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "name": "AHMET EMİN OKAN", "total_fee": 150000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "5c4bc6c5-1ebe-43c9-aaef-b909663d71f2", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "month_index": 8}, {"id": "d60c0928-019d-44bd-bec3-7c609fcb4216", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "month_index": 9}, {"id": "7dc8d6e8-4f46-425b-b6f0-aa595eee6858", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "month_index": 10}, {"id": "26495732-4c95-4831-b19b-f0092f55567c", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "month_index": 11}, {"id": "d3b2926a-9e11-4e62-8143-9b645ba2a447", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "month_index": 0}, {"id": "ff35ef6f-c878-4166-820e-7582a881f952", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "month_index": 1}, {"id": "a11bce75-a9ad-4356-bb6b-bbf7d80ec580", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "month_index": 2}, {"id": "68dec660-3006-40d4-bdf8-13af5647a076", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "month_index": 3}, {"id": "2d287b72-e692-47c1-8987-e4b2438ecbd2", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "month_index": 4}, {"id": "1e040ef0-391c-4c48-93db-cf6fdc551009", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "month_index": 5}, {"id": "10fb0423-8a00-4719-a29e-d79ee8ca7bc1", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5", "month_index": 8}]}, {"student": {"id": "0e29a922-e989-4b76-922d-fe68fe139d52", "name": "EMİNE SENA GENÇTÜRK", "total_fee": 58800, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 14350}, "installments": [{"id": "11068d23-890d-4506-9741-427816dd20eb", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "0e29a922-e989-4b76-922d-fe68fe139d52", "month_index": 8}, {"id": "b85fd9fc-42e7-4fcc-8d81-f00abc945764", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "0e29a922-e989-4b76-922d-fe68fe139d52", "month_index": 9}, {"id": "d3e86583-8aa5-4f43-9a1a-0df27b957a53", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "0e29a922-e989-4b76-922d-fe68fe139d52", "month_index": 10}, {"id": "94cf1a48-0cfb-47f3-af71-a962309a1a9b", "type": "tuition", "amount": 5880, "due_year": 2026, "student_id": "0e29a922-e989-4b76-922d-fe68fe139d52", "month_index": 11}, {"id": "7584ddb2-0595-4785-afb6-f362492b5801", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "0e29a922-e989-4b76-922d-fe68fe139d52", "month_index": 0}, {"id": "bbbe6ab7-5010-42f3-be5f-fccb0ab9f7ee", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "0e29a922-e989-4b76-922d-fe68fe139d52", "month_index": 1}, {"id": "259c8940-84d2-4f3b-b936-d5ca17d252c2", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "0e29a922-e989-4b76-922d-fe68fe139d52", "month_index": 2}, {"id": "9c46c558-3e79-4efb-a108-2bb4f91714e3", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "0e29a922-e989-4b76-922d-fe68fe139d52", "month_index": 3}, {"id": "e2a206ee-e3a9-4e5a-b3d0-650f7817dec7", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "0e29a922-e989-4b76-922d-fe68fe139d52", "month_index": 4}, {"id": "f83d829d-99de-4bb4-b8bc-2df5327ce7dd", "type": "tuition", "amount": 5880, "due_year": 2027, "student_id": "0e29a922-e989-4b76-922d-fe68fe139d52", "month_index": 5}, {"id": "a0894425-5b15-4501-82cc-539f5e18653f", "type": "stationery", "amount": 14350, "due_year": 2026, "student_id": "0e29a922-e989-4b76-922d-fe68fe139d52", "month_index": 8}]}, {"student": {"id": "289e3911-43be-49ad-b121-42f85b8d52ca", "name": "KEREM YEDEKÇİ", "total_fee": 150000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "93fe1aed-e383-4fb6-ac63-8225de13b8bb", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "289e3911-43be-49ad-b121-42f85b8d52ca", "month_index": 8}, {"id": "2552afbf-f34c-4704-be6a-64a631af58de", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "289e3911-43be-49ad-b121-42f85b8d52ca", "month_index": 9}, {"id": "3540d933-482e-4ef8-8b4b-b378a75474c7", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "289e3911-43be-49ad-b121-42f85b8d52ca", "month_index": 10}, {"id": "2b3381a7-7a84-4be7-b599-47a1107896ec", "type": "tuition", "amount": 15000, "due_year": 2026, "student_id": "289e3911-43be-49ad-b121-42f85b8d52ca", "month_index": 11}, {"id": "02f57c35-58fc-4c5d-b25c-26c7caca64f3", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "289e3911-43be-49ad-b121-42f85b8d52ca", "month_index": 0}, {"id": "793b3ae2-e23e-4d39-87f3-b24ab36a09a1", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "289e3911-43be-49ad-b121-42f85b8d52ca", "month_index": 1}, {"id": "7da84b38-e601-4eb3-ab99-e254f1e21e3a", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "289e3911-43be-49ad-b121-42f85b8d52ca", "month_index": 2}, {"id": "54ae4cea-f9c1-481c-a1a0-4f0504dfae16", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "289e3911-43be-49ad-b121-42f85b8d52ca", "month_index": 3}, {"id": "b8bf99c6-d835-4ca7-9aca-c1bf1986abe6", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "289e3911-43be-49ad-b121-42f85b8d52ca", "month_index": 4}, {"id": "299fa74b-b9cc-4e65-8b1e-071afb769c7d", "type": "tuition", "amount": 15000, "due_year": 2027, "student_id": "289e3911-43be-49ad-b121-42f85b8d52ca", "month_index": 5}, {"id": "a58ccf2a-134e-4690-adab-0e037ce0f881", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "289e3911-43be-49ad-b121-42f85b8d52ca", "month_index": 8}]}, {"student": {"id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "name": "MASAL DUA TAŞKIRAN", "total_fee": 186200, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "4cbb6758-96c0-4d3b-b73e-928d88bd5223", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "month_index": 8}, {"id": "24e1c7e9-b5b4-491a-bcca-6c899a30776c", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "month_index": 9}, {"id": "fd3e774b-283d-453d-86fd-c9b949394d40", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "month_index": 10}, {"id": "cec6e7f7-c347-44d0-a0a6-d6c61dd0bb45", "type": "tuition", "amount": 18620, "due_year": 2026, "student_id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "month_index": 11}, {"id": "1acdeace-73a2-4181-9ab6-b8ea535bcb05", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "month_index": 0}, {"id": "593c683e-b83d-4391-a694-da7b3203cd62", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "month_index": 1}, {"id": "5f92871d-a288-4f54-ae77-d0c8d95d832d", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "month_index": 2}, {"id": "ea92f450-782b-4895-a3d8-5046abda3425", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "month_index": 3}, {"id": "77778149-a0d2-4110-b285-a36a041759b7", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "month_index": 4}, {"id": "2b60d948-9736-43e6-8da7-c597b44443aa", "type": "tuition", "amount": 18620, "due_year": 2027, "student_id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "month_index": 5}, {"id": "0fe73e2d-9fc5-48e8-8cb0-1ea4dce1f300", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "2d9ba7dc-f54c-4769-b698-578ba1b485df", "month_index": 8}]}, {"student": {"id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "name": "MEHMET SELMAN CANEL", "total_fee": 147000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "045673c2-1211-4549-8af6-3d13a13dc058", "type": "tuition", "amount": 14700, "due_year": 2026, "student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "month_index": 8}, {"id": "5ed229fd-52ba-4ec0-97eb-c644cdabae13", "type": "tuition", "amount": 14700, "due_year": 2026, "student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "month_index": 9}, {"id": "cc93a01a-5577-4e72-9093-a0908cff740c", "type": "tuition", "amount": 14700, "due_year": 2026, "student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "month_index": 10}, {"id": "7f2cfe95-b37a-4ff9-b39b-aa1be9f21a37", "type": "tuition", "amount": 14700, "due_year": 2026, "student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "month_index": 11}, {"id": "6cd66a79-0f25-4646-a52f-a2c2a2cb21c1", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "month_index": 0}, {"id": "f09d825c-7536-4ce6-8871-f2a881a80d05", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "month_index": 1}, {"id": "58103a58-1aab-42fd-aeef-e88340bb8669", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "month_index": 2}, {"id": "0028fc14-4512-4e5f-b0d8-3e1a0c2aa344", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "month_index": 3}, {"id": "2eed37c9-3dd8-4a24-a384-c242abcc368e", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "month_index": 4}, {"id": "38744a5d-747a-46be-838f-37284e67101b", "type": "tuition", "amount": 14700, "due_year": 2027, "student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "month_index": 5}, {"id": "6842904f-aff0-4f54-bf99-770c4edaa1ac", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c", "month_index": 8}]}, {"student": {"id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "name": "SELİMHAN BAŞPINAR", "total_fee": 45000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 14350}, "installments": [{"id": "57d08d25-fe31-40b6-95e1-066d7f77f15b", "type": "tuition", "amount": 4500, "due_year": 2026, "student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "month_index": 8}, {"id": "a3eb01b1-1c05-474b-94d7-3e44926fec60", "type": "tuition", "amount": 4500, "due_year": 2026, "student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "month_index": 9}, {"id": "08f65fbe-c5b6-4aa6-abf3-49341a115432", "type": "tuition", "amount": 4500, "due_year": 2026, "student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "month_index": 10}, {"id": "ab8647e3-d381-45d5-8c86-bf20f84d743e", "type": "tuition", "amount": 4500, "due_year": 2026, "student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "month_index": 11}, {"id": "71fbf904-90cf-42d4-a876-5054a2ed60d3", "type": "tuition", "amount": 4500, "due_year": 2027, "student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "month_index": 0}, {"id": "a358e291-de44-4651-9565-2aad2fbaabca", "type": "tuition", "amount": 4500, "due_year": 2027, "student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "month_index": 1}, {"id": "c8711e4e-aff3-4845-982d-5b1f36b6903c", "type": "tuition", "amount": 4500, "due_year": 2027, "student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "month_index": 2}, {"id": "1050d54e-ac46-4c12-a27f-544485bef5ae", "type": "tuition", "amount": 4500, "due_year": 2027, "student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "month_index": 3}, {"id": "24fb3032-a371-420a-bdf1-3378f01a56fd", "type": "tuition", "amount": 4500, "due_year": 2027, "student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "month_index": 4}, {"id": "854b4e89-ad6d-4d42-a536-5fb985e4aad0", "type": "tuition", "amount": 4500, "due_year": 2027, "student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "month_index": 5}, {"id": "25e66d14-5a48-44e8-b0ba-8f3e840f163c", "type": "stationery", "amount": 14350, "due_year": 2026, "student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c", "month_index": 8}]}, {"student": {"id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "name": "YUSUF ERDEM ÖZTÜRK", "total_fee": 190000, "father_name": "", "mother_name": "", "start_month": 8, "father_phone": "", "mother_phone": "", "stationery_fee": 20500}, "installments": [{"id": "d4e20b7f-884d-4722-914c-e3e213d09293", "type": "tuition", "amount": 19000, "due_year": 2026, "student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "month_index": 8}, {"id": "37c8c0a0-f228-49bc-98e7-bbffa67951d5", "type": "tuition", "amount": 19000, "due_year": 2026, "student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "month_index": 9}, {"id": "65850b41-b44d-4ea8-ad8f-2019fc6ca3b9", "type": "tuition", "amount": 19000, "due_year": 2026, "student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "month_index": 10}, {"id": "5fe6e937-d096-48ef-8f7d-0d32f5b2ce70", "type": "tuition", "amount": 19000, "due_year": 2026, "student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "month_index": 11}, {"id": "248176e6-712e-44fa-9b31-1ee05c891be8", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "month_index": 0}, {"id": "48b3d6b5-a9e4-4777-a36d-01e247d404f0", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "month_index": 1}, {"id": "87e79479-2898-4807-b250-53ebf84179ec", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "month_index": 2}, {"id": "ee6544af-5621-4c24-b310-4b1bb21a9c19", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "month_index": 3}, {"id": "b48c4958-65a8-4652-af56-7c4fadc21c09", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "month_index": 4}, {"id": "cc464337-f498-4537-8080-ef655dda32b5", "type": "tuition", "amount": 19000, "due_year": 2027, "student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "month_index": 5}, {"id": "392ff2fb-c040-4988-a059-a4bfb755181e", "type": "stationery", "amount": 20500, "due_year": 2026, "student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0", "month_index": 8}]}]	{"count": 33}	2026-09-05 15:28:42.658365+00
b4bd83fb-3f84-42d1-b661-0cb652a4de06	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 15800, "installment_id": "b728ef10-1972-49b6-941e-d6586c2de67d"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "6de624ee-13ce-4017-9974-d10eeddbe0c9"}	{"payment_id": "aa56423b-5b95-45d7-ba86-583fa6f72199", "receipt_no": "MKB-2026-O2-0020"}	2026-09-05 15:31:59.983026+00
3c17e220-af1c-4f19-888a-44ab28668ee3	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 100000, "installment_id": "bff1425a-b9db-45cf-b027-a9d60c472515"}], "p_method": "Nakit", "p_rebalance": [{"amount": 100000, "installment_id": "bff1425a-b9db-45cf-b027-a9d60c472515"}, {"amount": 11112, "installment_id": "259f9464-c722-4c14-b2a8-124021d68ecf"}, {"amount": 11111, "installment_id": "34e25207-666b-40bd-93cf-4b3d0847255a"}, {"amount": 11111, "installment_id": "65b343e7-7a1e-4895-8682-43102fe45fd7"}, {"amount": 11111, "installment_id": "22b42446-38a1-44bd-9bed-963716cc7ddc"}, {"amount": 11111, "installment_id": "3b7e3e30-bfca-40c2-b7d1-59d7ab0ef531"}, {"amount": 11111, "installment_id": "8a0ac814-dad2-4edb-a231-68d681af0407"}, {"amount": 11111, "installment_id": "622044a3-4eae-4e89-8ab5-a7e89f988016"}, {"amount": 11111, "installment_id": "7892b32c-2100-40c3-936c-c382ab5a882a"}, {"amount": 11111, "installment_id": "ad2cfac2-23aa-4637-8dbe-7ff03c9113b6"}], "p_student_id": "c98275ac-5c79-424b-a79b-d5e1d6eca1e2"}	{"payment_id": "f6cc0c8d-0091-43e3-807e-61a8ab255136", "receipt_no": "MKB-2026-O2-0021"}	2026-09-05 15:32:29.049206+00
6aecb1e7-0cb6-4a04-ac08-dfb8d8a4ce82	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 190000, "installment_id": "4e9ab90b-7605-4615-a6cb-460d1c9188d5"}], "p_method": "Nakit", "p_rebalance": [{"amount": 190000, "installment_id": "4e9ab90b-7605-4615-a6cb-460d1c9188d5"}, {"amount": 0, "installment_id": "beed6c86-f5e2-4dc7-8784-19e73db13e1c"}, {"amount": 0, "installment_id": "dedb9845-7447-43f0-b388-b520ed7b73dd"}, {"amount": 0, "installment_id": "10944442-ee84-4e39-a3fd-76aea70d3921"}, {"amount": 0, "installment_id": "1c247365-be8f-4907-a41a-e18038031dd2"}, {"amount": 0, "installment_id": "3aca1523-e62e-48d5-acf4-910cb0b2f40f"}, {"amount": 0, "installment_id": "b52f523b-1427-4cd7-8df9-d3e616ca15cc"}, {"amount": 0, "installment_id": "4841ea91-597e-430b-adb8-89f2397f0e2d"}, {"amount": 0, "installment_id": "35fa49bb-41c9-4843-9ff3-f1cf8ee7e4f6"}, {"amount": 0, "installment_id": "881b621a-c05f-4d2a-a8b0-9ff540c742d8"}], "p_student_id": "7a5e4817-975f-486c-8ef7-682154e664c9"}	{"payment_id": "959e9232-4dd4-4fa8-a96d-0c89e17a2bfd", "receipt_no": "MKB-2026-O2-0022"}	2026-09-05 15:32:53.675781+00
ba4b5fd7-3970-48f9-b927-f6c338871f67	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 200000, "installment_id": "a910a9f0-1601-42fb-a919-5607413747a2"}], "p_method": "Nakit", "p_rebalance": [{"amount": 200000, "installment_id": "a910a9f0-1601-42fb-a919-5607413747a2"}, {"amount": 0, "installment_id": "a513add1-4246-4d07-b38c-1b592999a72a"}, {"amount": 0, "installment_id": "0b122401-be40-4a7f-9661-d9ca5eb490a4"}, {"amount": 0, "installment_id": "d28ad45c-12c9-45e4-bffb-3a7e6e41f5f5"}, {"amount": 0, "installment_id": "4fafa776-40bd-4669-a592-c1a718d23aa8"}, {"amount": 0, "installment_id": "6add872c-4a20-4bc1-968f-f9aacdb1fa78"}, {"amount": 0, "installment_id": "49028419-363b-4dbb-8012-1aaae4823c79"}, {"amount": 0, "installment_id": "771d88a1-0fb1-4337-884d-f303a0ec94a9"}, {"amount": 0, "installment_id": "98cb41ea-dada-4b5e-9d96-57b95521d097"}, {"amount": 0, "installment_id": "a41e9a86-9e3d-4268-911c-dffe3943d24f"}], "p_student_id": "51d06f92-b878-41b8-91fb-6e645c42aae9"}	{"payment_id": "71eed40a-7702-402a-9ebf-393a0e7fdf84", "receipt_no": "MKB-2026-O2-0023"}	2026-09-05 15:33:09.829245+00
8fb54eeb-3862-4012-88ab-a389df8d2565	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 14000, "installment_id": "e8cf884e-4bfc-43b6-9af3-392a7e240845"}], "p_method": "Nakit", "p_rebalance": [{"amount": 33600, "installment_id": "e8cf884e-4bfc-43b6-9af3-392a7e240845"}, {"amount": 19600, "installment_id": "cd6b8233-f018-4e47-b621-3f7d92abca6d"}, {"amount": 19600, "installment_id": "9c57684f-fde2-4391-859e-ac6607020c9b"}, {"amount": 19600, "installment_id": "6dc7e814-f7a7-4ba2-8f23-9f8816a27fab"}, {"amount": 19600, "installment_id": "6bc5f81c-f0ea-4ac4-936e-fd2335d88ccb"}, {"amount": 19600, "installment_id": "e5008d1a-6e72-47e5-b0a8-a7bc2b3bc6a8"}, {"amount": 19600, "installment_id": "1823433f-c448-4fa8-a45e-61f2e6d66e02"}, {"amount": 19600, "installment_id": "db772aef-2f2a-4d9b-96b8-f82c117ffa74"}, {"amount": 19600, "installment_id": "631e1717-6255-43b9-b979-c6526ee0dc0e"}, {"amount": 19600, "installment_id": "3b4080d8-bff6-4b89-b7c3-8f63799eca7b"}], "p_student_id": "96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0"}	{"payment_id": "3761d521-f414-4af9-94b6-e589ea9dbe45", "receipt_no": "MKB-2026-O2-0024"}	2026-09-05 15:33:32.804797+00
f3cd6bd0-968d-4244-b2ba-35c0ab533209	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 14350, "installment_id": "0146e23d-a2d4-4871-920a-76682098b1c3"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c"}	{"payment_id": "33f529c6-a8d3-4106-a9db-8397255fc855", "receipt_no": "MKB-2026-O1-0003"}	2026-09-05 15:38:02.01239+00
a042c91e-d03c-42ca-87b8-885fcaf3742e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 14350, "installment_id": "30edc022-5679-4378-95f4-f70ccee4858c"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd"}	{"payment_id": "1cc3ab2c-10ae-4fb4-ae4d-1675a63594d3", "receipt_no": "MKB-2026-O1-0004"}	2026-09-05 15:38:18.609445+00
d3f33d4f-c53e-45bd-a958-afd17c385673	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 14350, "installment_id": "a6a596f9-7c80-4415-a388-b457ff2dd66f"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "59765618-dba6-41d7-837e-03d8f5786570"}	{"payment_id": "ed17df6b-573f-40dd-b044-8b314c7a7b3a", "receipt_no": "MKB-2026-O1-0001"}	2026-09-05 15:37:31.125494+00
7d068a2d-ff58-48e6-aae2-bfb20f575d66	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 7500, "installment_id": "5a0bf35b-f60c-4eeb-b78f-787f0920fb3f"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "718b8915-9a42-49ac-a144-31f204d587e6"}	{"payment_id": "773240f3-2b33-416b-9a7e-a680bcc19d89", "receipt_no": "MKB-2026-O1-0002"}	2026-09-05 15:37:47.80736+00
8821fa78-8896-40d8-8f5f-ac5e5b8733a6	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 10250, "installment_id": "2ad74adc-fa5e-4ecc-9531-3cd9cb5bcf1b"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "bde922ac-a850-452b-b665-13806341773b"}	{"payment_id": "59b8837f-18f6-490e-9695-556ced9979bd", "receipt_no": "MKB-2026-O1-0005"}	2026-09-05 15:38:33.735893+00
488d08bd-5781-4f3f-81e7-431adcd5a79a	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 14350, "installment_id": "4745250f-6eb2-4f76-84ec-941c8e0f44ce"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247"}	{"payment_id": "99c3be67-5051-4b41-8af6-7599deeb79ea", "receipt_no": "MKB-2026-O1-0006"}	2026-09-05 15:38:56.98931+00
760ee82c-7d9b-4d28-bc19-8057b38f2b5b	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 20500, "installment_id": "39fb752b-8c99-491e-ba77-87b1f557f2c8"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "47578f5f-4362-4af4-b445-92c18c416a5c"}	{"payment_id": "406c973a-6bde-4c0a-84ff-6fa9d7548828", "receipt_no": "MKB-2026-O1-0007"}	2026-09-05 15:39:18.04779+00
7b0e6fbb-eae9-4620-808c-08638e96a54c	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 20500, "installment_id": "05612910-33ef-450f-93d2-c0932e6c336b"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf"}	{"payment_id": "a680bcd5-f701-4147-bb41-958022d73de3", "receipt_no": "MKB-2026-O1-0008"}	2026-09-05 15:39:37.135575+00
846432f9-8481-4612-88c0-763cdc972f52	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "13495,4", "p_lines": [{"amount": 20500, "installment_id": "ee8155d7-df75-4886-9a12-f05caf181280"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "babf0588-52fd-477d-8aab-9b82d08f29f4"}	{"payment_id": "2484ed44-5a84-4dd0-a5e5-4617e9db1d51", "receipt_no": "MKB-2026-O1-0009"}	2026-09-05 15:40:36.36621+00
171bffba-d1ce-41c6-91fb-123791db4967	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 120000, "installment_id": "66afe040-ef31-4400-9478-8d18c7be1d11"}], "p_method": "Nakit", "p_rebalance": [{"amount": 120000, "installment_id": "66afe040-ef31-4400-9478-8d18c7be1d11"}, {"amount": 1445, "installment_id": "b62de39f-56a9-4cfe-9890-a20a22dee7bf"}, {"amount": 1445, "installment_id": "ecc46b2c-dc2e-4ba9-adff-5dbfe70c5aa4"}, {"amount": 1445, "installment_id": "5731b9d6-9c82-489d-982d-de55fe88e6d6"}, {"amount": 1445, "installment_id": "bfb1109f-a4c5-42d4-b327-d139c1fae37d"}, {"amount": 1444, "installment_id": "4fd19d9f-513a-4950-a10b-22dac9047e00"}, {"amount": 1444, "installment_id": "72d6d4d7-2784-45a7-9444-388816e5a88b"}, {"amount": 1444, "installment_id": "f2af192f-b2c0-4651-9c3f-2b73559642c6"}, {"amount": 1444, "installment_id": "70b40490-553a-42d0-b237-d3c7427a6372"}, {"amount": 1444, "installment_id": "745750bc-3e3e-4d7b-b088-de6cab424572"}], "p_student_id": "e081d721-9a20-4ca4-835a-f4cce87d0c02"}	{"payment_id": "2482ebf7-03ef-4622-9e38-38947860ce5b", "receipt_no": "MKB-2026-O1-0010"}	2026-09-05 15:41:20.46017+00
2761b2f5-3fc5-4436-ad90-6d58f1d93361	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "21f918ff-26d3-44c0-b3ec-087bdf210942"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0"}	{"payment_id": "900117fe-998d-459b-a7ba-ba2614ef4a48", "receipt_no": "MKB-2026-O2-0037"}	2026-09-05 17:23:33.643368+00
e6e87741-840d-44b2-812e-05060be7a7e7	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 4270, "installment_id": "a381f766-f353-4ad3-b15f-8ef5b49bc8c0"}], "p_method": "Nakit", "p_rebalance": [{"amount": 22463, "installment_id": "a381f766-f353-4ad3-b15f-8ef5b49bc8c0"}, {"amount": 18193, "installment_id": "7e2d9187-d5ca-4e07-baeb-21d51a6130e9"}, {"amount": 18193, "installment_id": "016216dd-9e9a-449b-84ea-fd5ccfadfcd9"}, {"amount": 18193, "installment_id": "f199d018-c328-444a-8b09-c613d96c3597"}, {"amount": 18193, "installment_id": "96a084b2-84ac-4924-a5d6-4a8cd692f6c8"}, {"amount": 18193, "installment_id": "c71cf713-1095-4548-a55e-eee1a79067b1"}, {"amount": 18193, "installment_id": "540b37eb-a011-4807-8771-ea2f31c37ff4"}, {"amount": 18193, "installment_id": "843727f4-50b6-4f25-b52b-31990f1237e2"}, {"amount": 18193, "installment_id": "1880766a-0dcf-4b9e-9f01-85849120d737"}, {"amount": 18193, "installment_id": "dbdd6106-e512-4999-81a7-88935f88fe28"}], "p_student_id": "718b8915-9a42-49ac-a144-31f204d587e6"}	{"payment_id": "90bb8102-a6ab-4f49-b25c-f5a8ff82045d", "receipt_no": "MKB-2026-O1-0011"}	2026-09-05 15:41:36.086265+00
8b90d43a-0ac4-41cf-a551-dd3c78953495	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 18000, "installment_id": "689f0477-0cab-4c68-af1d-f7205079c2a4"}], "p_method": "Nakit", "p_rebalance": [{"amount": 34820, "installment_id": "689f0477-0cab-4c68-af1d-f7205079c2a4"}, {"amount": 16820, "installment_id": "ce2159b5-c945-428e-806b-10f13ed2dd25"}, {"amount": 16820, "installment_id": "aadac3dc-bea3-4994-a5f3-8b7f09fae73a"}, {"amount": 16820, "installment_id": "c692aeee-78b5-4f73-89f0-d10f37eb5693"}, {"amount": 16820, "installment_id": "352072c4-2dec-4aa4-a373-04350fddd791"}, {"amount": 16820, "installment_id": "4bea9c06-a18a-4e32-a6a1-eb6a911028ee"}, {"amount": 16820, "installment_id": "d794066d-3169-44b6-bb99-fe982081a322"}, {"amount": 16820, "installment_id": "b422807a-70f0-45f5-9d72-8136365f6a44"}, {"amount": 16820, "installment_id": "45ce0ce6-d084-435d-bcd5-0396fb51435b"}, {"amount": 16820, "installment_id": "077c53cb-fb20-40cf-be6b-eef820f59e55"}], "p_student_id": "47578f5f-4362-4af4-b445-92c18c416a5c"}	{"payment_id": "78a81f3f-658c-4a82-ae83-4dc2673ddaed", "receipt_no": "MKB-2026-O1-0013"}	2026-09-05 15:42:15.695475+00
daf076a4-b9fe-4ccc-adf9-f17ddf191bd8	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 31175, "installment_id": "b653d2d4-29b5-4088-b335-b6a2e61774f9"}], "p_method": "Nakit", "p_rebalance": [{"amount": 31175, "installment_id": "b653d2d4-29b5-4088-b335-b6a2e61774f9"}, {"amount": 17225, "installment_id": "b7704c6b-05ba-424b-8a67-452240a3c8b6"}, {"amount": 17225, "installment_id": "5d7bf44b-73cd-487d-a6e1-967924646a50"}, {"amount": 17225, "installment_id": "74d702e7-45cd-4936-8c95-982af21c4395"}, {"amount": 17225, "installment_id": "401e3cf6-9422-4d2f-925b-8b8878ce78a9"}, {"amount": 17225, "installment_id": "249333d0-95f9-4418-add3-6146730e0598"}, {"amount": 17225, "installment_id": "fff3337d-4ede-4ff2-ad1a-33ceb14544ab"}, {"amount": 17225, "installment_id": "de24f25d-74f3-4eff-966a-36a92c8f0c03"}, {"amount": 17225, "installment_id": "ac86a0bc-f7b2-4b0c-8f4d-9748c19afd5b"}, {"amount": 17225, "installment_id": "80331e87-7c0e-42df-b6d0-796633d36363"}], "p_student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf"}	{"payment_id": "7cc751fd-7f02-4c3b-a99d-88f7f057fdf0", "receipt_no": "MKB-2026-O1-0014"}	2026-09-05 15:42:36.094622+00
d752264c-5655-4efe-93f3-69ea39ad9a5d	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 58800, "installment_id": "293d453a-d345-47b3-9780-f9db970fa88e"}], "p_method": "Nakit", "p_rebalance": [{"amount": 58800, "installment_id": "293d453a-d345-47b3-9780-f9db970fa88e"}, {"amount": 0, "installment_id": "8cd54a00-4378-4c5f-a626-2bf820883041"}, {"amount": 0, "installment_id": "3a3c551e-ca8a-4096-959e-7680bde7ab2b"}, {"amount": 0, "installment_id": "0cecd8db-f5c1-407d-a8fb-5bd41067a6f6"}, {"amount": 0, "installment_id": "d46f39f6-d321-4241-863b-86c2612a2843"}, {"amount": 0, "installment_id": "5b91e709-6547-4980-b6b0-f71af52e4843"}, {"amount": 0, "installment_id": "510089fa-a01b-48fa-a56c-bb15eb557b83"}, {"amount": 0, "installment_id": "f184b9d4-0e80-4a49-b034-daf2debd469b"}, {"amount": 0, "installment_id": "ccddc79d-e388-4b04-b8ba-3ece7fc5048d"}, {"amount": 0, "installment_id": "96efbf54-3ce0-4f8d-8210-4c9ebae01e73"}], "p_student_id": "147b4b68-2e01-4ad0-a3f3-b8ef00db7247"}	{"payment_id": "d4647337-1e01-415d-add0-d7c31cb7c01b", "receipt_no": "MKB-2026-O1-0012"}	2026-09-05 15:41:56.248624+00
be032396-dafe-42c3-b2c8-51134776d03f	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 13500, "installment_id": "15637a0e-13f1-4567-8126-b689c268cfe5"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "c4356507-a24c-4476-8058-028f3be92f62"}	{"payment_id": "cf725035-12b8-4deb-b942-8efc667d574a", "receipt_no": "MKB-2026-O1-0015"}	2026-09-05 15:48:46.830065+00
81c23d23-dbd3-46de-883b-7f6ee0f0f511	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 10250, "installment_id": "a58ccf2a-134e-4690-adab-0e037ce0f881"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "51403f52-5ac5-4808-8636-4236c96ef25f", "receipt_no": "MKB-2026-O1-0016"}	2026-09-05 15:51:08.345745+00
a2a8d438-b1ed-4bc4-8302-a89b79408ef4	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "7 AĞUSTOS", "p_lines": [{"amount": 13000, "installment_id": "b62de39f-56a9-4cfe-9890-a20a22dee7bf"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 13000, "installment_id": "b62de39f-56a9-4cfe-9890-a20a22dee7bf"}, {"amount": 0, "installment_id": "ecc46b2c-dc2e-4ba9-adff-5dbfe70c5aa4"}, {"amount": 0, "installment_id": "5731b9d6-9c82-489d-982d-de55fe88e6d6"}, {"amount": 0, "installment_id": "bfb1109f-a4c5-42d4-b327-d139c1fae37d"}, {"amount": 0, "installment_id": "4fd19d9f-513a-4950-a10b-22dac9047e00"}, {"amount": 0, "installment_id": "72d6d4d7-2784-45a7-9444-388816e5a88b"}, {"amount": 0, "installment_id": "f2af192f-b2c0-4651-9c3f-2b73559642c6"}, {"amount": 0, "installment_id": "70b40490-553a-42d0-b237-d3c7427a6372"}, {"amount": 0, "installment_id": "745750bc-3e3e-4d7b-b088-de6cab424572"}], "p_student_id": "e081d721-9a20-4ca4-835a-f4cce87d0c02"}	{"payment_id": "1e10d5dd-103c-4c63-a1e7-5931cdba9777", "receipt_no": "MKB-2026-O1-0017"}	2026-09-05 15:59:53.651061+00
425d55b8-e149-48a7-8aff-a0bdc55f4a10	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "5 AĞUSTOS", "p_lines": [{"amount": 20500, "installment_id": "e630831e-87fb-4141-9872-57be1ae1c2ae"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633"}	{"payment_id": "eff9a3c4-0d38-42e5-927d-2b875b80e3a9", "receipt_no": "MKB-2026-O1-0018"}	2026-09-05 16:03:18.55883+00
f706afc7-a71b-4f5d-9fb3-0fbc25a67732	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "pos", "p_lines": [{"amount": 23000, "installment_id": "76c363db-e7f4-4c6f-b0a4-7f401fc8804c"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "6f17f66d-e63e-48d8-97ef-5ff88fa376f5"}	{"payment_id": "4d4fc1ee-d0c9-4fbc-aae5-bd2a16bea02a", "receipt_no": "MKB-2026-O2-0038"}	2026-09-05 17:25:32.671195+00
1601d883-cbf1-4133-aadd-4885f0133772	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "pos", "p_lines": [{"amount": 11000, "installment_id": "82c1d31c-4478-43cf-a36a-5487c2e5b006"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "c68b7ea1-24d2-430a-8f12-f5fce33a36fc"}	{"payment_id": "1587156e-d1c4-4bba-9a42-f21cf3b9a74f", "receipt_no": "MKB-2026-O2-0039"}	2026-09-05 17:26:02.930903+00
a7746be4-0f22-4531-9ca1-83f57f9b2cb2	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "pos", "p_lines": [{"amount": 20500, "installment_id": "922bc1b6-42d5-429c-9dab-4516b87aae6d"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "cce1587f-e4f2-46c7-830b-d96adcd23564"}	{"payment_id": "178a3fbd-ce3e-423a-9ac6-67a5bfe2b0ff", "receipt_no": "MKB-2026-O1-0028"}	2026-09-05 17:27:55.978881+00
157d06a7-e84c-4ffc-b2f8-93fc782b85fc	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "pos", "p_lines": [{"amount": 10250, "installment_id": "19d65a20-6165-4cb7-9744-b1d3336c95b4"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257"}	{"payment_id": "ccdb20f4-ffc1-48cc-b154-2748f9ad4a21", "receipt_no": "MKB-2026-O1-0029"}	2026-09-05 17:28:50.976476+00
0566fa8e-933a-445b-a34f-a36d988effe2	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "pos", "p_lines": [{"amount": 20500, "installment_id": "90367f31-16d4-4360-9838-5009224248d2"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661"}	{"payment_id": "2adc5be2-1f90-4793-bec0-a2d5dafcc486", "receipt_no": "MKB-2026-O1-0030"}	2026-09-05 17:34:02.482116+00
724a6fb3-33fb-45a9-9127-f9d576fefb45	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "6b316f18-0802-4220-86fe-eebd735e7356"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97"}	{"payment_id": "13c49523-dbb2-4cfe-9c93-041b8a877f4a", "receipt_no": "MKB-2026-O1-0037"}	2026-09-07 10:55:05.572267+00
970e8b83-71fb-4781-b866-b9b168440475	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "eca5505c-fdc5-427a-ba9c-fa862b6f9d93"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea"}	{"payment_id": "c0c6ee3b-1fbb-4c0d-bb0b-580c39b560cf", "receipt_no": "MKB-2026-O1-0038"}	2026-09-07 10:55:29.224243+00
c6c7220d-0caf-46a3-9486-7c859189ecb7	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 14000, "installment_id": "29858834-ebea-4db7-9e93-60a7db212014"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea"}	{"payment_id": "ed37a1de-ed6f-4f1e-8d3c-5dfd40563fda", "receipt_no": "MKB-2026-O1-0039"}	2026-09-07 10:55:55.749439+00
e676e22e-91ca-406d-ba1e-ae1742f07e84	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "pos", "p_lines": [{"amount": 10000, "installment_id": "081bff46-34af-4c41-8418-8959de1eaf1c"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "ab10bbdd-890e-44c0-abfe-86f9534c46bf"}	{"payment_id": "089bbe5e-bb87-41c9-baa1-85e91b7a68e3", "receipt_no": "MKB-2026-O2-0040"}	2026-09-07 10:57:04.430723+00
d6e27b72-2032-435a-bd38-db7482c4a525	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "5 AĞUSTOS", "p_lines": [{"amount": 7750, "installment_id": "5041cb53-994a-4725-bf51-735478a2b15d"}], "p_method": "Nakit", "p_rebalance": [{"amount": 25595, "installment_id": "5041cb53-994a-4725-bf51-735478a2b15d"}, {"amount": 17845, "installment_id": "8769f12a-4c7a-4c11-9ca7-528d4faaf675"}, {"amount": 17845, "installment_id": "fd5f1214-25d5-4502-ba99-159cf52e0acc"}, {"amount": 17845, "installment_id": "18310901-ae5e-4a7f-90e6-1840dbdb8e43"}, {"amount": 17845, "installment_id": "6a3d30a9-aea5-458e-aca4-364c9cfb884a"}, {"amount": 17845, "installment_id": "19d049eb-fd5f-46e4-90d9-d08e66908a51"}, {"amount": 17845, "installment_id": "5d9a254c-0b0b-438b-88d7-ba7ce61dcecd"}, {"amount": 17845, "installment_id": "4ea43b11-0c66-48ea-a25e-a8ced1fd944a"}, {"amount": 17845, "installment_id": "9ea6832d-c2a0-4289-86b6-0c39423592e7"}, {"amount": 17845, "installment_id": "feb544e6-099b-4c5a-9670-674ff6535aa4"}], "p_student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633"}	{"payment_id": "07e5328b-665d-4b80-bf7e-cd2b3bccd1c5", "receipt_no": "MKB-2026-O1-0019"}	2026-09-05 16:04:56.673079+00
475ea449-e4cf-4950-8929-a095546f9f8d	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "10 AĞUSTOS", "p_lines": [{"amount": 20500, "installment_id": "392ff2fb-c040-4988-a059-a4bfb755181e"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "e5430362-1cd4-47e0-b72a-9da1ee357fb0"}	{"payment_id": "b8017983-ceb1-4e97-a1ac-6e1c91035200", "receipt_no": "MKB-2026-O1-0020"}	2026-09-05 16:05:24.512691+00
8e056e5a-03dd-4d2d-8bc3-efea328219d7	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "24 AĞUSTOS", "p_lines": [{"amount": 17225, "installment_id": "7b4cc89c-39bd-4be0-94e2-81eea53e60c0"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 34123, "installment_id": "7b4cc89c-39bd-4be0-94e2-81eea53e60c0"}, {"amount": 16898, "installment_id": "10708949-697b-40a9-bcaa-0c5580881336"}, {"amount": 16898, "installment_id": "7609cf14-6676-466f-82f6-2dabc36ae911"}, {"amount": 16898, "installment_id": "d13be986-f847-4c26-8115-5b942016d509"}, {"amount": 16898, "installment_id": "61e702e9-e4c1-4fed-9f1d-435f1fab487e"}, {"amount": 16897, "installment_id": "fc28d557-3fa9-4e73-8569-a79570ece87e"}, {"amount": 16897, "installment_id": "57d45654-4714-41cc-a8f3-b9a8868ae951"}, {"amount": 16897, "installment_id": "bb9a0c09-8aa4-415f-b02e-898a1b84216d"}, {"amount": 16897, "installment_id": "f2015ab2-69d7-4358-acc3-26ed872796e0"}, {"amount": 16897, "installment_id": "01e1708b-3dfa-4d48-9018-3041de1ed2b3"}], "p_student_id": "3e631836-51c5-4de7-97bd-364a3a12224a"}	{"payment_id": "4be97fc2-838c-4f2a-a5cf-c706e5f86310", "receipt_no": "MKB-2026-O1-0021"}	2026-09-05 16:06:27.618735+00
61cca2e8-07e2-471d-9643-02f43d2beb8b	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "5300", "p_lines": [{"amount": 14350, "installment_id": "a0894425-5b15-4501-82cc-539f5e18653f"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "0e29a922-e989-4b76-922d-fe68fe139d52"}	{"payment_id": "81987038-ecb3-48ce-ac47-8c8e15a3bd0a", "receipt_no": "MKB-2026-O1-0022"}	2026-09-05 16:07:13.873693+00
9071bd4b-73e2-41f7-93b8-bc988a9933a4	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "5 AĞUSTOS NAKİT", "p_lines": [{"amount": 5300, "installment_id": "4ad5c9dc-26c4-48f2-b8dd-b858829ff66d"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "68a6deac-ab1a-4ef4-931d-2a4f058ec3af"}	{"payment_id": "237477e5-0430-4006-ba01-1b013f2b865b", "receipt_no": "MKB-2026-O1-0023"}	2026-09-05 16:09:18.476274+00
6ecbd8cf-41bd-4379-960f-51453da0a5b2	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "5880", "p_lines": [{"amount": 5880, "installment_id": "eefe5656-76cc-4c12-bbb5-6b8b4ef17e89"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd"}	{"payment_id": "b01bb89e-dcd0-43f8-82ea-d960f52d9f34", "receipt_no": "MKB-2026-O1-0031"}	2026-09-07 08:21:39.321391+00
c359dfa4-e9db-4f16-a8c8-58e32b0d30cf	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "353cffae-e23a-4e3e-b85b-3ef439273082"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd"}	{"payment_id": "fbb1fccf-8da5-4b09-972b-bd214ca4a7c6", "receipt_no": "MKB-2026-O1-0032"}	2026-09-07 08:21:57.531503+00
15ba6313-f503-4235-bf98-111170fddb1e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "afdfad1d-8cc0-41e2-ab78-620e01b757f7"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd"}	{"payment_id": "224ca8a0-eff2-4705-a184-8b172996c034", "receipt_no": "MKB-2026-O1-0033"}	2026-09-07 08:22:08.493301+00
51d50ff8-5ec7-4849-afd3-d91dc44822b2	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "7d8d804b-c2a8-4b9c-9856-d62a9aa37590"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd"}	{"payment_id": "e3628ace-d633-413f-b4ac-b179a1c8f982", "receipt_no": "MKB-2026-O1-0034"}	2026-09-07 08:22:21.798085+00
e2bcf1a9-8a83-4e04-8ca5-582d39c2b0f4	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "1ca1d683-f7ae-4b40-bc26-ddfbea02af2d"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd"}	{"payment_id": "23867556-49eb-49df-babb-44642a8cb3cc", "receipt_no": "MKB-2026-O1-0035"}	2026-09-07 08:22:35.109605+00
590b6fcf-76a8-434c-b3b2-0f50e77ac4ba	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 4500, "installment_id": "8d362149-07b9-4bde-8053-08767ae3bd07"}], "p_method": "Nakit", "p_rebalance": [{"amount": 9480, "installment_id": "8d362149-07b9-4bde-8053-08767ae3bd07"}, {"amount": 4980, "installment_id": "b841ff15-0c47-494a-b25a-90d16816ff6d"}, {"amount": 4980, "installment_id": "a2246e28-38d9-4636-9762-14f0c7181178"}, {"amount": 4980, "installment_id": "94e060dd-a52a-449f-928b-950aeb5780bb"}, {"amount": 4980, "installment_id": "4168261b-78c1-4d35-b187-e3886c156d0e"}], "p_student_id": "55f118bb-377c-4f03-b63a-ec93d93165fd"}	{"payment_id": "90c92f2c-8d55-44f6-826f-014e7b67044d", "receipt_no": "MKB-2026-O1-0036"}	2026-09-07 08:22:45.866921+00
6fa50597-036d-49e0-8089-4940161094cc	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 11500, "installment_id": "ed11628c-75c8-4168-b7d0-4ac8be437a6d"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "e081d721-9a20-4ca4-835a-f4cce87d0c02"}	{"payment_id": "28b9efa2-c1ac-4227-983e-4334a126c167", "receipt_no": "MKB-2026-O1-0040"}	2026-09-07 14:33:19.807548+00
3e70d7c9-fde6-430e-bedd-9ef8e9586349	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "abdurrahman ozyurek", "p_lines": [{"amount": 23000, "installment_id": "c44940b1-e26b-484f-ad45-4c24327999fe"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67"}	{"payment_id": "eebeb2a3-e0c4-40a3-8d92-b13d2b6dfbb1", "receipt_no": "MKB-2026-O2-0041"}	2026-09-07 15:27:11.751882+00
ee051844-5f10-450f-b1c2-fa2fcc1067ac	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "5 AĞUSTOS", "p_lines": [{"amount": 2200, "installment_id": "754c8df7-e599-4d70-918a-c1b0c087da88"}], "p_method": "Nakit", "p_rebalance": [{"amount": 7860, "installment_id": "754c8df7-e599-4d70-918a-c1b0c087da88"}, {"amount": 5660, "installment_id": "ba1038cd-71bf-429c-9bec-b0d086a06306"}, {"amount": 5660, "installment_id": "b0067cce-da26-47e2-bb97-5ebdf811f74f"}, {"amount": 5660, "installment_id": "e6785939-abc1-42bd-a382-9beec9a6cae4"}, {"amount": 5660, "installment_id": "5b8ccdaf-3c58-4057-a472-9190eecaaf7d"}, {"amount": 5660, "installment_id": "7e95b591-b4ac-43d7-ba51-9c0d484241af"}, {"amount": 5660, "installment_id": "5ca05731-5a86-4571-b25d-972608354fa2"}, {"amount": 5660, "installment_id": "233a0f6b-4889-4a07-8465-af5c666c7433"}, {"amount": 5660, "installment_id": "818fba24-0086-41c4-9ed4-b7d816c3b7bd"}, {"amount": 5660, "installment_id": "e674f072-1290-458f-bda3-b75c065b9c09"}], "p_student_id": "68a6deac-ab1a-4ef4-931d-2a4f058ec3af"}	{"payment_id": "55cd48fe-507a-4080-a833-b9881dffb3e1", "receipt_no": "MKB-2026-O1-0024"}	2026-09-05 16:11:29.77628+00
2616d397-0e09-4d4b-b160-a36038303db5	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "6 AĞUSTOS", "p_lines": [{"amount": 10250, "installment_id": "19d65a20-6165-4cb7-9744-b1d3336c95b4"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257"}	{"payment_id": "33eb0d2a-641b-4ebb-a1a1-7dcfc0b581ef", "receipt_no": "MKB-2026-O1-0025"}	2026-09-05 16:12:01.313426+00
697ec3fe-fac1-4502-83d0-471479bfa280	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "10 AĞUSTOS", "p_lines": [{"amount": 20500, "installment_id": "0d0c5268-94bd-4340-85b1-6e916d468c67"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "727ef462-56bf-4891-8706-4b1820e46600"}	{"payment_id": "6dd90234-4368-41e5-8be7-5a6322965667", "receipt_no": "MKB-2026-O1-0026"}	2026-09-05 16:12:48.212581+00
52a1a271-b4b0-4b2d-ac75-d1fd4a242d9d	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Pos", "p_lines": [{"amount": 14350, "installment_id": "56087e78-33cf-4548-a6ac-9764bf6e3a35"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8"}	{"payment_id": "50d5e7f7-590a-4ffe-b2c1-5f7be0a4ac68", "receipt_no": "MKB-2026-O1-0027"}	2026-09-05 16:50:48.845936+00
61343181-2228-4d4e-84ed-f5ab73225689	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 9490, "installment_id": "c5c407be-0126-4620-bbaf-eb6feaaf7f7a"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "922db9a0-e7c9-45c9-99c9-d8d260b35463"}	{"payment_id": "c9a2622a-77ae-450e-bd06-c815cb527553", "receipt_no": "MKB-2026-O2-0025"}	2026-09-05 17:12:18.601033+00
9991087d-620d-4b58-b398-8626948ccc32	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 11500, "installment_id": "4cd2cefc-8027-4738-917e-f185d2752b57"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "9e6c7b72-866a-4112-aa81-d46c33c924af"}	{"payment_id": "1c48121a-245a-4932-8b9d-57f075a2d003", "receipt_no": "MKB-2026-O2-0026"}	2026-09-05 17:12:51.47157+00
dd81850f-1048-4b12-9446-995cd8212ec0	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "17566eb1-7491-490f-af90-214c9afccec6"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "cbffbb02-9eaa-4147-a228-e48b67c87c3d"}	{"payment_id": "71ac2659-d28c-4cdf-bbed-a938266cfee5", "receipt_no": "MKB-2026-O2-0027"}	2026-09-05 17:13:19.270051+00
de7e8da5-943b-42a6-b599-940843643084	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 11500, "installment_id": "7191d475-b70e-40a5-bca9-89d6493a554a"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "8be32c92-92cd-487e-9075-e7190b0c15ef"}	{"payment_id": "b7ea67e6-67be-4718-9c7e-3e38e3797634", "receipt_no": "MKB-2026-O2-0028"}	2026-09-05 17:17:23.921166+00
18f51654-bd45-40d0-8e08-c4ac2d76c28b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 13000, "installment_id": "d2340468-504a-4933-a4b9-085b33953716"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "d94575ea-bb76-4d22-aedd-947b0bdc2ee0"}	{"payment_id": "271df5b8-674f-4021-b90a-e11d40bb58b4", "receipt_no": "MKB-2026-O2-0029"}	2026-09-05 17:19:27.274186+00
906a066e-91f7-465c-bb64-991c7cfd6a1d	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 11500, "installment_id": "5c32a5b2-b86f-43c5-a91a-f96fc378af71"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c30dad44-5385-47a0-a91f-c2bbea984257"}	{"payment_id": "d60116b7-242d-4034-8b27-5cdb7fcf84f0", "receipt_no": "MKB-2026-O2-0030"}	2026-09-05 17:20:00.536256+00
89307756-f1a6-40d3-9e9b-3e3dbb199dc3	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 8100, "installment_id": "0dfd8023-e971-4c9b-87ad-2bd5f1e18bdf"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c7d9ce0b-2f29-4985-a597-ee8f7708c5ad"}	{"payment_id": "8eee38e3-881b-4c6c-80ec-2bcab064e1cd", "receipt_no": "MKB-2026-O2-0031"}	2026-09-05 17:20:24.51531+00
595d8a85-f88d-4145-9693-3cf4f2e05ba2	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "e180e826-fac2-4ed6-9da9-2d8bd3c00f85"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "66d0aa41-9500-417d-a687-112f28724706"}	{"payment_id": "aeece0b8-e43a-480d-84f5-6a2e8f314c03", "receipt_no": "MKB-2026-O2-0032"}	2026-09-05 17:20:42.771499+00
bc0c20fc-2aeb-44ca-87c1-ac1aaef87ac7	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "a8499ff6-a782-499e-ad01-79a3750793d5"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "64f005d1-2733-493e-ac45-096a92e4ce99"}	{"payment_id": "62d447c8-3534-4d37-a371-87207c0c2c17", "receipt_no": "MKB-2026-O2-0033"}	2026-09-05 17:21:20.833925+00
214b8206-1496-4495-b5bd-e01615740486	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6888, "installment_id": "063f73ca-7499-4252-97ee-0b75d84440bd"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "922db9a0-e7c9-45c9-99c9-d8d260b35463"}	{"payment_id": "b1bb1e9d-4218-43c3-b307-6be9d33a4776", "receipt_no": "MKB-2026-O2-0034"}	2026-09-05 17:22:11.118972+00
46e6b143-44d6-436b-9fdd-c42975121b58	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 2602, "installment_id": "c5c407be-0126-4620-bbaf-eb6feaaf7f7a"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "922db9a0-e7c9-45c9-99c9-d8d260b35463"}	{"payment_id": "8331f2ab-e8f9-48cb-95e0-1766caad3fc8", "receipt_no": "MKB-2026-O2-0035"}	2026-09-05 17:22:39.262078+00
08ca1349-f83b-4fe8-8c29-100f425acf24	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "074e91b5-92de-47cf-a875-cf94630695ce"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3b7b7040-8851-4651-9b39-bb41f8af71de"}	{"payment_id": "525f075b-1ed1-4234-b362-2a97d2bf1d39", "receipt_no": "MKB-2026-O2-0036"}	2026-09-05 17:22:59.548242+00
ada67764-a26e-4b5d-abb8-e1505fac8553	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "abdurrahman ozyurek", "p_lines": [{"amount": 1000, "installment_id": "3c5a3579-1fb6-481d-b128-d553f49a9f2e"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 21900, "installment_id": "3c5a3579-1fb6-481d-b128-d553f49a9f2e"}, {"amount": 20900, "installment_id": "5eafc97c-fada-45d4-bd9e-9e26cd1bad0e"}, {"amount": 20900, "installment_id": "71abefd6-8502-4298-ad64-e98aaf1934a6"}, {"amount": 20900, "installment_id": "45b06770-ea1b-409b-9a45-67c6cbedfc11"}, {"amount": 20900, "installment_id": "0af271a3-866d-428c-81e6-a0d0ce6e9573"}, {"amount": 20900, "installment_id": "612657ab-6148-4c13-ba6e-b2f856d5c94a"}, {"amount": 20900, "installment_id": "df41f47f-d09b-44b4-abda-939313cbd52d"}, {"amount": 20900, "installment_id": "288a98d0-2f34-4a38-bd4f-fce2ebb250ee"}, {"amount": 20900, "installment_id": "bb450393-c686-49dd-b4f7-fcf9c44b7473"}, {"amount": 20900, "installment_id": "79141f07-901c-4fc6-90cb-64234a213b2c"}], "p_student_id": "9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67"}	{"payment_id": "7ed6b928-bf76-4593-9708-d7ab576ca679", "receipt_no": "MKB-2026-O2-0042"}	2026-09-07 15:27:51.600048+00
e8fbb40e-3686-4acd-b84b-3923203c4a0c	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10000, "installment_id": "920b123a-ce21-48ba-9301-73b3ff196865"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "eca14bfd-cfda-455d-9b2d-d663a18bc4ff"}	{"payment_id": "53d4086c-0f9b-4c03-8a11-c581862ec6b6", "receipt_no": "MKB-2026-O2-0043"}	2026-09-08 07:05:11.198328+00
4c55085b-c7e2-48a8-8f1e-79d2c6f18bb1	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	import	[{"student": {"id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "name": "enes", "total_fee": 210000, "father_name": "ibrahim", "mother_name": "ferhan", "start_month": 9, "father_phone": "", "mother_phone": "", "stationery_fee": 23000}, "installments": [{"id": "f1c3fcab-45c4-4b00-80da-2de7f355ebb2", "type": "tuition", "amount": 21000, "due_year": 2026, "student_id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "month_index": 9}, {"id": "f472d38f-bf70-41dd-9483-e7386ff2e047", "type": "tuition", "amount": 21000, "due_year": 2026, "student_id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "month_index": 10}, {"id": "48138e8a-d40e-4c9a-ab8c-0f31618cabfd", "type": "tuition", "amount": 21000, "due_year": 2026, "student_id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "month_index": 11}, {"id": "715b46c1-ffa1-4908-8b4a-e4e3143705a1", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "month_index": 0}, {"id": "277e88a5-bdb2-44ae-8a91-7af8774152d1", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "month_index": 1}, {"id": "4a89ab7c-5d00-44b7-8847-96e14418af93", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "month_index": 2}, {"id": "a96afaf3-61f1-4623-b25f-314515cf90bf", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "month_index": 3}, {"id": "493ee26e-bcce-4e51-b80e-5028681e063a", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "month_index": 4}, {"id": "89ceedaf-7a89-4abd-a992-687eb4d42b4f", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "month_index": 5}, {"id": "09cddc39-2f96-49e3-9e3d-6dd4bed7aa62", "type": "tuition", "amount": 21000, "due_year": 2027, "student_id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "month_index": 6}, {"id": "db97fd82-ea53-49d8-9359-9fcbfe7b23ab", "type": "stationery", "amount": 23000, "due_year": 2026, "student_id": "c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4", "month_index": 9}]}]	{"count": 1}	2026-09-08 07:34:00.930477+00
fb049498-806d-4122-99f1-537c6767f204	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "HASAN YILDIZ", "p_lines": [{"amount": 8000, "installment_id": "0dfd8023-e971-4c9b-87ad-2bd5f1e18bdf"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c7d9ce0b-2f29-4985-a597-ee8f7708c5ad"}	{"payment_id": "943e769d-6ca1-42dc-9549-14774e123f23", "receipt_no": "MKB-2026-O2-0044"}	2026-09-08 16:38:54.430626+00
7b4f4aff-c50a-49be-8e6b-823a13ec07cc	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "0372b233-3bd8-4143-8368-7814f16db3e9"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "acffe226-c8c6-4479-8995-805625673b97"}	{"payment_id": "a1cca443-645e-474c-8bbf-51f4517de302", "receipt_no": "MKB-2026-O2-0045"}	2026-09-08 16:39:17.680079+00
1c1dc254-1e37-4539-ba02-6d3e7b1184b6	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Arife Akça", "p_lines": [{"amount": 6880, "installment_id": "28d85fe7-9adf-4408-aa51-f4a0798e215d"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 13080, "installment_id": "28d85fe7-9adf-4408-aa51-f4a0798e215d"}, {"amount": 6200, "installment_id": "16eced84-d9ad-4c58-9896-bf7d3242a0eb"}, {"amount": 6200, "installment_id": "a2e77c5a-ed4e-487a-bae0-a2f6cb183f6d"}, {"amount": 6200, "installment_id": "b163ce10-e22f-48c0-80e0-2bf87c403cc5"}, {"amount": 6200, "installment_id": "f48c22a3-b8a9-48bc-85ac-ea7c4d6ebd0e"}, {"amount": 6200, "installment_id": "ef7d541d-8ec8-4351-98f3-d71b5f39429b"}, {"amount": 6200, "installment_id": "be861667-268c-483a-9a97-9f3b3a907d19"}, {"amount": 6200, "installment_id": "302de1c4-f51b-4551-999c-7a1b55e0c087"}, {"amount": 6200, "installment_id": "0bb65cea-acdc-4971-a56d-83c5c781bb65"}, {"amount": 6200, "installment_id": "631713ee-131f-4d91-9a30-3cbfeecf859a"}], "p_student_id": "b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48"}	{"payment_id": "f2093e26-21bc-4e60-bba9-e54acc50cee2", "receipt_no": "MKB-2026-O2-0046"}	2026-09-08 17:09:23.229857+00
4bf62fab-6bca-4e69-92dc-f567c7715fd1	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "yasin bugur", "p_lines": [{"amount": 10000, "installment_id": "7b098283-c6d6-41cf-8202-5d4f5158ae89"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 10000, "installment_id": "7b098283-c6d6-41cf-8202-5d4f5158ae89"}, {"amount": 9767, "installment_id": "4035bd4d-3684-4b66-a6d6-114ba57c545e"}, {"amount": 9767, "installment_id": "a6b86d15-2414-41e2-bf71-a6d00c01fc48"}, {"amount": 9767, "installment_id": "59234b59-0967-4369-924f-b886fda46e39"}, {"amount": 9767, "installment_id": "cd639a50-8248-4db3-ad21-0ae8ff6fa9f7"}, {"amount": 9767, "installment_id": "f25a20da-714a-4413-b9e3-da4fa5099c2b"}, {"amount": 9767, "installment_id": "9ab3f46e-79b0-4ef3-9c0e-ec8271607c92"}, {"amount": 9766, "installment_id": "b9b2c12c-6d3f-4e51-ae22-b70eb559f7cd"}, {"amount": 9766, "installment_id": "22a5d292-5f09-4586-9daf-a5da5dc901ca"}, {"amount": 9766, "installment_id": "9da9454c-4de8-4194-8240-eb2d088bec5f"}], "p_student_id": "cbffbb02-9eaa-4147-a228-e48b67c87c3d"}	{"payment_id": "75501b12-b883-4ec5-8a39-43ef9cccfd92", "receipt_no": "MKB-2026-O2-0047"}	2026-09-09 15:47:21.442194+00
55f46618-c1ab-44c8-92ef-9fa0d4662d67	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "melih ülker barut", "p_lines": [{"amount": 23000, "installment_id": "c00d209b-1d38-4c07-a7b3-184c6c1f1e98"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "f9757803-cf60-4b40-9251-eae885b4c80f"}	{"payment_id": "f96d21e1-a0aa-46e9-b6c0-4c0da86d2b03", "receipt_no": "MKB-2026-O2-0049"}	2026-09-09 16:20:31.519229+00
bcbbf1cc-a6d7-4c2f-8f33-62cc73d21bd3	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "zeynep yıldız", "p_lines": [{"amount": 23000, "installment_id": "f29e72ed-80fa-4c45-a6ae-f88c44b5d4a0"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3e07bf2e-3802-4f8a-83ce-bc022c18da32"}	{"payment_id": "22237cea-c606-4b2f-973b-9fddf52cb66f", "receipt_no": "MKB-2026-O2-0057"}	2026-09-16 13:30:37.270532+00
91abbe33-a144-4742-8885-b585a4df13a2	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "FAHRETTİN KOCA VİNOV", "p_lines": [{"amount": 20000, "installment_id": "808188d3-72a5-48cf-9543-7f5c6ce987ae"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9"}	{"payment_id": "c8a920b7-328f-4cfd-8052-56720505d482", "receipt_no": "MKB-2026-O2-0060"}	2026-09-19 10:58:50.323232+00
ca40a65f-28be-4d1a-aad7-f230ff915ae6	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 15000, "installment_id": "a02eea72-03c8-44d5-beb7-2b8615a1380a"}], "p_method": "Nakit", "p_rebalance": [{"amount": 29500, "installment_id": "a02eea72-03c8-44d5-beb7-2b8615a1380a"}, {"amount": 14500, "installment_id": "a4f57dac-d56c-4beb-940b-a0c7056a041f"}, {"amount": 14500, "installment_id": "50b80fb3-64e2-4c31-b4f0-ec137e471b08"}, {"amount": 14500, "installment_id": "704d9377-bde2-498a-930a-604312c2f057"}, {"amount": 14500, "installment_id": "01f0588a-8096-4b6f-8cda-613ca2f7d4c5"}, {"amount": 14500, "installment_id": "76ac1f56-3bd5-402c-a7d3-20b0010b3eb1"}, {"amount": 14500, "installment_id": "9552bf92-70a8-442e-80a5-4cf398b52966"}, {"amount": 14500, "installment_id": "d7c3e281-77ff-4d03-91fe-e0d9a487a531"}, {"amount": 14500, "installment_id": "c3cf5fa2-2050-45b2-9c47-d1feed8b0351"}, {"amount": 14500, "installment_id": "8e24b1d3-df74-4e54-9934-8490a57508a2"}], "p_student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec"}	{"payment_id": "63e7d7c8-2808-47b7-ac15-4ab9d117a9c4", "receipt_no": "MKB-2026-O1-0041"}	2026-09-10 11:50:55.443875+00
1e36ebe4-1e48-4ab4-ba36-f7c48307d32c	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "a02eea72-03c8-44d5-beb7-2b8615a1380a"}], "p_method": "Nakit", "p_rebalance": [{"amount": 35500, "installment_id": "a02eea72-03c8-44d5-beb7-2b8615a1380a"}, {"amount": 13834, "installment_id": "a4f57dac-d56c-4beb-940b-a0c7056a041f"}, {"amount": 13834, "installment_id": "50b80fb3-64e2-4c31-b4f0-ec137e471b08"}, {"amount": 13834, "installment_id": "704d9377-bde2-498a-930a-604312c2f057"}, {"amount": 13833, "installment_id": "01f0588a-8096-4b6f-8cda-613ca2f7d4c5"}, {"amount": 13833, "installment_id": "76ac1f56-3bd5-402c-a7d3-20b0010b3eb1"}, {"amount": 13833, "installment_id": "9552bf92-70a8-442e-80a5-4cf398b52966"}, {"amount": 13833, "installment_id": "d7c3e281-77ff-4d03-91fe-e0d9a487a531"}, {"amount": 13833, "installment_id": "c3cf5fa2-2050-45b2-9c47-d1feed8b0351"}, {"amount": 13833, "installment_id": "8e24b1d3-df74-4e54-9934-8490a57508a2"}], "p_student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec"}	{"payment_id": "3b3b0077-5573-4af6-b9f1-616d2066d519", "receipt_no": "MKB-2026-O1-0042"}	2026-09-10 11:51:58.241994+00
03c798ae-2f28-41e6-a3a6-b5afe7fdc63c	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "4432d944-fa52-42d5-964f-bb576487ea72"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "51cdc8ac-4d2d-4f70-80cf-58ed49e56eec"}	{"payment_id": "e9150e5c-3e22-46b9-9feb-680be42ed6d4", "receipt_no": "MKB-2026-O1-0043"}	2026-09-10 12:24:12.097109+00
b7d63897-228d-4d30-b618-cbb9f5a5da0f	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 15000, "installment_id": "566266ba-509b-4b5f-8e6e-a202fceecadd"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "902205cf-820f-46db-ac33-e3949d352771"}	{"payment_id": "0526fff6-e08c-4b48-b960-a093b0528004", "receipt_no": "MKB-2026-O1-0045"}	2026-09-15 05:47:10.913435+00
62d46c39-a082-46b8-8a73-d2329d31e171	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 7350, "installment_id": "ca25fd7b-1433-4263-a279-b188fc01a923"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51"}	{"payment_id": "32360433-edfd-4639-863a-eda133dda6d5", "receipt_no": "MKB-2026-O1-0046"}	2026-09-15 05:50:20.469149+00
f72dc149-93c4-4b11-80aa-203c4f36b4b8	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "9783c01c-82bc-4c09-93f4-9bbb1c827be2"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20"}	{"payment_id": "87f351c6-4e3e-4d0b-ae36-02143200503c", "receipt_no": "MKB-2026-O1-0047"}	2026-09-15 05:57:49.699812+00
ea6f5607-d039-4c4e-b836-7a34ca3bb2fa	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 7000, "installment_id": "15637a0e-13f1-4567-8126-b689c268cfe5"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c4356507-a24c-4476-8058-028f3be92f62"}	{"payment_id": "1f0de800-9dc0-4d4f-81b9-76af023d2b0f", "receipt_no": "MKB-2026-O1-0048"}	2026-09-15 06:02:09.993989+00
07c6db84-c838-4e4f-ad6c-7f2c24e0bd78	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "5f8b04cd-e446-47b0-82a6-e3725cd6b85a"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45"}	{"payment_id": "b3c5138e-cb89-4cf9-8307-6c2a3c0518e1", "receipt_no": "MKB-2026-O1-0049"}	2026-09-15 06:02:40.683229+00
d8a708e2-9635-4797-9f99-0cc33c59495c	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "176322e9-69ca-4840-94b2-0fa5ccde9f26"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45"}	{"payment_id": "e75166ac-3d12-48f2-be4f-0c9d311ee626", "receipt_no": "MKB-2026-O1-0050"}	2026-09-15 06:03:36.29594+00
543d6c1d-2aec-4996-b8ee-530c201ebaab	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "ee53d004-2d70-48c8-a519-3d27ab40513d"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "66d0aa41-9500-417d-a687-112f28724706"}	{"payment_id": "595b6076-408e-4292-992e-127821ff1c57", "receipt_no": "MKB-2026-O2-0051"}	2026-09-15 09:14:47.745464+00
439192b2-f7b8-4605-a967-e0f862222a03	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 16100, "installment_id": "64692ae8-15da-4515-94a5-6d224bdc987d"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "546dcb16-c912-4af7-8a16-1538e66f5ec4"}	{"payment_id": "be34aae1-1236-4039-8182-4df0e32fb37e", "receipt_no": "MKB-2026-O2-0058"}	2026-09-17 11:00:48.995915+00
9fd84b1c-32a3-4a37-b4bc-56e49026874b	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Selim Çakmak", "p_lines": [{"amount": 23750, "installment_id": "5041cb53-994a-4725-bf51-735478a2b15d"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 39995, "installment_id": "5041cb53-994a-4725-bf51-735478a2b15d"}, {"amount": 16245, "installment_id": "8769f12a-4c7a-4c11-9ca7-528d4faaf675"}, {"amount": 16245, "installment_id": "fd5f1214-25d5-4502-ba99-159cf52e0acc"}, {"amount": 16245, "installment_id": "18310901-ae5e-4a7f-90e6-1840dbdb8e43"}, {"amount": 16245, "installment_id": "6a3d30a9-aea5-458e-aca4-364c9cfb884a"}, {"amount": 16245, "installment_id": "19d049eb-fd5f-46e4-90d9-d08e66908a51"}, {"amount": 16245, "installment_id": "5d9a254c-0b0b-438b-88d7-ba7ce61dcecd"}, {"amount": 16245, "installment_id": "4ea43b11-0c66-48ea-a25e-a8ced1fd944a"}, {"amount": 16245, "installment_id": "9ea6832d-c2a0-4289-86b6-0c39423592e7"}, {"amount": 16245, "installment_id": "feb544e6-099b-4c5a-9670-674ff6535aa4"}], "p_student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633"}	{"payment_id": "a3ef0ea9-ae7c-4cd3-9369-bee4fe07a3ad", "receipt_no": "MKB-2026-O1-0051"}	2026-09-15 09:39:11.638386+00
bc7e8b1e-5b39-497d-845c-644745a10984	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "SEYİT TAHA GENÇ", "p_lines": [{"amount": 23000, "installment_id": "374cd7f4-cc4f-47f7-9834-fa6252b0bf6c"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "357f9e5e-181f-4b06-95db-252eb581ae04"}	{"payment_id": "370c9c42-bb75-4c3e-a497-f5ea72390365", "receipt_no": "MKB-2026-O2-0052"}	2026-09-15 10:45:10.325013+00
0ede518f-0e09-4e90-9712-7ed1af09aa21	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "SEYİT TAHA GENÇ", "p_lines": [{"amount": 4500, "installment_id": "d200a0c1-2a8b-48fb-bf2c-ee7530072184"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 20050, "installment_id": "d200a0c1-2a8b-48fb-bf2c-ee7530072184"}, {"amount": 15550, "installment_id": "a1fbeecb-025e-4a14-9bbb-12b5ec06d2c8"}, {"amount": 15550, "installment_id": "efa916bc-d79e-4988-891a-68b143103cb1"}, {"amount": 15550, "installment_id": "33920f92-6d13-411e-afdd-b1881a55d188"}, {"amount": 15550, "installment_id": "ae99a61b-10bf-4616-8b21-c6ce4d7c97ce"}, {"amount": 15550, "installment_id": "15c2ccce-f711-4d54-9876-3c1722a0a3d2"}, {"amount": 15550, "installment_id": "99f941af-30d9-41e8-a3e3-23246e5ac066"}, {"amount": 15550, "installment_id": "a290f8ca-de1d-4018-baf8-ccc1db591a34"}, {"amount": 15550, "installment_id": "b87e6576-5cb4-4674-b31d-871e5c5ad205"}, {"amount": 15550, "installment_id": "b2652de7-8f9a-460f-ae8e-e5439867176c"}], "p_student_id": "357f9e5e-181f-4b06-95db-252eb581ae04"}	{"payment_id": "d06e73f8-bc71-4849-b378-00c7ac951209", "receipt_no": "MKB-2026-O2-0053"}	2026-09-15 10:45:33.732228+00
8449a97c-1ab0-463e-9b09-ad85c32bd7f9	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "HAMZA ŞİMŞEK", "p_lines": [{"amount": 23000, "installment_id": "db529897-d80f-4fbf-a72c-d528cd0fdc17"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "7a5e4817-975f-486c-8ef7-682154e664c9"}	{"payment_id": "d770a635-0189-4501-8fe6-47cbdd16ff2c", "receipt_no": "MKB-2026-O2-0054"}	2026-09-15 11:05:22.002101+00
18c2b3fe-d57d-4226-8a85-c1214812e748	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "TUNAHAN ÖZDEMIR", "p_lines": [{"amount": 21000, "installment_id": "9168585c-1c1d-4719-89be-9f5c60364fed"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "c68b7ea1-24d2-430a-8f12-f5fce33a36fc"}	{"payment_id": "e5c3d451-c2a2-4cb5-8302-fd31d7aa3b3d", "receipt_no": "MKB-2026-O2-0055"}	2026-09-15 11:06:56.955602+00
df7789c1-24eb-46f1-b9b6-21794ad62767	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "EMRE ALÇİÇEK", "p_lines": [{"amount": 21000, "installment_id": "62211182-accc-41bc-bb95-c2102b0e4866"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "60614cac-4e0e-4901-9b0c-fc9669fc1367"}	{"payment_id": "5e88574f-c61c-495a-be6b-9c4cf142ed95", "receipt_no": "MKB-2026-O2-0059"}	2026-09-17 12:17:16.819838+00
07dfd2b9-3eed-4e2b-a2aa-fdccb21e8f3d	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6880, "installment_id": "28d85fe7-9adf-4408-aa51-f4a0798e215d"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 13760, "installment_id": "28d85fe7-9adf-4408-aa51-f4a0798e215d"}, {"amount": 6125, "installment_id": "16eced84-d9ad-4c58-9896-bf7d3242a0eb"}, {"amount": 6125, "installment_id": "a2e77c5a-ed4e-487a-bae0-a2f6cb183f6d"}, {"amount": 6125, "installment_id": "b163ce10-e22f-48c0-80e0-2bf87c403cc5"}, {"amount": 6125, "installment_id": "f48c22a3-b8a9-48bc-85ac-ea7c4d6ebd0e"}, {"amount": 6124, "installment_id": "ef7d541d-8ec8-4351-98f3-d71b5f39429b"}, {"amount": 6124, "installment_id": "be861667-268c-483a-9a97-9f3b3a907d19"}, {"amount": 6124, "installment_id": "302de1c4-f51b-4551-999c-7a1b55e0c087"}, {"amount": 6124, "installment_id": "0bb65cea-acdc-4971-a56d-83c5c781bb65"}, {"amount": 6124, "installment_id": "631713ee-131f-4d91-9a30-3cbfeecf859a"}], "p_student_id": "b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48"}	{"payment_id": "4d99237a-faa9-48d3-8ed7-977724af8542", "receipt_no": "MKB-2026-O2-0056"}	2026-09-15 11:39:51.88373+00
53565b86-1126-4c0c-a144-3e927dfdbee9	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "EMRULLAH UÇARKUŞ VINOV", "p_lines": [{"amount": 20500, "installment_id": "3149c29b-5869-4414-8725-ab673c4d2fe4"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "727ef462-56bf-4891-8706-4b1820e46600"}	{"payment_id": "d4cb199b-4172-43db-8b50-87f90491725a", "receipt_no": "MKB-2026-O1-0052"}	2026-09-15 13:01:10.832634+00
7a9a1c9b-7f57-4698-96c2-d6e4250539b4	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "BUSE YAVUZ VINOV", "p_lines": [{"amount": 17225, "installment_id": "b7704c6b-05ba-424b-8a67-452240a3c8b6"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "92160e35-cd9c-4dee-baef-5ab728f035bf"}	{"payment_id": "fab969c6-db6d-428f-8ca4-c30172f6ce93", "receipt_no": "MKB-2026-O1-0053"}	2026-09-15 13:02:29.043012+00
c481f3f7-9d82-4ace-9dde-affe2b9f26e3	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 14350, "installment_id": "1292014e-31b1-4fc5-99cf-f139dd011eb0"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "9d7d79be-1083-4370-b139-df51584d53b9"}	{"payment_id": "97d97eef-4941-4dcb-9162-cd1a4c979e7f", "receipt_no": "MKB-2026-O1-0054"}	2026-09-15 15:07:33.648757+00
32c3b9c7-ce6a-4745-bc9c-0553d7cd9bbb	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 33000, "installment_id": "57be4b81-59e9-4037-af2e-d252bd807531"}], "p_method": "Kredi kartı", "p_rebalance": [{"amount": 33000, "installment_id": "57be4b81-59e9-4037-af2e-d252bd807531"}, {"amount": 2490, "installment_id": "3d886b1f-e4f3-4b14-9302-ea847c5b14a8"}, {"amount": 2490, "installment_id": "89cab3d6-a1a5-4ff2-9c1e-91b046566867"}, {"amount": 2490, "installment_id": "29de7561-3482-4f97-b26a-c626803346e4"}, {"amount": 2490, "installment_id": "a7f780b6-ed81-4556-beaa-05bdc7be7ac7"}, {"amount": 2490, "installment_id": "c10ddbc7-5fd2-4803-a63d-a2fefd8dbbb7"}, {"amount": 2490, "installment_id": "80a69787-5f6c-4c7f-a355-2a81578197ec"}, {"amount": 2490, "installment_id": "8e02c860-0c4a-455d-9585-1d8000731ad7"}, {"amount": 2490, "installment_id": "e5fb7ea0-58a4-496b-a211-8fdde93724cd"}], "p_student_id": "9d7d79be-1083-4370-b139-df51584d53b9"}	{"payment_id": "56e85f52-fcc4-47d9-a357-80aabfe283d1", "receipt_no": "MKB-2026-O1-0056"}	2026-09-15 15:08:49.950437+00
20141a86-26a0-45e3-bee3-5f39dcb96896	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "57be4b81-59e9-4037-af2e-d252bd807531"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "9d7d79be-1083-4370-b139-df51584d53b9"}	{"payment_id": "8f2db033-5359-4260-aca8-71dad157c3b6", "receipt_no": "MKB-2026-O1-0057"}	2026-09-15 15:13:56.930466+00
e8584a8a-a513-4805-bf29-0c0d644dd643	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "5880", "p_lines": [{"amount": 5880, "installment_id": "3d886b1f-e4f3-4b14-9302-ea847c5b14a8"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "9d7d79be-1083-4370-b139-df51584d53b9"}	{"payment_id": "105c114e-b403-44e2-9695-3d910e6672d3", "receipt_no": "MKB-2026-O1-0058"}	2026-09-15 15:14:37.703388+00
f8345351-81d2-4e40-a535-a4fe0dc2819f	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "89cab3d6-a1a5-4ff2-9c1e-91b046566867"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "9d7d79be-1083-4370-b139-df51584d53b9"}	{"payment_id": "d0b2d21f-13e8-4c25-bd5a-339bbaf19158", "receipt_no": "MKB-2026-O1-0059"}	2026-09-15 15:14:44.469539+00
6b5b794f-6142-4bba-9198-99110c562e9f	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "29de7561-3482-4f97-b26a-c626803346e4"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "9d7d79be-1083-4370-b139-df51584d53b9"}	{"payment_id": "30263c94-f224-45d3-a436-b986512271bc", "receipt_no": "MKB-2026-O1-0060"}	2026-09-15 15:14:51.413519+00
02a4eedc-34a0-48eb-b47a-a820e4e95045	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "a7f780b6-ed81-4556-beaa-05bdc7be7ac7"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "9d7d79be-1083-4370-b139-df51584d53b9"}	{"payment_id": "9f429290-63f7-434e-9fe9-a01dfe030d64", "receipt_no": "MKB-2026-O1-0061"}	2026-09-15 15:14:58.182457+00
8087b37c-e748-4080-816c-6984e87ad8e1	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 3600, "installment_id": "c10ddbc7-5fd2-4803-a63d-a2fefd8dbbb7"}], "p_method": "Kredi kartı", "p_rebalance": [{"amount": 8580, "installment_id": "c10ddbc7-5fd2-4803-a63d-a2fefd8dbbb7"}, {"amount": 4980, "installment_id": "80a69787-5f6c-4c7f-a355-2a81578197ec"}, {"amount": 4980, "installment_id": "8e02c860-0c4a-455d-9585-1d8000731ad7"}, {"amount": 4980, "installment_id": "e5fb7ea0-58a4-496b-a211-8fdde93724cd"}], "p_student_id": "9d7d79be-1083-4370-b139-df51584d53b9"}	{"payment_id": "597f9a03-9927-4c58-9530-3a8434d2b259", "receipt_no": "MKB-2026-O1-0062"}	2026-09-15 15:15:46.020649+00
b7f867f3-93b1-4b57-a312-ccf6ddda1fcc	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "25 Ağustosta öedeme yaptılar", "p_lines": [{"amount": 20500, "installment_id": "10fb0423-8a00-4719-a29e-d79ee8ca7bc1"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "fce12070-dd84-447d-a0c8-1ee30a75b3d7", "receipt_no": "MKB-2026-O1-0063"}	2026-09-16 10:50:16.633422+00
85f78f9a-89e3-47c8-839b-67f60cd4daee	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "3b51dccd-ec35-4f66-a5fd-a7a192ee41f4"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "95c88255-2948-452e-8b8f-1133c8d7d156"}	{"payment_id": "7073e0d5-297b-4cb5-b89a-9423e906b736", "receipt_no": "MKB-2026-O1-0064"}	2026-09-16 11:08:02.379363+00
68b7f108-83e8-4122-8932-5e15aa813e90	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 16500, "installment_id": "d77785d8-cd68-4b1f-bfd0-b07bd5342403"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "ab10bbdd-890e-44c0-abfe-86f9534c46bf"}	{"payment_id": "00631b86-0060-4d43-841a-756dc5bcba77", "receipt_no": "MKB-2026-O2-0061"}	2026-09-19 11:00:01.887381+00
7bee6c2f-5dda-41ff-84c7-018e2a34ace8	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Salih İnce CebimPos", "p_lines": [{"amount": 15000, "installment_id": "b3ec9b13-a50a-4d0c-be92-f0a456f190bb"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "95c88255-2948-452e-8b8f-1133c8d7d156"}	{"payment_id": "cb62890d-56ee-4182-8b2e-1fcd2375e506", "receipt_no": "MKB-2026-O1-0065"}	2026-09-19 11:54:13.740959+00
37e8f427-efc2-497e-b60d-96b63260e0f4	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Salih İnce CebimPos", "p_lines": [{"amount": 15000, "installment_id": "ccb4ca2a-1c69-4e34-969f-db1a0c990b26"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "95c88255-2948-452e-8b8f-1133c8d7d156"}	{"payment_id": "bc1a6892-62d8-43a1-976c-334960bc07de", "receipt_no": "MKB-2026-O1-0066"}	2026-09-19 11:54:24.59603+00
ca80952d-edf9-40bf-997d-b52cfafd6e38	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Salih İnce CebimPos", "p_lines": [{"amount": 15000, "installment_id": "6bcfd13b-94d2-4bb9-a794-ab36e38b9daf"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "95c88255-2948-452e-8b8f-1133c8d7d156"}	{"payment_id": "eb3ca0ea-4d31-4393-9c66-536d2c2947c7", "receipt_no": "MKB-2026-O1-0067"}	2026-09-19 11:54:30.829909+00
e5488e5a-5d2c-46c6-94aa-53a15f0b7d1b	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Salih İnce CebimPos", "p_lines": [{"amount": 15000, "installment_id": "59724dbd-8aeb-49d3-96a5-c4de863721e8"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "95c88255-2948-452e-8b8f-1133c8d7d156"}	{"payment_id": "7479efc2-ed42-41c2-a66a-4df2cecc87de", "receipt_no": "MKB-2026-O1-0068"}	2026-09-19 11:54:36.983967+00
f2fbeb9e-ba6a-44db-8472-88543864eb15	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Salih İnce CebimPos", "p_lines": [{"amount": 15000, "installment_id": "f191e2e0-475f-4735-9063-053f8b105b38"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "95c88255-2948-452e-8b8f-1133c8d7d156"}	{"payment_id": "fdb7abd8-4f75-488a-88f9-88b6db956364", "receipt_no": "MKB-2026-O1-0069"}	2026-09-19 11:54:43.949878+00
bd810299-22e6-4e0a-9705-910d3c62cdd3	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "SALİH İNCE CEBİMPOS", "p_lines": [{"amount": 16100, "installment_id": "b96843f4-0739-4956-9448-4beb0ddb6281"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "949be70b-9eb9-433f-a57f-5183e064b10b"}	{"payment_id": "217c8bb9-bff3-48d9-b5fa-cdbcee29d3a3", "receipt_no": "MKB-2026-O2-0062"}	2026-09-19 11:55:58.292539+00
3129fd96-6cc6-4ae1-8a71-4e112978305d	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "68880", "p_lines": [{"amount": 6888, "installment_id": "fc2869db-0e57-417a-aa4f-e38a33e17b17"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "fda0d310-9183-4c6c-904d-ff5bba6793fc"}	{"payment_id": "13d83a1d-4e19-47df-8f0c-bb5d2ad8542f", "receipt_no": "MKB-2026-O2-0064"}	2026-09-21 11:51:04.667697+00
a2ab351b-bb01-48bd-8398-866b8d26b7e2	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 2200, "installment_id": "cf11464c-a7ce-4be7-aba5-f12b10980b5f"}], "p_method": "Nakit", "p_rebalance": [{"amount": 8844, "installment_id": "cf11464c-a7ce-4be7-aba5-f12b10980b5f"}, {"amount": 6644, "installment_id": "56651e7e-83a6-4f76-bac9-de5d69df2be0"}, {"amount": 6644, "installment_id": "79b22da7-1330-4c8b-8715-c3c1070665bc"}, {"amount": 6644, "installment_id": "3689ef21-09fa-4a51-a19d-29c81834233b"}, {"amount": 6644, "installment_id": "e8cc116e-1658-4d21-ba77-145f0d462354"}, {"amount": 6643, "installment_id": "1a33285e-0c27-4668-9e48-aeac3ed6c4d0"}, {"amount": 6643, "installment_id": "5656e4f4-08e5-447e-9ced-bcc143de8476"}, {"amount": 6643, "installment_id": "bc742a75-78fc-4582-bad7-cf8fde8dd723"}, {"amount": 6643, "installment_id": "35f0b6c0-a008-402c-8aa1-cd1f51d141ec"}], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "602d4683-79ea-4bbd-a228-06bd034c22eb", "receipt_no": "MKB-2026-O2-0085"}	2026-10-01 09:52:57.679945+00
65b591a4-ed58-43af-9c89-c145a5551379	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 16100, "installment_id": "8c9f9130-d861-41f1-9959-a712e355227c"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "20ab2728-e05c-4561-b9ce-3787fc436b5d"}	{"payment_id": "ebb8c96c-721f-4833-b67c-653c907467fb", "receipt_no": "MKB-2026-O2-0087"}	2026-10-01 13:38:27.463481+00
e4876138-8868-46bf-a9d3-658583c32c1b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6888, "installment_id": "465735b3-1505-4f1f-b1aa-a5e071a47d90"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "20ab2728-e05c-4561-b9ce-3787fc436b5d"}	{"payment_id": "0d93597c-f7d2-40f8-8d1b-49a781c59aed", "receipt_no": "MKB-2026-O2-0088"}	2026-10-01 13:38:35.363095+00
6b943d8e-9689-480f-83a7-8841b3a75d31	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6888, "installment_id": "8ba0edd8-cdd2-45fc-a586-41f44146fa83"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "20ab2728-e05c-4561-b9ce-3787fc436b5d"}	{"payment_id": "88d0530a-cb4e-49c4-9577-5f11f5b6eed7", "receipt_no": "MKB-2026-O2-0089"}	2026-10-01 13:38:55.374359+00
a2263caa-bf41-4ae4-b84d-fce8df723d52	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "e10d2e22-b3df-45a9-8d01-579651c8a513"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7c90052b-1a44-4e33-a39f-8d19eba7ab76"}	{"payment_id": "d65a5998-59a2-4c5e-9f39-a45ffb07e862", "receipt_no": "MKB-2026-O1-0095"}	2026-10-01 14:59:29.487979+00
c5c9dc59-4705-4839-b628-3230e34ab180	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Sümeyye Çetinhan Vinov", "p_lines": [{"amount": 21000, "installment_id": "e8cf884e-4bfc-43b6-9af3-392a7e240845"}], "p_method": "Kredi kartı", "p_rebalance": [{"amount": 35000, "installment_id": "e8cf884e-4bfc-43b6-9af3-392a7e240845"}, {"amount": 19445, "installment_id": "cd6b8233-f018-4e47-b621-3f7d92abca6d"}, {"amount": 19445, "installment_id": "9c57684f-fde2-4391-859e-ac6607020c9b"}, {"amount": 19445, "installment_id": "6dc7e814-f7a7-4ba2-8f23-9f8816a27fab"}, {"amount": 19445, "installment_id": "6bc5f81c-f0ea-4ac4-936e-fd2335d88ccb"}, {"amount": 19444, "installment_id": "e5008d1a-6e72-47e5-b0a8-a7bc2b3bc6a8"}, {"amount": 19444, "installment_id": "1823433f-c448-4fa8-a45e-61f2e6d66e02"}, {"amount": 19444, "installment_id": "db772aef-2f2a-4d9b-96b8-f82c117ffa74"}, {"amount": 19444, "installment_id": "631e1717-6255-43b9-b979-c6526ee0dc0e"}, {"amount": 19444, "installment_id": "3b4080d8-bff6-4b89-b7c3-8f63799eca7b"}], "p_student_id": "96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0"}	{"payment_id": "1f1f1106-29a6-4d80-b979-9adbcb6d5d2b", "receipt_no": "MKB-2026-O2-0065"}	2026-09-22 07:19:49.757116+00
1065cfcc-c71c-496a-856e-42ed0a46d814	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "HASAN YILDIZ VİNOV", "p_lines": [{"amount": 6888, "installment_id": "43f1dd86-13d9-4fbf-9299-3e7bff452286"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "c7d9ce0b-2f29-4985-a597-ee8f7708c5ad"}	{"payment_id": "8b787785-284d-463f-91bb-cbb73a57b891", "receipt_no": "MKB-2026-O2-0066"}	2026-09-22 07:20:41.456594+00
8dfd41a3-0a6c-4742-a852-6983da3e1c7b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "zeynep yıldız vinov", "p_lines": [{"amount": 21000, "installment_id": "8ac0698d-58f7-4992-8250-be9f282d2489"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "64f005d1-2733-493e-ac45-096a92e4ce99"}	{"payment_id": "974a615c-8c01-42d0-9d70-00841653b05d", "receipt_no": "MKB-2026-O2-0067"}	2026-09-22 08:14:48.825353+00
63b742ff-39b8-48fa-804c-c6536868447e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "oğuz cihan vinov", "p_lines": [{"amount": 18000, "installment_id": "e872c2b5-55c6-4e20-9cc5-fe7a822fce4b"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "acffe226-c8c6-4479-8995-805625673b97"}	{"payment_id": "23789493-659b-459c-92d2-a025be0193f1", "receipt_no": "MKB-2026-O2-0068"}	2026-09-22 08:16:29.79596+00
42fb0c17-79a4-4983-a071-2d9e4b87f967	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "mustafa emre kaya vinov", "p_lines": [{"amount": 21000, "installment_id": "b88ee29b-2d91-4af1-970a-74e1ff2e68b4"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "8be32c92-92cd-487e-9075-e7190b0c15ef"}	{"payment_id": "afa1a911-1147-46e7-ae04-7e4dbb5cb6a9", "receipt_no": "MKB-2026-O2-0069"}	2026-09-22 08:17:01.848018+00
1ca71f76-6ed1-44ef-824d-1b95a5d0814e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "9100", "p_lines": [{"amount": 16100, "installment_id": "eb8938b4-5f05-4353-93eb-158a81e5a54f"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "d8f42b0e-e126-4ebd-aab9-5b41ce33784f", "receipt_no": "MKB-2026-O2-0070"}	2026-09-23 14:57:40.689406+00
545c455f-c2c4-406a-8878-f4ff6b29b9b0	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Hamdi Yılmaz vakıf", "p_lines": [{"amount": 21000, "installment_id": "f3086900-4c67-4f46-ac52-35a9f5a1ea8f"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "888bafa8-04ef-4fe1-bd35-1641e3617464"}	{"payment_id": "7b66f7d6-419b-489c-b83c-407d858ebe70", "receipt_no": "MKB-2026-O2-0072"}	2026-09-23 15:14:41.985844+00
8d30962a-3cda-470b-b54f-7c598a41323c	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ESRA TUNCER VAKIF", "p_lines": [{"amount": 16100, "installment_id": "f7bee750-1092-4e13-9d66-a5f5ab97a36c"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "ac4eee62-80f4-44eb-be84-5ab0866bb9d9"}	{"payment_id": "9fbac8ba-3dbd-4130-91aa-1cfaa058a3d4", "receipt_no": "MKB-2026-O2-0073"}	2026-09-23 15:16:00.644606+00
421d3389-4e2a-4a16-80a9-c02a87ba6e4d	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ESRA TUNCER VAKIF", "p_lines": [{"amount": 3900, "installment_id": "052134ab-b26d-4726-8ab1-e30bc06d5458"}], "p_method": "Nakit", "p_rebalance": [{"amount": 10398, "installment_id": "052134ab-b26d-4726-8ab1-e30bc06d5458"}, {"amount": 6498, "installment_id": "b4a2ccbb-44cf-4271-a086-a1d2faaf2bfd"}, {"amount": 6498, "installment_id": "e2e751ef-eb13-4172-9beb-5f2cc868d427"}, {"amount": 6498, "installment_id": "ecda8abc-d1cc-4abc-ade2-06ef5c215919"}, {"amount": 6498, "installment_id": "f665f479-d044-488f-9e65-861ceeaade2f"}, {"amount": 6498, "installment_id": "15afd867-ff76-49c2-8e16-cb1f2270a8da"}, {"amount": 6498, "installment_id": "21de7bdf-f73d-45ff-ad78-f1bf4bda1890"}, {"amount": 6498, "installment_id": "52b3f62c-6108-47b5-8e40-b0b2cd44c3c1"}, {"amount": 6498, "installment_id": "2ea806d3-d849-4eaa-8d31-942ea58457d3"}, {"amount": 6498, "installment_id": "f84b80b4-f527-4dee-bf2e-c4acc264af5a"}], "p_student_id": "ac4eee62-80f4-44eb-be84-5ab0866bb9d9"}	{"payment_id": "bdc973d8-be21-4de6-9e76-2ae6fd851af1", "receipt_no": "MKB-2026-O2-0074"}	2026-09-23 15:16:15.599568+00
dac771cc-6b3f-4d4d-b88c-dae58bdcd396	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VAKIF", "p_lines": [{"amount": 11500, "installment_id": "5c32a5b2-b86f-43c5-a91a-f96fc378af71"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c30dad44-5385-47a0-a91f-c2bbea984257"}	{"payment_id": "cd1d66b5-bbb2-4af1-846a-6860fdad20f1", "receipt_no": "MKB-2026-O2-0075"}	2026-09-23 15:17:29.480408+00
23fd2167-616e-4eb5-a274-49ab7bd55d11	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "HÜSEYİN TUNA DEMİRAĞ", "p_lines": [{"amount": 5880, "installment_id": "1b285032-288e-4d90-ad75-d032a6c4b145"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8"}	{"payment_id": "fcfd5372-9aa3-4445-962a-c1fdde5b05ca", "receipt_no": "MKB-2026-O1-0092"}	2026-10-01 11:55:32.338691+00
89f0f8fd-dc2f-4a8d-ae57-884c7d34beae	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "feb5ab51-828f-4c0d-b963-61058b333fbd"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "cf696750-c053-406f-8dcd-bd7e32597a5c"}	{"payment_id": "ba82b0b1-0134-4bdd-a350-05971ca03643", "receipt_no": "MKB-2026-O1-0094"}	2026-10-01 13:46:10.021888+00
f0bf5960-d5d0-4ce7-a585-25d57797fde3	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 15000, "installment_id": "c5d6d46d-57c6-4a29-8de2-2b48c77d9995"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7c90052b-1a44-4e33-a39f-8d19eba7ab76"}	{"payment_id": "fc9e097d-78e8-4e4b-b7c3-42bcffaee8e7", "receipt_no": "MKB-2026-O1-0096"}	2026-10-01 14:59:39.717575+00
cf371a01-dd4f-484d-acdf-4f7ac2512d64	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 15000, "installment_id": "689357d1-71cd-4edc-9a78-98e267c6229e"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7c90052b-1a44-4e33-a39f-8d19eba7ab76"}	{"payment_id": "dc879ea1-90bb-45d9-8cc5-03930f15dd2c", "receipt_no": "MKB-2026-O1-0098"}	2026-10-01 15:00:33.123527+00
2a40d9cf-1b65-49fe-a159-95a5895efaf0	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VAKIF", "p_lines": [{"amount": 11500, "installment_id": "27948f28-b430-4134-b979-ab0c3a629fd5"}], "p_method": "Nakit", "p_rebalance": [{"amount": 32850, "installment_id": "27948f28-b430-4134-b979-ab0c3a629fd5"}, {"amount": 21350, "installment_id": "d98a07bc-d3c1-4299-9ce6-c56152f356e6"}, {"amount": 21350, "installment_id": "02aaa596-c67c-4610-bb89-36197dcf375a"}, {"amount": 21350, "installment_id": "d6d92270-5ef6-441c-baef-380e46a23eb7"}, {"amount": 21350, "installment_id": "0a73d3df-ed81-4366-aee2-132a11912efd"}, {"amount": 21350, "installment_id": "af2d8eb0-23e3-43d2-801a-f2b80d7e6610"}, {"amount": 21350, "installment_id": "b8fd2be1-9533-46bc-89f6-842ab60fc060"}, {"amount": 21350, "installment_id": "1a9b770d-898c-4b9a-a6d1-5843a7b23cdf"}, {"amount": 21350, "installment_id": "65bb7c0c-0eb2-440c-823f-913ee71fc391"}, {"amount": 21350, "installment_id": "acae7fe9-8886-4658-a7b7-3b560b3e4db8"}], "p_student_id": "c30dad44-5385-47a0-a91f-c2bbea984257"}	{"payment_id": "65016fb7-6aea-4363-aac4-3d14ac401cdd", "receipt_no": "MKB-2026-O2-0076"}	2026-09-23 15:17:42.473679+00
3df3c2a0-124f-4fa8-b7fd-14a73a1dea8e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VAKIZ", "p_lines": [{"amount": 10250, "installment_id": "2ad74adc-fa5e-4ecc-9531-3cd9cb5bcf1b"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "bde922ac-a850-452b-b665-13806341773b"}	{"payment_id": "acd88065-8dd3-4502-b3cd-7f529b4a1e12", "receipt_no": "MKB-2026-O1-0070"}	2026-09-23 16:24:18.671052+00
47174491-f49a-4f79-b2c4-7e0d6fb23a59	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VAKIF", "p_lines": [{"amount": 18620, "installment_id": "b895573a-c293-4871-adb0-6a6db8cbaf5c"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "bde922ac-a850-452b-b665-13806341773b"}	{"payment_id": "82f2468f-a6e7-44f8-838e-d23cd0ed8fc5", "receipt_no": "MKB-2026-O1-0072"}	2026-09-23 16:24:45.020723+00
054abedf-425f-493e-9ccc-e7636be9b3da	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VAKIF", "p_lines": [{"amount": 20000, "installment_id": "fb394e37-ebfb-42da-89c6-205cda56383f"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "d94575ea-bb76-4d22-aedd-947b0bdc2ee0"}	{"payment_id": "5ec5cd09-faa7-419e-8c0b-1b4dca9a8957", "receipt_no": "MKB-2026-O2-0078"}	2026-09-23 19:06:26.427364+00
d03966f5-ad55-4cf7-a0d8-f09f82d329cf	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "318b473c-a3f6-4b0c-941b-173e1c752a26"}], "p_method": "Nakit", "p_rebalance": [{"amount": 23000, "installment_id": "318b473c-a3f6-4b0c-941b-173e1c752a26"}, {"amount": 20778, "installment_id": "cfe805ad-c6f6-4321-9263-cdb61ab356cf"}, {"amount": 20778, "installment_id": "08f32eed-7c4e-4eea-88df-56617df67af2"}, {"amount": 20778, "installment_id": "02e2e599-1b63-4597-b2e1-a4d64694bccb"}, {"amount": 20778, "installment_id": "8e948c50-4f7d-4870-b17a-017d20e34501"}, {"amount": 20778, "installment_id": "3483adcf-3bca-45f8-821e-9f06b1eb74c5"}, {"amount": 20778, "installment_id": "87119a7d-0237-4983-b822-0a39d0f077a2"}, {"amount": 20778, "installment_id": "b5508f22-46a7-4e49-8b77-fdc4986f72c8"}, {"amount": 20777, "installment_id": "7bfa2560-3a83-474a-b295-6f43c2ad5d50"}, {"amount": 20777, "installment_id": "58575a90-a6df-411a-b76d-996750b1d2e4"}], "p_student_id": "87c4c0c7-c177-4185-853d-c50eb808b8a2"}	{"payment_id": "be795ced-34e3-4a13-aad2-886c5af68bbd", "receipt_no": "MKB-2026-O2-0079"}	2026-09-23 19:10:01.905878+00
d38bdb88-b8a9-4f84-9184-9dc80dd17eba	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "SEMİH GÜNDÜZ VAKIF", "p_lines": [{"amount": 17000, "installment_id": "f3bdc02c-590c-426f-a563-1b011b5bd836"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "e8ed4e76-d11d-48ed-b23d-69fa4e1f1031"}	{"payment_id": "7132a933-db92-43a7-881d-acd166b90771", "receipt_no": "MKB-2026-O2-0080"}	2026-09-23 19:14:18.370086+00
a5bacf88-8355-46ce-8219-632722878a2a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "SEMİH GÜNDÜZ VAKIF", "p_lines": [{"amount": 19000, "installment_id": "05c51828-ffc0-4b18-8031-f64adae22e3e"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 36600, "installment_id": "05c51828-ffc0-4b18-8031-f64adae22e3e"}, {"amount": 17600, "installment_id": "9cf198ad-1808-4d22-a7c5-338330856b4e"}, {"amount": 17600, "installment_id": "2d925dc3-15b6-4b68-b3e9-6949310e80f4"}, {"amount": 17600, "installment_id": "39eeff4e-7580-4112-bf7f-d2357e5ea7ba"}, {"amount": 17600, "installment_id": "6b736795-9419-40ad-aed0-6521bfe5d868"}, {"amount": 17600, "installment_id": "f48805b2-e515-43a1-9977-b2686ea3ed2c"}, {"amount": 17600, "installment_id": "8fa80527-cf0c-49d1-920f-c5f5d3832513"}, {"amount": 17600, "installment_id": "de3deac6-b69a-45ab-961a-211f04538db1"}, {"amount": 17600, "installment_id": "bfed4abe-75a7-4684-8a91-8659caabd819"}, {"amount": 17600, "installment_id": "11566c8a-edd8-4632-a8c7-e703527cdc01"}], "p_student_id": "e8ed4e76-d11d-48ed-b23d-69fa4e1f1031"}	{"payment_id": "0d43953f-8ded-41fc-b68c-ff2d6dc5cb9c", "receipt_no": "MKB-2026-O2-0081"}	2026-09-23 19:14:37.94949+00
5ecaa310-1b58-4b5a-aa7d-9aaeb3995568	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CebimPos", "p_lines": [{"amount": 5880, "installment_id": "bf104ac2-56d7-46c8-a9c6-c198a6da8299"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "59765618-dba6-41d7-837e-03d8f5786570"}	{"payment_id": "84472aba-723e-410a-a0b0-e6e313ba3f53", "receipt_no": "MKB-2026-O1-0073"}	2026-09-24 07:24:46.578035+00
eb52117c-1487-4e31-ad5a-1f8b819ff000	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ZEYNEP YILDIZ VİNOV", "p_lines": [{"amount": 21000, "installment_id": "de0ee76e-cc45-4069-8ad8-573793ff1e79"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "3e07bf2e-3802-4f8a-83ce-bc022c18da32"}	{"payment_id": "e99001cf-ee7b-4da3-a8aa-4559c3cfeec0", "receipt_no": "MKB-2026-O2-0082"}	2026-09-24 09:50:11.057395+00
beda6af8-69e2-43da-b1a4-31061e5b559b	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 10000, "installment_id": "8a64a35d-9f66-40db-aa0e-77015901868d"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7"}	{"payment_id": "252eb118-d202-4316-81f2-f71070de5e7b", "receipt_no": "MKB-2026-O1-0074"}	2026-09-24 11:32:11.8208+00
53af1ced-8297-4895-a4b5-f83a7e78235e	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 17640, "installment_id": "9e213fb5-e421-4eef-bb50-759c9cb3188b"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7"}	{"payment_id": "46312bb8-4122-4e14-ab28-b6b207983e53", "receipt_no": "MKB-2026-O1-0075"}	2026-09-24 11:32:55.477561+00
36bddbe1-4cf0-4297-b7b4-e554b25d3944	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "66dd1e8f-7ae1-40a0-b2ce-978ebd0b1d6d"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cce1587f-e4f2-46c7-830b-d96adcd23564"}	{"payment_id": "8313afd3-8c3f-4eef-bf09-73e5b1677c34", "receipt_no": "MKB-2026-O1-0093"}	2026-10-01 12:42:18.576545+00
b7d41ada-205b-43e6-8e23-589f9729e7ff	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5300, "installment_id": "754c8df7-e599-4d70-918a-c1b0c087da88"}], "p_method": "Nakit", "p_rebalance": [{"amount": 10650, "installment_id": "754c8df7-e599-4d70-918a-c1b0c087da88"}, {"amount": 5350, "installment_id": "ba1038cd-71bf-429c-9bec-b0d086a06306"}, {"amount": 5350, "installment_id": "b0067cce-da26-47e2-bb97-5ebdf811f74f"}, {"amount": 5350, "installment_id": "e6785939-abc1-42bd-a382-9beec9a6cae4"}, {"amount": 5350, "installment_id": "5b8ccdaf-3c58-4057-a472-9190eecaaf7d"}, {"amount": 5350, "installment_id": "7e95b591-b4ac-43d7-ba51-9c0d484241af"}, {"amount": 5350, "installment_id": "5ca05731-5a86-4571-b25d-972608354fa2"}, {"amount": 5350, "installment_id": "233a0f6b-4889-4a07-8465-af5c666c7433"}, {"amount": 5350, "installment_id": "818fba24-0086-41c4-9ed4-b7d816c3b7bd"}, {"amount": 5350, "installment_id": "e674f072-1290-458f-bda3-b75c065b9c09"}], "p_student_id": "68a6deac-ab1a-4ef4-931d-2a4f058ec3af"}	{"payment_id": "d6597216-c4ed-4170-8ebd-0d453da93ed8", "receipt_no": "MKB-2026-O1-0076"}	2026-09-24 12:54:42.211611+00
6102ba9b-fc05-4acf-96aa-171ea1ad2ccd	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "9050", "p_lines": [{"amount": 9000, "installment_id": "4ad5c9dc-26c4-48f2-b8dd-b858829ff66d"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "68a6deac-ab1a-4ef4-931d-2a4f058ec3af"}	{"payment_id": "b218f485-c31c-46b0-b82a-2890072f8049", "receipt_no": "MKB-2026-O1-0077"}	2026-09-24 12:55:03.234867+00
4f54995e-9244-494f-99b4-3c3333664730	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 18000, "installment_id": "cca27a8b-774f-40f8-9057-4266130d11b5"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257"}	{"payment_id": "dcd98a9d-7993-4294-9290-19298cbdd58c", "receipt_no": "MKB-2026-O1-0078"}	2026-09-24 13:02:55.325101+00
02e5bfd0-8218-4295-b830-f9cf8eb37022	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VAKIFBANK", "p_lines": [{"amount": 18620, "installment_id": "8c9aaaaa-a79f-4511-a33a-234abc8dea32"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661"}	{"payment_id": "d0602598-928e-48f8-8746-85fad0335cc6", "receipt_no": "MKB-2026-O1-0079"}	2026-09-25 12:40:17.023928+00
0072d5d4-d7c7-42d6-85b3-f2f6ba0d53fb	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VAKIF", "p_lines": [{"amount": 5880, "installment_id": "7212b999-c29a-40ff-b1db-c0ac61249191"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7f975213-9adf-433d-bf98-abbebf3ce387"}	{"payment_id": "8e02345d-9462-43d4-aee5-1038ad08df58", "receipt_no": "MKB-2026-O1-0080"}	2026-09-25 12:40:51.505842+00
1af60b77-9ffb-4249-9ee0-a3e3a557fb11	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 22500, "installment_id": "950da875-e76f-4c75-ada7-7c11105bec13"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "6f17f66d-e63e-48d8-97ef-5ff88fa376f5"}	{"payment_id": "35624d0e-5dbd-425f-ac7b-1320548c08e0", "receipt_no": "MKB-2026-O2-0083"}	2026-09-25 12:45:15.162363+00
8b921641-8cad-47a2-8830-c7884f8a75e5	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 22500, "installment_id": "1ad0be50-1c4f-4a03-afe9-22547891a56a"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "6f17f66d-e63e-48d8-97ef-5ff88fa376f5"}	{"payment_id": "a4549574-cf4a-469b-bbcc-71d1526060e3", "receipt_no": "MKB-2026-O2-0084"}	2026-09-25 12:46:32.890707+00
192b20d7-8f45-421f-8f46-67068d19b10f	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "5f12e1fb-ad14-45f6-aef7-29b6f0190da9"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c4356507-a24c-4476-8058-028f3be92f62"}	{"payment_id": "3ca2a285-cd5c-4013-bdd6-d6c172381068", "receipt_no": "MKB-2026-O1-0081"}	2026-09-29 10:28:20.180039+00
4005a12c-fd06-454a-9bfa-ec532b0c00d0	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 5500, "installment_id": "566266ba-509b-4b5f-8e6e-a202fceecadd"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "902205cf-820f-46db-ac33-e3949d352771"}	{"payment_id": "a0e182cd-16c8-4577-91ee-8d7b652238fd", "receipt_no": "MKB-2026-O1-0082"}	2026-09-29 10:40:46.042065+00
0ca8829f-71be-40a3-96e3-6983787fa1b9	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 14700, "installment_id": "c7e83d28-42d7-4b22-9229-60c9541c27dc"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "902205cf-820f-46db-ac33-e3949d352771"}	{"payment_id": "7184dd68-4004-4a3c-a8f0-f7af49486832", "receipt_no": "MKB-2026-O1-0083"}	2026-09-29 10:41:54.194859+00
e829c6b6-5fa4-4ae1-921f-b68f9d2e530b	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Elif Arslan Vakıfbank", "p_lines": [{"amount": 19000, "installment_id": "de1b8e6a-64a3-4c61-96d6-648a048eaadd"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "c4356507-a24c-4476-8058-028f3be92f62"}	{"payment_id": "2e02c34a-f105-4023-8cfc-1bf047361b49", "receipt_no": "MKB-2026-O1-0084"}	2026-09-29 12:02:08.614429+00
9699122d-013a-4930-bafe-e6a7ee441ee0	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "18240", "p_lines": [{"amount": 18620, "installment_id": "689f0477-0cab-4c68-af1d-f7205079c2a4"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "47578f5f-4362-4af4-b445-92c18c416a5c"}	{"payment_id": "264127ce-6251-430c-8fc0-caee8e3a06f6", "receipt_no": "MKB-2026-O1-0086"}	2026-09-30 15:03:42.395722+00
51cb7a11-9fd9-4969-b6a9-fe6f9317ae5e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "20500", "p_lines": [{"amount": 20500, "installment_id": "39fb752b-8c99-491e-ba77-87b1f557f2c8"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "47578f5f-4362-4af4-b445-92c18c416a5c"}	{"payment_id": "43d20efd-4594-4761-8601-0ea898eb968e", "receipt_no": "MKB-2026-O1-0087"}	2026-09-30 15:04:26.306242+00
779f9aef-5b90-4c15-82c6-8d62614cdda9	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "18620", "p_lines": [{"amount": 18620, "installment_id": "689f0477-0cab-4c68-af1d-f7205079c2a4"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "47578f5f-4362-4af4-b445-92c18c416a5c"}	{"payment_id": "3891d271-c36b-4d02-a378-1cf0eef2d4d6", "receipt_no": "MKB-2026-O1-0088"}	2026-09-30 15:04:40.836116+00
3516681d-1b68-46d7-86c9-d317f8b15734	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "18620", "p_lines": [{"amount": 18620, "installment_id": "ce2159b5-c945-428e-806b-10f13ed2dd25"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "47578f5f-4362-4af4-b445-92c18c416a5c"}	{"payment_id": "7a2f5f97-2e4e-4eae-a01b-c3a401d90f42", "receipt_no": "MKB-2026-O1-0089"}	2026-09-30 15:05:30.415992+00
e236fb3e-456e-4271-9e30-8eb334d64e07	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VAKIF", "p_lines": [{"amount": 21000, "installment_id": "60178a8f-7faf-426d-a236-136989e39fa0"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "53436d14-e337-463e-af78-280914b287f5"}	{"payment_id": "82b0b4ba-c838-435a-afaa-e8396143f0b5", "receipt_no": "MKB-2026-O2-0086"}	2026-10-01 09:54:11.794825+00
7d81f8e6-47e4-4848-b766-c2be3cb22c0a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "EMRULLAH KUL CEBİM POS", "p_lines": [{"amount": 7000, "installment_id": "6f3ce474-2ceb-4e89-8b04-09dff39775d8"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 7000, "installment_id": "6f3ce474-2ceb-4e89-8b04-09dff39775d8"}, {"amount": 6874, "installment_id": "ac73ccd4-3eb7-4611-b327-c10088e5eac2"}, {"amount": 6874, "installment_id": "aa3b24a3-cd14-43f1-9bda-cfa906b07a08"}, {"amount": 6874, "installment_id": "ae834367-c01f-4c91-98ff-47fc560cb245"}, {"amount": 6874, "installment_id": "fabd81e9-cfef-431a-bab0-f2d6fe976af0"}, {"amount": 6874, "installment_id": "bf59aff5-02c7-4682-a922-1314aea44442"}, {"amount": 6874, "installment_id": "5a9e627f-e128-4154-9b09-d1697295d279"}, {"amount": 6874, "installment_id": "a73c2f8d-1d51-43b7-bb64-36247795b320"}, {"amount": 6874, "installment_id": "e27d6715-5e7a-42db-ae12-91e703750595"}], "p_student_id": "3dd8b9e3-2ece-49f6-b479-6e57d05d45cc"}	{"payment_id": "79345a10-5051-4a9a-b655-fb553a50fb79", "receipt_no": "MKB-2026-O2-0090"}	2026-10-02 06:45:53.732932+00
be021c8b-0b26-4921-93e5-a02295995810	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "39c9974c-c765-4a10-8afd-8cc059435648"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "66d0aa41-9500-417d-a687-112f28724706"}	{"payment_id": "7143915f-f811-4d0b-a181-e1034e0f24bd", "receipt_no": "MKB-2026-O2-0091"}	2026-10-02 06:50:00.024699+00
db176f16-6aac-4956-9749-db889ad889e8	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "MUHAMMET BESTAMİ KÖSE", "p_lines": [{"amount": 18620, "installment_id": "df6b75df-18c6-4bfe-8df7-6e98e725cc76"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cce1587f-e4f2-46c7-830b-d96adcd23564"}	{"payment_id": "bac3f07c-1d2f-443a-91da-cea8b27ec748", "receipt_no": "MKB-2026-O1-0099"}	2026-10-02 09:51:49.902918+00
897ecde3-5d2b-4924-99d1-d3dd37b8e841	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "df6b75df-18c6-4bfe-8df7-6e98e725cc76"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cce1587f-e4f2-46c7-830b-d96adcd23564"}	{"payment_id": "c86ef80b-2687-4899-b723-8842a0df3300", "receipt_no": "MKB-2026-O1-0100"}	2026-10-02 10:07:55.038393+00
4309e70d-ab9f-4a7c-bfd6-a2bb603d6eac	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "faa81ceb-bc2a-4c1a-a807-0fcb45a956cc"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20"}	{"payment_id": "7ab724f3-e56d-4dd3-9ab7-d7daf97dff4b", "receipt_no": "MKB-2026-O1-0101"}	2026-10-02 12:19:18.672766+00
2c25e274-8d56-4896-8b77-ac6ed7ff767c	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "8ad631fe-d9d0-446f-ac22-573554f7224e"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "53436d14-e337-463e-af78-280914b287f5"}	{"payment_id": "6a63ee42-b350-4cca-98ec-4cd6780def76", "receipt_no": "MKB-2026-O2-0092"}	2026-10-02 14:08:47.500079+00
764d9a3c-dcf6-4fd2-b9d9-6aded5e91092	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 10500, "installment_id": "0c140091-4d2f-48f5-b41a-ba02c4b8bab1"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e"}	{"payment_id": "34ee7aff-1bf7-44bb-bf0f-a68d392ef19e", "receipt_no": "MKB-2026-O1-0102"}	2026-10-03 15:04:33.318459+00
ab5af36b-e7cd-4cfa-80d5-12c72cd9e82e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "d20c6bac-29c6-4f64-88e0-411e4d85b8c5"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e"}	{"payment_id": "88fff028-a23d-4b39-afed-c4c36f5de5fa", "receipt_no": "MKB-2026-O1-0103"}	2026-10-03 15:05:10.670948+00
16eb7694-046b-49d1-a858-c82f642c352d	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "d41fe332-1140-4184-9939-1737d5a34adf"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8"}	{"payment_id": "ccb78585-d766-44e8-a1fd-51b65bbba0d5", "receipt_no": "MKB-2026-O1-0104"}	2026-10-03 15:05:43.029042+00
31c9be33-dee3-4e15-8165-d89ca7a34d12	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "15637a0e-13f1-4567-8126-b689c268cfe5"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c4356507-a24c-4476-8058-028f3be92f62"}	{"payment_id": "469d9883-b3a8-4e4e-926e-8122eae1ffec", "receipt_no": "MKB-2026-O1-0105"}	2026-10-03 15:19:33.441947+00
05de537e-d623-4ed5-a997-a34b60f1026d	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "15637a0e-13f1-4567-8126-b689c268cfe5"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c4356507-a24c-4476-8058-028f3be92f62"}	{"payment_id": "f454b0a1-3215-4ad1-98b3-6c40fd42bbf2", "receipt_no": "MKB-2026-O1-0106"}	2026-10-03 15:21:10.079323+00
afa2eb22-1f1d-4565-9472-d0214e65b438	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "e1a11d2e-9af3-4b6d-a438-886607337728"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c4356507-a24c-4476-8058-028f3be92f62"}	{"payment_id": "59f592a5-742e-47cc-ac23-135d7769d23d", "receipt_no": "MKB-2026-O1-0107"}	2026-10-03 15:21:34.868859+00
6fc25636-76b7-4218-b51a-48b8e838c263	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VAKIFBANK", "p_lines": [{"amount": 14350, "installment_id": "5774f812-4446-4efb-a22a-3533fc7d321d"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7f975213-9adf-433d-bf98-abbebf3ce387"}	{"payment_id": "3374ec7d-7221-4dc8-9efd-96a2a100556d", "receipt_no": "MKB-2026-O1-0108"}	2026-10-03 15:24:57.002923+00
3c1028e0-8f7a-422d-98db-74b47adf07f6	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "9287b3b8-5602-4113-ac13-2f87e0a04878"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "cf696750-c053-406f-8dcd-bd7e32597a5c"}	{"payment_id": "d6b00b0a-8c9e-4780-a352-ce7b4f76bf45", "receipt_no": "MKB-2026-O1-0109"}	2026-10-03 16:34:49.074429+00
e62f9019-601d-4cbf-9608-731777d3c117	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 1800, "installment_id": "eb8938b4-5f05-4353-93eb-158a81e5a54f"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "f5325b19-ea41-4afe-9bfa-2df486dbf035", "receipt_no": "MKB-2026-O2-0104"}	2026-10-05 16:14:19.548287+00
65c7628f-74f4-40f1-8af2-a3f5b58e0cfa	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "ca60d7d0-f774-441e-922f-a5440d6d3aa1"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20"}	{"payment_id": "e1b65050-6003-4301-9130-7d58d4b6fc67", "receipt_no": "MKB-2026-O1-0113"}	2026-10-06 09:22:30.775897+00
ee9b7e11-ca8e-4827-b441-4a3e22ffb66b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Vinov", "p_lines": [{"amount": 21000, "installment_id": "60178a8f-7faf-426d-a236-136989e39fa0"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "53436d14-e337-463e-af78-280914b287f5"}	{"payment_id": "0c3547cf-331a-4d92-8ada-c371ad024a95", "receipt_no": "MKB-2026-O2-0141"}	2026-10-12 12:17:09.753825+00
a665d1e5-c0a7-4ed8-b1fc-8ae72cd0b682	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 3800, "installment_id": "4dd32ba4-9340-4db5-9b0c-3e77bb5d9a8b"}], "p_method": "Nakit", "p_rebalance": [{"amount": 10088, "installment_id": "4dd32ba4-9340-4db5-9b0c-3e77bb5d9a8b"}, {"amount": 8488, "installment_id": "cf11464c-a7ce-4be7-aba5-f12b10980b5f"}, {"amount": 6288, "installment_id": "56651e7e-83a6-4f76-bac9-de5d69df2be0"}, {"amount": 6288, "installment_id": "79b22da7-1330-4c8b-8715-c3c1070665bc"}, {"amount": 6288, "installment_id": "3689ef21-09fa-4a51-a19d-29c81834233b"}, {"amount": 6288, "installment_id": "e8cc116e-1658-4d21-ba77-145f0d462354"}, {"amount": 6288, "installment_id": "1a33285e-0c27-4668-9e48-aeac3ed6c4d0"}, {"amount": 6288, "installment_id": "5656e4f4-08e5-447e-9ced-bcc143de8476"}, {"amount": 6288, "installment_id": "bc742a75-78fc-4582-bad7-cf8fde8dd723"}, {"amount": 6288, "installment_id": "35f0b6c0-a008-402c-8aa1-cd1f51d141ec"}], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "5bfb9cf4-efb9-4925-a62d-624540be3717", "receipt_no": "MKB-2026-O2-0094"}	2026-10-02 15:32:54.222876+00
54d0259c-43ca-4cdd-b55d-481bab374b05	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10100, "installment_id": "bbcfec85-562e-451d-87b6-475012cc33ac"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "fda0d310-9183-4c6c-904d-ff5bba6793fc"}	{"payment_id": "d61f5dc2-6b12-4f87-9cb9-28063ac6dfd1", "receipt_no": "MKB-2026-O2-0095"}	2026-10-02 17:02:15.45433+00
fc10089b-6889-4ce5-a5e5-c0ff35fa1286	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ŞEYMA BOZ", "p_lines": [{"amount": 20500, "installment_id": "8757f16a-5ea8-42ea-a444-a4352a0cf244"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "197ae36d-fefc-48eb-a2e3-0d9599186354"}	{"payment_id": "39278619-c354-4141-a3fd-fc19523b059d", "receipt_no": "MKB-2026-O2-0096"}	2026-10-03 13:33:33.401026+00
7ead5252-a383-4eb4-b9e2-8378d6d6080b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "bf527f1f-074b-4b0d-9c02-b63e409097c9"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "197ae36d-fefc-48eb-a2e3-0d9599186354"}	{"payment_id": "56991737-e1ba-4c40-909d-8bd32debf25f", "receipt_no": "MKB-2026-O2-0097"}	2026-10-03 13:33:56.166098+00
3e5f1683-7d1b-4f8d-8463-a4f556df117a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6500, "installment_id": "b12e89fa-9a42-45a9-b31e-51806afacbeb"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "197ae36d-fefc-48eb-a2e3-0d9599186354"}	{"payment_id": "1769c9c8-8c65-4f95-a534-d797321ed937", "receipt_no": "MKB-2026-O2-0098"}	2026-10-03 13:34:27.109683+00
833a0d83-e303-4eea-9849-ac0cc2aa3374	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ÖMER ÇUBUKÇU VAKIFBANK", "p_lines": [{"amount": 23000, "installment_id": "7caf87a9-f69a-4e81-8ef7-77346a3b8bb6"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3145e5b1-e8aa-4a90-8c50-0497d77c5240"}	{"payment_id": "72daab9f-4610-4ce3-a3ce-7a867f56689a", "receipt_no": "MKB-2026-O2-0099"}	2026-10-03 13:36:25.13843+00
05feaae4-8527-48de-8309-861bc6eaa4b6	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ÖMER ÇUBUKÇU VAKIFBANK", "p_lines": [{"amount": 23000, "installment_id": "18a0001c-07ca-4423-8891-cc9daf270f3e"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3145e5b1-e8aa-4a90-8c50-0497d77c5240"}	{"payment_id": "12c99942-621b-4e70-a63f-d8c1b4d716ee", "receipt_no": "MKB-2026-O2-0100"}	2026-10-03 13:37:11.726343+00
4bb86ee5-ffe3-484e-bed8-d9f0d655e7a9	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ÖMER ÇUBUKÇU VAKIFBANK", "p_lines": [{"amount": 11000, "installment_id": "a858496d-ef98-4dc6-9142-9cf5a79cccc8"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3145e5b1-e8aa-4a90-8c50-0497d77c5240"}	{"payment_id": "4652b166-1d18-4a03-b3ac-d12bb0fbc89f", "receipt_no": "MKB-2026-O2-0101"}	2026-10-03 13:37:34.694236+00
0159fb15-bda0-4bc4-8994-8f864d77e914	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "d390d62c-2d60-4d36-bf88-f7f0bbfafeeb"}], "p_method": "Nakit", "p_rebalance": [{"amount": 37100, "installment_id": "d390d62c-2d60-4d36-bf88-f7f0bbfafeeb"}, {"amount": 18100, "installment_id": "058b4c06-fff4-4b78-bd42-60e74f144cc9"}, {"amount": 18100, "installment_id": "414060e0-6ec0-42b0-af04-efc45fa78ed8"}, {"amount": 18100, "installment_id": "8c837d78-67e1-4d0e-b98b-271be1de7976"}, {"amount": 18100, "installment_id": "a44ba6fa-8ef8-408c-9224-5f64aab9f81a"}, {"amount": 18100, "installment_id": "6c3486dc-bc6b-4229-ac43-f3074a3df3cf"}, {"amount": 18100, "installment_id": "971c05f6-3040-4d73-ba47-6b5ab1d0eb36"}, {"amount": 18100, "installment_id": "723189bf-863c-403c-ad9b-840ae608aa35"}, {"amount": 18100, "installment_id": "fa6fb362-3d2a-41e5-bda8-faa9da990a34"}, {"amount": 18100, "installment_id": "31b673bd-09a4-4626-916c-519489dc3d2b"}], "p_student_id": "b03bceea-2579-43a0-9c08-3a92a6a464b4"}	{"payment_id": "2a716a16-696d-4970-8625-d4de22e8a5ec", "receipt_no": "MKB-2026-O2-0102"}	2026-10-03 13:37:50.214642+00
42a359d1-0e54-41e4-88ea-e182023ef40e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "058b4c06-fff4-4b78-bd42-60e74f144cc9"}], "p_method": "Nakit", "p_rebalance": [{"amount": 36889, "installment_id": "058b4c06-fff4-4b78-bd42-60e74f144cc9"}, {"amount": 17889, "installment_id": "414060e0-6ec0-42b0-af04-efc45fa78ed8"}, {"amount": 17889, "installment_id": "8c837d78-67e1-4d0e-b98b-271be1de7976"}, {"amount": 17889, "installment_id": "a44ba6fa-8ef8-408c-9224-5f64aab9f81a"}, {"amount": 17889, "installment_id": "6c3486dc-bc6b-4229-ac43-f3074a3df3cf"}, {"amount": 17889, "installment_id": "971c05f6-3040-4d73-ba47-6b5ab1d0eb36"}, {"amount": 17889, "installment_id": "723189bf-863c-403c-ad9b-840ae608aa35"}, {"amount": 17889, "installment_id": "fa6fb362-3d2a-41e5-bda8-faa9da990a34"}, {"amount": 17888, "installment_id": "31b673bd-09a4-4626-916c-519489dc3d2b"}], "p_student_id": "b03bceea-2579-43a0-9c08-3a92a6a464b4"}	{"payment_id": "0b83f306-d556-4101-a969-932131e0a3d5", "receipt_no": "MKB-2026-O2-0103"}	2026-10-03 13:43:16.47871+00
6d2d1f54-3b41-4817-9202-a5289bfe9dda	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 10250, "installment_id": "6bc6b220-1a75-41d7-bdef-962cde04c4fd"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "5e2d8a32-c689-45dd-96ac-9a69c388ef46"}	{"payment_id": "936a5868-cde7-4866-a9c5-5ef359a8fdbd", "receipt_no": "MKB-2026-O1-0110"}	2026-10-05 14:42:23.911089+00
667ad342-790b-4c8d-b82b-5115a9600872	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 16000, "installment_id": "fc0cb33a-740b-4a1d-8431-9a76f279bedc"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "5e2d8a32-c689-45dd-96ac-9a69c388ef46"}	{"payment_id": "5be82a0b-34f6-4e6c-a94b-fd3240596ee7", "receipt_no": "MKB-2026-O1-0112"}	2026-10-05 14:44:47.176116+00
5300f5a8-8f39-45e5-bf1c-7616e27bb661	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 18000, "installment_id": "7e2d9187-d5ca-4e07-baeb-21d51a6130e9"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 18000, "installment_id": "7e2d9187-d5ca-4e07-baeb-21d51a6130e9"}, {"amount": 20492, "installment_id": "016216dd-9e9a-449b-84ea-fd5ccfadfcd9"}, {"amount": 20492, "installment_id": "f199d018-c328-444a-8b09-c613d96c3597"}, {"amount": 20491, "installment_id": "96a084b2-84ac-4924-a5d6-4a8cd692f6c8"}, {"amount": 20491, "installment_id": "c71cf713-1095-4548-a55e-eee1a79067b1"}, {"amount": 20491, "installment_id": "540b37eb-a011-4807-8771-ea2f31c37ff4"}, {"amount": 20491, "installment_id": "843727f4-50b6-4f25-b52b-31990f1237e2"}, {"amount": 20491, "installment_id": "1880766a-0dcf-4b9e-9f01-85849120d737"}, {"amount": 20491, "installment_id": "dbdd6106-e512-4999-81a7-88935f88fe28"}], "p_student_id": "718b8915-9a42-49ac-a144-31f204d587e6"}	{"payment_id": "88d78f46-5c39-400b-850c-a9207c51e5e7", "receipt_no": "MKB-2026-O1-0114"}	2026-10-06 09:38:18.281587+00
2b1d8ef7-6bb7-485a-92eb-38cd700d8870	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 10250, "installment_id": "6bc6b220-1a75-41d7-bdef-962cde04c4fd"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "5e2d8a32-c689-45dd-96ac-9a69c388ef46"}	{"payment_id": "34513e3e-13d2-4c41-991b-d977ede145e8", "receipt_no": "MKB-2026-O1-0115"}	2026-10-06 10:30:33.660898+00
ec58099e-b03a-400c-b67b-d1dfbcb72815	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 10250, "installment_id": "6bc6b220-1a75-41d7-bdef-962cde04c4fd"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "5e2d8a32-c689-45dd-96ac-9a69c388ef46"}	{"payment_id": "90ac4a1f-4523-48d1-ae58-4fcc7a6c69c3", "receipt_no": "MKB-2026-O1-0116"}	2026-10-06 10:31:27.176251+00
6cb69934-5176-48c6-9607-9605bbfb2710	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 16000, "installment_id": "97805f94-b301-4eb0-ad2f-f9a8b295d773"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "5e2d8a32-c689-45dd-96ac-9a69c388ef46"}	{"payment_id": "d6a96aec-4f55-4e47-a842-9e8cfe32fdff", "receipt_no": "MKB-2026-O1-0117"}	2026-10-06 10:32:09.962233+00
d9fb7fad-adff-4878-bb15-58457c8ce8e4	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 2200, "installment_id": "4dd32ba4-9340-4db5-9b0c-3e77bb5d9a8b"}], "p_method": "Nakit", "p_rebalance": [{"amount": 6000, "installment_id": "4dd32ba4-9340-4db5-9b0c-3e77bb5d9a8b"}, {"amount": 6987, "installment_id": "cf11464c-a7ce-4be7-aba5-f12b10980b5f"}, {"amount": 6987, "installment_id": "56651e7e-83a6-4f76-bac9-de5d69df2be0"}, {"amount": 6987, "installment_id": "79b22da7-1330-4c8b-8715-c3c1070665bc"}, {"amount": 6987, "installment_id": "3689ef21-09fa-4a51-a19d-29c81834233b"}, {"amount": 6987, "installment_id": "e8cc116e-1658-4d21-ba77-145f0d462354"}, {"amount": 6987, "installment_id": "1a33285e-0c27-4668-9e48-aeac3ed6c4d0"}, {"amount": 6986, "installment_id": "5656e4f4-08e5-447e-9ced-bcc143de8476"}, {"amount": 6986, "installment_id": "bc742a75-78fc-4582-bad7-cf8fde8dd723"}, {"amount": 6986, "installment_id": "35f0b6c0-a008-402c-8aa1-cd1f51d141ec"}], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "96b86a2d-ab9b-4b97-8e7c-baf518e68e20", "receipt_no": "MKB-2026-O2-0105"}	2026-10-06 10:35:55.480616+00
8213d18f-4f66-446b-ac96-f679b1dfe65e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 15000, "installment_id": "5c4bc6c5-1ebe-43c9-aaef-b909663d71f2"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "2d975302-534f-4b4a-a5a8-d3501aa8ce89", "receipt_no": "MKB-2026-O1-0118"}	2026-10-06 13:59:58.734726+00
2cac3b89-5a81-4ad6-931f-7de0d439d502	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "c77d150e-e9c8-4d76-839f-2bb8731dfed1"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3e631836-51c5-4de7-97bd-364a3a12224a"}	{"payment_id": "1e76290b-cc19-4423-9b0e-ffcb387fa72a", "receipt_no": "MKB-2026-O1-0119"}	2026-10-06 14:08:02.919796+00
9aa36cfe-e2d0-4cdb-bb40-680dc17ba312	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "5577dec7-527c-4fb0-a242-326644b1153d"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "b23aa57f-6e7c-40d7-a44c-fb6682790b13"}	{"payment_id": "e1ad03b2-c2ed-46fa-adc7-2573ce5568af", "receipt_no": "MKB-2026-O1-0120"}	2026-10-06 14:13:10.088101+00
87b1db04-bdac-46a1-9116-fee14650c922	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "63ab7323-f55a-499b-8602-46bbdab5274e"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "b23aa57f-6e7c-40d7-a44c-fb6682790b13"}	{"payment_id": "a79cd64c-d38c-412b-b165-d00fe9e6d065", "receipt_no": "MKB-2026-O1-0121"}	2026-10-06 14:16:42.443433+00
3f7a6faa-8de0-4553-a3be-38ed37b04c5f	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "03f82d0e-7f49-48a7-a278-43c324954a02"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "b23aa57f-6e7c-40d7-a44c-fb6682790b13"}	{"payment_id": "3e4a592f-2589-4271-82c3-a10f0640585b", "receipt_no": "MKB-2026-O1-0122"}	2026-10-06 14:16:54.184856+00
1e53d441-5d53-4bb8-bb7d-302d1d76ca5f	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "KARAKAŞ", "p_lines": [{"amount": 9490, "installment_id": "063f73ca-7499-4252-97ee-0b75d84440bd"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "922db9a0-e7c9-45c9-99c9-d8d260b35463"}	{"payment_id": "c6f803f2-0d4a-4572-ab90-3d6551b442e4", "receipt_no": "MKB-2026-O2-0120"}	2026-10-07 11:51:36.068921+00
5efe3624-2657-4fec-8c9d-e85adf4cc0d9	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6000, "installment_id": "c5c407be-0126-4620-bbaf-eb6feaaf7f7a"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "922db9a0-e7c9-45c9-99c9-d8d260b35463"}	{"payment_id": "249620a8-50bc-4e13-b739-b9113f28b75a", "receipt_no": "MKB-2026-O2-0121"}	2026-10-07 11:57:09.089891+00
384bafb9-7acc-4e40-83ab-48d29d63740e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Vinov", "p_lines": [{"amount": 6888, "installment_id": "8d64d280-8ec1-4f8a-8797-f51bd3435062"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "b0f5b645-a7aa-491f-a5d2-8747f62d16a6"}	{"payment_id": "2e38973d-0899-4bac-b942-def47af86df4", "receipt_no": "MKB-2026-O2-0142"}	2026-10-12 12:17:47.91309+00
64c0b17a-162d-48de-9b90-dcfe1c60c953	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Vinov", "p_lines": [{"amount": 20000, "installment_id": "0c5f9f36-8189-4706-88e6-1da1706a6a10"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "f9757803-cf60-4b40-9251-eae885b4c80f"}	{"payment_id": "e9235b26-0bf8-44fc-bd53-91949322c533", "receipt_no": "MKB-2026-O2-0143"}	2026-10-12 12:18:33.234964+00
bbdcc36c-ec10-4109-a4e5-6b913486be13	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 1395, "installment_id": "5005ede5-d29b-4eb5-a877-ba6b70689e9d"}], "p_method": "Nakit", "p_rebalance": [{"amount": 1395, "installment_id": "5005ede5-d29b-4eb5-a877-ba6b70689e9d"}, {"amount": 19204, "installment_id": "a38c5a51-34d6-4adc-bc3b-2ef9183890f8"}, {"amount": 19204, "installment_id": "512de559-7456-4c76-82a3-f67877c4bc88"}, {"amount": 19204, "installment_id": "0391c2e1-5945-49f5-88ce-a5d61436192d"}, {"amount": 19204, "installment_id": "d10544be-c66a-4950-a245-c6e1079e2cf9"}, {"amount": 19204, "installment_id": "186cea02-9996-4833-82df-08751ded0d15"}, {"amount": 19204, "installment_id": "223afd2b-7e0d-4f97-8c63-66ef9835ff19"}, {"amount": 19203, "installment_id": "8ac06251-fcd0-45f6-9a23-3ffcbdb91b4d"}, {"amount": 19203, "installment_id": "25674db6-c0d8-4ebc-aee4-ce899342c42b"}], "p_student_id": "b23aa57f-6e7c-40d7-a44c-fb6682790b13"}	{"payment_id": "d5923741-d5c1-4747-9a15-98451cbd0525", "receipt_no": "MKB-2026-O1-0123"}	2026-10-06 14:21:24.845637+00
33713c24-20ee-41ed-8813-70fcef160230	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "6b316f18-0802-4220-86fe-eebd735e7356"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97"}	{"payment_id": "128b0c9e-a99a-4ca2-a5e4-f75456192471", "receipt_no": "MKB-2026-O1-0125"}	2026-10-06 14:27:39.106787+00
f993e07d-98c5-4917-95c0-098ef24507af	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18000, "installment_id": "7e2d9187-d5ca-4e07-baeb-21d51a6130e9"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 18000, "installment_id": "7e2d9187-d5ca-4e07-baeb-21d51a6130e9"}, {"amount": 18698, "installment_id": "016216dd-9e9a-449b-84ea-fd5ccfadfcd9"}, {"amount": 18698, "installment_id": "f199d018-c328-444a-8b09-c613d96c3597"}, {"amount": 18698, "installment_id": "96a084b2-84ac-4924-a5d6-4a8cd692f6c8"}, {"amount": 18698, "installment_id": "c71cf713-1095-4548-a55e-eee1a79067b1"}, {"amount": 18697, "installment_id": "540b37eb-a011-4807-8771-ea2f31c37ff4"}, {"amount": 18697, "installment_id": "843727f4-50b6-4f25-b52b-31990f1237e2"}, {"amount": 18697, "installment_id": "1880766a-0dcf-4b9e-9f01-85849120d737"}, {"amount": 18697, "installment_id": "dbdd6106-e512-4999-81a7-88935f88fe28"}], "p_student_id": "718b8915-9a42-49ac-a144-31f204d587e6"}	{"payment_id": "475d6547-3dd0-484c-8ae0-e40d9a365eee", "receipt_no": "MKB-2026-O1-0126"}	2026-10-06 15:13:24.769398+00
921023bb-8b39-491c-8809-0319ed0e4378	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10000, "installment_id": "4035bd4d-3684-4b66-a6d6-114ba57c545e"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 10000, "installment_id": "4035bd4d-3684-4b66-a6d6-114ba57c545e"}, {"amount": 9738, "installment_id": "a6b86d15-2414-41e2-bf71-a6d00c01fc48"}, {"amount": 9738, "installment_id": "59234b59-0967-4369-924f-b886fda46e39"}, {"amount": 9738, "installment_id": "cd639a50-8248-4db3-ad21-0ae8ff6fa9f7"}, {"amount": 9738, "installment_id": "f25a20da-714a-4413-b9e3-da4fa5099c2b"}, {"amount": 9737, "installment_id": "9ab3f46e-79b0-4ef3-9c0e-ec8271607c92"}, {"amount": 9737, "installment_id": "b9b2c12c-6d3f-4e51-ae22-b70eb559f7cd"}, {"amount": 9737, "installment_id": "22a5d292-5f09-4586-9daf-a5da5dc901ca"}, {"amount": 9737, "installment_id": "9da9454c-4de8-4194-8240-eb2d088bec5f"}], "p_student_id": "cbffbb02-9eaa-4147-a228-e48b67c87c3d"}	{"payment_id": "54179982-f6bd-469a-b5f1-4a65689efe1c", "receipt_no": "MKB-2026-O2-0106"}	2026-10-06 16:02:00.716985+00
1bbcd421-d429-4e00-a58c-24c32b99077e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 22500, "installment_id": "6779b81e-980b-48af-9ed7-1d3fc90d4bed"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "43d820cf-eece-4c4b-9ce7-82e308231cb9"}	{"payment_id": "22574f9a-339a-4e10-ae39-40c549508ef0", "receipt_no": "MKB-2026-O2-0107"}	2026-10-06 16:04:06.774691+00
42896b87-199b-47be-bd37-2e04ddb88752	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "HALİM GÖREN", "p_lines": [{"amount": 22500, "installment_id": "6779b81e-980b-48af-9ed7-1d3fc90d4bed"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "43d820cf-eece-4c4b-9ce7-82e308231cb9"}	{"payment_id": "efc11087-98e3-4e57-8299-a4125257781f", "receipt_no": "MKB-2026-O2-0108"}	2026-10-06 16:04:37.400731+00
a894fc82-8d3d-404f-8eee-8c609b4aa8d7	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "HALİM GÖREN", "p_lines": [{"amount": 22500, "installment_id": "23cf0eb3-bccb-4172-9272-d0f9f7271db0"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "43d820cf-eece-4c4b-9ce7-82e308231cb9"}	{"payment_id": "4068a512-3f04-4916-9aaa-96cd2ca7a4b6", "receipt_no": "MKB-2026-O2-0109"}	2026-10-06 16:05:13.48146+00
3b46717e-c57f-4911-82a2-b8b29333adfc	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "5577dec7-527c-4fb0-a242-326644b1153d"}], "p_method": "Nakit", "p_rebalance": [{"amount": 18620, "installment_id": "5577dec7-527c-4fb0-a242-326644b1153d"}, {"amount": 17070, "installment_id": "5005ede5-d29b-4eb5-a877-ba6b70689e9d"}, {"amount": 17070, "installment_id": "a38c5a51-34d6-4adc-bc3b-2ef9183890f8"}, {"amount": 17070, "installment_id": "512de559-7456-4c76-82a3-f67877c4bc88"}, {"amount": 17070, "installment_id": "0391c2e1-5945-49f5-88ce-a5d61436192d"}, {"amount": 17070, "installment_id": "d10544be-c66a-4950-a245-c6e1079e2cf9"}, {"amount": 17070, "installment_id": "186cea02-9996-4833-82df-08751ded0d15"}, {"amount": 17070, "installment_id": "223afd2b-7e0d-4f97-8c63-66ef9835ff19"}, {"amount": 17070, "installment_id": "8ac06251-fcd0-45f6-9a23-3ffcbdb91b4d"}, {"amount": 17070, "installment_id": "25674db6-c0d8-4ebc-aee4-ce899342c42b"}], "p_student_id": "b23aa57f-6e7c-40d7-a44c-fb6682790b13"}	{"payment_id": "d7e04ed8-1f66-4abd-9728-1f8bc37e5abb", "receipt_no": "MKB-2026-O1-0128"}	2026-10-06 16:12:18.720499+00
6bcb4534-3607-441e-a921-1619ea0dff8e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "63ab7323-f55a-499b-8602-46bbdab5274e"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 17086, "installment_id": "03f82d0e-7f49-48a7-a278-43c324954a02"}, {"amount": 17086, "installment_id": "5005ede5-d29b-4eb5-a877-ba6b70689e9d"}, {"amount": 17086, "installment_id": "a38c5a51-34d6-4adc-bc3b-2ef9183890f8"}, {"amount": 17086, "installment_id": "512de559-7456-4c76-82a3-f67877c4bc88"}, {"amount": 17086, "installment_id": "0391c2e1-5945-49f5-88ce-a5d61436192d"}, {"amount": 17085, "installment_id": "d10544be-c66a-4950-a245-c6e1079e2cf9"}, {"amount": 17085, "installment_id": "186cea02-9996-4833-82df-08751ded0d15"}, {"amount": 17085, "installment_id": "223afd2b-7e0d-4f97-8c63-66ef9835ff19"}, {"amount": 17085, "installment_id": "8ac06251-fcd0-45f6-9a23-3ffcbdb91b4d"}, {"amount": 17085, "installment_id": "25674db6-c0d8-4ebc-aee4-ce899342c42b"}], "p_student_id": "b23aa57f-6e7c-40d7-a44c-fb6682790b13"}	{"payment_id": "a24f8363-07ac-4415-aa06-ac1f32f100cd", "receipt_no": "MKB-2026-O1-0129"}	2026-10-06 16:12:28.146356+00
65e6f599-063d-43d5-91aa-734a72387d49	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "03f82d0e-7f49-48a7-a278-43c324954a02"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 17225, "installment_id": "03f82d0e-7f49-48a7-a278-43c324954a02"}, {"amount": 17070, "installment_id": "5005ede5-d29b-4eb5-a877-ba6b70689e9d"}, {"amount": 17070, "installment_id": "a38c5a51-34d6-4adc-bc3b-2ef9183890f8"}, {"amount": 17070, "installment_id": "512de559-7456-4c76-82a3-f67877c4bc88"}, {"amount": 17070, "installment_id": "0391c2e1-5945-49f5-88ce-a5d61436192d"}, {"amount": 17070, "installment_id": "d10544be-c66a-4950-a245-c6e1079e2cf9"}, {"amount": 17070, "installment_id": "186cea02-9996-4833-82df-08751ded0d15"}, {"amount": 17070, "installment_id": "223afd2b-7e0d-4f97-8c63-66ef9835ff19"}, {"amount": 17070, "installment_id": "8ac06251-fcd0-45f6-9a23-3ffcbdb91b4d"}, {"amount": 17070, "installment_id": "25674db6-c0d8-4ebc-aee4-ce899342c42b"}], "p_student_id": "b23aa57f-6e7c-40d7-a44c-fb6682790b13"}	{"payment_id": "f3eb5f4b-d17b-4776-8f22-f52f7da1ec21", "receipt_no": "MKB-2026-O1-0130"}	2026-10-06 16:12:38.57832+00
f5093122-b79a-4825-8d60-2320397c600e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "abdülaziz salim", "p_lines": [{"amount": 20500, "installment_id": "7a158a6c-608e-41dc-b7d2-2113f95914cc"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "59826de4-31c1-4871-b184-15614016d6f8"}	{"payment_id": "b85b77bc-64d9-49c3-b691-0b2c49a39f5d", "receipt_no": "MKB-2026-O1-0132"}	2026-10-07 07:10:42.858598+00
81266f88-4421-49a0-aaa7-238888875ce6	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "ALİHAN YÜCEER", "p_lines": [{"amount": 9000, "installment_id": "ed11628c-75c8-4168-b7d0-4ac8be437a6d"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "e081d721-9a20-4ca4-835a-f4cce87d0c02"}	{"payment_id": "4093dafe-0be1-443f-8bad-a1e9ff8cf884", "receipt_no": "MKB-2026-O1-0133"}	2026-10-07 09:15:15.350105+00
6f91add2-577a-49d8-80a1-f328d3c5f97e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "fd3b8af6-3794-42c5-ae60-6f1655f0a385"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bec92b21-7088-4fc5-8317-0c761e50b122"}	{"payment_id": "2db2cb51-112a-43ec-bdc3-3c366302b0eb", "receipt_no": "MKB-2026-O1-0134"}	2026-10-07 09:40:27.457131+00
3d7e3c3e-bbe0-4d28-9c2d-0cdf37f26601	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "18baf5ae-f536-4740-9dc8-eeb37bf095fa"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "c327611a-8bd5-432d-9257-51ec9d20df20"}	{"payment_id": "97ebc181-821d-414e-83de-0742f0d0f7b3", "receipt_no": "MKB-2026-O1-0158"}	2026-10-12 09:09:55.154601+00
565267df-f099-431c-9520-fd52d69dd6ba	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "75a7bdd3-58be-49da-bbc3-3376e3cc56b8"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "c327611a-8bd5-432d-9257-51ec9d20df20"}	{"payment_id": "22a4e49c-713b-4d6a-a2ee-42320cd26843", "receipt_no": "MKB-2026-O1-0159"}	2026-10-12 09:10:02.47284+00
a559ca94-be05-4304-b2f5-7815a77b4d6d	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "5e407453-c13b-48fc-81b4-d8ca7af1ab87"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "c327611a-8bd5-432d-9257-51ec9d20df20"}	{"payment_id": "e8752893-be57-4ba8-a98b-9913e12659de", "receipt_no": "MKB-2026-O1-0160"}	2026-10-12 09:10:08.975415+00
36d67805-fb0d-419a-a201-e49b506b91fb	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 14000, "installment_id": "95356fcd-5e46-465b-8c63-77f018ec761b"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea"}	{"payment_id": "0f8ed3a8-39c0-4bfc-8c0b-e65b7e434490", "receipt_no": "MKB-2026-O1-0162"}	2026-10-13 07:16:50.518854+00
5b8d2d58-4402-4e56-b026-157a9f33d362	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 10000, "installment_id": "0c140091-4d2f-48f5-b41a-ba02c4b8bab1"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e"}	{"payment_id": "6ac1423c-d7cd-4ae2-9f6e-e450cd612ef2", "receipt_no": "MKB-2026-O1-0166"}	2026-10-15 07:16:30.746622+00
6b617dd4-125d-4b9c-b6ed-d533a59a2004	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "vinov", "p_lines": [{"amount": 18000, "installment_id": "3ae30728-ad58-4cb8-8062-e03eb74962a5"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "acffe226-c8c6-4479-8995-805625673b97"}	{"payment_id": "4ee78f36-152b-4e75-8b98-17d586471d1a", "receipt_no": "MKB-2026-O2-0180"}	2026-10-22 06:59:32.319165+00
ec3f3954-6480-4391-8484-4bc5b7fcb57c	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 18620, "installment_id": "aa946cb3-d055-44d0-8c5a-3aafdb5b2224"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45"}	{"payment_id": "2971ee3c-d333-48e1-bf20-81b1d758b537", "receipt_no": "MKB-2026-O1-0177"}	2026-10-22 08:03:17.058927+00
e935c1a3-3adf-4cb9-bcf4-69662b0e9157	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 10250, "installment_id": "6bc6b220-1a75-41d7-bdef-962cde04c4fd"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "5e2d8a32-c689-45dd-96ac-9a69c388ef46"}	{"payment_id": "cbeed479-93bf-4b07-87bc-b94179dd27c1", "receipt_no": "MKB-2026-O1-0222"}	2026-11-06 13:59:10.89293+00
371bcc2c-66d0-4f1a-bd2c-843f9aae869a	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 10250, "installment_id": "6bc6b220-1a75-41d7-bdef-962cde04c4fd"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "5e2d8a32-c689-45dd-96ac-9a69c388ef46"}	{"payment_id": "167436a6-358c-42ba-8760-bf54275babb1", "receipt_no": "MKB-2026-O1-0223"}	2026-11-06 14:02:16.912894+00
30aeb719-27b8-4008-9735-a5f2977534fc	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "SEMİH GÜNDÜZ", "p_lines": [{"amount": 19000, "installment_id": "9cf198ad-1808-4d22-a7c5-338330856b4e"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 19000, "installment_id": "9cf198ad-1808-4d22-a7c5-338330856b4e"}, {"amount": 19563, "installment_id": "2d925dc3-15b6-4b68-b3e9-6949310e80f4"}, {"amount": 19563, "installment_id": "39eeff4e-7580-4112-bf7f-d2357e5ea7ba"}, {"amount": 19563, "installment_id": "6b736795-9419-40ad-aed0-6521bfe5d868"}, {"amount": 19563, "installment_id": "f48805b2-e515-43a1-9977-b2686ea3ed2c"}, {"amount": 19562, "installment_id": "8fa80527-cf0c-49d1-920f-c5f5d3832513"}, {"amount": 19562, "installment_id": "de3deac6-b69a-45ab-961a-211f04538db1"}, {"amount": 19562, "installment_id": "bfed4abe-75a7-4684-8a91-8659caabd819"}, {"amount": 19562, "installment_id": "11566c8a-edd8-4632-a8c7-e703527cdc01"}], "p_student_id": "e8ed4e76-d11d-48ed-b23d-69fa4e1f1031"}	{"payment_id": "6b3b9d46-8392-41cc-9bc4-d3aadb934287", "receipt_no": "MKB-2026-O2-0110"}	2026-10-07 09:55:29.715043+00
3b4ed9f8-ac80-447f-8a85-ecf8cf8d801f	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "KEMAL KARAKAŞ", "p_lines": [{"amount": 6000, "installment_id": "00b6404d-0232-438c-8c91-bacbc2dbf489"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 6000, "installment_id": "00b6404d-0232-438c-8c91-bacbc2dbf489"}, {"amount": 6999, "installment_id": "ceb27db6-8ba7-4ef1-9bba-78be95217c5c"}, {"amount": 6999, "installment_id": "74ac1249-d385-47cd-8f6b-dd8cf809acd4"}, {"amount": 6999, "installment_id": "45f6fc8e-7d52-4334-92dc-0812ddb84480"}, {"amount": 6999, "installment_id": "4c1f4d24-15f2-40a4-8e06-85e56d24ca6e"}, {"amount": 6999, "installment_id": "79a4dcc1-6adc-4018-ab15-923ce74519d2"}, {"amount": 6999, "installment_id": "55675a6a-545a-4f55-9f5d-0e7f4ebabcbc"}, {"amount": 6999, "installment_id": "901c04cd-077b-4037-8495-f06586eaff34"}, {"amount": 6999, "installment_id": "d01405cc-ffba-4f59-ab28-e251f0612ac1"}], "p_student_id": "922db9a0-e7c9-45c9-99c9-d8d260b35463"}	{"payment_id": "1040e8c8-b793-4290-b8b0-60fa08903f97", "receipt_no": "MKB-2026-O2-0111"}	2026-10-07 09:56:43.847558+00
946fbae3-4039-4011-a796-201f68d1e40c	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "İBRAHİM UYUMAZ", "p_lines": [{"amount": 22000, "installment_id": "0e599a59-9e13-4d19-8137-1ba375cbd607"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "9e6c7b72-866a-4112-aa81-d46c33c924af"}	{"payment_id": "08cea66d-3801-410e-a2dd-ce59dbf55884", "receipt_no": "MKB-2026-O2-0112"}	2026-10-07 09:57:47.338082+00
676e1802-3255-4f67-9c7f-22785c6757e4	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ALİ TOMAKİN", "p_lines": [{"amount": 23000, "installment_id": "cfe805ad-c6f6-4321-9263-cdb61ab356cf"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 23000, "installment_id": "cfe805ad-c6f6-4321-9263-cdb61ab356cf"}, {"amount": 20500, "installment_id": "08f32eed-7c4e-4eea-88df-56617df67af2"}, {"amount": 20500, "installment_id": "02e2e599-1b63-4597-b2e1-a4d64694bccb"}, {"amount": 20500, "installment_id": "8e948c50-4f7d-4870-b17a-017d20e34501"}, {"amount": 20500, "installment_id": "3483adcf-3bca-45f8-821e-9f06b1eb74c5"}, {"amount": 20500, "installment_id": "87119a7d-0237-4983-b822-0a39d0f077a2"}, {"amount": 20500, "installment_id": "b5508f22-46a7-4e49-8b77-fdc4986f72c8"}, {"amount": 20500, "installment_id": "7bfa2560-3a83-474a-b295-6f43c2ad5d50"}, {"amount": 20500, "installment_id": "58575a90-a6df-411a-b76d-996750b1d2e4"}], "p_student_id": "87c4c0c7-c177-4185-853d-c50eb808b8a2"}	{"payment_id": "7d7706f1-ae3a-4c73-a9b7-84330314018c", "receipt_no": "MKB-2026-O2-0118"}	2026-10-07 11:47:14.855704+00
e7d5fd2a-7b24-4ee4-a0dc-e8bfd44fd76b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "KARAKAŞ", "p_lines": [{"amount": 9490, "installment_id": "00b6404d-0232-438c-8c91-bacbc2dbf489"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 6238, "installment_id": "ceb27db6-8ba7-4ef1-9bba-78be95217c5c"}, {"amount": 6238, "installment_id": "74ac1249-d385-47cd-8f6b-dd8cf809acd4"}, {"amount": 6238, "installment_id": "45f6fc8e-7d52-4334-92dc-0812ddb84480"}, {"amount": 6238, "installment_id": "4c1f4d24-15f2-40a4-8e06-85e56d24ca6e"}, {"amount": 6237, "installment_id": "79a4dcc1-6adc-4018-ab15-923ce74519d2"}, {"amount": 6237, "installment_id": "55675a6a-545a-4f55-9f5d-0e7f4ebabcbc"}, {"amount": 6237, "installment_id": "901c04cd-077b-4037-8495-f06586eaff34"}, {"amount": 6237, "installment_id": "d01405cc-ffba-4f59-ab28-e251f0612ac1"}], "p_student_id": "922db9a0-e7c9-45c9-99c9-d8d260b35463"}	{"payment_id": "5fca9a37-8fde-4996-8525-f5a346cd42e5", "receipt_no": "MKB-2026-O2-0119"}	2026-10-07 11:50:08.566385+00
58fd167e-2d4a-4564-9a01-445e3ca2f99b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 9490, "installment_id": "00b6404d-0232-438c-8c91-bacbc2dbf489"}], "p_method": "Nakit", "p_rebalance": [{"amount": 6238, "installment_id": "ceb27db6-8ba7-4ef1-9bba-78be95217c5c"}, {"amount": 6238, "installment_id": "74ac1249-d385-47cd-8f6b-dd8cf809acd4"}, {"amount": 6238, "installment_id": "45f6fc8e-7d52-4334-92dc-0812ddb84480"}, {"amount": 6238, "installment_id": "4c1f4d24-15f2-40a4-8e06-85e56d24ca6e"}, {"amount": 6237, "installment_id": "79a4dcc1-6adc-4018-ab15-923ce74519d2"}, {"amount": 6237, "installment_id": "55675a6a-545a-4f55-9f5d-0e7f4ebabcbc"}, {"amount": 6237, "installment_id": "901c04cd-077b-4037-8495-f06586eaff34"}, {"amount": 6237, "installment_id": "d01405cc-ffba-4f59-ab28-e251f0612ac1"}], "p_student_id": "922db9a0-e7c9-45c9-99c9-d8d260b35463"}	{"payment_id": "03af8ca2-3d30-4c6e-a051-f429f6f5f549", "receipt_no": "MKB-2026-O2-0122"}	2026-10-07 11:57:18.506294+00
4dcfcabf-574d-4f17-a746-d76006a31dde	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 9490, "installment_id": "063f73ca-7499-4252-97ee-0b75d84440bd"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "922db9a0-e7c9-45c9-99c9-d8d260b35463"}	{"payment_id": "ab191708-4d2a-41cb-af74-b72840c6c958", "receipt_no": "MKB-2026-O2-0123"}	2026-10-07 11:57:26.374683+00
e9d8cd43-af87-4835-9bad-5136cd3722e5	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "KEMAL KARAKAŞ", "p_lines": [{"amount": 8880, "installment_id": "aae99efc-71cf-4336-acc9-d9b39c4b996c"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "8824cfa4-08a1-4663-9c27-1eb06f954ff3"}	{"payment_id": "322b4bff-0b53-4fc9-ab38-ad82d68c177f", "receipt_no": "MKB-2026-O2-0124"}	2026-10-07 12:23:06.092121+00
5b1cd286-b2ca-416c-b66a-4d8fd50f50a7	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "KEMAL KARAKAŞ", "p_lines": [{"amount": 16100, "installment_id": "ef7a7353-ae34-4f5e-b6e5-5d20030ed5bb"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "8824cfa4-08a1-4663-9c27-1eb06f954ff3"}	{"payment_id": "38dbcc71-653c-4350-952b-89e1a4ff1591", "receipt_no": "MKB-2026-O2-0125"}	2026-10-07 12:23:22.888132+00
9ca2552b-0868-4e9b-89fb-54537e0e6a7c	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AYŞEGÜL ÜNSAL", "p_lines": [{"amount": 7000, "installment_id": "ca25fd7b-1433-4263-a279-b188fc01a923"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51"}	{"payment_id": "8bfa74c8-7e00-4e60-86b1-329fb207a6b9", "receipt_no": "MKB-2026-O1-0135"}	2026-10-07 12:33:57.780274+00
4bf8cc29-1426-4769-b9fc-781f22902cff	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AYŞWGÜL ÜNSAL", "p_lines": [{"amount": 5880, "installment_id": "d8e264ce-2c70-4190-884f-487dacad596a"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51"}	{"payment_id": "4f4981bb-9fd5-49cd-8d7f-d4b17409e9a9", "receipt_no": "MKB-2026-O1-0136"}	2026-10-07 12:34:07.601446+00
a94d9825-affc-479b-a57a-f645793e3716	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "AYŞEGÜL ÜNSAL", "p_lines": [{"amount": 5880, "installment_id": "5563ac04-40e9-4ddb-83db-fa8ae9b66493"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51"}	{"payment_id": "6c5f0bb0-2f16-4f15-9ecd-09ada22d5bc6", "receipt_no": "MKB-2026-O1-0138"}	2026-10-07 12:36:19.609011+00
211ee4d3-86c2-4233-b847-fcc1c1560c11	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "SELİM ÇAKMAK", "p_lines": [{"amount": 18620, "installment_id": "8769f12a-4c7a-4c11-9ca7-528d4faaf675"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633"}	{"payment_id": "404ab586-3a14-481a-8bff-4b27aeff3d8a", "receipt_no": "MKB-2026-O1-0139"}	2026-10-07 12:38:43.501438+00
2e6d9ecf-8dfb-4b5f-8613-fe4fd92d82ff	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "5041cb53-994a-4725-bf51-735478a2b15d"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633"}	{"payment_id": "93e4c03e-128d-4b83-880e-790a4c0e3835", "receipt_no": "MKB-2026-O1-0140"}	2026-10-07 12:51:27.908621+00
01c67667-8495-4365-a7f7-7b0b605df80f	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 4200, "installment_id": "eb8938b4-5f05-4353-93eb-158a81e5a54f"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "474c02f7-d903-4e0b-bdb3-c38a23bdf322", "receipt_no": "MKB-2026-O2-0126"}	2026-10-07 14:52:15.775755+00
e488e6b6-66e5-47cf-9751-790bdd9f0b31	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 21000, "installment_id": "5419d607-a583-452d-b2d2-2839ad15a41d"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3"}	{"payment_id": "3fba5770-99b4-41e4-b3b9-477eb60ff667", "receipt_no": "MKB-2026-O2-0127"}	2026-10-08 07:56:36.739582+00
2e7b246a-2101-4215-ac8a-9ee94f0f9fff	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 21000, "installment_id": "8777ccee-5124-48e5-b023-fb6ffa0a878b"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3"}	{"payment_id": "94ccaac1-077a-4af4-875d-e162f354efee", "receipt_no": "MKB-2026-O2-0128"}	2026-10-08 07:58:36.787716+00
5ffff257-9a38-4aa8-b31f-43021573b854	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 15000, "installment_id": "c5d6d46d-57c6-4a29-8de2-2b48c77d9995"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "7c90052b-1a44-4e33-a39f-8d19eba7ab76"}	{"payment_id": "3b5cbacd-ff02-445e-8fa2-1a40c7bce2e4", "receipt_no": "MKB-2026-O1-0141"}	2026-10-08 14:24:20.753976+00
1fb6f9ec-29d9-4b94-a0f5-85ed97d97fd8	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "77ca58a3-7bb8-4c38-b250-fa12ff5b23c3"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c"}	{"payment_id": "5400b6fa-5178-406b-ac2c-3801ede7fee2", "receipt_no": "MKB-2026-O1-0161"}	2026-10-12 11:08:29.588501+00
1c4b3a38-c1c7-4012-8c79-385b2021c1ad	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "HASAN KARAN", "p_lines": [{"amount": 5880, "installment_id": "211be7c9-53b5-43cd-a557-c0802f7df525"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c"}	{"payment_id": "9d1787a3-2603-442b-a1ac-141ec6365612", "receipt_no": "MKB-2026-O1-0163"}	2026-10-14 12:17:14.221728+00
c1669f7d-4271-426e-a371-3a5c1f39bf8a	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "211be7c9-53b5-43cd-a557-c0802f7df525"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c"}	{"payment_id": "28821386-1c91-4a57-8a2d-534fb9bd9533", "receipt_no": "MKB-2026-O1-0165"}	2026-10-14 12:20:03.943564+00
fdb57d68-243f-47f3-acf7-4eb24f174787	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Kızılay", "p_lines": [{"amount": 10000, "installment_id": "2552afbf-f34c-4704-be6a-64a631af58de"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 10000, "installment_id": "2552afbf-f34c-4704-be6a-64a631af58de"}, {"amount": 15625, "installment_id": "3540d933-482e-4ef8-8b4b-b378a75474c7"}, {"amount": 15625, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}, {"amount": 15625, "installment_id": "02f57c35-58fc-4c5d-b25c-26c7caca64f3"}, {"amount": 15625, "installment_id": "793b3ae2-e23e-4d39-87f3-b24ab36a09a1"}, {"amount": 15625, "installment_id": "7da84b38-e601-4eb3-ab99-e254f1e21e3a"}, {"amount": 15625, "installment_id": "54ae4cea-f9c1-481c-a1a0-4f0504dfae16"}, {"amount": 15625, "installment_id": "b8bf99c6-d835-4ca7-9aca-c1bf1986abe6"}, {"amount": 15625, "installment_id": "299fa74b-b9cc-4e65-8b1e-071afb769c7d"}], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "06af93db-197a-43d7-b20d-ab60bf8d09a3", "receipt_no": "MKB-2026-O1-0142"}	2026-10-08 15:28:18.541885+00
95ed581d-c326-4c27-ad5b-c8012da89e41	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "be18bbc4-d36d-45df-ab80-deda9f7af064"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "727ef462-56bf-4891-8706-4b1820e46600"}	{"payment_id": "466429e1-1d7a-4208-8c27-e4928c447a21", "receipt_no": "MKB-2026-O1-0143"}	2026-10-08 15:29:29.643543+00
b9a51e64-21ae-4c25-a028-6d73332d008c	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "cd6b8233-f018-4e47-b621-3f7d92abca6d"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0"}	{"payment_id": "98069cc5-a1a7-4486-8a5e-d8d7069ef95e", "receipt_no": "MKB-2026-O2-0129"}	2026-10-08 15:31:29.500962+00
f2817421-bf7e-4291-8248-222b6614d070	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "kızılay", "p_lines": [{"amount": 10000, "installment_id": "93fe1aed-e383-4fb6-ac63-8225de13b8bb"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 10000, "installment_id": "93fe1aed-e383-4fb6-ac63-8225de13b8bb"}, {"amount": 15556, "installment_id": "2552afbf-f34c-4704-be6a-64a631af58de"}, {"amount": 15556, "installment_id": "3540d933-482e-4ef8-8b4b-b378a75474c7"}, {"amount": 15556, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}, {"amount": 15556, "installment_id": "02f57c35-58fc-4c5d-b25c-26c7caca64f3"}, {"amount": 15556, "installment_id": "793b3ae2-e23e-4d39-87f3-b24ab36a09a1"}, {"amount": 15555, "installment_id": "7da84b38-e601-4eb3-ab99-e254f1e21e3a"}, {"amount": 15555, "installment_id": "54ae4cea-f9c1-481c-a1a0-4f0504dfae16"}, {"amount": 15555, "installment_id": "b8bf99c6-d835-4ca7-9aca-c1bf1986abe6"}, {"amount": 15555, "installment_id": "299fa74b-b9cc-4e65-8b1e-071afb769c7d"}], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "1d591525-bfc3-4194-a1f5-77c37094d185", "receipt_no": "MKB-2026-O1-0144"}	2026-10-08 15:37:22.519867+00
09a31126-1c9f-4782-9c68-d08d9954c104	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VAKIF", "p_lines": [{"amount": 22500, "installment_id": "d98a07bc-d3c1-4299-9ce6-c56152f356e6"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c30dad44-5385-47a0-a91f-c2bbea984257"}	{"payment_id": "0290684e-eac4-48aa-9566-c523100e9a8e", "receipt_no": "MKB-2026-O2-0130"}	2026-10-08 15:50:19.010077+00
44ee5be7-9d76-4e8e-b551-291155160272	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "kerem yedekçi", "p_lines": [{"amount": 20500, "installment_id": "a58ccf2a-134e-4690-adab-0e037ce0f881"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "3a205ef6-c490-4547-b956-6ec7147cd7f9", "receipt_no": "MKB-2026-O1-0145"}	2026-10-09 08:28:03.458043+00
abe5855a-113c-48d6-b961-f195f3e5bdef	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 2700, "installment_id": "2552afbf-f34c-4704-be6a-64a631af58de"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 2700, "installment_id": "2552afbf-f34c-4704-be6a-64a631af58de"}, {"amount": 16538, "installment_id": "3540d933-482e-4ef8-8b4b-b378a75474c7"}, {"amount": 16538, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}, {"amount": 16538, "installment_id": "02f57c35-58fc-4c5d-b25c-26c7caca64f3"}, {"amount": 16538, "installment_id": "793b3ae2-e23e-4d39-87f3-b24ab36a09a1"}, {"amount": 16537, "installment_id": "7da84b38-e601-4eb3-ab99-e254f1e21e3a"}, {"amount": 16537, "installment_id": "54ae4cea-f9c1-481c-a1a0-4f0504dfae16"}, {"amount": 16537, "installment_id": "b8bf99c6-d835-4ca7-9aca-c1bf1986abe6"}, {"amount": 16537, "installment_id": "299fa74b-b9cc-4e65-8b1e-071afb769c7d"}], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "cf5c6305-fcde-47e1-bfd0-5d3dc4ac4494", "receipt_no": "MKB-2026-O1-0146"}	2026-10-09 08:28:18.068256+00
d611805b-9eed-4fa6-b074-ed3404d5003b	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 2700, "installment_id": "93fe1aed-e383-4fb6-ac63-8225de13b8bb"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 2700, "installment_id": "93fe1aed-e383-4fb6-ac63-8225de13b8bb"}, {"amount": 18075, "installment_id": "3540d933-482e-4ef8-8b4b-b378a75474c7"}, {"amount": 18075, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}, {"amount": 18075, "installment_id": "02f57c35-58fc-4c5d-b25c-26c7caca64f3"}, {"amount": 18075, "installment_id": "793b3ae2-e23e-4d39-87f3-b24ab36a09a1"}, {"amount": 18075, "installment_id": "7da84b38-e601-4eb3-ab99-e254f1e21e3a"}, {"amount": 18075, "installment_id": "54ae4cea-f9c1-481c-a1a0-4f0504dfae16"}, {"amount": 18075, "installment_id": "b8bf99c6-d835-4ca7-9aca-c1bf1986abe6"}, {"amount": 18075, "installment_id": "299fa74b-b9cc-4e65-8b1e-071afb769c7d"}], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "7878707a-3553-4bd6-97f2-067258c3e905", "receipt_no": "MKB-2026-O1-0147"}	2026-10-09 08:28:34.723755+00
e25cd3e3-ea15-4832-9285-5fc78b80b242	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 6880, "installment_id": "1362c168-4ff8-4e2e-b38a-8d8664e0dd7d"}], "p_method": "Nakit", "p_rebalance": [{"amount": 6880, "installment_id": "1362c168-4ff8-4e2e-b38a-8d8664e0dd7d"}, {"amount": 6889, "installment_id": "2df6099f-47d5-412e-9191-ae8692709d7d"}, {"amount": 6889, "installment_id": "0c407d1b-a32f-44d5-8c1e-66c997bfbfa7"}, {"amount": 6889, "installment_id": "3a088fd7-da78-4b30-a096-70dd4e0d2372"}, {"amount": 6889, "installment_id": "322572e1-8630-425a-968c-b4bffa75ba04"}, {"amount": 6889, "installment_id": "47434b36-6a53-4e97-ab65-5428ee10ee82"}, {"amount": 6889, "installment_id": "26432125-ce0d-4660-91cb-a64b8f96e760"}, {"amount": 6889, "installment_id": "8b160f7c-7611-473b-8166-54ce08583bbe"}, {"amount": 6889, "installment_id": "220db7b9-e98d-4299-99b0-4a2e86f93c8e"}], "p_student_id": "546dcb16-c912-4af7-8a16-1538e66f5ec4"}	{"payment_id": "e1ae6fa8-fb8f-4704-bd63-f133a02791ae", "receipt_no": "MKB-2026-O2-0131"}	2026-10-09 09:36:42.362584+00
27ba1377-2ac3-43af-ac3b-5de272f89aac	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 6900, "installment_id": "b8dbbdf4-99ee-4711-8d87-1332a8185976"}], "p_method": "Nakit", "p_rebalance": [{"amount": 6900, "installment_id": "b8dbbdf4-99ee-4711-8d87-1332a8185976"}, {"amount": 6887, "installment_id": "4eb89db6-a215-487f-beae-46cf802f630e"}, {"amount": 6887, "installment_id": "56fc79ea-b098-4a21-b1eb-60ea0dbde4bb"}, {"amount": 6887, "installment_id": "9325ac5d-0e9e-41dc-aae8-019b23772774"}, {"amount": 6887, "installment_id": "00cfe51a-dde7-4f16-a742-24fe53a6ec06"}, {"amount": 6886, "installment_id": "2b3c28a4-db59-46f6-87fe-2deed7034b81"}, {"amount": 6886, "installment_id": "35bb0dcc-8e30-4b27-94bd-fc7eb72f3bb6"}, {"amount": 6886, "installment_id": "64e2cecc-2c72-41c2-b2ee-9b35e8e2f567"}, {"amount": 6886, "installment_id": "8049b582-c3e5-4ee6-82ea-3c07743554ed"}], "p_student_id": "fda0d310-9183-4c6c-904d-ff5bba6793fc"}	{"payment_id": "e26aa1fa-c9e2-40e4-af37-77dc6aeaa19b", "receipt_no": "MKB-2026-O2-0132"}	2026-10-09 09:39:15.844738+00
e4260ea1-4528-42a5-8938-03d4b6afb670	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "ERDAL ÖZEN", "p_lines": [{"amount": 16000, "installment_id": "85dea7b4-ef95-4479-ad38-9cb1fcea9a27"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "61049825-aeb0-4732-ba42-33068d173c73"}	{"payment_id": "0accfcd7-bd53-4fe1-a19d-a1421cb80a6a", "receipt_no": "MKB-2026-O1-0148"}	2026-10-09 19:17:25.188504+00
2987e234-6348-47a9-a2f9-513b12ca6545	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 4000, "installment_id": "30df18af-8f21-40f0-9590-a91a822ec876"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "61049825-aeb0-4732-ba42-33068d173c73"}	{"payment_id": "6108eb54-f170-49eb-9d7f-8f824619d38f", "receipt_no": "MKB-2026-O1-0149"}	2026-10-09 19:17:38.769378+00
a9407f62-40ee-4178-b575-328a8b6249a5	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Pos", "p_lines": [{"amount": 23000, "installment_id": "d6cc303c-3c43-4007-9e63-468c75c1ab7b"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "43d820cf-eece-4c4b-9ce7-82e308231cb9"}	{"payment_id": "9699a35f-16f1-4f94-bce0-2ece6240b0f5", "receipt_no": "MKB-2026-O2-0140"}	2026-10-12 12:03:37.087441+00
a4fbaceb-a825-4c55-a36e-59652f35ff0c	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "7caf87a9-f69a-4e81-8ef7-77346a3b8bb6"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3145e5b1-e8aa-4a90-8c50-0497d77c5240"}	{"payment_id": "54b7742a-af09-4172-9f0f-f7117d3c311d", "receipt_no": "MKB-2026-O2-0144"}	2026-10-14 16:08:50.169849+00
30f5e662-d742-47c8-840c-d3c258e838ba	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 888, "installment_id": "4dd32ba4-9340-4db5-9b0c-3e77bb5d9a8b"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "3b755dfe-e59d-4990-bd87-0a16542d2a98", "receipt_no": "MKB-2026-O2-0171"}	2026-10-17 15:19:16.853425+00
914ce952-d5b1-4efe-a159-3fd7abcedc1a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 1000, "installment_id": "eb8938b4-5f05-4353-93eb-158a81e5a54f"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "668e190d-72f4-49c6-9b88-680dd70e2985", "receipt_no": "MKB-2026-O2-0172"}	2026-10-17 15:19:27.29643+00
18daab69-b652-47d5-807f-ac8a6f051d65	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ZEYNEP YILDIZ", "p_lines": [{"amount": 21000, "installment_id": "f96bba3f-be11-4aaf-996d-30c750b1d56a"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "64f005d1-2733-493e-ac45-096a92e4ce99"}	{"payment_id": "0c13bbd5-d919-4f82-9f3f-def2e7d0d1d9", "receipt_no": "MKB-2026-O2-0181"}	2026-10-22 08:00:37.114962+00
bcba9539-58cd-49b2-9c70-7cda903a9e11	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "HASAN YILDIZ", "p_lines": [{"amount": 6888, "installment_id": "3f2eb391-cdc5-424c-8e29-30f5565432ae"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "c7d9ce0b-2f29-4985-a597-ee8f7708c5ad"}	{"payment_id": "cb5c49e0-aad1-4adb-9338-df72140b8b63", "receipt_no": "MKB-2026-O2-0182"}	2026-10-22 08:01:05.383001+00
bf8a325b-1335-4923-ac51-29e09e8f2458	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 500, "installment_id": "dee5887f-2ee4-410a-b63b-fb45f0eff280"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "690aee73-19b3-4249-90b3-178fb230d179"}	{"payment_id": "15b023d4-d095-4121-81cf-081bfe339f7e", "receipt_no": "MKB-2026-O1-0178"}	2026-10-23 13:59:49.903099+00
910e2a40-bb75-456b-b12d-4b72ec9a9120	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 16000, "installment_id": "7c51bfbf-4502-4279-8a2c-345df21962f4"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "5e2d8a32-c689-45dd-96ac-9a69c388ef46"}	{"payment_id": "a7dfde68-6fc2-494e-a1a0-616917409b00", "receipt_no": "MKB-2026-O1-0224"}	2026-11-06 14:02:29.22461+00
2fd6123b-c352-43ca-9033-5bafd7a455c7	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEMİBPOS", "p_lines": [{"amount": 16000, "installment_id": "fc0cb33a-740b-4a1d-8431-9a76f279bedc"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "5e2d8a32-c689-45dd-96ac-9a69c388ef46"}	{"payment_id": "e21a09e7-56aa-4a43-89ea-99ee364ca3ec", "receipt_no": "MKB-2026-O1-0225"}	2026-11-06 14:03:02.187216+00
ee2e7d7b-3682-4b70-bcf4-169dadd5bfc3	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18000, "installment_id": "7e2d9187-d5ca-4e07-baeb-21d51a6130e9"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "718b8915-9a42-49ac-a144-31f204d587e6"}	{"payment_id": "a8776ab9-e587-42ba-ad18-dbf06b45db75", "receipt_no": "MKB-2026-O1-0227"}	2026-11-07 11:32:51.403577+00
40a2651c-b7db-40a4-ab6c-4ecb0d8600a4	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 14000, "installment_id": "37948ad5-a129-43e2-87ee-c5feb738a1c1"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea"}	{"payment_id": "eaa55e0c-bc09-4b70-8621-3720d720271b", "receipt_no": "MKB-2026-O1-0228"}	2026-11-09 11:21:50.453203+00
bc5deed7-5f62-4529-a948-f3624c7faa8d	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "ALİ OSMAN YOLERİ", "p_lines": [{"amount": 17225, "installment_id": "5005ede5-d29b-4eb5-a877-ba6b70689e9d"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 17225, "installment_id": "5005ede5-d29b-4eb5-a877-ba6b70689e9d"}, {"amount": 17051, "installment_id": "a38c5a51-34d6-4adc-bc3b-2ef9183890f8"}, {"amount": 17051, "installment_id": "512de559-7456-4c76-82a3-f67877c4bc88"}, {"amount": 17051, "installment_id": "0391c2e1-5945-49f5-88ce-a5d61436192d"}, {"amount": 17051, "installment_id": "d10544be-c66a-4950-a245-c6e1079e2cf9"}, {"amount": 17051, "installment_id": "186cea02-9996-4833-82df-08751ded0d15"}, {"amount": 17050, "installment_id": "223afd2b-7e0d-4f97-8c63-66ef9835ff19"}, {"amount": 17050, "installment_id": "8ac06251-fcd0-45f6-9a23-3ffcbdb91b4d"}, {"amount": 17050, "installment_id": "25674db6-c0d8-4ebc-aee4-ce899342c42b"}], "p_student_id": "b23aa57f-6e7c-40d7-a44c-fb6682790b13"}	{"payment_id": "1c206a0f-fd4b-48f4-86a7-24870f3e139b", "receipt_no": "MKB-2026-O1-0151"}	2026-10-09 19:57:58.053376+00
a38fe348-ae8c-4910-85a4-6576864928ec	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6880, "installment_id": "317fe684-e324-47d7-8f78-4bc1d06647b0"}], "p_method": "Nakit", "p_rebalance": [{"amount": 6880, "installment_id": "317fe684-e324-47d7-8f78-4bc1d06647b0"}, {"amount": 6890, "installment_id": "2df6099f-47d5-412e-9191-ae8692709d7d"}, {"amount": 6890, "installment_id": "0c407d1b-a32f-44d5-8c1e-66c997bfbfa7"}, {"amount": 6890, "installment_id": "3a088fd7-da78-4b30-a096-70dd4e0d2372"}, {"amount": 6890, "installment_id": "322572e1-8630-425a-968c-b4bffa75ba04"}, {"amount": 6890, "installment_id": "47434b36-6a53-4e97-ab65-5428ee10ee82"}, {"amount": 6890, "installment_id": "26432125-ce0d-4660-91cb-a64b8f96e760"}, {"amount": 6890, "installment_id": "8b160f7c-7611-473b-8166-54ce08583bbe"}, {"amount": 6890, "installment_id": "220db7b9-e98d-4299-99b0-4a2e86f93c8e"}], "p_student_id": "546dcb16-c912-4af7-8a16-1538e66f5ec4"}	{"payment_id": "559ec847-c9fc-4cfb-8577-970c0d151847", "receipt_no": "MKB-2026-O2-0133"}	2026-10-10 09:31:41.869403+00
23e64fee-0b10-49e6-8058-0d4f1c0fcf00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6900, "installment_id": "4eb89db6-a215-487f-beae-46cf802f630e"}], "p_method": "Nakit", "p_rebalance": [{"amount": 6900, "installment_id": "4eb89db6-a215-487f-beae-46cf802f630e"}, {"amount": 6885, "installment_id": "56fc79ea-b098-4a21-b1eb-60ea0dbde4bb"}, {"amount": 6885, "installment_id": "9325ac5d-0e9e-41dc-aae8-019b23772774"}, {"amount": 6885, "installment_id": "00cfe51a-dde7-4f16-a742-24fe53a6ec06"}, {"amount": 6885, "installment_id": "2b3c28a4-db59-46f6-87fe-2deed7034b81"}, {"amount": 6884, "installment_id": "35bb0dcc-8e30-4b27-94bd-fc7eb72f3bb6"}, {"amount": 6884, "installment_id": "64e2cecc-2c72-41c2-b2ee-9b35e8e2f567"}, {"amount": 6884, "installment_id": "8049b582-c3e5-4ee6-82ea-3c07743554ed"}], "p_student_id": "fda0d310-9183-4c6c-904d-ff5bba6793fc"}	{"payment_id": "8f8dd9e9-2a0f-4619-9e47-16b7fa8f0c78", "receipt_no": "MKB-2026-O2-0134"}	2026-10-10 09:32:04.531016+00
336903a5-6aa3-4390-a9ab-e63b66dcd2c6	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "c00d209b-1d38-4c07-a7b3-184c6c1f1e98"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "f9757803-cf60-4b40-9251-eae885b4c80f"}	{"payment_id": "50485444-e4fb-4355-8f56-fac8a1da2775", "receipt_no": "MKB-2026-O2-0136"}	2026-10-10 14:34:37.399463+00
0806dd3d-9022-495c-987c-a0c997aa2099	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 21000, "installment_id": "eda0e521-86b6-4fb2-ba0c-089376de47d9"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "dcd36606-a3b5-4594-a400-29c42e93355a"}	{"payment_id": "5d4e591a-020f-4069-91ad-d29ed01c5689", "receipt_no": "MKB-2026-O2-0137"}	2026-10-12 08:01:54.305011+00
d4595b17-924f-44ec-954d-46c16383dbb2	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "AĞUSTOS ÖNCESİ", "p_lines": [{"amount": 12000, "installment_id": "685b7454-6a6a-4611-b791-d9411c551bda"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "dcd36606-a3b5-4594-a400-29c42e93355a"}	{"payment_id": "c469dac2-89e3-42c4-8a72-ed202d28d880", "receipt_no": "MKB-2026-O2-0138"}	2026-10-12 08:12:42.628336+00
9ab6ddfe-dbde-4fba-b4a0-279b0e1fca7b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 12000, "installment_id": "bbc5a121-763b-495e-a314-436ba34b08ba"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "bd2df2d1-7478-4eb0-b194-93fbb69f7c9a"}	{"payment_id": "b70a2518-c3c8-41ad-b99d-1930b013868a", "receipt_no": "MKB-2026-O2-0139"}	2026-10-12 08:23:57.552501+00
0b5514bb-99eb-43c2-bd49-bc0c2c957710	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "9163127c-28c6-429d-b103-1b372b7402a2"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "4a92a110-d074-4159-81f7-52223d721bcf"}	{"payment_id": "0149f26c-d55d-4ff2-a7c9-8300f91cfa27", "receipt_no": "MKB-2026-O1-0152"}	2026-10-12 09:05:45.912525+00
72b7b7a6-7046-494f-816b-0f59bdd940f4	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "8118dc98-e3f8-4db0-85d1-fd386d61162e"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "4a92a110-d074-4159-81f7-52223d721bcf"}	{"payment_id": "956eb6e0-c1f2-4b05-8c00-0824f4bcb752", "receipt_no": "MKB-2026-O1-0153"}	2026-10-12 09:06:29.326369+00
c75e92cb-b814-4979-a8bf-a8a478ecd437	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "cefb4ad1-f3b1-47ee-ae1a-4c34610eab91"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "4a92a110-d074-4159-81f7-52223d721bcf"}	{"payment_id": "6435e2d2-d5cd-4c68-8e43-1994ece81247", "receipt_no": "MKB-2026-O1-0154"}	2026-10-12 09:06:36.470855+00
5a765656-355c-4c1a-a2a6-e5e79c8f9740	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "e971bb0a-e364-4311-9ad2-a99fc7b31892"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "4a92a110-d074-4159-81f7-52223d721bcf"}	{"payment_id": "425904f2-3d7c-4e93-9e46-db2c4ba669eb", "receipt_no": "MKB-2026-O1-0155"}	2026-10-12 09:06:44.203976+00
6dc19342-12e9-4251-9721-dca55e6718d7	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "f8c2f539-14cd-4deb-871f-6b2d54618252"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "4a92a110-d074-4159-81f7-52223d721bcf"}	{"payment_id": "d9d434dd-71aa-4086-bb6f-0441499c7e63", "receipt_no": "MKB-2026-O1-0156"}	2026-10-12 09:06:51.42439+00
9c47bdf6-66e1-43d4-8f30-8c33955d0a30	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "85f07c45-425c-4d2e-886e-c051cb1dbe32"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "4a92a110-d074-4159-81f7-52223d721bcf"}	{"payment_id": "bd51451f-d591-41e6-8826-3ea321d73b2f", "receipt_no": "MKB-2026-O1-0157"}	2026-10-12 09:06:57.580774+00
19d47c80-8844-4582-83e0-1aec5e68ff7c	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "ef3311cf-3f35-4271-ae37-ae59595853c1"}], "p_method": "Nakit", "p_rebalance": [{"amount": 20500, "installment_id": "ef3311cf-3f35-4271-ae37-ae59595853c1"}, {"amount": 19938, "installment_id": "fe27fa3e-fb2f-404e-a411-b04476af9604"}, {"amount": 19938, "installment_id": "9ca3f8a2-374b-499a-9955-166bfe7d4478"}, {"amount": 19938, "installment_id": "a9985473-0ca4-43e7-9a3c-73cecf0c36bf"}, {"amount": 19938, "installment_id": "bf96d857-f92e-480b-b406-398ac27db1a4"}, {"amount": 19937, "installment_id": "b99f1aa1-600e-49c8-b1bd-197575d86da3"}, {"amount": 19937, "installment_id": "1b65a0aa-907d-457e-896a-3bc7172b4984"}, {"amount": 19937, "installment_id": "e1587012-a42d-41b7-b954-ecfb6c6a5695"}, {"amount": 19937, "installment_id": "bf5fcb0e-71d4-41fa-a553-39d24d0e5125"}], "p_student_id": "6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e"}	{"payment_id": "2b26bbf8-5e33-4207-b443-edfd914d13ac", "receipt_no": "MKB-2026-O1-0167"}	2026-10-15 07:16:42.515823+00
e890f5b3-6e27-4e6f-addf-8f4676d6284c	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "3949b818-03af-4b2c-aba6-f4e0461305ee"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "d94575ea-bb76-4d22-aedd-947b0bdc2ee0"}	{"payment_id": "9e48790b-5511-4915-99c8-9ce028c3b535", "receipt_no": "MKB-2026-O2-0145"}	2026-10-15 07:21:01.958158+00
0f441ae5-af94-4141-82b9-e99831706a16	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 12000, "installment_id": "a858496d-ef98-4dc6-9142-9cf5a79cccc8"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3145e5b1-e8aa-4a90-8c50-0497d77c5240"}	{"payment_id": "fe630b6d-6f46-4aeb-ad46-8467c1cdac08", "receipt_no": "MKB-2026-O2-0146"}	2026-10-15 07:50:36.189432+00
4f6d98d8-24f2-4983-902c-fe362c6b976e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "84abe795-3c90-49be-9691-71e0a851e0a6"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c98275ac-5c79-424b-a79b-d5e1d6eca1e2"}	{"payment_id": "693be7dd-5c5f-46b9-9425-57b8c97bfcc0", "receipt_no": "MKB-2026-O2-0147"}	2026-10-15 07:58:59.497397+00
8ae2dda4-625e-4187-a939-bcdc77fc9bf9	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "259f9464-c722-4c14-b2a8-124021d68ecf"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "c98275ac-5c79-424b-a79b-d5e1d6eca1e2"}	{"payment_id": "8fc761a3-6745-4a86-b193-4e50856b0c6a", "receipt_no": "MKB-2026-O2-0148"}	2026-10-15 08:04:40.885528+00
b7992afd-392b-4dba-82ba-fd54df0fe35d	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "bff1425a-b9db-45cf-b027-a9d60c472515"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "c98275ac-5c79-424b-a79b-d5e1d6eca1e2"}	{"payment_id": "272e9b0e-3e93-409a-a90c-4a5aeef560cf", "receipt_no": "MKB-2026-O2-0149"}	2026-10-15 08:04:50.763109+00
4de9813d-c926-470e-998b-51085cecc2f2	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "34e25207-666b-40bd-93cf-4b3d0847255a"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c98275ac-5c79-424b-a79b-d5e1d6eca1e2"}	{"payment_id": "844ee523-1d2a-4947-9f89-4822d8a1eed8", "receipt_no": "MKB-2026-O2-0150"}	2026-10-15 08:04:56.432154+00
0ee8c0b7-d0d6-4ba5-9416-80f3955f8140	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 17000, "installment_id": "65b343e7-7a1e-4895-8682-43102fe45fd7"}], "p_method": "Kredi kartı", "p_rebalance": [{"amount": 17000, "installment_id": "65b343e7-7a1e-4895-8682-43102fe45fd7"}, {"amount": 20500, "installment_id": "22b42446-38a1-44bd-9bed-963716cc7ddc"}, {"amount": 20500, "installment_id": "3b7e3e30-bfca-40c2-b7d1-59d7ab0ef531"}, {"amount": 20500, "installment_id": "8a0ac814-dad2-4edb-a231-68d681af0407"}, {"amount": 20500, "installment_id": "622044a3-4eae-4e89-8ab5-a7e89f988016"}, {"amount": 20500, "installment_id": "7892b32c-2100-40c3-936c-c382ab5a882a"}, {"amount": 20500, "installment_id": "ad2cfac2-23aa-4637-8dbe-7ff03c9113b6"}], "p_student_id": "c98275ac-5c79-424b-a79b-d5e1d6eca1e2"}	{"payment_id": "3a653775-a21b-4d70-89e8-65c1d085faf4", "receipt_no": "MKB-2026-O2-0151"}	2026-10-15 08:05:07.909849+00
d5d6921c-96a6-49d7-9670-70e255faf36a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 11500, "installment_id": "374cd7f4-cc4f-47f7-9834-fa6252b0bf6c"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "357f9e5e-181f-4b06-95db-252eb581ae04"}	{"payment_id": "c07205b3-1eea-48ad-a7c6-8055c5937545", "receipt_no": "MKB-2026-O2-0152"}	2026-10-15 08:34:40.974358+00
4f0f0cff-bbae-4a05-a742-3cdcfec3904e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 1500, "installment_id": "3b17a11e-45fd-4a5d-abc8-753fe482e052"}], "p_method": "Nakit", "p_rebalance": [{"amount": 1500, "installment_id": "3b17a11e-45fd-4a5d-abc8-753fe482e052"}, {"amount": 18375, "installment_id": "fcda0618-2511-43f1-9340-d4f19c11fc60"}, {"amount": 18375, "installment_id": "77103486-7fc8-4873-b349-35c6b538d9a3"}, {"amount": 18375, "installment_id": "b9515a20-626f-4f8b-8e11-acea9a37c2aa"}, {"amount": 18375, "installment_id": "d6a4fe89-3c87-4e2d-a2c8-390194ed4b20"}, {"amount": 18375, "installment_id": "c1df9c66-e40b-4996-a9d9-fe513e6f4e12"}, {"amount": 18375, "installment_id": "d0f012fc-952e-4403-8024-512f49feed58"}, {"amount": 18375, "installment_id": "988fc31d-b8c0-4360-b48e-4c903f26c426"}, {"amount": 18375, "installment_id": "814d941b-5745-4952-b588-06e804647fc5"}], "p_student_id": "950fb397-6018-4373-9f43-6c028e8323a8"}	{"payment_id": "10e05c98-25ed-416e-b4ba-f547a5771457", "receipt_no": "MKB-2026-O2-0153"}	2026-10-15 08:38:03.829957+00
9dad1278-d602-4ee1-9d72-3f0bd114fc54	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "374cd7f4-cc4f-47f7-9834-fa6252b0bf6c"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "357f9e5e-181f-4b06-95db-252eb581ae04"}	{"payment_id": "b90fa635-e957-4c16-9fd5-d1248ac66861", "receipt_no": "MKB-2026-O2-0154"}	2026-10-15 08:38:57.324327+00
e80c06e6-739f-4ffc-af0d-b98741cbd866	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 16000, "installment_id": "a1fbeecb-025e-4a14-9bbb-12b5ec06d2c8"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "357f9e5e-181f-4b06-95db-252eb581ae04"}	{"payment_id": "60b0e35e-46c3-41e8-9828-6711fa0d1b5c", "receipt_no": "MKB-2026-O2-0155"}	2026-10-15 08:39:05.848208+00
f21abadf-02d9-4ef7-b93f-88b5d8c130d3	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 16000, "installment_id": "d200a0c1-2a8b-48fb-bf2c-ee7530072184"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "357f9e5e-181f-4b06-95db-252eb581ae04"}	{"payment_id": "a77b2e93-ac2c-4729-befc-eb2c03b9a9c7", "receipt_no": "MKB-2026-O2-0156"}	2026-10-15 08:39:28.665697+00
bc9f472d-2065-4527-8d02-32fc77f44a06	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 2000, "installment_id": "efa916bc-d79e-4988-891a-68b143103cb1"}], "p_method": "Nakit", "p_rebalance": [{"amount": 2000, "installment_id": "efa916bc-d79e-4988-891a-68b143103cb1"}, {"amount": 18000, "installment_id": "33920f92-6d13-411e-afdd-b1881a55d188"}, {"amount": 18000, "installment_id": "ae99a61b-10bf-4616-8b21-c6ce4d7c97ce"}, {"amount": 18000, "installment_id": "15c2ccce-f711-4d54-9876-3c1722a0a3d2"}, {"amount": 18000, "installment_id": "99f941af-30d9-41e8-a3e3-23246e5ac066"}, {"amount": 18000, "installment_id": "a290f8ca-de1d-4018-baf8-ccc1db591a34"}, {"amount": 18000, "installment_id": "b87e6576-5cb4-4674-b31d-871e5c5ad205"}, {"amount": 18000, "installment_id": "b2652de7-8f9a-460f-ae8e-e5439867176c"}], "p_student_id": "357f9e5e-181f-4b06-95db-252eb581ae04"}	{"payment_id": "0833b8f5-c40a-4d4a-a7a1-43f2cde2f89d", "receipt_no": "MKB-2026-O2-0157"}	2026-10-15 08:39:43.024129+00
1b32abb3-4cc6-42d6-a340-c752f952b4cc	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "5eafc97c-fada-45d4-bd9e-9e26cd1bad0e"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67"}	{"payment_id": "f8538acb-1d85-48f1-810b-988f522ee544", "receipt_no": "MKB-2026-O2-0158"}	2026-10-15 08:46:17.297983+00
a71ed26a-166c-45c3-9d0b-30c7517f2313	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "3c5a3579-1fb6-481d-b128-d553f49a9f2e"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67"}	{"payment_id": "9211c070-c422-40ef-b6a5-50e0c98c7fe5", "receipt_no": "MKB-2026-O2-0159"}	2026-10-15 08:46:37.264383+00
6d3778f8-dc16-4e10-b318-5974d80803ca	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "c44940b1-e26b-484f-ad45-4c24327999fe"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67"}	{"payment_id": "a8ffa75d-b955-46ce-acf3-c1bc8a596221", "receipt_no": "MKB-2026-O2-0160"}	2026-10-15 08:46:52.474844+00
d917e2cf-6fce-4611-8e24-70df6de31ee5	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 3600, "installment_id": "71abefd6-8502-4298-ad64-e98aaf1934a6"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 3600, "installment_id": "71abefd6-8502-4298-ad64-e98aaf1934a6"}, {"amount": 23486, "installment_id": "45b06770-ea1b-409b-9a45-67c6cbedfc11"}, {"amount": 23486, "installment_id": "0af271a3-866d-428c-81e6-a0d0ce6e9573"}, {"amount": 23486, "installment_id": "612657ab-6148-4c13-ba6e-b2f856d5c94a"}, {"amount": 23486, "installment_id": "df41f47f-d09b-44b4-abda-939313cbd52d"}, {"amount": 23486, "installment_id": "288a98d0-2f34-4a38-bd4f-fce2ebb250ee"}, {"amount": 23485, "installment_id": "bb450393-c686-49dd-b4f7-fcf9c44b7473"}, {"amount": 23485, "installment_id": "79141f07-901c-4fc6-90cb-64234a213b2c"}], "p_student_id": "9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67"}	{"payment_id": "bc94ba97-16fa-4a87-bf43-2b48777b7e4c", "receipt_no": "MKB-2026-O2-0161"}	2026-10-15 08:47:27.218951+00
f3b1e4bd-34dd-42bc-8e47-8b48c87bfd5f	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 15000, "installment_id": "12828e7d-6fa1-46eb-a208-114ae95c5c08"}], "p_method": "Nakit", "p_rebalance": [{"amount": 15000, "installment_id": "12828e7d-6fa1-46eb-a208-114ae95c5c08"}, {"amount": 21750, "installment_id": "52a916f5-e6cb-4a94-99a9-7f6f10e15a92"}, {"amount": 21750, "installment_id": "916a8d9c-e115-45bf-b82e-49ee34aed2d0"}, {"amount": 21750, "installment_id": "e0eb4a72-f02e-41a9-9a2f-0b384684e44c"}, {"amount": 21750, "installment_id": "48f76d03-53e9-4cce-932d-c69f6c68f38f"}, {"amount": 21750, "installment_id": "9a3d1c15-185b-4a68-a21e-d3ee940a28ab"}, {"amount": 21750, "installment_id": "ba86b750-fc9a-400e-bda5-c29c35244a97"}, {"amount": 21750, "installment_id": "afbdc486-3f3c-4244-8a61-b8732e7d8aee"}, {"amount": 21750, "installment_id": "69d818bb-5acf-41b4-9896-281ea3e75882"}], "p_student_id": "bd2df2d1-7478-4eb0-b194-93fbb69f7c9a"}	{"payment_id": "4117aaee-3a56-4b16-9778-f9967c87325b", "receipt_no": "MKB-2026-O2-0162"}	2026-10-15 13:02:23.695423+00
4d602573-e7cf-4280-be66-5d8642665e2f	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 11000, "installment_id": "bbc5a121-763b-495e-a314-436ba34b08ba"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bd2df2d1-7478-4eb0-b194-93fbb69f7c9a"}	{"payment_id": "a921721b-c249-4bd2-bcf8-ad7043337635", "receipt_no": "MKB-2026-O2-0163"}	2026-10-15 13:10:44.234264+00
a5a0c749-fb74-494d-8448-ec4caa4f66a9	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "e8e7f0a9-164a-4cf4-bce1-569ca4c0d3b1"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bd2df2d1-7478-4eb0-b194-93fbb69f7c9a"}	{"payment_id": "efddf352-63d4-4489-81c0-4a72bb330c4d", "receipt_no": "MKB-2026-O2-0164"}	2026-10-15 13:10:56.068118+00
9e98997f-58f2-44a3-bed8-dbb44909fa81	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6000, "installment_id": "12828e7d-6fa1-46eb-a208-114ae95c5c08"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bd2df2d1-7478-4eb0-b194-93fbb69f7c9a"}	{"payment_id": "180af525-90ae-44a4-ab32-c609ef05df04", "receipt_no": "MKB-2026-O2-0165"}	2026-10-15 13:17:42.055627+00
7db3a3d6-4051-487b-8a49-926416081f81	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18000, "installment_id": "0b802a90-cad3-4b30-9ce5-1ba4398f0996"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "59826de4-31c1-4871-b184-15614016d6f8"}	{"payment_id": "6f4cc6e6-1e97-49d0-b942-1ace6a630345", "receipt_no": "MKB-2026-O1-0169"}	2026-10-15 14:31:02.726104+00
c7211054-16a7-45fe-9e0f-04f9949e97da	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "0394f766-a045-48ec-b27d-a5a9dca3aa01"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "8be32c92-92cd-487e-9075-e7190b0c15ef"}	{"payment_id": "c3e3f169-5b1e-4610-8196-7da72a62471e", "receipt_no": "MKB-2026-O2-0166"}	2026-10-15 17:13:47.48542+00
55bbb3e8-7ad0-4e71-a4e5-aa8b8ef239e0	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "8757f16a-5ea8-42ea-a444-a4352a0cf244"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "197ae36d-fefc-48eb-a2e3-0d9599186354"}	{"payment_id": "fe4a8b7a-31dd-40ed-b6f8-84c1370bc1c6", "receipt_no": "MKB-2026-O2-0167"}	2026-10-16 12:09:07.660936+00
e1a981ee-ce24-4cdb-8103-a8df9f9f6385	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6500, "installment_id": "b12e89fa-9a42-45a9-b31e-51806afacbeb"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "197ae36d-fefc-48eb-a2e3-0d9599186354"}	{"payment_id": "8dd6e13a-03b5-40ce-8df4-ffbd142f25a5", "receipt_no": "MKB-2026-O2-0168"}	2026-10-16 12:09:22.223412+00
3321b1b8-6a4b-4fa3-8c59-5fe16e3cf45a	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "eac1440d-18dc-454d-89d0-2491fdd2cbdd"}], "p_method": "Nakit", "p_rebalance": [{"amount": 20000, "installment_id": "eac1440d-18dc-454d-89d0-2491fdd2cbdd"}, {"amount": 14375, "installment_id": "3b070c77-bf8a-48f8-82d8-8bc8eac81e34"}, {"amount": 14375, "installment_id": "39bd6c47-4d93-4bd5-92cd-c390b7a8c876"}, {"amount": 14375, "installment_id": "57b5845e-2bdc-426f-a459-8c528cca525b"}, {"amount": 14375, "installment_id": "c1c0cf81-1239-4514-8146-10db160b1272"}, {"amount": 14375, "installment_id": "ccedbcca-1b29-4e6a-99de-09c8a1f0d3ff"}, {"amount": 14375, "installment_id": "b7bb2870-3abe-4fff-8864-b12f0cdb36b5"}, {"amount": 14375, "installment_id": "470d6e04-a3b6-4a7d-9cc3-d8c9f391fb85"}, {"amount": 14375, "installment_id": "05f7b6a5-00cb-4d33-82b7-ffd84f7b3f41"}], "p_student_id": "690aee73-19b3-4249-90b3-178fb230d179"}	{"payment_id": "30e4589f-07e6-4dc1-8daf-b500e81750ff", "receipt_no": "MKB-2026-O1-0170"}	2026-10-19 13:52:24.929388+00
9dd90ac3-d221-4a86-825a-a5ed1e3a4041	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 20000, "installment_id": "80bb6701-7aa4-4adf-a95f-7300f6ae6442"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9"}	{"payment_id": "cde3f2e1-f91a-48a6-b2f5-58f8e75b3d20", "receipt_no": "MKB-2026-O2-0174"}	2026-10-19 15:26:11.665963+00
f281a5cc-aa46-4cde-ad1a-088b48a6c9bf	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 16500, "installment_id": "2c6cf166-806c-4414-9223-643a0ba4f000"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "ab10bbdd-890e-44c0-abfe-86f9534c46bf"}	{"payment_id": "2be2e405-f6c0-4f1e-9281-9a2279cf9104", "receipt_no": "MKB-2026-O2-0175"}	2026-10-19 15:26:26.022288+00
a3e9d6ba-f52f-4411-a6d6-0bd70145deb0	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18000, "installment_id": "a381f766-f353-4ad3-b15f-8ef5b49bc8c0"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 18000, "installment_id": "a381f766-f353-4ad3-b15f-8ef5b49bc8c0"}, {"amount": 18775, "installment_id": "016216dd-9e9a-449b-84ea-fd5ccfadfcd9"}, {"amount": 18775, "installment_id": "f199d018-c328-444a-8b09-c613d96c3597"}, {"amount": 18775, "installment_id": "96a084b2-84ac-4924-a5d6-4a8cd692f6c8"}, {"amount": 18775, "installment_id": "c71cf713-1095-4548-a55e-eee1a79067b1"}, {"amount": 18775, "installment_id": "540b37eb-a011-4807-8771-ea2f31c37ff4"}, {"amount": 18775, "installment_id": "843727f4-50b6-4f25-b52b-31990f1237e2"}, {"amount": 18775, "installment_id": "1880766a-0dcf-4b9e-9f01-85849120d737"}, {"amount": 18775, "installment_id": "dbdd6106-e512-4999-81a7-88935f88fe28"}], "p_student_id": "718b8915-9a42-49ac-a144-31f204d587e6"}	{"payment_id": "8d0e07ba-f69c-4d85-a9ec-fcff53310e4e", "receipt_no": "MKB-2026-O1-0171"}	2026-10-20 09:13:03.825813+00
990d7f15-8b4f-4e57-a809-7a66910c457f	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20500, "installment_id": "32a0b134-d278-4e7b-9456-9cedb01a0356"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53"}	{"payment_id": "3fb63122-7dfa-477c-92c3-7aeec2e1b215", "receipt_no": "MKB-2026-O1-0172"}	2026-10-20 09:48:46.310701+00
d6f5ff7f-744d-4def-bff2-aab503ea65b1	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "61f3990a-91c8-4273-bd34-0c5f4a73a9e4"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53"}	{"payment_id": "450699fb-179f-4a2f-9ebf-e31588b891d4", "receipt_no": "MKB-2026-O1-0173"}	2026-10-20 09:49:18.344083+00
7dba1a59-c487-4fa1-86b4-4bb54ab8fbef	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "2a5c91ff-888c-4147-bec8-49415725e16c"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "9feeb810-5248-4e9d-9d2d-a5fc0a434b53"}	{"payment_id": "0cca3254-7478-48e4-8b89-a3abbf25d9d0", "receipt_no": "MKB-2026-O1-0174"}	2026-10-20 09:49:54.209097+00
a1326d30-dcaa-4f41-bd60-ad954e9f768b	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "70f7d26d-0e79-49c6-b8eb-499cdee0af7b"}], "p_method": "Nakit", "p_rebalance": [{"amount": 20000, "installment_id": "70f7d26d-0e79-49c6-b8eb-499cdee0af7b"}, {"amount": 12813, "installment_id": "3b070c77-bf8a-48f8-82d8-8bc8eac81e34"}, {"amount": 12813, "installment_id": "39bd6c47-4d93-4bd5-92cd-c390b7a8c876"}, {"amount": 12813, "installment_id": "57b5845e-2bdc-426f-a459-8c528cca525b"}, {"amount": 12813, "installment_id": "c1c0cf81-1239-4514-8146-10db160b1272"}, {"amount": 12812, "installment_id": "ccedbcca-1b29-4e6a-99de-09c8a1f0d3ff"}, {"amount": 12812, "installment_id": "b7bb2870-3abe-4fff-8864-b12f0cdb36b5"}, {"amount": 12812, "installment_id": "470d6e04-a3b6-4a7d-9cc3-d8c9f391fb85"}, {"amount": 12812, "installment_id": "05f7b6a5-00cb-4d33-82b7-ffd84f7b3f41"}], "p_student_id": "690aee73-19b3-4249-90b3-178fb230d179"}	{"payment_id": "4431b44e-bba1-4d33-ac3a-8690a5de9da4", "receipt_no": "MKB-2026-O1-0175"}	2026-10-21 08:09:42.988002+00
623acde0-955a-49c5-99cc-8befd99bd6b3	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "dee5887f-2ee4-410a-b63b-fb45f0eff280"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "690aee73-19b3-4249-90b3-178fb230d179"}	{"payment_id": "0b458f24-963b-4e60-8c23-1e665380270c", "receipt_no": "MKB-2026-O1-0176"}	2026-10-21 08:11:41.631205+00
58d1ecfe-2b3c-449d-a20a-4e9942fdf5d7	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 6888, "installment_id": "897f3f71-6d72-49f9-82b2-1ec12ccafe65"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "0dbc0f2c-37eb-4116-8d4e-ea165bc337dd"}	{"payment_id": "1428fc76-7c56-49bf-80dd-e4f04ea8fbc7", "receipt_no": "MKB-2026-O2-0176"}	2026-10-21 11:41:56.011118+00
dc77eb0e-aa8d-46f0-a65c-1854e1e02d01	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 6888, "installment_id": "a0febd75-8e86-41bf-a87f-7d0094a294e0"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "0dbc0f2c-37eb-4116-8d4e-ea165bc337dd"}	{"payment_id": "bc78df82-e59f-4784-881b-bdbab0dbce38", "receipt_no": "MKB-2026-O2-0177"}	2026-10-21 11:42:26.829804+00
805f597f-5b28-42fb-9f99-0bfb2248702a	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "f265b02a-d9df-4f45-9d40-ce4973481c6a"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "60614cac-4e0e-4901-9b0c-fc9669fc1367"}	{"payment_id": "0f6b963b-b08c-46d7-9b10-fd3bfa359151", "receipt_no": "MKB-2026-O2-0178"}	2026-10-21 11:53:15.867818+00
3600152e-5910-4ab3-a5d7-42ae14f9c0e2	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 7312, "installment_id": "003065a1-3673-4d50-9f22-a2e00ffb755b"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "0dbc0f2c-37eb-4116-8d4e-ea165bc337dd"}	{"payment_id": "3d62664d-6c27-4d82-b495-926e3c3997f2", "receipt_no": "MKB-2026-O2-0179"}	2026-10-21 14:26:35.697993+00
137f2d88-385c-4ca9-8e03-496de4cf4342	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 2000, "installment_id": "eac1440d-18dc-454d-89d0-2491fdd2cbdd"}], "p_method": "Nakit", "p_rebalance": [{"amount": 2000, "installment_id": "eac1440d-18dc-454d-89d0-2491fdd2cbdd"}, {"amount": 15782, "installment_id": "3b070c77-bf8a-48f8-82d8-8bc8eac81e34"}, {"amount": 15782, "installment_id": "39bd6c47-4d93-4bd5-92cd-c390b7a8c876"}, {"amount": 15781, "installment_id": "57b5845e-2bdc-426f-a459-8c528cca525b"}, {"amount": 15781, "installment_id": "c1c0cf81-1239-4514-8146-10db160b1272"}, {"amount": 15781, "installment_id": "ccedbcca-1b29-4e6a-99de-09c8a1f0d3ff"}, {"amount": 15781, "installment_id": "b7bb2870-3abe-4fff-8864-b12f0cdb36b5"}, {"amount": 15781, "installment_id": "470d6e04-a3b6-4a7d-9cc3-d8c9f391fb85"}, {"amount": 15781, "installment_id": "05f7b6a5-00cb-4d33-82b7-ffd84f7b3f41"}], "p_student_id": "690aee73-19b3-4249-90b3-178fb230d179"}	{"payment_id": "67eca1af-2ede-4c3e-b258-1dce2b04bd91", "receipt_no": "MKB-2026-O1-0179"}	2026-10-23 14:00:26.572939+00
4d0f1872-c132-4817-a2a3-311d8abafa1c	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Cebimpos", "p_lines": [{"amount": 5880, "installment_id": "97d7dbbe-9bfa-46bd-9e42-8a482fee7b55"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "59765618-dba6-41d7-837e-03d8f5786570"}	{"payment_id": "d0cf93db-d3eb-4035-a741-e3c69e0e9ada", "receipt_no": "MKB-2026-O1-0180"}	2026-10-24 11:33:20.475995+00
bf7c6735-2140-4c69-ac36-265b283b6a23	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Cebimpos", "p_lines": [{"amount": 5880, "installment_id": "61a9f149-a6fc-4d1b-aebe-c478ddc32959"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "59765618-dba6-41d7-837e-03d8f5786570"}	{"payment_id": "5c0abb2d-b333-41f8-9044-f35784f44563", "receipt_no": "MKB-2026-O1-0181"}	2026-10-24 11:33:39.609193+00
8b9c37f7-9472-4650-86f1-dae64cb334ab	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 10000, "installment_id": "2ad74adc-fa5e-4ecc-9531-3cd9cb5bcf1b"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bde922ac-a850-452b-b665-13806341773b"}	{"payment_id": "2a1fb150-f4f5-4276-adf7-a6b4b403cac5", "receipt_no": "MKB-2026-O1-0183"}	2026-10-24 18:33:26.243984+00
571105be-8f86-4127-a090-bc36a0efa206	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "fdf23c97-ea76-4ff7-a86f-9f8035e1cade"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bde922ac-a850-452b-b665-13806341773b"}	{"payment_id": "bcd7d087-c1a4-4dc2-beb1-d1d681e54c5d", "receipt_no": "MKB-2026-O1-0184"}	2026-10-24 18:34:01.083492+00
6debbd71-bb84-420b-8da2-49afa50f31fb	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "SİNAN İLHAN", "p_lines": [{"amount": 18620, "installment_id": "79e81ecb-d152-4c9a-b4d5-21b6ba279eba"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661"}	{"payment_id": "cb45ff25-67c2-4008-95c7-1f0c95058f4c", "receipt_no": "MKB-2026-O1-0185"}	2026-10-24 18:46:23.167736+00
cb588f3a-6926-452c-94da-9e424cbf87d6	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 14700, "installment_id": "ffd732e1-b56f-43ad-ab3f-fc27ed942c24"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "902205cf-820f-46db-ac33-e3949d352771"}	{"payment_id": "5cb6109a-db79-4238-8b38-b5fbba1e57c1", "receipt_no": "MKB-2026-O1-0186"}	2026-10-27 13:49:34.905666+00
49bc654f-1a69-48dc-9b17-f99fbdbd1761	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18000, "installment_id": "d1963ea1-4420-4e78-9b83-dc7527606e25"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257"}	{"payment_id": "61b68124-be44-4d70-9de7-e0826aebb97e", "receipt_no": "MKB-2026-O1-0187"}	2026-10-28 07:08:02.73277+00
f1d436a2-c4ff-4c43-ad67-112c520c1ffb	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Cebimpos", "p_lines": [{"amount": 18000, "installment_id": "d1963ea1-4420-4e78-9b83-dc7527606e25"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257"}	{"payment_id": "7eab9639-2085-4c49-b0e3-f8e9b0085bc0", "receipt_no": "MKB-2026-O1-0188"}	2026-10-28 07:11:35.341761+00
33dc011f-96ff-46b7-9d6b-0eb1d7e4b19e	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 22500, "installment_id": "1ad0be50-1c4f-4a03-afe9-22547891a56a"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "6f17f66d-e63e-48d8-97ef-5ff88fa376f5"}	{"payment_id": "7e7e39c1-5b6d-401e-bf98-e2b6ed05a02c", "receipt_no": "MKB-2026-O2-0183"}	2026-10-28 14:23:23.195606+00
ef2dfe84-34cb-453e-8976-153cffb53dbd	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 9442, "installment_id": "27199db7-ddc2-42a4-8843-35c862b5c290"}], "p_method": "Kredi kartı", "p_rebalance": [{"amount": 9443, "installment_id": "6db0a0c8-9451-4aba-8e83-87c9443a6b77"}, {"amount": 9443, "installment_id": "af8bb6b3-26c9-487d-9aa1-6d4c10c83c47"}, {"amount": 9442, "installment_id": "02842786-9888-4437-958f-de801ab6d785"}], "p_student_id": "7568dfe1-b7fa-417a-8211-8c875cf61d95"}	{"payment_id": "109d6d49-43bf-40be-b05c-ed01d7dae7ea", "receipt_no": "MKB-2026-O2-0184"}	2026-10-28 19:05:06.018979+00
51c5e046-872c-4203-85b6-cebcafb6a1f1	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 21000, "installment_id": "decfc123-bb0c-476f-aa51-cfa76511874f"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "dcd36606-a3b5-4594-a400-29c42e93355a"}	{"payment_id": "9f505f75-095b-4138-a6e9-5ebd6d92dbf4", "receipt_no": "MKB-2026-O2-0185"}	2026-10-28 19:05:40.148956+00
5e7117af-d7df-46ac-8c7f-dfae6a5d2dc9	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 18620, "installment_id": "a8491e61-6c87-46d6-bc5c-61157a508e37"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97"}	{"payment_id": "6d570110-3da3-4543-8723-9704acedd66e", "receipt_no": "MKB-2026-O1-0189"}	2026-10-28 19:07:43.892153+00
4075644b-76c5-436a-88da-97868901cba9	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "be3df8bc-3bd6-444b-8881-0c28fbce6cad"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "66d0aa41-9500-417d-a687-112f28724706"}	{"payment_id": "deccada9-4e41-4d2f-8840-9aaf9aefabf4", "receipt_no": "MKB-2026-O2-0206"}	2026-11-06 15:41:21.687054+00
59f101ae-e8b7-4dc0-b354-14d5a112076e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Toplu Ödeme", "p_lines": [{"amount": 15800, "installment_id": "333f6a3b-c7ab-4f36-905d-03b3e6c15a04"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6de624ee-13ce-4017-9974-d10eeddbe0c9"}	{"payment_id": "3b984560-e577-44be-92ea-1c7bd75a237f", "receipt_no": "MKB-2026-O2-0216"}	2026-11-08 21:27:55.258601+00
cf602e9a-c6b3-4fdd-adaf-052ca6fec229	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "c00d209b-1d38-4c07-a7b3-184c6c1f1e98"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "f9757803-cf60-4b40-9251-eae885b4c80f"}	{"payment_id": "3763d359-f18e-4955-887d-ee082e9b6548", "receipt_no": "MKB-2026-O2-0217"}	2026-11-09 13:34:18.488169+00
5620a3b1-aa59-44a5-8145-31d74b46bfbe	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 24950, "installment_id": "5ed229fd-52ba-4ec0-97eb-c644cdabae13"}], "p_method": "Kredi kartı", "p_rebalance": [{"amount": 15839, "installment_id": "cc93a01a-5577-4e72-9093-a0908cff740c"}, {"amount": 15839, "installment_id": "7f2cfe95-b37a-4ff9-b39b-aa1be9f21a37"}, {"amount": 15839, "installment_id": "6cd66a79-0f25-4646-a52f-a2c2a2cb21c1"}, {"amount": 15839, "installment_id": "f09d825c-7536-4ce6-8871-f2a881a80d05"}, {"amount": 15839, "installment_id": "58103a58-1aab-42fd-aeef-e88340bb8669"}, {"amount": 15839, "installment_id": "0028fc14-4512-4e5f-b0d8-3e1a0c2aa344"}, {"amount": 15839, "installment_id": "2eed37c9-3dd8-4a24-a384-c242abcc368e"}, {"amount": 15839, "installment_id": "38744a5d-747a-46be-838f-37284e67101b"}, {"amount": 15838, "installment_id": "4187da1f-f6e9-4ee1-83a3-3f75f7f2f579"}], "p_student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c"}	{"payment_id": "78b9a561-df21-475b-b170-74c51b1f6dc4", "receipt_no": "MKB-2026-O1-0190"}	2026-10-28 19:08:11.290971+00
d22b7eb7-a416-423f-aef1-feab97ad6159	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "şaziye yıldız", "p_lines": [{"amount": 21000, "installment_id": "f96bba3f-be11-4aaf-996d-30c750b1d56a"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "64f005d1-2733-493e-ac45-096a92e4ce99"}	{"payment_id": "a670d1ae-003e-4bfe-9601-4c24d666bbc2", "receipt_no": "MKB-2026-O2-0186"}	2026-10-28 20:56:50.368333+00
d277409d-1998-4670-9eb0-9dc3846f1617	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "şaziye yıldız", "p_lines": [{"amount": 21000, "installment_id": "8ac0698d-58f7-4992-8250-be9f282d2489"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "64f005d1-2733-493e-ac45-096a92e4ce99"}	{"payment_id": "1f54dd50-f5a1-49d4-b46b-36e5a328e51d", "receipt_no": "MKB-2026-O2-0187"}	2026-10-28 20:57:03.294593+00
62615a54-fdea-4ec8-9311-1c22a5fbb931	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "zeynep yıldız", "p_lines": [{"amount": 21000, "installment_id": "7478e85d-592e-4109-bab0-0e68d8652595"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "3e07bf2e-3802-4f8a-83ce-bc022c18da32"}	{"payment_id": "a1958d96-db18-4a74-ab3e-e10f24558180", "receipt_no": "MKB-2026-O2-0188"}	2026-10-28 20:58:45.355908+00
05d960d0-41fb-43be-a9ee-f6a5b15f79a1	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6880, "installment_id": "96db4e56-efef-42aa-b636-d244e86ff93d"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 6880, "installment_id": "96db4e56-efef-42aa-b636-d244e86ff93d"}, {"amount": 6889, "installment_id": "3cd0dd0e-18e9-48a7-aee4-6bff4099fe4f"}, {"amount": 6889, "installment_id": "320e2f55-3e12-47bf-a5dc-5520dea08667"}, {"amount": 6889, "installment_id": "c3aa1c47-0313-45b0-8f24-45f75a89aac4"}, {"amount": 6889, "installment_id": "eba530ac-c7d9-478e-ba85-e9b6f35863a4"}, {"amount": 6889, "installment_id": "9145f79f-bba8-4816-9d4c-8e522d640337"}, {"amount": 6889, "installment_id": "17587a5b-83ff-4008-8be6-3675fcdb4167"}, {"amount": 6889, "installment_id": "1ccc59d2-480f-473a-8d2d-04debb26985b"}, {"amount": 6889, "installment_id": "b66f02bf-a006-4ca3-bc24-6a6ada65a14b"}], "p_student_id": "949be70b-9eb9-433f-a57f-5183e064b10b"}	{"payment_id": "f33eee5d-990f-4310-9557-6f39a08241a0", "receipt_no": "MKB-2026-O2-0190"}	2026-10-30 07:15:33.75511+00
a8da2d53-5658-4e84-abb5-a7fd3907e377	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "kırtasiye ve ekim ayının geri kalan tutarını (15.000tl) kurstan bir hocamıza teslim etmişler.", "p_lines": [{"amount": 3850, "installment_id": "08f65fbe-c5b6-4aa6-abf3-49341a115432"}], "p_method": "Nakit", "p_rebalance": [{"amount": 3850, "installment_id": "08f65fbe-c5b6-4aa6-abf3-49341a115432"}, {"amount": 4593, "installment_id": "ab8647e3-d381-45d5-8c86-bf20f84d743e"}, {"amount": 4593, "installment_id": "71fbf904-90cf-42d4-a876-5054a2ed60d3"}, {"amount": 4593, "installment_id": "a358e291-de44-4651-9565-2aad2fbaabca"}, {"amount": 4593, "installment_id": "c8711e4e-aff3-4845-982d-5b1f36b6903c"}, {"amount": 4593, "installment_id": "1050d54e-ac46-4c12-a27f-544485bef5ae"}, {"amount": 4593, "installment_id": "24fb3032-a371-420a-bdf1-3378f01a56fd"}, {"amount": 4592, "installment_id": "854b4e89-ad6d-4d42-a536-5fb985e4aad0"}], "p_student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c"}	{"payment_id": "20b1d35b-bd04-46a1-b22b-ae94074a9db2", "receipt_no": "MKB-2026-O1-0202"}	2026-11-03 12:37:56.952698+00
f26fe59f-d452-4b78-8915-924fddb85f76	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "08f32eed-7c4e-4eea-88df-56617df67af2"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 23000, "installment_id": "08f32eed-7c4e-4eea-88df-56617df67af2"}, {"amount": 20143, "installment_id": "02e2e599-1b63-4597-b2e1-a4d64694bccb"}, {"amount": 20143, "installment_id": "8e948c50-4f7d-4870-b17a-017d20e34501"}, {"amount": 20143, "installment_id": "3483adcf-3bca-45f8-821e-9f06b1eb74c5"}, {"amount": 20143, "installment_id": "87119a7d-0237-4983-b822-0a39d0f077a2"}, {"amount": 20143, "installment_id": "b5508f22-46a7-4e49-8b77-fdc4986f72c8"}, {"amount": 20143, "installment_id": "7bfa2560-3a83-474a-b295-6f43c2ad5d50"}, {"amount": 20142, "installment_id": "58575a90-a6df-411a-b76d-996750b1d2e4"}], "p_student_id": "87c4c0c7-c177-4185-853d-c50eb808b8a2"}	{"payment_id": "667ec176-ee43-4ba2-aaca-b749a6faef69", "receipt_no": "MKB-2026-O2-0197"}	2026-11-04 13:49:02.535442+00
6836ac9e-7072-48ee-892f-3f9af67c36ca	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "02e2e599-1b63-4597-b2e1-a4d64694bccb"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 23000, "installment_id": "02e2e599-1b63-4597-b2e1-a4d64694bccb"}, {"amount": 19667, "installment_id": "8e948c50-4f7d-4870-b17a-017d20e34501"}, {"amount": 19667, "installment_id": "3483adcf-3bca-45f8-821e-9f06b1eb74c5"}, {"amount": 19667, "installment_id": "87119a7d-0237-4983-b822-0a39d0f077a2"}, {"amount": 19667, "installment_id": "b5508f22-46a7-4e49-8b77-fdc4986f72c8"}, {"amount": 19666, "installment_id": "7bfa2560-3a83-474a-b295-6f43c2ad5d50"}, {"amount": 19666, "installment_id": "58575a90-a6df-411a-b76d-996750b1d2e4"}], "p_student_id": "87c4c0c7-c177-4185-853d-c50eb808b8a2"}	{"payment_id": "b38184e4-5aba-4b14-825d-609efa10f8bf", "receipt_no": "MKB-2026-O2-0198"}	2026-11-04 13:52:32.762075+00
8b466b4c-1c63-4be2-8a8d-21172fed7611	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "MUSTAFA ERDOĞAN", "p_lines": [{"amount": 6888, "installment_id": "6e0a500d-ebbd-431b-a9cb-b1f979bb7842"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 6888, "installment_id": "96db4e56-efef-42aa-b636-d244e86ff93d"}, {"amount": 6888, "installment_id": "3cd0dd0e-18e9-48a7-aee4-6bff4099fe4f"}, {"amount": 6888, "installment_id": "320e2f55-3e12-47bf-a5dc-5520dea08667"}, {"amount": 6888, "installment_id": "c3aa1c47-0313-45b0-8f24-45f75a89aac4"}, {"amount": 6888, "installment_id": "eba530ac-c7d9-478e-ba85-e9b6f35863a4"}, {"amount": 6888, "installment_id": "9145f79f-bba8-4816-9d4c-8e522d640337"}, {"amount": 6888, "installment_id": "17587a5b-83ff-4008-8be6-3675fcdb4167"}, {"amount": 6888, "installment_id": "1ccc59d2-480f-473a-8d2d-04debb26985b"}, {"amount": 6888, "installment_id": "b66f02bf-a006-4ca3-bc24-6a6ada65a14b"}], "p_student_id": "949be70b-9eb9-433f-a57f-5183e064b10b"}	{"payment_id": "9cd879c2-0996-4677-8f4c-6984bfb50a32", "receipt_no": "MKB-2026-O2-0191"}	2026-10-30 07:16:16.714081+00
ef51a7e8-bbee-49f7-9150-62f3e07fbacf	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 10000, "installment_id": "93fe1aed-e383-4fb6-ac63-8225de13b8bb"}], "p_method": "Nakit", "p_rebalance": [{"amount": 12700, "installment_id": "93fe1aed-e383-4fb6-ac63-8225de13b8bb"}, {"amount": 15256, "installment_id": "2552afbf-f34c-4704-be6a-64a631af58de"}, {"amount": 15256, "installment_id": "3540d933-482e-4ef8-8b4b-b378a75474c7"}, {"amount": 15256, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}, {"amount": 15256, "installment_id": "02f57c35-58fc-4c5d-b25c-26c7caca64f3"}, {"amount": 15256, "installment_id": "793b3ae2-e23e-4d39-87f3-b24ab36a09a1"}, {"amount": 15255, "installment_id": "7da84b38-e601-4eb3-ab99-e254f1e21e3a"}, {"amount": 15255, "installment_id": "54ae4cea-f9c1-481c-a1a0-4f0504dfae16"}, {"amount": 15255, "installment_id": "b8bf99c6-d835-4ca7-9aca-c1bf1986abe6"}, {"amount": 15255, "installment_id": "299fa74b-b9cc-4e65-8b1e-071afb769c7d"}], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "294ed922-35aa-4ea0-9a9c-010737ed1790", "receipt_no": "MKB-2026-O1-0191"}	2026-10-30 07:50:22.857644+00
6266fd22-0aad-4df0-8ba1-cfc6649cbd81	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ziraat pos haziran", "p_lines": [{"amount": 96000, "installment_id": "9780598e-f53b-4d0c-9e53-8080b8939332"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "e85e7f7f-1def-4285-8988-fbf8bf7f5146"}	{"payment_id": "1576f230-c78a-4d7c-9bd4-20dfa491b0ef", "receipt_no": "MKB-2026-O2-0193"}	2026-10-30 08:31:29.174273+00
55f905a9-93b2-4525-8369-c083cc50ef17	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "05.09 DA KAYDEDİLDİ", "p_lines": [{"amount": 23000, "installment_id": "0cafec87-a718-4d99-936a-fd508163c6ef"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "e85e7f7f-1def-4285-8988-fbf8bf7f5146"}	{"payment_id": "9029e8a2-24bf-410a-8715-ccfc13c1e3ad", "receipt_no": "MKB-2026-O2-0194"}	2026-10-30 08:32:04.923818+00
1a509dc6-2f51-4408-a8b2-d682a737c6af	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "feb5ab51-828f-4c0d-b963-61058b333fbd"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "cf696750-c053-406f-8dcd-bd7e32597a5c"}	{"payment_id": "b2463cb9-edfc-46bf-adf6-925e51b27081", "receipt_no": "MKB-2026-O1-0192"}	2026-10-30 09:14:19.621099+00
bfb03885-a306-4a10-b728-030428f73eaa	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "Nisan Mayıs Haziranda Fazla Ödemelerle Ödendi", "p_lines": [{"amount": 18000, "installment_id": "5a0bf35b-f60c-4eeb-b78f-787f0920fb3f"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "718b8915-9a42-49ac-a144-31f204d587e6"}	{"payment_id": "5b57d078-9a98-4e5a-8cb8-fcde378ce319", "receipt_no": "MKB-2026-O1-0193"}	2026-10-30 09:31:39.214978+00
35d031ec-cecf-44b9-a40d-2d5400d3c03c	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "5f12e1fb-ad14-45f6-aef7-29b6f0190da9"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c4356507-a24c-4476-8058-028f3be92f62"}	{"payment_id": "12420657-3cbf-4d33-a8d9-af7c2a6bd92b", "receipt_no": "MKB-2026-O1-0194"}	2026-10-30 14:01:52.446604+00
4ee30062-f9b9-4be8-888b-2fc5458b1768	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VAKIF", "p_lines": [{"amount": 19000, "installment_id": "cd61bde3-3393-41e6-bce3-b1f7bb694ef9"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bec92b21-7088-4fc5-8317-0c761e50b122"}	{"payment_id": "224c835a-6ada-40a0-9315-7c3c8c490b6a", "receipt_no": "MKB-2026-O1-0195"}	2026-10-31 07:49:54.762657+00
2a60179c-6780-41b6-8710-481a0d76350d	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 15000, "installment_id": "d60c0928-019d-44bd-bec3-7c609fcb4216"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "6ffcc805-90df-40dd-aef3-35b4b96d01aa", "receipt_no": "MKB-2026-O1-0196"}	2026-10-31 08:17:44.95225+00
ce2d2db7-44fe-4c9d-9224-90c49152c40d	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "1b285032-288e-4d90-ad75-d032a6c4b145"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8"}	{"payment_id": "887d1d89-17b4-4a22-a9fa-dcb068a63ff0", "receipt_no": "MKB-2026-O1-0197"}	2026-10-31 12:05:39.53895+00
b42f3cb8-8578-4c52-a485-c75f2abdd730	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 11000, "installment_id": "62eb15ff-83d9-4753-adfd-c6e2cc747508"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "77054410-bff0-4d0c-af21-dab690de16b4"}	{"payment_id": "992e75b2-e4d1-4f3c-996c-c8a85d80aa59", "receipt_no": "MKB-2026-O1-0198"}	2026-11-03 08:27:33.351641+00
7f86c826-d41b-4b7e-af5b-a4bbefbf4ff0	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "aadac3dc-bea3-4994-a5f3-8b7f09fae73a"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "47578f5f-4362-4af4-b445-92c18c416a5c"}	{"payment_id": "7836a85f-e612-47f1-b31a-efb04534f4df", "receipt_no": "MKB-2026-O1-0199"}	2026-11-03 08:29:01.091186+00
adf4bb17-f299-42c4-a5ee-ba2e6510a469	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "19 Ekim de ödeme yapıldı.", "p_lines": [{"amount": 5880, "installment_id": "360e89d9-aa15-407f-929d-8a16a71d42c8"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7f975213-9adf-433d-bf98-abbebf3ce387"}	{"payment_id": "a2cf08e0-3097-41b9-a5c8-447e40b6790c", "receipt_no": "MKB-2026-O1-0200"}	2026-11-03 12:29:37.416408+00
87520eab-c94a-4702-b786-155183ee8c12	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 17640, "installment_id": "ca562797-0589-43f5-b182-242c24918346"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7"}	{"payment_id": "e0c2d4e7-7a4d-42d6-bb0b-69c178abeab6", "receipt_no": "MKB-2026-O1-0201"}	2026-11-03 12:33:24.968994+00
b10810a6-72b6-45a2-8e21-9a7d09c83cf2	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6800, "installment_id": "ac73ccd4-3eb7-4611-b327-c10088e5eac2"}], "p_method": "Nakit", "p_rebalance": [{"amount": 6800, "installment_id": "ac73ccd4-3eb7-4611-b327-c10088e5eac2"}, {"amount": 6885, "installment_id": "aa3b24a3-cd14-43f1-9bda-cfa906b07a08"}, {"amount": 6885, "installment_id": "ae834367-c01f-4c91-98ff-47fc560cb245"}, {"amount": 6885, "installment_id": "fabd81e9-cfef-431a-bab0-f2d6fe976af0"}, {"amount": 6885, "installment_id": "bf59aff5-02c7-4682-a922-1314aea44442"}, {"amount": 6884, "installment_id": "5a9e627f-e128-4154-9b09-d1697295d279"}, {"amount": 6884, "installment_id": "a73c2f8d-1d51-43b7-bb64-36247795b320"}, {"amount": 6884, "installment_id": "e27d6715-5e7a-42db-ae12-91e703750595"}], "p_student_id": "3dd8b9e3-2ece-49f6-b479-6e57d05d45cc"}	{"payment_id": "89cd7167-e3f7-4d29-9f14-52a40e1e7cb5", "receipt_no": "MKB-2026-O2-0195"}	2026-11-03 17:30:09.661087+00
c100feee-f960-4c33-a8ab-6cee7bbf5160	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 200, "installment_id": "aa3b24a3-cd14-43f1-9bda-cfa906b07a08"}], "p_method": "Nakit", "p_rebalance": [{"amount": 200, "installment_id": "aa3b24a3-cd14-43f1-9bda-cfa906b07a08"}, {"amount": 7999, "installment_id": "ae834367-c01f-4c91-98ff-47fc560cb245"}, {"amount": 7999, "installment_id": "fabd81e9-cfef-431a-bab0-f2d6fe976af0"}, {"amount": 7999, "installment_id": "bf59aff5-02c7-4682-a922-1314aea44442"}, {"amount": 7999, "installment_id": "5a9e627f-e128-4154-9b09-d1697295d279"}, {"amount": 7998, "installment_id": "a73c2f8d-1d51-43b7-bb64-36247795b320"}, {"amount": 7998, "installment_id": "e27d6715-5e7a-42db-ae12-91e703750595"}], "p_student_id": "3dd8b9e3-2ece-49f6-b479-6e57d05d45cc"}	{"payment_id": "e655b22c-1a9e-490a-b037-743620d7b090", "receipt_no": "MKB-2026-O2-0196"}	2026-11-03 17:31:44.482881+00
f41f6085-d3b6-4747-99b3-5398423249b4	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "ee651d3d-b88d-4764-adec-3c799ed913ca"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7f975213-9adf-433d-bf98-abbebf3ce387"}	{"payment_id": "bed02e5f-f9b2-4914-933d-b18071775548", "receipt_no": "MKB-2026-O1-0203"}	2026-11-04 12:18:09.535252+00
8cd2aaf1-b4f9-46f2-9068-fe839a9a657b	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 3850, "installment_id": "a3eb01b1-1c05-474b-94d7-3e44926fec60"}], "p_method": "Nakit", "p_rebalance": [{"amount": 3850, "installment_id": "a3eb01b1-1c05-474b-94d7-3e44926fec60"}, {"amount": 4686, "installment_id": "ab8647e3-d381-45d5-8c86-bf20f84d743e"}, {"amount": 4686, "installment_id": "71fbf904-90cf-42d4-a876-5054a2ed60d3"}, {"amount": 4686, "installment_id": "a358e291-de44-4651-9565-2aad2fbaabca"}, {"amount": 4686, "installment_id": "c8711e4e-aff3-4845-982d-5b1f36b6903c"}, {"amount": 4686, "installment_id": "1050d54e-ac46-4c12-a27f-544485bef5ae"}, {"amount": 4685, "installment_id": "24fb3032-a371-420a-bdf1-3378f01a56fd"}, {"amount": 4685, "installment_id": "854b4e89-ad6d-4d42-a536-5fb985e4aad0"}], "p_student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c"}	{"payment_id": "397a9dc5-3e4b-4619-9945-ecd004ac1e4c", "receipt_no": "MKB-2026-O1-0204"}	2026-11-04 13:29:09.024387+00
5b077634-a43d-42ff-a36b-78f41d9cb536	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "KASIMA GİRİLEN DÜZELTME", "p_lines": [{"amount": 17640, "installment_id": "db20790f-0374-46f2-bafe-467e0d683ab3"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7"}	{"payment_id": "65ac3ab9-88f3-412c-98ce-c08bab25a0c4", "receipt_no": "MKB-2026-O1-0205"}	2026-11-04 13:33:32.676263+00
e2d85ebd-6042-4ca7-bc90-442c5ae5589f	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "ce2159b5-c945-428e-806b-10f13ed2dd25"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "47578f5f-4362-4af4-b445-92c18c416a5c"}	{"payment_id": "999a868f-857e-4c83-b91d-f86482d8ac28", "receipt_no": "MKB-2026-O1-0208"}	2026-11-04 13:34:21.473352+00
d3950fb0-dcba-449e-8c43-7619cbebb673	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "b82ff6aa-2311-4ce8-a4aa-b68db218ddda"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6698786a-e915-4423-a52a-973fc6ff840d"}	{"payment_id": "dc2e2149-b7cf-4c38-83ec-ba34d5ee0c37", "receipt_no": "MKB-2026-O2-0199"}	2026-11-04 13:53:39.241133+00
c30ecb8d-2b5e-4859-acdc-c028b87b71a4	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "2005d45f-f792-4017-a6a6-52266fc53d75"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6698786a-e915-4423-a52a-973fc6ff840d"}	{"payment_id": "604c255c-ee34-4d35-b3f6-230039361b7d", "receipt_no": "MKB-2026-O2-0200"}	2026-11-04 13:53:57.917689+00
4eaf4df4-23f4-4bd1-921f-7b10811e7800	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "67e7a950-571f-4b20-897f-39d157d851ad"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "888bafa8-04ef-4fe1-bd35-1641e3617464"}	{"payment_id": "6324161f-2ab9-4c63-983d-2be42bca72ec", "receipt_no": "MKB-2026-O2-0201"}	2026-11-04 13:55:13.384259+00
e411b5ee-d5d3-4deb-aad1-4826939b64e3	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 22000, "installment_id": "98fd1aad-c49f-42e1-a634-fc2a901f2290"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "9e6c7b72-866a-4112-aa81-d46c33c924af"}	{"payment_id": "bd4ebc50-2444-41f3-990f-80311c3c83e5", "receipt_no": "MKB-2026-O2-0202"}	2026-11-04 13:55:50.479745+00
5c0b4343-997f-477a-beed-646596a73c9c	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18000, "installment_id": "3c65cbfb-9f3c-40d0-9e84-a88803d762cd"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "59826de4-31c1-4871-b184-15614016d6f8"}	{"payment_id": "b719cf28-3952-4807-9309-46635c873f61", "receipt_no": "MKB-2026-O1-0211"}	2026-11-05 10:53:01.302465+00
78ede684-c45c-427c-86d2-47d63a7d09ae	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "77ca58a3-7bb8-4c38-b250-fa12ff5b23c3"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c"}	{"payment_id": "6baacbb0-cda8-4833-80a4-0cc72bc99a8e", "receipt_no": "MKB-2026-O1-0212"}	2026-11-05 10:53:22.993718+00
af9f1ded-8ccd-4186-abde-7a9a1346edb2	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "fd5f1214-25d5-4502-ba99-159cf52e0acc"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633"}	{"payment_id": "e07d2faa-37cd-46c8-8c0d-180d0422414d", "receipt_no": "MKB-2026-O1-0213"}	2026-11-05 10:53:53.560997+00
6d2345fa-84fb-44e0-84c1-1f24753fe407	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6000, "installment_id": "398f7a33-7604-48bb-81f4-1e8dd14a6a79"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "8824cfa4-08a1-4663-9c27-1eb06f954ff3"}	{"payment_id": "6f353a46-e853-4854-8181-65f83e987826", "receipt_no": "MKB-2026-O2-0203"}	2026-11-05 10:57:40.753663+00
d4c1a638-452d-4c31-b364-a2a1af5bab06	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10000, "installment_id": "a6b86d15-2414-41e2-bf71-a6d00c01fc48"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 10000, "installment_id": "a6b86d15-2414-41e2-bf71-a6d00c01fc48"}, {"amount": 9700, "installment_id": "59234b59-0967-4369-924f-b886fda46e39"}, {"amount": 9700, "installment_id": "cd639a50-8248-4db3-ad21-0ae8ff6fa9f7"}, {"amount": 9700, "installment_id": "f25a20da-714a-4413-b9e3-da4fa5099c2b"}, {"amount": 9700, "installment_id": "9ab3f46e-79b0-4ef3-9c0e-ec8271607c92"}, {"amount": 9700, "installment_id": "b9b2c12c-6d3f-4e51-ae22-b70eb559f7cd"}, {"amount": 9700, "installment_id": "22a5d292-5f09-4586-9daf-a5da5dc901ca"}, {"amount": 9700, "installment_id": "9da9454c-4de8-4194-8240-eb2d088bec5f"}], "p_student_id": "cbffbb02-9eaa-4147-a228-e48b67c87c3d"}	{"payment_id": "d944bd3a-32fb-40db-a55d-2a5bdae6b8ec", "receipt_no": "MKB-2026-O2-0204"}	2026-11-05 10:58:23.032985+00
0aaf0ac9-ab19-4186-9a14-e5bd536431c0	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 22500, "installment_id": "02aaa596-c67c-4610-bb89-36197dcf375a"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c30dad44-5385-47a0-a91f-c2bbea984257"}	{"payment_id": "128430cc-7625-4864-8755-1ce5d39846ea", "receipt_no": "MKB-2026-O2-0205"}	2026-11-05 10:58:58.767098+00
35cd4ad8-e2a4-43c1-9461-e370276187cc	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 14350, "installment_id": "25e66d14-5a48-44e8-b0ba-8f3e840f163c"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c"}	{"payment_id": "876ec0fd-187c-4094-a375-341d3699815a", "receipt_no": "MKB-2026-O1-0214"}	2026-11-05 11:19:37.45599+00
5d6e7fdb-6659-4d93-9d23-b391eeeaf766	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 650, "installment_id": "a3eb01b1-1c05-474b-94d7-3e44926fec60"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c"}	{"payment_id": "9ca059a4-25e4-4982-aaa8-39874891d779", "receipt_no": "MKB-2026-O1-0215"}	2026-11-05 11:22:28.587724+00
bc2cf3e4-d86b-4051-95a7-0e50bea929dd	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOD", "p_lines": [{"amount": 17640, "installment_id": "ca562797-0589-43f5-b182-242c24918346"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7"}	{"payment_id": "06068663-4991-40d8-b1e5-9fd81acd1371", "receipt_no": "MKB-2026-O1-0216"}	2026-11-05 17:17:13.106355+00
28d51171-da5c-4031-ac04-4f4fc46789d5	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 17225, "installment_id": "928c9126-8e65-44b5-adb1-a330fb9775b5"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "4a92a110-d074-4159-81f7-52223d721bcf"}	{"payment_id": "c9dc9a5e-07f4-4b59-ba58-276c152d94dd", "receipt_no": "MKB-2026-O1-0218"}	2026-11-06 12:42:15.062467+00
d5d7b9c1-e74d-44c5-8522-94bb2e3d21c8	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 18620, "installment_id": "a38c5a51-34d6-4adc-bc3b-2ef9183890f8"}], "p_method": "Kredi kartı", "p_rebalance": [{"amount": 18620, "installment_id": "a38c5a51-34d6-4adc-bc3b-2ef9183890f8"}, {"amount": 16827, "installment_id": "512de559-7456-4c76-82a3-f67877c4bc88"}, {"amount": 16827, "installment_id": "0391c2e1-5945-49f5-88ce-a5d61436192d"}, {"amount": 16827, "installment_id": "d10544be-c66a-4950-a245-c6e1079e2cf9"}, {"amount": 16826, "installment_id": "186cea02-9996-4833-82df-08751ded0d15"}, {"amount": 16826, "installment_id": "223afd2b-7e0d-4f97-8c63-66ef9835ff19"}, {"amount": 16826, "installment_id": "8ac06251-fcd0-45f6-9a23-3ffcbdb91b4d"}, {"amount": 16826, "installment_id": "25674db6-c0d8-4ebc-aee4-ce899342c42b"}], "p_student_id": "b23aa57f-6e7c-40d7-a44c-fb6682790b13"}	{"payment_id": "a5c64ad7-194a-4846-9566-873abdb087b4", "receipt_no": "MKB-2026-O1-0219"}	2026-11-06 12:43:04.966403+00
0014b48f-7d39-4d85-b6c0-bfd623cfd19a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "sene başında toplu", "p_lines": [{"amount": 15800, "installment_id": "bc13757d-c34a-4061-9822-a9430e73b644"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6de624ee-13ce-4017-9974-d10eeddbe0c9"}	{"payment_id": "82546c19-ab1e-47d9-b7bc-b234c8b9c60b", "receipt_no": "MKB-2026-O2-0207"}	2026-11-08 21:26:33.912581+00
7bb1a03b-fbff-48d4-9cdf-667cd8670740	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Toplu Ödeme", "p_lines": [{"amount": 15800, "installment_id": "18feb789-f803-47bf-a6eb-b6a43ef791c8"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6de624ee-13ce-4017-9974-d10eeddbe0c9"}	{"payment_id": "51b1b539-1804-42fd-9597-0f46bb835703", "receipt_no": "MKB-2026-O2-0209"}	2026-11-08 21:27:02.280684+00
e0ed01f5-1797-4d2b-b904-7b1ff04f8a30	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Toplu Ödeme", "p_lines": [{"amount": 15800, "installment_id": "92281627-5687-465a-bac5-fe33d48aff6c"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6de624ee-13ce-4017-9974-d10eeddbe0c9"}	{"payment_id": "b71369d7-8e81-4dd5-92d2-04a00d844363", "receipt_no": "MKB-2026-O2-0210"}	2026-11-08 21:27:10.959429+00
1fcf0eda-0972-4c85-9b9f-a6d7aaa2fb15	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Toplu Ödeme", "p_lines": [{"amount": 15800, "installment_id": "f9ec6534-cd81-4a93-af5b-8f0c601ef6ed"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6de624ee-13ce-4017-9974-d10eeddbe0c9"}	{"payment_id": "417fdb17-003c-4265-949d-8c7676290e80", "receipt_no": "MKB-2026-O2-0211"}	2026-11-08 21:27:17.386022+00
ab07b285-83c0-48ec-82b6-42fb871caa77	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Toplu Ödeme", "p_lines": [{"amount": 15800, "installment_id": "2229e4de-4cfb-4112-af8a-aaaa34b859fa"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6de624ee-13ce-4017-9974-d10eeddbe0c9"}	{"payment_id": "c43cad3d-26ba-441b-9d97-6b039daed781", "receipt_no": "MKB-2026-O2-0212"}	2026-11-08 21:27:23.76427+00
247d4d5a-d389-4500-8fa8-2ead19fad7c8	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Toplu Ödeme", "p_lines": [{"amount": 15800, "installment_id": "3782eea6-84b9-4280-a805-b45189da68e2"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6de624ee-13ce-4017-9974-d10eeddbe0c9"}	{"payment_id": "a9f22c3d-9b52-441f-bd85-198477c7f651", "receipt_no": "MKB-2026-O2-0213"}	2026-11-08 21:27:32.870391+00
036170b9-00b6-4dac-9a2b-7484572a662c	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Toplu Ödeme", "p_lines": [{"amount": 15800, "installment_id": "3aa53d17-3650-4953-a6dd-f7178394d86f"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6de624ee-13ce-4017-9974-d10eeddbe0c9"}	{"payment_id": "a72e3544-283f-4156-8c37-49b9973f86e2", "receipt_no": "MKB-2026-O2-0214"}	2026-11-08 21:27:40.339395+00
c190a401-84f1-4ebd-bf35-e6563dfd8c22	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "Toplu Ödeme", "p_lines": [{"amount": 15800, "installment_id": "10faa4b7-8fb4-41f0-ba00-ea700fbb0d62"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6de624ee-13ce-4017-9974-d10eeddbe0c9"}	{"payment_id": "0fc403ac-ed09-4be5-9b8e-aac27ff2bcdb", "receipt_no": "MKB-2026-O2-0215"}	2026-11-08 21:27:47.36668+00
ce93a581-a82e-435c-9044-d1ff0bc551ff	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "9fc7bc2e-82a7-42de-a144-ddb3161d9356"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "f9757803-cf60-4b40-9251-eae885b4c80f"}	{"payment_id": "36766d01-eed2-4e36-b7ff-4a24a17b7c7c", "receipt_no": "MKB-2026-O2-0218"}	2026-11-09 13:34:38.32093+00
47f40157-d6fa-4c85-966c-526ca611316e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "da50b390-228d-459a-a268-76abd0f31e0e"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3b7b7040-8851-4651-9b39-bb41f8af71de"}	{"payment_id": "443a9de5-1ced-4241-8848-12859f87293a", "receipt_no": "MKB-2026-O2-0219"}	2026-11-09 13:43:20.747268+00
614144f9-e0f9-4647-ba0d-19c28369c204	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "3dc56837-87d2-4a64-a013-9748aa1ff99c"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3b7b7040-8851-4651-9b39-bb41f8af71de"}	{"payment_id": "98614ccf-2b85-4d89-a3d7-85735976028d", "receipt_no": "MKB-2026-O2-0220"}	2026-11-09 13:44:14.958885+00
b89d89b7-6339-422d-9562-d62d8268dddb	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "8406a82f-dced-49eb-8b47-c86c948a32fb"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3b7b7040-8851-4651-9b39-bb41f8af71de"}	{"payment_id": "c76f9b7d-a698-421d-8089-3d03e03ef6bb", "receipt_no": "MKB-2026-O2-0221"}	2026-11-09 13:44:25.533227+00
61271d98-dc9e-4f42-b1f8-a5a94bed2492	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 22500, "installment_id": "6779b81e-980b-48af-9ed7-1d3fc90d4bed"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "43d820cf-eece-4c4b-9ce7-82e308231cb9"}	{"payment_id": "e508b00a-31df-4e0a-9261-ecfc307a62d6", "receipt_no": "MKB-2026-O2-0222"}	2026-11-12 08:45:07.202569+00
a79c56c0-fdfc-4330-af4e-60cb01f710a7	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 16100, "installment_id": "ad3b7765-0546-4aa7-a05a-4e55ac933d16"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "b0f5b645-a7aa-491f-a5d2-8747f62d16a6"}	{"payment_id": "2506fcd1-aaac-4e51-a779-16cc616c42f9", "receipt_no": "MKB-2026-O2-0223"}	2026-11-12 10:06:45.906435+00
88b61804-271d-4b8f-a954-53f54098fbc8	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 18620, "installment_id": "bd936c1d-937d-4141-aa97-a7ce9a6dc834"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45"}	{"payment_id": "60d37337-b418-4c2f-a793-c0540e461b83", "receipt_no": "MKB-2026-O1-0229"}	2026-11-12 10:08:56.059441+00
9e31c402-bde7-4bc8-8161-0ffc2f17aa8a	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "SULTAN YEDEKÇİ", "p_lines": [{"amount": 10000, "installment_id": "2552afbf-f34c-4704-be6a-64a631af58de"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 10000, "installment_id": "2552afbf-f34c-4704-be6a-64a631af58de"}, {"amount": 15625, "installment_id": "3540d933-482e-4ef8-8b4b-b378a75474c7"}, {"amount": 15625, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}, {"amount": 15625, "installment_id": "02f57c35-58fc-4c5d-b25c-26c7caca64f3"}, {"amount": 15625, "installment_id": "793b3ae2-e23e-4d39-87f3-b24ab36a09a1"}, {"amount": 15625, "installment_id": "7da84b38-e601-4eb3-ab99-e254f1e21e3a"}, {"amount": 15625, "installment_id": "54ae4cea-f9c1-481c-a1a0-4f0504dfae16"}, {"amount": 15625, "installment_id": "b8bf99c6-d835-4ca7-9aca-c1bf1986abe6"}, {"amount": 15625, "installment_id": "299fa74b-b9cc-4e65-8b1e-071afb769c7d"}], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "9205ce32-3c59-454a-8943-809439b6dc58", "receipt_no": "MKB-2026-O1-0230"}	2026-11-12 11:14:49.412475+00
0f3f835d-7fbc-440d-980b-b9cb7eb42b04	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "8c076735-0e5e-4bdb-97a7-114078219d02"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "16f83d50-1deb-4f6a-b995-31d14cafcf20"}	{"payment_id": "bbe05135-ec20-46f0-b9ae-ae95552729a7", "receipt_no": "MKB-2026-O1-0231"}	2026-11-12 11:15:54.70182+00
1c78a814-0c19-461d-8d00-193b5474f32d	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "360e89d9-aa15-407f-929d-8a16a71d42c8"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7f975213-9adf-433d-bf98-abbebf3ce387"}	{"payment_id": "08278747-7341-4602-8530-43326c847829", "receipt_no": "MKB-2026-O1-0232"}	2026-11-12 11:17:03.125146+00
2be81b1b-d493-4c03-88f3-a487af7564c6	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "e44494b7-c442-4367-a6f2-e958d6668944"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cce1587f-e4f2-46c7-830b-d96adcd23564"}	{"payment_id": "751faa87-cdca-4373-8ad0-c3cbdd85e94d", "receipt_no": "MKB-2026-O1-0233"}	2026-11-12 11:17:53.216378+00
bc081b11-66a7-468b-a078-8f5acf439bfc	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 20500, "installment_id": "016a4b1b-51a0-49ef-905e-578429d0daab"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c327611a-8bd5-432d-9257-51ec9d20df20"}	{"payment_id": "f3cc3307-f998-498d-8b5e-ad82db8a4748", "receipt_no": "MKB-2026-O1-0234"}	2026-11-12 14:44:39.542471+00
9e03c19c-6884-4188-9fa4-9f7d84299249	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 6888, "installment_id": "9cf1bdcb-f687-4710-b543-eecf532c08c3"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "b0f5b645-a7aa-491f-a5d2-8747f62d16a6"}	{"payment_id": "22adcb18-3fbf-4cbe-92ad-6292f8ebbfae", "receipt_no": "MKB-2026-O2-0224"}	2026-11-12 14:46:21.281202+00
876d7a6a-d64c-4ce3-b5c7-8a9538567cfa	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 21000, "installment_id": "0008c0da-45f6-48c9-b924-76a8d23c785a"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "53436d14-e337-463e-af78-280914b287f5"}	{"payment_id": "ce2849a7-c43b-463f-b00d-c2c241f97b9f", "receipt_no": "MKB-2026-O2-0225"}	2026-11-12 14:46:54.259195+00
56c9ad9b-93f3-4874-872d-5d4bc6cd53a9	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 20000, "installment_id": "9fc7bc2e-82a7-42de-a144-ddb3161d9356"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "f9757803-cf60-4b40-9251-eae885b4c80f"}	{"payment_id": "47818927-0492-4cd8-9a37-14d587941230", "receipt_no": "MKB-2026-O2-0226"}	2026-11-12 14:47:22.522122+00
5600e51a-bc77-4dc8-9642-11e5cdc4e850	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 21000, "installment_id": "d2bf5ea6-53a1-46db-b215-ac660eba5991"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "dcd36606-a3b5-4594-a400-29c42e93355a"}	{"payment_id": "8d9a42f2-bb6d-41fd-b5eb-e2fc33ab78b7", "receipt_no": "MKB-2026-O2-0227"}	2026-11-12 14:47:50.877837+00
becb5864-eb86-40e6-b069-c636222ec67e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 9443, "installment_id": "6db0a0c8-9451-4aba-8e83-87c9443a6b77"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "7568dfe1-b7fa-417a-8211-8c875cf61d95"}	{"payment_id": "59ff2805-5fb3-407d-80f8-bcf6d6d68185", "receipt_no": "MKB-2026-O2-0228"}	2026-11-12 14:48:22.408466+00
1693b6b2-2505-41b8-8913-a22768cf8707	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 21000, "installment_id": "9c57684f-fde2-4391-859e-ac6607020c9b"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0"}	{"payment_id": "45424af0-b9c4-4ff1-8be6-3dee447be4ce", "receipt_no": "MKB-2026-O2-0229"}	2026-11-12 14:48:47.002907+00
1f53e3fa-94c2-4ffe-996f-94a9c3adf10a	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİM POS", "p_lines": [{"amount": 5880, "installment_id": "e2f9e660-ac42-4e37-a4a5-c33fe2962998"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "8386b698-7fde-4f9b-91e5-f02329fb5b6f"}	{"payment_id": "45010639-5560-46a8-bbdd-1afe712b1d68", "receipt_no": "MKB-2026-O1-0235"}	2026-11-12 15:08:02.737346+00
76acc5a6-b9c4-49f4-9ad1-c355f6cb2deb	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "9b86a761-b585-438a-a3d3-e45b0ad14715"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "8386b698-7fde-4f9b-91e5-f02329fb5b6f"}	{"payment_id": "07d3a644-27be-4e90-af47-9efb8c82d7a7", "receipt_no": "MKB-2026-O1-0236"}	2026-11-12 15:08:16.63481+00
97c2f04d-64d1-4fa6-8a34-fb292731663b	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "1da279ce-7f84-4254-b3b1-5286eca3db29"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "8386b698-7fde-4f9b-91e5-f02329fb5b6f"}	{"payment_id": "c6dff0ca-f05e-49e8-a22f-fc5bc44a52ea", "receipt_no": "MKB-2026-O1-0237"}	2026-11-12 15:08:22.85005+00
1bcd88cc-8ab1-4590-ac48-477932ad00a6	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 14350, "installment_id": "b2791487-ffe1-4241-846a-3b71bc128f9b"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "8386b698-7fde-4f9b-91e5-f02329fb5b6f"}	{"payment_id": "4b9c99ee-14eb-4292-ae48-c6e84e4b5e0c", "receipt_no": "MKB-2026-O1-0238"}	2026-11-12 15:09:01.601281+00
45b9ed7c-db93-40af-ab6a-2694f8a3d482	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "6900", "p_lines": [{"amount": 6900, "installment_id": "4eb89db6-a215-487f-beae-46cf802f630e"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "fda0d310-9183-4c6c-904d-ff5bba6793fc"}	{"payment_id": "ceb0060a-7b38-42d9-add1-2b39584baab3", "receipt_no": "MKB-2026-O2-0230"}	2026-11-13 09:23:12.368336+00
ba4551cd-3e29-4b49-a443-577a923d33ef	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 16500, "installment_id": "621baa24-e8a4-4466-a724-b1126336c6bc"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 17834, "installment_id": "3b17a11e-45fd-4a5d-abc8-753fe482e052"}, {"amount": 16334, "installment_id": "fcda0618-2511-43f1-9340-d4f19c11fc60"}, {"amount": 16334, "installment_id": "77103486-7fc8-4873-b349-35c6b538d9a3"}, {"amount": 16333, "installment_id": "b9515a20-626f-4f8b-8e11-acea9a37c2aa"}, {"amount": 16333, "installment_id": "d6a4fe89-3c87-4e2d-a2c8-390194ed4b20"}, {"amount": 16333, "installment_id": "c1df9c66-e40b-4996-a9d9-fe513e6f4e12"}, {"amount": 16333, "installment_id": "d0f012fc-952e-4403-8024-512f49feed58"}, {"amount": 16333, "installment_id": "988fc31d-b8c0-4360-b48e-4c903f26c426"}, {"amount": 16333, "installment_id": "814d941b-5745-4952-b588-06e804647fc5"}], "p_student_id": "950fb397-6018-4373-9f43-6c028e8323a8"}	{"payment_id": "ea2429cb-e498-4c16-9c8c-5131a8f348d0", "receipt_no": "MKB-2026-O2-0231"}	2026-11-13 09:36:52.915783+00
3993c0c6-7de0-4efd-bb03-1074c6e38df2	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21500, "installment_id": "2283a580-d7b3-4a0f-aa55-2c0d1b6de254"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "950fb397-6018-4373-9f43-6c028e8323a8"}	{"payment_id": "1311ffe8-14d8-41f6-a6cb-f86ce81a588f", "receipt_no": "MKB-2026-O2-0232"}	2026-11-13 09:37:23.311181+00
b19fd4c8-1226-4a1c-8b7b-87234ab6569e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "7d2abbca-0174-4840-9648-39279891a523"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 19487, "installment_id": "8fa59d5d-1215-4fc0-a249-70e25c11dbf2"}, {"amount": 19487, "installment_id": "f1b90bb9-51cc-4613-a23f-39610a6a2647"}, {"amount": 19487, "installment_id": "5a0814e7-fd5f-4305-a701-5e7d14e1ded0"}, {"amount": 19486, "installment_id": "61540e7f-d5d9-44c7-bd1c-9347dae51d2f"}, {"amount": 19486, "installment_id": "0c7ccbb0-8826-423c-a32d-86f061458828"}, {"amount": 19486, "installment_id": "6567e226-e687-4146-9343-b6f18fcd9ef1"}, {"amount": 19486, "installment_id": "75caa9dd-f24d-4755-a0c2-b27259fba037"}], "p_student_id": "96a43f71-3c0b-45d8-a9ae-4b1e897b40cd"}	{"payment_id": "bdbb1a43-93fc-4d4e-9b5d-00775412fb6d", "receipt_no": "MKB-2026-O1-0239"}	2026-11-13 09:49:02.030819+00
a5db1cb1-d464-4e6d-b1d2-baedad656631	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "48d3fa3f-5dbf-4907-a30d-d864fabb81e2"}], "p_method": "Nakit", "p_rebalance": [{"amount": 19139, "installment_id": "e88c70c1-2987-4105-9dfa-504aa7f74088"}, {"amount": 19139, "installment_id": "9a54ddf5-0818-4cbf-9a07-03b566b6fdbe"}, {"amount": 19139, "installment_id": "8fa59d5d-1215-4fc0-a249-70e25c11dbf2"}, {"amount": 19139, "installment_id": "f1b90bb9-51cc-4613-a23f-39610a6a2647"}, {"amount": 19139, "installment_id": "5a0814e7-fd5f-4305-a701-5e7d14e1ded0"}, {"amount": 19139, "installment_id": "61540e7f-d5d9-44c7-bd1c-9347dae51d2f"}, {"amount": 19139, "installment_id": "0c7ccbb0-8826-423c-a32d-86f061458828"}, {"amount": 19139, "installment_id": "6567e226-e687-4146-9343-b6f18fcd9ef1"}, {"amount": 19138, "installment_id": "75caa9dd-f24d-4755-a0c2-b27259fba037"}], "p_student_id": "96a43f71-3c0b-45d8-a9ae-4b1e897b40cd"}	{"payment_id": "5199fce2-29b6-450c-93c0-3d23193a747d", "receipt_no": "MKB-2026-O1-0240"}	2026-11-13 09:49:09.157439+00
382a9f91-5965-4d9d-8fd0-30a440d2d170	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "48d3fa3f-5dbf-4907-a30d-d864fabb81e2"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 18948, "installment_id": "e88c70c1-2987-4105-9dfa-504aa7f74088"}, {"amount": 18948, "installment_id": "9a54ddf5-0818-4cbf-9a07-03b566b6fdbe"}, {"amount": 18948, "installment_id": "7d2abbca-0174-4840-9648-39279891a523"}, {"amount": 18948, "installment_id": "8fa59d5d-1215-4fc0-a249-70e25c11dbf2"}, {"amount": 18948, "installment_id": "f1b90bb9-51cc-4613-a23f-39610a6a2647"}, {"amount": 18947, "installment_id": "5a0814e7-fd5f-4305-a701-5e7d14e1ded0"}, {"amount": 18947, "installment_id": "61540e7f-d5d9-44c7-bd1c-9347dae51d2f"}, {"amount": 18947, "installment_id": "0c7ccbb0-8826-423c-a32d-86f061458828"}, {"amount": 18947, "installment_id": "6567e226-e687-4146-9343-b6f18fcd9ef1"}, {"amount": 18947, "installment_id": "75caa9dd-f24d-4755-a0c2-b27259fba037"}], "p_student_id": "96a43f71-3c0b-45d8-a9ae-4b1e897b40cd"}	{"payment_id": "031d1fea-6849-4c59-80d4-98e15e0af94f", "receipt_no": "MKB-2026-O1-0241"}	2026-11-13 09:50:06.087262+00
b7ee8a94-aca9-4343-ab6c-b359d35e443e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "e88c70c1-2987-4105-9dfa-504aa7f74088"}], "p_method": "Nakit", "p_rebalance": [{"amount": 17225, "installment_id": "e88c70c1-2987-4105-9dfa-504aa7f74088"}, {"amount": 19139, "installment_id": "9a54ddf5-0818-4cbf-9a07-03b566b6fdbe"}, {"amount": 19139, "installment_id": "7d2abbca-0174-4840-9648-39279891a523"}, {"amount": 19139, "installment_id": "8fa59d5d-1215-4fc0-a249-70e25c11dbf2"}, {"amount": 19139, "installment_id": "f1b90bb9-51cc-4613-a23f-39610a6a2647"}, {"amount": 19139, "installment_id": "5a0814e7-fd5f-4305-a701-5e7d14e1ded0"}, {"amount": 19139, "installment_id": "61540e7f-d5d9-44c7-bd1c-9347dae51d2f"}, {"amount": 19139, "installment_id": "0c7ccbb0-8826-423c-a32d-86f061458828"}, {"amount": 19139, "installment_id": "6567e226-e687-4146-9343-b6f18fcd9ef1"}, {"amount": 19138, "installment_id": "75caa9dd-f24d-4755-a0c2-b27259fba037"}], "p_student_id": "96a43f71-3c0b-45d8-a9ae-4b1e897b40cd"}	{"payment_id": "78e4b510-c324-41be-962c-169543f70486", "receipt_no": "MKB-2026-O1-0242"}	2026-11-13 09:50:17.509877+00
d002f1aa-48de-4ddc-b231-a6b876459de9	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "9a54ddf5-0818-4cbf-9a07-03b566b6fdbe"}], "p_method": "Nakit", "p_rebalance": [{"amount": 18620, "installment_id": "9a54ddf5-0818-4cbf-9a07-03b566b6fdbe"}, {"amount": 19204, "installment_id": "7d2abbca-0174-4840-9648-39279891a523"}, {"amount": 19204, "installment_id": "8fa59d5d-1215-4fc0-a249-70e25c11dbf2"}, {"amount": 19204, "installment_id": "f1b90bb9-51cc-4613-a23f-39610a6a2647"}, {"amount": 19204, "installment_id": "5a0814e7-fd5f-4305-a701-5e7d14e1ded0"}, {"amount": 19204, "installment_id": "61540e7f-d5d9-44c7-bd1c-9347dae51d2f"}, {"amount": 19204, "installment_id": "0c7ccbb0-8826-423c-a32d-86f061458828"}, {"amount": 19203, "installment_id": "6567e226-e687-4146-9343-b6f18fcd9ef1"}, {"amount": 19203, "installment_id": "75caa9dd-f24d-4755-a0c2-b27259fba037"}], "p_student_id": "96a43f71-3c0b-45d8-a9ae-4b1e897b40cd"}	{"payment_id": "c6f63cb4-abcb-45af-bf9d-5538f57572b8", "receipt_no": "MKB-2026-O1-0243"}	2026-11-13 09:50:29.250113+00
0b7580fe-42be-40de-94ce-f5798a090124	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6100, "installment_id": "920b123a-ce21-48ba-9301-73b3ff196865"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "eca14bfd-cfda-455d-9b2d-d663a18bc4ff"}	{"payment_id": "3f453fef-5dec-42f3-9224-9ae5af2eecde", "receipt_no": "MKB-2026-O2-0269"}	2026-11-20 15:23:28.595948+00
e89eb020-0a2a-48a5-8b1a-25f81d44326a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6888, "installment_id": "91eaacd0-94b9-41de-b5c4-776fcfa5e979"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "eca14bfd-cfda-455d-9b2d-d663a18bc4ff"}	{"payment_id": "43670640-114f-4eaf-b473-9e4007493922", "receipt_no": "MKB-2026-O2-0270"}	2026-11-20 15:23:45.140866+00
caa4bf5e-4f45-4442-8d2f-4e8493f6e81f	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6888, "installment_id": "2312efdf-c7df-44ee-8b95-5ba09f20346c"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "eca14bfd-cfda-455d-9b2d-d663a18bc4ff"}	{"payment_id": "fd0266a5-044b-476c-b3c4-d04ee5cf539d", "receipt_no": "MKB-2026-O2-0271"}	2026-11-20 15:23:59.232212+00
879e4144-8f31-4428-98bc-9d76e00e3d41	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ziraat", "p_lines": [{"amount": 22500, "installment_id": "f0b16bf7-518e-48eb-aebb-101cc14382fd"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "6f17f66d-e63e-48d8-97ef-5ff88fa376f5"}	{"payment_id": "d6a05561-cdf0-4192-adb0-33b94802b3f8", "receipt_no": "MKB-2026-O2-0321"}	2026-12-11 15:48:22.73412+00
2bbdb5f2-f1a0-4c36-8bcd-1e797594dd23	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 8, "installment_id": "28d85fe7-9adf-4408-aa51-f4a0798e215d"}], "p_method": "Kredi kartı", "p_rebalance": [{"amount": 6888, "installment_id": "b163ce10-e22f-48c0-80e0-2bf87c403cc5"}, {"amount": 6888, "installment_id": "f48c22a3-b8a9-48bc-85ac-ea7c4d6ebd0e"}, {"amount": 6888, "installment_id": "ef7d541d-8ec8-4351-98f3-d71b5f39429b"}, {"amount": 6888, "installment_id": "be861667-268c-483a-9a97-9f3b3a907d19"}, {"amount": 6888, "installment_id": "302de1c4-f51b-4551-999c-7a1b55e0c087"}, {"amount": 6888, "installment_id": "0bb65cea-acdc-4971-a56d-83c5c781bb65"}, {"amount": 6888, "installment_id": "631713ee-131f-4d91-9a30-3cbfeecf859a"}], "p_student_id": "b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48"}	{"payment_id": "9453d9b2-683a-453d-ab29-96cf416a7447", "receipt_no": "MKB-2026-O2-0322"}	2026-12-11 15:52:53.021421+00
81fa0c10-7093-4728-8af8-c9bcc0320192	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 17225, "installment_id": "7d2abbca-0174-4840-9648-39279891a523"}], "p_method": "Nakit", "p_rebalance": [{"amount": 17225, "installment_id": "7d2abbca-0174-4840-9648-39279891a523"}, {"amount": 19487, "installment_id": "8fa59d5d-1215-4fc0-a249-70e25c11dbf2"}, {"amount": 19487, "installment_id": "f1b90bb9-51cc-4613-a23f-39610a6a2647"}, {"amount": 19487, "installment_id": "5a0814e7-fd5f-4305-a701-5e7d14e1ded0"}, {"amount": 19486, "installment_id": "61540e7f-d5d9-44c7-bd1c-9347dae51d2f"}, {"amount": 19486, "installment_id": "0c7ccbb0-8826-423c-a32d-86f061458828"}, {"amount": 19486, "installment_id": "6567e226-e687-4146-9343-b6f18fcd9ef1"}, {"amount": 19486, "installment_id": "75caa9dd-f24d-4755-a0c2-b27259fba037"}], "p_student_id": "96a43f71-3c0b-45d8-a9ae-4b1e897b40cd"}	{"payment_id": "a46cccf1-0221-4fc7-9f36-5b733eccba44", "receipt_no": "MKB-2026-O1-0244"}	2026-11-13 09:50:44.575107+00
cd79fa78-3c15-4efc-9621-f2c4fb9c3679	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "8fa59d5d-1215-4fc0-a249-70e25c11dbf2"}], "p_method": "Nakit", "p_rebalance": [{"amount": 18620, "installment_id": "8fa59d5d-1215-4fc0-a249-70e25c11dbf2"}, {"amount": 19631, "installment_id": "f1b90bb9-51cc-4613-a23f-39610a6a2647"}, {"amount": 19631, "installment_id": "5a0814e7-fd5f-4305-a701-5e7d14e1ded0"}, {"amount": 19631, "installment_id": "61540e7f-d5d9-44c7-bd1c-9347dae51d2f"}, {"amount": 19631, "installment_id": "0c7ccbb0-8826-423c-a32d-86f061458828"}, {"amount": 19631, "installment_id": "6567e226-e687-4146-9343-b6f18fcd9ef1"}, {"amount": 19630, "installment_id": "75caa9dd-f24d-4755-a0c2-b27259fba037"}], "p_student_id": "96a43f71-3c0b-45d8-a9ae-4b1e897b40cd"}	{"payment_id": "3361c66d-9d54-444c-8029-5a2bb21c0b62", "receipt_no": "MKB-2026-O1-0245"}	2026-11-13 09:50:57.012317+00
4f771a4f-2bd7-4725-8dc5-2103586006d0	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21500, "installment_id": "2283a580-d7b3-4a0f-aa55-2c0d1b6de254"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "950fb397-6018-4373-9f43-6c028e8323a8"}	{"payment_id": "ae1f3fff-2b53-47d0-a024-446c7bdc0019", "receipt_no": "MKB-2026-O2-0233"}	2026-11-13 10:41:45.498395+00
7ef8e2e0-8a88-4bc9-8711-44a41d443d65	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "fcda0618-2511-43f1-9340-d4f19c11fc60"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 18250, "installment_id": "77103486-7fc8-4873-b349-35c6b538d9a3"}, {"amount": 18250, "installment_id": "b9515a20-626f-4f8b-8e11-acea9a37c2aa"}, {"amount": 18250, "installment_id": "d6a4fe89-3c87-4e2d-a2c8-390194ed4b20"}, {"amount": 18250, "installment_id": "c1df9c66-e40b-4996-a9d9-fe513e6f4e12"}, {"amount": 18250, "installment_id": "d0f012fc-952e-4403-8024-512f49feed58"}, {"amount": 18250, "installment_id": "988fc31d-b8c0-4360-b48e-4c903f26c426"}], "p_student_id": "950fb397-6018-4373-9f43-6c028e8323a8"}	{"payment_id": "05c2d8a7-f3ff-4877-ab3c-af8a84d8f832", "receipt_no": "MKB-2026-O2-0234"}	2026-11-13 10:41:53.932928+00
22087c89-f044-408b-b9bf-5a03dbeb1bba	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 16500, "installment_id": "621baa24-e8a4-4466-a724-b1126336c6bc"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 18215, "installment_id": "3b17a11e-45fd-4a5d-abc8-753fe482e052"}, {"amount": 18215, "installment_id": "77103486-7fc8-4873-b349-35c6b538d9a3"}, {"amount": 18214, "installment_id": "b9515a20-626f-4f8b-8e11-acea9a37c2aa"}, {"amount": 18214, "installment_id": "d6a4fe89-3c87-4e2d-a2c8-390194ed4b20"}, {"amount": 18214, "installment_id": "c1df9c66-e40b-4996-a9d9-fe513e6f4e12"}, {"amount": 18214, "installment_id": "d0f012fc-952e-4403-8024-512f49feed58"}, {"amount": 18214, "installment_id": "988fc31d-b8c0-4360-b48e-4c903f26c426"}], "p_student_id": "950fb397-6018-4373-9f43-6c028e8323a8"}	{"payment_id": "2b721bc9-14fb-4e0d-9ec4-6944ba760a65", "receipt_no": "MKB-2026-O2-0235"}	2026-11-13 10:42:01.599935+00
62ff640f-4c80-4f16-90ca-d18a965fee8a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 18215, "installment_id": "3b17a11e-45fd-4a5d-abc8-753fe482e052"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "950fb397-6018-4373-9f43-6c028e8323a8"}	{"payment_id": "fa4fdc7c-2176-49ab-b538-c82797b9814c", "receipt_no": "MKB-2026-O2-0236"}	2026-11-13 10:42:09.464704+00
a6325c13-3bf4-44c5-8714-9efa1eaa877a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "77103486-7fc8-4873-b349-35c6b538d9a3"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 17700, "installment_id": "b9515a20-626f-4f8b-8e11-acea9a37c2aa"}, {"amount": 17700, "installment_id": "d6a4fe89-3c87-4e2d-a2c8-390194ed4b20"}, {"amount": 17700, "installment_id": "c1df9c66-e40b-4996-a9d9-fe513e6f4e12"}, {"amount": 17700, "installment_id": "d0f012fc-952e-4403-8024-512f49feed58"}, {"amount": 17700, "installment_id": "988fc31d-b8c0-4360-b48e-4c903f26c426"}], "p_student_id": "950fb397-6018-4373-9f43-6c028e8323a8"}	{"payment_id": "a1ed44dd-51c5-4e28-87fd-9235929eb027", "receipt_no": "MKB-2026-O2-0238"}	2026-11-13 10:43:32.341597+00
528a2c56-46d7-4dc0-9300-95d40d35f13f	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 3500, "installment_id": "b9515a20-626f-4f8b-8e11-acea9a37c2aa"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 3500, "installment_id": "b9515a20-626f-4f8b-8e11-acea9a37c2aa"}, {"amount": 21250, "installment_id": "d6a4fe89-3c87-4e2d-a2c8-390194ed4b20"}, {"amount": 21250, "installment_id": "c1df9c66-e40b-4996-a9d9-fe513e6f4e12"}, {"amount": 21250, "installment_id": "d0f012fc-952e-4403-8024-512f49feed58"}, {"amount": 21250, "installment_id": "988fc31d-b8c0-4360-b48e-4c903f26c426"}], "p_student_id": "950fb397-6018-4373-9f43-6c028e8323a8"}	{"payment_id": "be8fe679-a40e-42a0-a8b2-2cdc418a6d90", "receipt_no": "MKB-2026-O2-0239"}	2026-11-13 10:44:17.144922+00
6bd6f0fd-3906-40a3-ab2d-66c45a325586	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 1500, "installment_id": "2283a580-d7b3-4a0f-aa55-2c0d1b6de254"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "950fb397-6018-4373-9f43-6c028e8323a8"}	{"payment_id": "796e9080-5c60-43e0-bcd9-81c5f1d45f5f", "receipt_no": "MKB-2026-O2-0241"}	2026-11-13 10:52:28.683965+00
dee1325c-55a9-41a3-92d2-dd31e7b8ca62	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "8e6a7b1a-9335-471c-985e-1e1470bbbac3"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cf4f02ea-55a2-432a-abd4-7a2f57858300"}	{"payment_id": "88e863ff-3553-4b58-bace-adc59a331787", "receipt_no": "MKB-2026-O2-0242"}	2026-11-13 11:08:46.962462+00
20dd0671-b2de-4c54-a93f-aea8fb3fc404	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "cb0e8599-efb9-40bb-a723-471bf001b96c"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cf4f02ea-55a2-432a-abd4-7a2f57858300"}	{"payment_id": "d65d01ba-ef7e-4ed8-8325-be7ac252d121", "receipt_no": "MKB-2026-O2-0243"}	2026-11-13 11:08:55.726824+00
e34df5af-28ec-4e0c-93ec-0ad376e36b78	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 16500, "installment_id": "faff97ff-1328-4746-b23f-00c6fd132fd7"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 20625, "installment_id": "2ca22936-e4f7-42d0-a797-207ebb10bac8"}, {"amount": 20625, "installment_id": "668d9abf-5dcd-499a-858b-01639ba13df7"}, {"amount": 20625, "installment_id": "fe60671b-dab8-42f3-83e8-97dc4f9475c9"}, {"amount": 20625, "installment_id": "a50205c9-2263-4048-bfc1-42c5bb3e6219"}, {"amount": 20625, "installment_id": "cc91b4ce-4d22-4d5b-8384-104d76edbb3d"}, {"amount": 20625, "installment_id": "8cb8ec2d-65c1-4b70-ae8d-7b1bd4ced77d"}, {"amount": 20625, "installment_id": "e117d19e-5fd3-41d3-8b9e-f18ac674f64a"}, {"amount": 20625, "installment_id": "c6e75b8c-5c42-4734-a803-e0fb1277bc06"}], "p_student_id": "cf4f02ea-55a2-432a-abd4-7a2f57858300"}	{"payment_id": "34c31409-2878-4464-8b9a-c1ffe50c4d81", "receipt_no": "MKB-2026-O2-0244"}	2026-11-13 11:09:01.784772+00
13f8edda-d643-484a-8cc4-c60c4f281d92	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20625, "installment_id": "2ca22936-e4f7-42d0-a797-207ebb10bac8"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cf4f02ea-55a2-432a-abd4-7a2f57858300"}	{"payment_id": "2f5e628d-6358-4f8c-aec7-0b85fdb74931", "receipt_no": "MKB-2026-O2-0245"}	2026-11-13 11:09:07.277168+00
7086317a-efaa-40de-8b77-2fa83912dbbf	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20625, "installment_id": "668d9abf-5dcd-499a-858b-01639ba13df7"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cf4f02ea-55a2-432a-abd4-7a2f57858300"}	{"payment_id": "c47f0a03-700a-4a24-b125-f23657f21537", "receipt_no": "MKB-2026-O2-0246"}	2026-11-13 11:09:12.974471+00
c9461621-b405-4b1b-8a43-cfd970de4ae7	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 18000, "installment_id": "2ca22936-e4f7-42d0-a797-207ebb10bac8"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cf4f02ea-55a2-432a-abd4-7a2f57858300"}	{"payment_id": "242e93a5-b52c-43c4-ae3a-9a86d0a743d8", "receipt_no": "MKB-2026-O2-0247"}	2026-11-13 11:10:21.168974+00
984a5bbb-30a1-433d-86b0-af23722526ae	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "668d9abf-5dcd-499a-858b-01639ba13df7"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "cf4f02ea-55a2-432a-abd4-7a2f57858300"}	{"payment_id": "d39fc500-e649-4961-8dbe-1957574b9adc", "receipt_no": "MKB-2026-O2-0248"}	2026-11-13 11:10:39.816249+00
6fc4e130-9feb-400b-b98f-de2e6f00566e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "fe60671b-dab8-42f3-83e8-97dc4f9475c9"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "cf4f02ea-55a2-432a-abd4-7a2f57858300"}	{"payment_id": "6405ee66-b80c-4875-bc9b-9515df995212", "receipt_no": "MKB-2026-O2-0249"}	2026-11-13 11:10:49.808929+00
9538fbbc-4202-4bfe-9856-ab1e0aa1d9c7	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 2000, "installment_id": "fe60671b-dab8-42f3-83e8-97dc4f9475c9"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 2000, "installment_id": "fe60671b-dab8-42f3-83e8-97dc4f9475c9"}, {"amount": 24800, "installment_id": "a50205c9-2263-4048-bfc1-42c5bb3e6219"}, {"amount": 24800, "installment_id": "cc91b4ce-4d22-4d5b-8384-104d76edbb3d"}, {"amount": 24800, "installment_id": "8cb8ec2d-65c1-4b70-ae8d-7b1bd4ced77d"}, {"amount": 24800, "installment_id": "e117d19e-5fd3-41d3-8b9e-f18ac674f64a"}, {"amount": 24800, "installment_id": "c6e75b8c-5c42-4734-a803-e0fb1277bc06"}], "p_student_id": "cf4f02ea-55a2-432a-abd4-7a2f57858300"}	{"payment_id": "dab3c40a-c69e-485c-93ff-652beb7c476f", "receipt_no": "MKB-2026-O2-0250"}	2026-11-13 11:16:15.327279+00
38a1a44d-96a9-412e-a09c-30c8f404c478	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "8fa59d5d-1215-4fc0-a249-70e25c11dbf2"}], "p_method": "Nakit", "p_rebalance": [{"amount": 19631, "installment_id": "f1b90bb9-51cc-4613-a23f-39610a6a2647"}, {"amount": 19631, "installment_id": "5a0814e7-fd5f-4305-a701-5e7d14e1ded0"}, {"amount": 19631, "installment_id": "61540e7f-d5d9-44c7-bd1c-9347dae51d2f"}, {"amount": 19631, "installment_id": "0c7ccbb0-8826-423c-a32d-86f061458828"}, {"amount": 19631, "installment_id": "6567e226-e687-4146-9343-b6f18fcd9ef1"}, {"amount": 19630, "installment_id": "75caa9dd-f24d-4755-a0c2-b27259fba037"}], "p_student_id": "96a43f71-3c0b-45d8-a9ae-4b1e897b40cd"}	{"payment_id": "496e426e-c339-4077-814d-6d8ae42f4c58", "receipt_no": "MKB-2026-O1-0250"}	2026-11-13 11:18:48.312523+00
d8e239c2-849b-44b1-b431-f54a0e200414	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "66dd1e8f-7ae1-40a0-b2ce-978ebd0b1d6d"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cce1587f-e4f2-46c7-830b-d96adcd23564"}	{"payment_id": "612f2b9d-df37-410f-980b-48bfc381b2c9", "receipt_no": "MKB-2026-O1-0251"}	2026-11-13 11:43:53.127061+00
93f2185d-099e-4e3a-9218-bd9c585b2527	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "5e592a4e-164e-4a19-99bb-a2917cd756e3"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7f975213-9adf-433d-bf98-abbebf3ce387"}	{"payment_id": "9a40f589-ec24-4a69-a73a-a0232594703c", "receipt_no": "MKB-2026-O1-0252"}	2026-11-13 11:46:36.785887+00
4f707057-215d-4af2-a374-518edb2aa145	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "de05d136-edd7-492b-ace5-53dd5ed50e90"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "d94575ea-bb76-4d22-aedd-947b0bdc2ee0"}	{"payment_id": "83aef3a3-a2b9-4c6e-96a1-c0847fa542e1", "receipt_no": "MKB-2026-O2-0251"}	2026-11-18 09:05:04.033481+00
6a2d4dbd-709c-47ae-b8a1-2fed425b70f9	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 10000, "installment_id": "d2340468-504a-4933-a4b9-085b33953716"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "d94575ea-bb76-4d22-aedd-947b0bdc2ee0"}	{"payment_id": "75cd0b43-22a8-4846-bc92-c1c37741d9a4", "receipt_no": "MKB-2026-O2-0252"}	2026-11-18 09:06:47.436814+00
cd48bd13-e77c-4b98-99a9-78e820cc4073	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 3000, "installment_id": "d9dc3665-933a-4bd4-8867-c4903e2ae38a"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 3000, "installment_id": "d9dc3665-933a-4bd4-8867-c4903e2ae38a"}, {"amount": 22834, "installment_id": "676fe6d1-104b-4cb4-b7bc-80b9b88793f0"}, {"amount": 22834, "installment_id": "7bbb37b0-f922-408a-b6a8-e622a0214387"}, {"amount": 22833, "installment_id": "b76d838e-ef01-43d4-ba7f-252a2966e1be"}, {"amount": 22833, "installment_id": "30974636-3bb4-449b-80bc-157ee282d875"}, {"amount": 22833, "installment_id": "1643d269-b154-4611-bfc2-e9a7e720dea4"}, {"amount": 22833, "installment_id": "040a7a2c-9ce5-44a1-89fe-f052bda862a1"}], "p_student_id": "d94575ea-bb76-4d22-aedd-947b0bdc2ee0"}	{"payment_id": "3b6e7802-e9dd-436c-9c24-a3d72d602ec3", "receipt_no": "MKB-2026-O2-0253"}	2026-11-18 09:07:40.6747+00
3bc93f10-d570-4311-b472-cb339c76d46b	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 14250, "installment_id": "70f7d26d-0e79-49c6-b8eb-499cdee0af7b"}], "p_method": "Nakit", "p_rebalance": [{"amount": 16028, "installment_id": "eac1440d-18dc-454d-89d0-2491fdd2cbdd"}, {"amount": 14028, "installment_id": "3b070c77-bf8a-48f8-82d8-8bc8eac81e34"}, {"amount": 14028, "installment_id": "39bd6c47-4d93-4bd5-92cd-c390b7a8c876"}, {"amount": 14028, "installment_id": "57b5845e-2bdc-426f-a459-8c528cca525b"}, {"amount": 14028, "installment_id": "c1c0cf81-1239-4514-8146-10db160b1272"}, {"amount": 14028, "installment_id": "ccedbcca-1b29-4e6a-99de-09c8a1f0d3ff"}, {"amount": 14028, "installment_id": "b7bb2870-3abe-4fff-8864-b12f0cdb36b5"}, {"amount": 14027, "installment_id": "470d6e04-a3b6-4a7d-9cc3-d8c9f391fb85"}, {"amount": 14027, "installment_id": "05f7b6a5-00cb-4d33-82b7-ffd84f7b3f41"}], "p_student_id": "690aee73-19b3-4249-90b3-178fb230d179"}	{"payment_id": "e9d5a63d-e6ee-48b0-983c-2ad4c78f959f", "receipt_no": "MKB-2026-O1-0253"}	2026-11-18 15:17:14.775923+00
be33674b-830d-4832-b983-6191a6090888	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "de1b8e6a-64a3-4c61-96d6-648a048eaadd"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c4356507-a24c-4476-8058-028f3be92f62"}	{"payment_id": "bd18832d-0b58-4afb-8ca6-2ca38904d8eb", "receipt_no": "MKB-2026-O1-0286"}	2026-12-02 09:50:43.034882+00
e34e8760-fbee-4e85-80ee-1bcc9cef5648	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "18310901-ae5e-4a7f-90e6-1840dbdb8e43"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "e954bdbb-68cf-4137-8cbf-48db1499b633"}	{"payment_id": "1dbedddf-0ade-4850-83e4-3bc50d066b09", "receipt_no": "MKB-2026-O1-0287"}	2026-12-02 09:52:58.508984+00
47dcb6a1-d027-44ee-a906-416ea940a934	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 7000, "installment_id": "ae834367-c01f-4c91-98ff-47fc560cb245"}], "p_method": "Nakit", "p_rebalance": [{"amount": 7000, "installment_id": "ae834367-c01f-4c91-98ff-47fc560cb245"}, {"amount": 6799, "installment_id": "fabd81e9-cfef-431a-bab0-f2d6fe976af0"}, {"amount": 6799, "installment_id": "bf59aff5-02c7-4682-a922-1314aea44442"}, {"amount": 6798, "installment_id": "5a9e627f-e128-4154-9b09-d1697295d279"}, {"amount": 6798, "installment_id": "a73c2f8d-1d51-43b7-bb64-36247795b320"}, {"amount": 6798, "installment_id": "e27d6715-5e7a-42db-ae12-91e703750595"}], "p_student_id": "3dd8b9e3-2ece-49f6-b479-6e57d05d45cc"}	{"payment_id": "45d7e8b2-1d8e-411d-9c98-7026c816873e", "receipt_no": "MKB-2026-O2-0297"}	2026-12-04 15:33:55.262079+00
935a1521-f6c9-466a-8df2-64e4a848dce0	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6888, "installment_id": "a2e77c5a-ed4e-487a-bae0-a2f6cb183f6d"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48"}	{"payment_id": "dbe3820c-f04f-4b38-8047-4405b10a1cee", "receipt_no": "MKB-2026-O2-0324"}	2026-12-11 15:53:51.83342+00
49be9fe9-36d7-4708-9509-0c004052b39d	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10480, "installment_id": "05e465a7-ac61-4e61-9d19-42b057e3e651"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "003a81d5-bd31-4912-9da9-ab566a1e9719"}	{"payment_id": "6c3a2248-3465-4bcf-8357-84a4f1709d5a", "receipt_no": "MKB-2026-O2-0329"}	2026-12-11 16:22:23.883555+00
d34f1cfd-5e72-4f45-b762-6f9ca5c188ad	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 750, "installment_id": "eac1440d-18dc-454d-89d0-2491fdd2cbdd"}], "p_method": "Nakit", "p_rebalance": [{"amount": 2750, "installment_id": "eac1440d-18dc-454d-89d0-2491fdd2cbdd"}, {"amount": 15688, "installment_id": "3b070c77-bf8a-48f8-82d8-8bc8eac81e34"}, {"amount": 15688, "installment_id": "39bd6c47-4d93-4bd5-92cd-c390b7a8c876"}, {"amount": 15688, "installment_id": "57b5845e-2bdc-426f-a459-8c528cca525b"}, {"amount": 15688, "installment_id": "c1c0cf81-1239-4514-8146-10db160b1272"}, {"amount": 15687, "installment_id": "ccedbcca-1b29-4e6a-99de-09c8a1f0d3ff"}, {"amount": 15687, "installment_id": "b7bb2870-3abe-4fff-8864-b12f0cdb36b5"}, {"amount": 15687, "installment_id": "470d6e04-a3b6-4a7d-9cc3-d8c9f391fb85"}, {"amount": 15687, "installment_id": "05f7b6a5-00cb-4d33-82b7-ffd84f7b3f41"}], "p_student_id": "690aee73-19b3-4249-90b3-178fb230d179"}	{"payment_id": "a9936397-72b7-4d63-afff-066c2fc9e3e5", "receipt_no": "MKB-2026-O1-0254"}	2026-11-18 15:17:29.350754+00
753e04af-bf81-454f-bda8-3e73ac86bd62	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6888, "installment_id": "cf11464c-a7ce-4be7-aba5-f12b10980b5f"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "32e11bc1-6308-462a-8c0f-b5d407d8c82d", "receipt_no": "MKB-2026-O2-0254"}	2026-11-18 15:23:11.891382+00
f488b821-32d8-450c-8d88-98084c56feec	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 122, "installment_id": "56651e7e-83a6-4f76-bac9-de5d69df2be0"}], "p_method": "Nakit", "p_rebalance": [{"amount": 122, "installment_id": "56651e7e-83a6-4f76-bac9-de5d69df2be0"}, {"amount": 7855, "installment_id": "79b22da7-1330-4c8b-8715-c3c1070665bc"}, {"amount": 7855, "installment_id": "3689ef21-09fa-4a51-a19d-29c81834233b"}, {"amount": 7855, "installment_id": "e8cc116e-1658-4d21-ba77-145f0d462354"}, {"amount": 7855, "installment_id": "1a33285e-0c27-4668-9e48-aeac3ed6c4d0"}, {"amount": 7854, "installment_id": "5656e4f4-08e5-447e-9ced-bcc143de8476"}, {"amount": 7854, "installment_id": "bc742a75-78fc-4582-bad7-cf8fde8dd723"}, {"amount": 7854, "installment_id": "35f0b6c0-a008-402c-8aa1-cd1f51d141ec"}], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "d46103cb-be7b-4449-a03d-90221752f91c", "receipt_no": "MKB-2026-O2-0255"}	2026-11-18 15:24:03.98312+00
3b3c54be-3f30-4737-9d03-9397066d2d98	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "efa916bc-d79e-4988-891a-68b143103cb1"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 23000, "installment_id": "efa916bc-d79e-4988-891a-68b143103cb1"}, {"amount": 15000, "installment_id": "33920f92-6d13-411e-afdd-b1881a55d188"}, {"amount": 15000, "installment_id": "ae99a61b-10bf-4616-8b21-c6ce4d7c97ce"}, {"amount": 15000, "installment_id": "15c2ccce-f711-4d54-9876-3c1722a0a3d2"}, {"amount": 15000, "installment_id": "99f941af-30d9-41e8-a3e3-23246e5ac066"}, {"amount": 15000, "installment_id": "a290f8ca-de1d-4018-baf8-ccc1db591a34"}, {"amount": 15000, "installment_id": "b87e6576-5cb4-4674-b31d-871e5c5ad205"}, {"amount": 15000, "installment_id": "b2652de7-8f9a-460f-ae8e-e5439867176c"}], "p_student_id": "357f9e5e-181f-4b06-95db-252eb581ae04"}	{"payment_id": "aad1f075-a5e3-48fa-a45d-9d859136d288", "receipt_no": "MKB-2026-O2-0257"}	2026-11-18 19:59:57.551286+00
bff8cef0-2371-4d40-b120-ac613d060776	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 21000, "installment_id": "9f3230b7-0c40-4d4d-8a67-561df1ed36ad"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "8be32c92-92cd-487e-9075-e7190b0c15ef"}	{"payment_id": "90247be0-f65c-4612-8101-4898f6404aeb", "receipt_no": "MKB-2026-O2-0258"}	2026-11-19 08:44:36.185465+00
8e4ff529-cc64-4c86-a500-9209a7b69d3d	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 20500, "installment_id": "f5efbc5c-98f3-4877-b8cb-e090ac605566"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "197ae36d-fefc-48eb-a2e3-0d9599186354"}	{"payment_id": "648c139e-5b8a-4864-8d28-70bed085f525", "receipt_no": "MKB-2026-O2-0259"}	2026-11-19 08:44:50.51084+00
e46ae36f-04dc-43f7-8ad5-6f505ef9eb6a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "20000", "p_lines": [{"amount": 20000, "installment_id": "f533b257-2397-49d1-b470-aaa56ff9943f"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9"}	{"payment_id": "39fb9e27-fb5d-491f-9abf-8f0601096749", "receipt_no": "MKB-2026-O2-0260"}	2026-11-19 09:04:52.051443+00
cdc16069-0591-475f-a93f-a69274884ad5	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "vinov", "p_lines": [{"amount": 16500, "installment_id": "a49a7c30-0305-43ef-adb5-ea66aba9ac4a"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "ab10bbdd-890e-44c0-abfe-86f9534c46bf"}	{"payment_id": "eda658e1-f66d-4c23-8c52-59aa8a9716d9", "receipt_no": "MKB-2026-O2-0261"}	2026-11-19 09:05:18.234338+00
1f219f9e-7f08-4056-a9f8-1c66935ecdad	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "MAHMUT KAYMAZ", "p_lines": [{"amount": 18620, "installment_id": "7eecfbbe-947b-4098-9e71-b09db58d1026"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bde922ac-a850-452b-b665-13806341773b"}	{"payment_id": "e556d82d-a0ba-4141-a062-b6d67d167635", "receipt_no": "MKB-2026-O1-0255"}	2026-11-19 09:57:08.010881+00
f70b0be7-8601-431f-9f5b-d083f42e3b3a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "52a916f5-e6cb-4a94-99a9-7f6f10e15a92"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bd2df2d1-7478-4eb0-b194-93fbb69f7c9a"}	{"payment_id": "7930fbf5-c1aa-406b-8346-30b0bd067b10", "receipt_no": "MKB-2026-O2-0263"}	2026-11-19 14:25:50.132974+00
003bd201-bdd4-408a-978e-9fbee35f3abe	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "vinov", "p_lines": [{"amount": 6888, "installment_id": "66dc5207-d841-41a0-9bbb-91536f56e5a1"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "c7d9ce0b-2f29-4985-a597-ee8f7708c5ad"}	{"payment_id": "808c9a27-92dd-4362-84cf-b453fa0cfe7f", "receipt_no": "MKB-2026-O2-0265"}	2026-11-20 13:53:17.42609+00
3f0ad20d-267f-49e4-b11e-0c5d1a434889	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ZEYNEP YILDIZ v.", "p_lines": [{"amount": 21000, "installment_id": "c82e3c51-8c14-4aaa-a4d2-ea5c3ec8125b"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "3e07bf2e-3802-4f8a-83ce-bc022c18da32"}	{"payment_id": "49f904d6-57a0-4755-8a94-39a536092278", "receipt_no": "MKB-2026-O2-0266"}	2026-11-20 13:54:00.611576+00
f5ebfc0d-69ca-4560-89a6-9dcb2d281d39	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 18000, "installment_id": "377b7c30-1933-4bee-be64-aca37e72055c"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "acffe226-c8c6-4479-8995-805625673b97"}	{"payment_id": "24258e15-b2a1-4c34-94b0-7761ba69a986", "receipt_no": "MKB-2026-O2-0268"}	2026-11-20 13:55:20.747651+00
3dd6fd26-be57-4fc7-9fb9-67dcc5e7dd39	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 2012, "installment_id": "cb286e0c-8ae5-4dbb-a208-3fd6f5c8178b"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 2012, "installment_id": "cb286e0c-8ae5-4dbb-a208-3fd6f5c8178b"}, {"amount": 7585, "installment_id": "65b5e1e0-9606-4772-bfe0-ed850c400b96"}, {"amount": 7585, "installment_id": "0b876055-1433-4393-83bf-27fb4d9ebdc9"}, {"amount": 7585, "installment_id": "df7e58ca-246c-4d4f-8188-c478c62c6030"}, {"amount": 7585, "installment_id": "1f216a8a-005d-4ce3-9437-24ebab50a12d"}, {"amount": 7584, "installment_id": "a30d528f-34da-4268-a47a-c5edb3a164b1"}, {"amount": 7584, "installment_id": "54d84878-91eb-41e5-a9c9-012b3ffd369d"}, {"amount": 7584, "installment_id": "b6bace02-2e0e-4dfc-b37b-67e914a78aa4"}], "p_student_id": "eca14bfd-cfda-455d-9b2d-d663a18bc4ff"}	{"payment_id": "b6363fed-3577-4200-a935-afd07aaa868f", "receipt_no": "MKB-2026-O2-0272"}	2026-11-20 15:24:11.079001+00
7269356e-5a71-4c22-b60b-78eebc102b0f	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "6200", "p_lines": [{"amount": 6888, "installment_id": "c1037da0-08f9-4b19-8e25-8ad4dcdb2726"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "0dbc0f2c-37eb-4116-8d4e-ea165bc337dd"}	{"payment_id": "a4fae051-a322-49b2-a461-8dbbe34ec8e2", "receipt_no": "MKB-2026-O2-0273"}	2026-11-23 09:51:45.490883+00
819ef554-d79f-4b38-863d-cff07d316ef3	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "7312", "p_lines": [{"amount": 8788, "installment_id": "003065a1-3673-4d50-9f22-a2e00ffb755b"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "0dbc0f2c-37eb-4116-8d4e-ea165bc337dd"}	{"payment_id": "753bca65-93d4-4e17-8f0a-fc7ef6ddc5df", "receipt_no": "MKB-2026-O2-0274"}	2026-11-23 10:02:06.544971+00
c4df028c-1b46-4687-94be-edd47e292b40	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 1340, "installment_id": "79b22da7-1330-4c8b-8715-c3c1070665bc"}], "p_method": "Nakit", "p_rebalance": [{"amount": 1340, "installment_id": "79b22da7-1330-4c8b-8715-c3c1070665bc"}, {"amount": 8942, "installment_id": "3689ef21-09fa-4a51-a19d-29c81834233b"}, {"amount": 8942, "installment_id": "e8cc116e-1658-4d21-ba77-145f0d462354"}, {"amount": 8942, "installment_id": "1a33285e-0c27-4668-9e48-aeac3ed6c4d0"}, {"amount": 8942, "installment_id": "5656e4f4-08e5-447e-9ced-bcc143de8476"}, {"amount": 8942, "installment_id": "bc742a75-78fc-4582-bad7-cf8fde8dd723"}, {"amount": 8942, "installment_id": "35f0b6c0-a008-402c-8aa1-cd1f51d141ec"}], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "dbf9ea51-015f-4dae-b6db-08ed5c4ee9e9", "receipt_no": "MKB-2026-O2-0275"}	2026-11-24 13:07:45.424722+00
1ea63d34-ff4f-4d53-bdb7-7c0e859cf108	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "b22640b9-2cf2-499a-9070-f0687600933f"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51"}	{"payment_id": "281b8204-e982-4d22-b75c-0486e3d4a335", "receipt_no": "MKB-2026-O1-0256"}	2026-11-24 13:08:49.130298+00
c6cf4916-d45e-4787-b010-6e4a8e25c54b	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 15000, "installment_id": "142b8fac-12d1-489d-ab82-f356c5dbd18e"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "7c90052b-1a44-4e33-a39f-8d19eba7ab76"}	{"payment_id": "15cfbf77-38ab-4e5c-b2a4-729fe738bd8b", "receipt_no": "MKB-2026-O1-0257"}	2026-11-24 13:14:32.050302+00
176ecf63-08ae-4f46-8704-d6bcdd2baba8	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 3350, "installment_id": "62eb15ff-83d9-4753-adfd-c6e2cc747508"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "77054410-bff0-4d0c-af21-dab690de16b4"}	{"payment_id": "91f15b27-85b7-4c67-922b-62866ace949a", "receipt_no": "MKB-2026-O1-0258"}	2026-11-25 12:22:16.110782+00
53b2104d-483f-4829-ae49-fecf72f659cd	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 18620, "installment_id": "4544d1e1-9bb4-4201-8633-64340eaa1c99"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "dd3068d1-bfed-477c-90eb-e9ae96bb2b97"}	{"payment_id": "e75ecffb-577f-42a9-9b42-5d10a462024d", "receipt_no": "MKB-2026-O1-0288"}	2026-12-02 10:05:14.093637+00
162c5d5f-2960-4f60-ac17-758c02755ac6	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 24950, "installment_id": "cc93a01a-5577-4e72-9093-a0908cff740c"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "2e89fa15-0cf5-4996-beac-a9440bd2835c"}	{"payment_id": "b3d5133c-2ed7-4789-9a49-e163733f9ca4", "receipt_no": "MKB-2026-O1-0289"}	2026-12-02 10:05:32.53046+00
edfce648-cf0a-498b-b62f-514a11ab56a3	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "VİNOV", "p_lines": [{"amount": 15000, "installment_id": "7dc8d6e8-4f46-425b-b6f0-aa595eee6858"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "b6460db8-012f-4695-ae1f-3d42386e0b17", "receipt_no": "MKB-2026-O1-0290"}	2026-12-02 10:05:57.255832+00
f5891db0-f547-4436-b831-ba0507da157e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "HAMDİ YILMAZ", "p_lines": [{"amount": 21000, "installment_id": "8f4bece8-dfce-4c25-a168-14491eb91ac9"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "888bafa8-04ef-4fe1-bd35-1641e3617464"}	{"payment_id": "ccd33074-481c-405a-a55d-54d338f399f4", "receipt_no": "MKB-2026-O2-0298"}	2026-12-04 16:12:19.359408+00
22a0b2c0-c00f-4437-94bd-80f15c68436c	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "5d6779ea-3e9c-466a-bebb-dc32d4a3bfc2"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51"}	{"payment_id": "403fc07d-b860-4a6f-ac83-84a2b666e1ef", "receipt_no": "MKB-2026-O1-0303"}	2026-12-10 11:01:13.649853+00
65fa1531-4923-4bd3-86c3-3836c7b01047	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 15000, "installment_id": "dc4d968a-6991-4b72-9dfe-aebed7b5078e"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "7c90052b-1a44-4e33-a39f-8d19eba7ab76"}	{"payment_id": "cda559ef-396a-4b50-bbcd-ff63e07b7d8a", "receipt_no": "MKB-2026-O1-0304"}	2026-12-10 11:04:20.206752+00
554ea202-d998-410b-ac85-d6c837427fc0	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10480, "installment_id": "1c214eb7-34fe-40e3-a9ac-9ebdb7f6f9c1"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "003a81d5-bd31-4912-9da9-ab566a1e9719"}	{"payment_id": "fd3cff92-87f1-45a0-a289-3bd2f46efe3c", "receipt_no": "MKB-2026-O2-0325"}	2026-12-11 16:21:47.727392+00
07f10e7f-2aa7-4990-9276-c527da47959d	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "09dff2b7-6641-40c6-9f4a-167e5f0e8cdf"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "003a81d5-bd31-4912-9da9-ab566a1e9719"}	{"payment_id": "9f34fdf4-abd5-4c74-8c32-c1524e7c416e", "receipt_no": "MKB-2026-O2-0326"}	2026-12-11 16:21:54.972185+00
a688ca28-bf9f-4f43-9e4a-2751858d7686	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 3650, "installment_id": "258f302d-88fc-4e9c-9c84-d63723ba77a5"}], "p_method": "Nakit", "p_rebalance": [{"amount": 3650, "installment_id": "258f302d-88fc-4e9c-9c84-d63723ba77a5"}, {"amount": 6128, "installment_id": "5b9b1170-b9ce-4cf5-aa16-663a4f8680a4"}, {"amount": 6128, "installment_id": "d0a900ca-d537-4d47-becf-23833c3800f6"}, {"amount": 6128, "installment_id": "f1c5caef-d9cf-43f0-ae0c-8a3c3fda8023"}, {"amount": 6128, "installment_id": "ef20587a-bdcd-4d5a-96d6-7d3a19edca5e"}, {"amount": 6128, "installment_id": "30cec0c2-a55c-452e-88d6-66cbf93ac61e"}, {"amount": 6128, "installment_id": "5125c75d-0f57-40fc-ad27-efcc58e32680"}, {"amount": 6128, "installment_id": "04e76faf-96da-43c3-b445-103cbba61173"}, {"amount": 6127, "installment_id": "e0b10ffa-cae5-4057-9893-8a9e55d21525"}, {"amount": 6127, "installment_id": "d6d504d7-f60f-4122-a9ea-747542107653"}], "p_student_id": "77054410-bff0-4d0c-af21-dab690de16b4"}	{"payment_id": "c9e65100-4e60-417e-bfb3-c01f0c2eeb4d", "receipt_no": "MKB-2026-O1-0259"}	2026-11-25 12:23:15.325272+00
19a595ba-e72e-4e89-8bd4-c06c79c2d5d4	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "a1401771-dcc3-4252-8b9e-1666de9e2001"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "f7124766-a3c0-4cb4-9832-52cd0dd4f661"}	{"payment_id": "a037d384-20f2-4115-b26b-fcbbf0226b5e", "receipt_no": "MKB-2026-O1-0260"}	2026-11-25 14:33:46.869203+00
0a509858-ff12-4cab-9b0e-a8f08696a058	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "cebimpos", "p_lines": [{"amount": 18000, "installment_id": "99bfb887-037e-4ffc-9a9c-fe8c238fda04"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "6f55d900-4c0a-4c87-b24e-2025b25ac257"}	{"payment_id": "c5d9321f-656a-4180-874d-81c6e64adce3", "receipt_no": "MKB-2026-O1-0261"}	2026-11-25 14:57:21.652471+00
68dcb0fa-91a3-4c1e-ade3-b7297a374a3b	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "cebimpos", "p_lines": [{"amount": 5880, "installment_id": "fa654b2e-7307-4479-a133-8e6b5dafff43"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "59765618-dba6-41d7-837e-03d8f5786570"}	{"payment_id": "a9218959-5558-40c3-acd4-61ce4a9c1911", "receipt_no": "MKB-2026-O1-0262"}	2026-11-25 14:57:40.851404+00
92c9c6dc-c67e-4864-b2ea-d6351c15e1e2	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 1340, "installment_id": "56651e7e-83a6-4f76-bac9-de5d69df2be0"}], "p_method": "Nakit", "p_rebalance": [{"amount": 1452, "installment_id": "56651e7e-83a6-4f76-bac9-de5d69df2be0"}, {"amount": 8814, "installment_id": "79b22da7-1330-4c8b-8715-c3c1070665bc"}, {"amount": 7473, "installment_id": "3689ef21-09fa-4a51-a19d-29c81834233b"}, {"amount": 7473, "installment_id": "e8cc116e-1658-4d21-ba77-145f0d462354"}, {"amount": 7473, "installment_id": "1a33285e-0c27-4668-9e48-aeac3ed6c4d0"}, {"amount": 7473, "installment_id": "5656e4f4-08e5-447e-9ced-bcc143de8476"}, {"amount": 7473, "installment_id": "bc742a75-78fc-4582-bad7-cf8fde8dd723"}, {"amount": 7473, "installment_id": "35f0b6c0-a008-402c-8aa1-cd1f51d141ec"}], "p_student_id": "eedb292f-fafc-443d-9206-ba5ff1fb9600"}	{"payment_id": "215b9d5b-e0a5-4000-af35-a74388421317", "receipt_no": "MKB-2026-O2-0280"}	2026-11-25 15:05:08.760934+00
8e02b153-cb7d-4150-b266-7760d9a9c7f5	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6888, "installment_id": "897f3f71-6d72-49f9-82b2-1ec12ccafe65"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "0dbc0f2c-37eb-4116-8d4e-ea165bc337dd"}	{"payment_id": "8673536d-5e85-4d51-b94c-ddb6671e610a", "receipt_no": "MKB-2026-O2-0281"}	2026-11-25 15:29:21.190032+00
03d201b7-2d97-4a2d-99db-58d6729c56e7	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 10875, "installment_id": "2642e650-66f7-4b3f-bbd7-2a6fcbbaff1a"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "dac4f41f-19a2-46da-aa62-4cb267bf420d"}	{"payment_id": "d9d16d40-e67f-4443-8718-835f0d3ff151", "receipt_no": "MKB-2026-O1-0263"}	2026-11-26 11:14:06.988759+00
2a910f9a-32a4-49c1-84b4-920c2baaf57a	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 5880, "installment_id": "754c8df7-e599-4d70-918a-c1b0c087da88"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "68a6deac-ab1a-4ef4-931d-2a4f058ec3af"}	{"payment_id": "b29d4161-c69f-4445-a2c2-539adf7e972e", "receipt_no": "MKB-2026-O1-0264"}	2026-11-26 11:28:11.6844+00
f7ef6c27-6fa3-463d-a274-703394ba423f	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 10500, "installment_id": "8a64a35d-9f66-40db-aa0e-77015901868d"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "78a7918a-99b8-4960-bff0-90077d5d9bd7"}	{"payment_id": "2379c758-f64a-4aa1-85a8-af39592f117b", "receipt_no": "MKB-2026-O1-0265"}	2026-11-30 07:48:56.970595+00
72709895-0e55-44c5-96ea-d80591837f78	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "cebim pos", "p_lines": [{"amount": 5880, "installment_id": "de9da291-9186-4d48-9df9-04d162ad63fe"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "e3f8765c-bfc3-4662-bcee-ce20512d1cb8"}	{"payment_id": "765eb1c8-abd9-45e9-9951-58f1f2ff3919", "receipt_no": "MKB-2026-O1-0266"}	2026-11-30 08:28:37.548927+00
c2ed8558-30d1-48cf-b67d-c99df4d6af94	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 22500, "installment_id": "5c00d4ce-0dd9-4302-ae14-a04df2615c0e"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "6f17f66d-e63e-48d8-97ef-5ff88fa376f5"}	{"payment_id": "afe3d76b-d4e0-4705-a682-508f89c38c6c", "receipt_no": "MKB-2026-O2-0282"}	2026-12-01 14:04:36.96859+00
efcb2d18-2479-45a4-92d8-c3f4c3fdf5cf	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "792b53f0-4c24-469e-bf3a-7270872eb6cd"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "cf696750-c053-406f-8dcd-bd7e32597a5c"}	{"payment_id": "5bba80c8-7a35-428f-8973-fd65502a248b", "receipt_no": "MKB-2026-O1-0267"}	2026-12-02 03:48:36.755787+00
3976295f-e39a-47d8-8457-0666006f4721	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "c76503bc-4568-41ba-a38e-45c1b998d49a"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "64f005d1-2733-493e-ac45-096a92e4ce99"}	{"payment_id": "9cef05e8-ab33-4cc3-9f05-3485b671e6ca", "receipt_no": "MKB-2026-O2-0283"}	2026-12-02 10:39:25.547017+00
1175996f-f3af-4ee5-826e-39bf410633ac	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6000, "installment_id": "ad56a8d3-d155-45ba-9f85-ad219d52f52e"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "8824cfa4-08a1-4663-9c27-1eb06f954ff3"}	{"payment_id": "f6592804-7b89-4eae-b9ec-998f9417beaa", "receipt_no": "MKB-2026-O2-0285"}	2026-12-02 10:40:25.544346+00
b0b6a2aa-74a8-4955-aaa4-d628688827fe	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "MUSTAFA ERDOĞAN", "p_lines": [{"amount": 6888, "installment_id": "96db4e56-efef-42aa-b636-d244e86ff93d"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "949be70b-9eb9-433f-a57f-5183e064b10b"}	{"payment_id": "8304811d-388a-4949-9ae3-6084534d0c38", "receipt_no": "MKB-2026-O2-0299"}	2026-12-04 17:29:05.10132+00
b47e0369-70d6-4d43-907b-f20849bc0747	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 7500, "installment_id": "39bd6c47-4d93-4bd5-92cd-c390b7a8c876"}], "p_method": "Nakit", "p_rebalance": [{"amount": 7500, "installment_id": "39bd6c47-4d93-4bd5-92cd-c390b7a8c876"}, {"amount": 17052, "installment_id": "57b5845e-2bdc-426f-a459-8c528cca525b"}, {"amount": 17052, "installment_id": "c1c0cf81-1239-4514-8146-10db160b1272"}, {"amount": 17052, "installment_id": "ccedbcca-1b29-4e6a-99de-09c8a1f0d3ff"}, {"amount": 17052, "installment_id": "b7bb2870-3abe-4fff-8864-b12f0cdb36b5"}, {"amount": 17052, "installment_id": "470d6e04-a3b6-4a7d-9cc3-d8c9f391fb85"}, {"amount": 17052, "installment_id": "05f7b6a5-00cb-4d33-82b7-ffd84f7b3f41"}], "p_student_id": "690aee73-19b3-4249-90b3-178fb230d179"}	{"payment_id": "2406f1e0-4eb4-48dc-8c3f-74e7307cee99", "receipt_no": "MKB-2026-O1-0268"}	2026-12-02 03:49:46.373459+00
50d49b08-3114-48c9-924e-e7cc9c17953b	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 14700, "installment_id": "be150e4d-e7ec-4b64-b22e-293006a99681"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "902205cf-820f-46db-ac33-e3949d352771"}	{"payment_id": "4e2748c6-044b-45b9-a4e0-a2a792331d4c", "receipt_no": "MKB-2026-O1-0269"}	2026-12-02 04:00:57.496229+00
80a031ed-40a1-4a3a-b602-f53537330ab7	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 15000, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "0dc251c4-a0b5-450a-9b4c-05fa4688f1d4", "receipt_no": "MKB-2026-O1-0270"}	2026-12-02 04:03:37.551493+00
db5b9364-2b61-43d9-bfeb-1153f7ada222	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "d2d430ae-ba05-43b2-b88b-3929bb043e4f"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c4356507-a24c-4476-8058-028f3be92f62"}	{"payment_id": "af2b01f2-d86e-478b-93c3-e53d0efe7bd7", "receipt_no": "MKB-2026-O1-0271"}	2026-12-02 04:07:58.882422+00
9f425e39-3595-42c0-9d45-2035cdfa1e79	b7bb53c0-339a-4177-a18b-22cc69c9cf75	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "213ccefb-e731-41cd-af80-7b60401de404"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bec92b21-7088-4fc5-8317-0c761e50b122"}	{"payment_id": "429604dc-ec36-4299-9f4b-86650c3b630b", "receipt_no": "MKB-2026-O1-0272"}	2026-12-02 04:08:59.802852+00
16725a8f-b00c-4cf2-9e63-fa8c0f22eecb	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5500, "installment_id": "3b070c77-bf8a-48f8-82d8-8bc8eac81e34"}], "p_method": "Nakit", "p_rebalance": [{"amount": 5500, "installment_id": "3b070c77-bf8a-48f8-82d8-8bc8eac81e34"}, {"amount": 15500, "installment_id": "39bd6c47-4d93-4bd5-92cd-c390b7a8c876"}, {"amount": 15500, "installment_id": "57b5845e-2bdc-426f-a459-8c528cca525b"}, {"amount": 15500, "installment_id": "c1c0cf81-1239-4514-8146-10db160b1272"}, {"amount": 15500, "installment_id": "ccedbcca-1b29-4e6a-99de-09c8a1f0d3ff"}, {"amount": 15500, "installment_id": "b7bb2870-3abe-4fff-8864-b12f0cdb36b5"}, {"amount": 15500, "installment_id": "470d6e04-a3b6-4a7d-9cc3-d8c9f391fb85"}, {"amount": 15500, "installment_id": "05f7b6a5-00cb-4d33-82b7-ffd84f7b3f41"}], "p_student_id": "690aee73-19b3-4249-90b3-178fb230d179"}	{"payment_id": "beaedcba-92b4-4f5d-985c-42765a01c169", "receipt_no": "MKB-2026-O1-0275"}	2026-12-02 09:44:41.50047+00
3e913983-70ae-46c1-9681-9d5a4a3b7eb8	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 14700, "installment_id": "deefb9da-92d1-4605-8003-1b9036329720"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "902205cf-820f-46db-ac33-e3949d352771"}	{"payment_id": "05b817cf-a175-48bd-abe7-45c5a510cf90", "receipt_no": "MKB-2026-O1-0277"}	2026-12-02 09:45:54.798213+00
a58e9f8b-8320-4067-a71c-1ff4faa3d8fa	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "6885fe64-f00d-4873-a1bb-0ccb2481012f"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "cf696750-c053-406f-8dcd-bd7e32597a5c"}	{"payment_id": "86708b58-6fa0-4da8-a2e6-7b3db39b8a1a", "receipt_no": "MKB-2026-O1-0278"}	2026-12-02 09:46:37.275674+00
8366f07c-a3f0-4690-b789-02eba24554d3	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 16000, "installment_id": "48f04397-9042-4305-9866-2a48acf2d9f8"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "61049825-aeb0-4732-ba42-33068d173c73"}	{"payment_id": "8a0b6f62-3e27-4708-9c4a-7c12f5ac77ef", "receipt_no": "MKB-2026-O1-0280"}	2026-12-02 09:47:28.460622+00
f59ecd2e-74f8-4221-acb6-1156fea95d18	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18000, "installment_id": "d2fcac25-6767-4697-b9bf-76f0aea45f0a"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "59826de4-31c1-4871-b184-15614016d6f8"}	{"payment_id": "4b5dc949-7f56-4786-8527-635a54920fe4", "receipt_no": "MKB-2026-O1-0282"}	2026-12-02 09:48:03.94079+00
cc510cfc-aa1e-4fa3-91ae-5926f8a0fd84	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 7000, "installment_id": "aa3b24a3-cd14-43f1-9bda-cfa906b07a08"}], "p_method": "Nakit", "p_rebalance": [{"amount": 7200, "installment_id": "aa3b24a3-cd14-43f1-9bda-cfa906b07a08"}, {"amount": 6832, "installment_id": "ae834367-c01f-4c91-98ff-47fc560cb245"}, {"amount": 6832, "installment_id": "fabd81e9-cfef-431a-bab0-f2d6fe976af0"}, {"amount": 6832, "installment_id": "bf59aff5-02c7-4682-a922-1314aea44442"}, {"amount": 6832, "installment_id": "5a9e627f-e128-4154-9b09-d1697295d279"}, {"amount": 6832, "installment_id": "a73c2f8d-1d51-43b7-bb64-36247795b320"}, {"amount": 6832, "installment_id": "e27d6715-5e7a-42db-ae12-91e703750595"}], "p_student_id": "3dd8b9e3-2ece-49f6-b479-6e57d05d45cc"}	{"payment_id": "ae1e88fa-2a23-4571-889d-c3d8e8d8145f", "receipt_no": "MKB-2026-O2-0296"}	2026-12-04 15:33:44.118136+00
0f73f694-1ea5-4aab-9741-78a437695fe6	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "HASAN KARAN", "p_lines": [{"amount": 5880, "installment_id": "44362609-ebac-4519-a018-4825185f9bb5"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "d7737ce0-f55d-4136-b8bf-2a3b5179829c"}	{"payment_id": "be9682f3-0a19-4254-a386-57f00bb5843c", "receipt_no": "MKB-2026-O1-0295"}	2026-12-04 18:29:49.608272+00
01ba6c70-1990-4334-aec5-5d563a44c595	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ziraat", "p_lines": [{"amount": 21000, "installment_id": "4b7e9174-78c7-4e81-967f-2656f15cb3e3"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "60614cac-4e0e-4901-9b0c-fc9669fc1367"}	{"payment_id": "975c8c17-e9d4-4000-89b2-9b7b2a162e06", "receipt_no": "MKB-2026-O2-0317"}	2026-12-11 15:18:58.447174+00
b1db0743-9132-4e71-9399-d87b10f36902	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10480, "installment_id": "21369e09-2faa-4b28-b567-f5a5324a340b"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "003a81d5-bd31-4912-9da9-ab566a1e9719"}	{"payment_id": "8a2bc7db-6f16-4d8b-ae80-9555d5e7bf43", "receipt_no": "MKB-2026-O2-0327"}	2026-12-11 16:22:05.27089+00
0afdbe47-2be2-43b1-b54c-7b431d876700	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5500, "installment_id": "eac1440d-18dc-454d-89d0-2491fdd2cbdd"}], "p_method": "Nakit", "p_rebalance": [{"amount": 8250, "installment_id": "eac1440d-18dc-454d-89d0-2491fdd2cbdd"}, {"amount": 16358, "installment_id": "39bd6c47-4d93-4bd5-92cd-c390b7a8c876"}, {"amount": 16357, "installment_id": "57b5845e-2bdc-426f-a459-8c528cca525b"}, {"amount": 16357, "installment_id": "c1c0cf81-1239-4514-8146-10db160b1272"}, {"amount": 16357, "installment_id": "ccedbcca-1b29-4e6a-99de-09c8a1f0d3ff"}, {"amount": 16357, "installment_id": "b7bb2870-3abe-4fff-8864-b12f0cdb36b5"}, {"amount": 16357, "installment_id": "470d6e04-a3b6-4a7d-9cc3-d8c9f391fb85"}, {"amount": 16357, "installment_id": "05f7b6a5-00cb-4d33-82b7-ffd84f7b3f41"}], "p_student_id": "690aee73-19b3-4249-90b3-178fb230d179"}	{"payment_id": "35f610a4-ef24-4b3e-9bfe-79b58d6fd931", "receipt_no": "MKB-2026-O1-0276"}	2026-12-02 09:45:06.21217+00
1a2176fe-5239-4dcd-9fce-a2abe2af4601	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "6630e437-5c3f-4568-9189-96e301363db4"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "bec92b21-7088-4fc5-8317-0c761e50b122"}	{"payment_id": "5686df5c-e72a-4bfb-8423-49ab66d488fb", "receipt_no": "MKB-2026-O1-0279"}	2026-12-02 09:47:04.381724+00
85a0b204-df59-433f-9aab-b27c03af786e	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 4000, "installment_id": "30df18af-8f21-40f0-9590-a91a822ec876"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "61049825-aeb0-4732-ba42-33068d173c73"}	{"payment_id": "69b87559-2d93-45a1-871f-04a53d7727b9", "receipt_no": "MKB-2026-O1-0281"}	2026-12-02 09:47:40.357111+00
5fcfe64d-03d3-4cfd-b372-4df48dcd62e7	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 2300, "installment_id": "93fe1aed-e383-4fb6-ac63-8225de13b8bb"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 23889, "installment_id": "2552afbf-f34c-4704-be6a-64a631af58de"}, {"amount": 13889, "installment_id": "3540d933-482e-4ef8-8b4b-b378a75474c7"}, {"amount": 13889, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}, {"amount": 13889, "installment_id": "02f57c35-58fc-4c5d-b25c-26c7caca64f3"}, {"amount": 13889, "installment_id": "793b3ae2-e23e-4d39-87f3-b24ab36a09a1"}, {"amount": 13889, "installment_id": "7da84b38-e601-4eb3-ab99-e254f1e21e3a"}, {"amount": 13889, "installment_id": "54ae4cea-f9c1-481c-a1a0-4f0504dfae16"}, {"amount": 13889, "installment_id": "b8bf99c6-d835-4ca7-9aca-c1bf1986abe6"}, {"amount": 13888, "installment_id": "299fa74b-b9cc-4e65-8b1e-071afb769c7d"}], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "1e9a5f9b-180e-48e0-9a46-c2628e6d66be", "receipt_no": "MKB-2026-O1-0283"}	2026-12-02 09:48:38.841914+00
421b26bb-5a2d-4e49-90f9-fc822b7b76ae	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5000, "installment_id": "2552afbf-f34c-4704-be6a-64a631af58de"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "ba6be912-5b26-4cdb-a17d-be6097924685", "receipt_no": "MKB-2026-O1-0284"}	2026-12-02 09:49:25.005936+00
74ac1bb0-62d0-4600-8637-3d4a88c38aea	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 7700, "installment_id": "3540d933-482e-4ef8-8b4b-b378a75474c7"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 7700, "installment_id": "3540d933-482e-4ef8-8b4b-b378a75474c7"}, {"amount": 16043, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}, {"amount": 16043, "installment_id": "02f57c35-58fc-4c5d-b25c-26c7caca64f3"}, {"amount": 16043, "installment_id": "793b3ae2-e23e-4d39-87f3-b24ab36a09a1"}, {"amount": 16043, "installment_id": "7da84b38-e601-4eb3-ab99-e254f1e21e3a"}, {"amount": 16043, "installment_id": "54ae4cea-f9c1-481c-a1a0-4f0504dfae16"}, {"amount": 16043, "installment_id": "b8bf99c6-d835-4ca7-9aca-c1bf1986abe6"}, {"amount": 16042, "installment_id": "299fa74b-b9cc-4e65-8b1e-071afb769c7d"}], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "b9cb0135-c000-48e8-8366-5276fbb8979f", "receipt_no": "MKB-2026-O1-0285"}	2026-12-02 09:50:00.377055+00
e1a2769f-fa33-4132-8cfd-63d4d5f576b7	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "fe27fa3e-fb2f-404e-a411-b04476af9604"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 20000, "installment_id": "fe27fa3e-fb2f-404e-a411-b04476af9604"}, {"amount": 19929, "installment_id": "9ca3f8a2-374b-499a-9955-166bfe7d4478"}, {"amount": 19929, "installment_id": "a9985473-0ca4-43e7-9a3c-73cecf0c36bf"}, {"amount": 19929, "installment_id": "bf96d857-f92e-480b-b406-398ac27db1a4"}, {"amount": 19929, "installment_id": "b99f1aa1-600e-49c8-b1bd-197575d86da3"}, {"amount": 19928, "installment_id": "1b65a0aa-907d-457e-896a-3bc7172b4984"}, {"amount": 19928, "installment_id": "e1587012-a42d-41b7-b954-ecfb6c6a5695"}, {"amount": 19928, "installment_id": "bf5fcb0e-71d4-41fa-a553-39d24d0e5125"}], "p_student_id": "6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e"}	{"payment_id": "fe381dd9-2e98-4f6e-b145-9cf44042b16a", "receipt_no": "MKB-2026-O1-0291"}	2026-12-03 14:02:57.487552+00
c552668b-a2e2-4820-bdf6-3fd3c5a5ec05	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "587bcbc4-1b46-4bb9-b1ed-8902099b87e4"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "6698786a-e915-4423-a52a-973fc6ff840d"}	{"payment_id": "cdcb5d9c-4b0a-4c90-bac4-7a922b998496", "receipt_no": "MKB-2026-O2-0286"}	2026-12-03 14:57:06.464279+00
ff6ee437-6db5-4bb7-aced-fab7bef02325	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 22000, "installment_id": "28303e09-5e44-4cc6-84d1-9e8481105f04"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "9e6c7b72-866a-4112-aa81-d46c33c924af"}	{"payment_id": "510b932e-40aa-4f34-ac8c-fe0f95fc5bd4", "receipt_no": "MKB-2026-O2-0287"}	2026-12-03 14:57:23.440907+00
b83f7d8f-6059-4de1-a227-bcaa3e76f55c	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "e44494b7-c442-4367-a6f2-e958d6668944"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cce1587f-e4f2-46c7-830b-d96adcd23564"}	{"payment_id": "bf06985d-7fa3-44db-a116-8583775945c7", "receipt_no": "MKB-2026-O1-0292"}	2026-12-03 15:07:06.820454+00
489be71d-f34a-40b0-ba9d-3e81d4b8edcd	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 22000, "installment_id": "ed36c8ee-0076-44df-89c5-8f713d854334"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "9e6c7b72-866a-4112-aa81-d46c33c924af"}	{"payment_id": "f66b2d7a-483c-4dc5-9377-b7570df26bdd", "receipt_no": "MKB-2026-O2-0288"}	2026-12-03 16:10:51.516303+00
6b0c7d72-136c-469d-9c93-e3c9dae7e0ec	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10000, "installment_id": "b12e89fa-9a42-45a9-b31e-51806afacbeb"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "197ae36d-fefc-48eb-a2e3-0d9599186354"}	{"payment_id": "19052430-0aa9-4c74-a9ca-7e7dc35ca7c7", "receipt_no": "MKB-2026-O2-0289"}	2026-12-03 16:23:02.945862+00
d2bc4519-ced6-4c2f-a568-169f6f3f9aed	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 6900, "installment_id": "56fc79ea-b098-4a21-b1eb-60ea0dbde4bb"}], "p_method": "Nakit", "p_rebalance": [{"amount": 6900, "installment_id": "56fc79ea-b098-4a21-b1eb-60ea0dbde4bb"}, {"amount": 6882, "installment_id": "9325ac5d-0e9e-41dc-aae8-019b23772774"}, {"amount": 6882, "installment_id": "00cfe51a-dde7-4f16-a742-24fe53a6ec06"}, {"amount": 6882, "installment_id": "2b3c28a4-db59-46f6-87fe-2deed7034b81"}, {"amount": 6882, "installment_id": "35bb0dcc-8e30-4b27-94bd-fc7eb72f3bb6"}, {"amount": 6882, "installment_id": "64e2cecc-2c72-41c2-b2ee-9b35e8e2f567"}, {"amount": 6882, "installment_id": "8049b582-c3e5-4ee6-82ea-3c07743554ed"}], "p_student_id": "fda0d310-9183-4c6c-904d-ff5bba6793fc"}	{"payment_id": "dfed8f94-d1b4-4bc0-8c60-3a3ace7190c2", "receipt_no": "MKB-2026-O2-0290"}	2026-12-04 09:25:41.838351+00
b4542e0e-34a4-4dcd-8102-c34c567576a9	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "CEBİMPOS", "p_lines": [{"amount": 18620, "installment_id": "eb05c19d-8026-4b95-a8a3-918da041ed0c"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "41344c23-5f72-4ed1-8f56-53770eff4f45"}	{"payment_id": "f5b38a5e-bfd3-4af6-bdea-f4e59506fb55", "receipt_no": "MKB-2026-O1-0293"}	2026-12-04 11:50:06.381859+00
05a4d9b0-61c8-4c85-841b-ac0afe01e0e2	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 18620, "installment_id": "aadac3dc-bea3-4994-a5f3-8b7f09fae73a"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "47578f5f-4362-4af4-b445-92c18c416a5c"}	{"payment_id": "85d8a85f-f122-4098-a74b-622b07756605", "receipt_no": "MKB-2026-O1-0294"}	2026-12-04 11:51:02.190787+00
eb39fa7f-8a1f-4b59-86c6-b365bf88a78a	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 19000, "installment_id": "fe60671b-dab8-42f3-83e8-97dc4f9475c9"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "cf4f02ea-55a2-432a-abd4-7a2f57858300"}	{"payment_id": "e2110c7f-0794-4479-9ab0-3b6b4a17349a", "receipt_no": "MKB-2026-O2-0294"}	2026-12-04 12:19:21.890829+00
a625ee05-5d68-4a5c-98ee-f2ce1db6efc8	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 2000, "installment_id": "a50205c9-2263-4048-bfc1-42c5bb3e6219"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 2000, "installment_id": "a50205c9-2263-4048-bfc1-42c5bb3e6219"}, {"amount": 25750, "installment_id": "cc91b4ce-4d22-4d5b-8384-104d76edbb3d"}, {"amount": 25750, "installment_id": "8cb8ec2d-65c1-4b70-ae8d-7b1bd4ced77d"}, {"amount": 25750, "installment_id": "e117d19e-5fd3-41d3-8b9e-f18ac674f64a"}, {"amount": 25750, "installment_id": "c6e75b8c-5c42-4734-a803-e0fb1277bc06"}], "p_student_id": "cf4f02ea-55a2-432a-abd4-7a2f57858300"}	{"payment_id": "9cfcdd96-567f-4b2f-a10b-5b2a136aaa1a", "receipt_no": "MKB-2026-O2-0295"}	2026-12-04 12:19:38.621072+00
29ade8eb-f1da-4b48-9e6e-d449ff92ba71	8646f30d-0d49-4780-908c-dc019f49e9e3	payment	{"p_note": "", "p_lines": [{"amount": 21000, "installment_id": "46a052c2-60cb-4721-bc68-e9124c749aa6"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "66d0aa41-9500-417d-a687-112f28724706"}	{"payment_id": "6b3bf021-4f0a-4819-af20-986745a679bf", "receipt_no": "MKB-2026-O2-0300"}	2026-12-07 08:52:10.997599+00
e6d7a707-49de-478c-a68f-6363db4ddb06	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 22500, "installment_id": "d6d92270-5ef6-441c-baef-380e46a23eb7"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c30dad44-5385-47a0-a91f-c2bbea984257"}	{"payment_id": "73ae9170-9452-4545-bc16-469e99f0afe1", "receipt_no": "MKB-2026-O2-0301"}	2026-12-07 10:43:44.99117+00
a81bab7d-d3de-4c70-8380-238e349bf0d2	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "vinov", "p_lines": [{"amount": 6888, "installment_id": "2ce217cf-8bc1-42e0-8f15-f8dca812e123"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "b0f5b645-a7aa-491f-a5d2-8747f62d16a6"}	{"payment_id": "bfff7839-7692-47cd-b2f3-97a9ddce3f1c", "receipt_no": "MKB-2026-O2-0318"}	2026-12-11 15:43:53.895614+00
ddf03c30-62e4-4cc8-9a5c-91fed54f769c	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10000, "installment_id": "59234b59-0967-4369-924f-b886fda46e39"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 10000, "installment_id": "59234b59-0967-4369-924f-b886fda46e39"}, {"amount": 9650, "installment_id": "cd639a50-8248-4db3-ad21-0ae8ff6fa9f7"}, {"amount": 9650, "installment_id": "f25a20da-714a-4413-b9e3-da4fa5099c2b"}, {"amount": 9650, "installment_id": "9ab3f46e-79b0-4ef3-9c0e-ec8271607c92"}, {"amount": 9650, "installment_id": "b9b2c12c-6d3f-4e51-ae22-b70eb559f7cd"}, {"amount": 9650, "installment_id": "22a5d292-5f09-4586-9daf-a5da5dc901ca"}, {"amount": 9650, "installment_id": "9da9454c-4de8-4194-8240-eb2d088bec5f"}], "p_student_id": "cbffbb02-9eaa-4147-a228-e48b67c87c3d"}	{"payment_id": "f830777c-aed5-4214-8b81-1e0761941e53", "receipt_no": "MKB-2026-O2-0302"}	2026-12-07 10:44:08.966942+00
4a829dad-0e32-4d89-8bc8-d1baff57d92e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 22500, "installment_id": "89ee402f-2140-4c23-be21-d509851d1d98"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "43d820cf-eece-4c4b-9ce7-82e308231cb9"}	{"payment_id": "522d7636-2183-4ba2-8e46-19f6f0dbd431", "receipt_no": "MKB-2026-O2-0303"}	2026-12-07 10:44:51.120624+00
11f04e51-925f-44ef-b7c2-84c5d22af1d5	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 11500, "installment_id": "5c32a5b2-b86f-43c5-a91a-f96fc378af71"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c30dad44-5385-47a0-a91f-c2bbea984257"}	{"payment_id": "53cbd6ea-ab27-40f4-a016-841f44a0fa6c", "receipt_no": "MKB-2026-O2-0304"}	2026-12-07 10:46:16.064059+00
fd2a44dd-8d23-4c9d-a92d-e1b42f351518	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "5e592a4e-164e-4a19-99bb-a2917cd756e3"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7f975213-9adf-433d-bf98-abbebf3ce387"}	{"payment_id": "ed6698c2-415c-413a-bda8-062f9a4d610b", "receipt_no": "MKB-2026-O1-0296"}	2026-12-07 11:00:17.868065+00
a8bc0355-a79d-4224-a4c0-11489be4002b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "isa karadayı", "p_lines": [{"amount": 4876, "installment_id": "cb286e0c-8ae5-4dbb-a208-3fd6f5c8178b"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "eca14bfd-cfda-455d-9b2d-d663a18bc4ff"}	{"payment_id": "8b55f4db-4143-4560-aeab-65ddf61eae29", "receipt_no": "MKB-2026-O2-0305"}	2026-12-09 07:26:42.661704+00
1dbe3974-d3bc-4c81-a911-7ec5d73f1cf1	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "isa karadayı", "p_lines": [{"amount": 5124, "installment_id": "91eaacd0-94b9-41de-b5c4-776fcfa5e979"}], "p_method": "Nakit", "p_rebalance": [{"amount": 5124, "installment_id": "91eaacd0-94b9-41de-b5c4-776fcfa5e979"}, {"amount": 7140, "installment_id": "65b5e1e0-9606-4772-bfe0-ed850c400b96"}, {"amount": 7140, "installment_id": "0b876055-1433-4393-83bf-27fb4d9ebdc9"}, {"amount": 7140, "installment_id": "df7e58ca-246c-4d4f-8188-c478c62c6030"}, {"amount": 7140, "installment_id": "1f216a8a-005d-4ce3-9437-24ebab50a12d"}, {"amount": 7140, "installment_id": "a30d528f-34da-4268-a47a-c5edb3a164b1"}, {"amount": 7140, "installment_id": "54d84878-91eb-41e5-a9c9-012b3ffd369d"}, {"amount": 7140, "installment_id": "b6bace02-2e0e-4dfc-b37b-67e914a78aa4"}], "p_student_id": "eca14bfd-cfda-455d-9b2d-d663a18bc4ff"}	{"payment_id": "0b91cba3-5675-4269-9f17-eb213b51678e", "receipt_no": "MKB-2026-O2-0306"}	2026-12-09 07:27:08.899891+00
597f69a7-43d9-4db3-afe2-400bab1cd0e3	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "vinov", "p_lines": [{"amount": 21000, "installment_id": "b4558e8f-87e8-44f7-aa88-eed043af3909"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "53436d14-e337-463e-af78-280914b287f5"}	{"payment_id": "86cf6047-fbb3-4157-87f9-6b49274d7589", "receipt_no": "MKB-2026-O2-0319"}	2026-12-11 15:44:20.734284+00
ea3de2c5-5f74-4dd8-bceb-7f9ca80c70b5	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 13784, "installment_id": "b163ce10-e22f-48c0-80e0-2bf87c403cc5"}], "p_method": "Kredi kartı", "p_rebalance": [{"amount": 13784, "installment_id": "b163ce10-e22f-48c0-80e0-2bf87c403cc5"}, {"amount": 5739, "installment_id": "f48c22a3-b8a9-48bc-85ac-ea7c4d6ebd0e"}, {"amount": 5739, "installment_id": "ef7d541d-8ec8-4351-98f3-d71b5f39429b"}, {"amount": 5739, "installment_id": "be861667-268c-483a-9a97-9f3b3a907d19"}, {"amount": 5739, "installment_id": "302de1c4-f51b-4551-999c-7a1b55e0c087"}, {"amount": 5738, "installment_id": "0bb65cea-acdc-4971-a56d-83c5c781bb65"}, {"amount": 5738, "installment_id": "631713ee-131f-4d91-9a30-3cbfeecf859a"}], "p_student_id": "b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48"}	{"payment_id": "53535c59-0de9-44a2-8737-64989a15e6d2", "receipt_no": "MKB-2026-O2-0320"}	2026-12-11 15:47:22.710013+00
aafa8418-7a40-4f8d-b1d7-d270d83b1bf5	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 6888, "installment_id": "16eced84-d9ad-4c58-9896-bf7d3242a0eb"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48"}	{"payment_id": "520f9837-5cfd-458a-921b-13574d17bd9e", "receipt_no": "MKB-2026-O2-0323"}	2026-12-11 15:53:44.289934+00
300178a5-ae13-4466-9d06-9d66dd5a1b84	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10480, "installment_id": "6e8b59d1-f42e-4535-9355-b10f6851a7af"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "003a81d5-bd31-4912-9da9-ab566a1e9719"}	{"payment_id": "aabc9753-c5ea-472b-826b-fb5d8b714809", "receipt_no": "MKB-2026-O2-0328"}	2026-12-11 16:22:12.518304+00
96263057-76da-46d0-8080-0f04e79e15c9	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10480, "installment_id": "07d1d85e-4a34-449f-a916-84a059c5e392"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "003a81d5-bd31-4912-9da9-ab566a1e9719"}	{"payment_id": "1f7d812c-df1e-4815-8ee0-858b283b06b2", "receipt_no": "MKB-2026-O2-0331"}	2026-12-11 16:22:41.120273+00
c9b52708-c0f4-42de-b4dc-0467a9e7c7bb	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10480, "installment_id": "5a29a2c0-f3e8-46cd-9c8e-6f695708c8c5"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "003a81d5-bd31-4912-9da9-ab566a1e9719"}	{"payment_id": "832c1075-fda0-4644-b0b7-a999738b4466", "receipt_no": "MKB-2026-O2-0332"}	2026-12-11 16:24:23.472671+00
02f0797b-c78b-41b3-b71c-30438fa5192b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 10480, "installment_id": "7a6c7226-453d-4876-8189-1062c3205504"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "003a81d5-bd31-4912-9da9-ab566a1e9719"}	{"payment_id": "7c697d6c-f6b8-4351-a8dd-54ef4d7bafb3", "receipt_no": "MKB-2026-O2-0333"}	2026-12-11 16:24:35.216984+00
fac9e190-110d-4ac3-be51-9f935778419f	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 1000, "installment_id": "26495732-4c95-4831-b19b-f0092f55567c"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "e5e4ea4c-9308-4fd9-83fa-2de97a117832", "receipt_no": "MKB-2026-O1-0311"}	2026-12-12 17:10:05.887975+00
a9bd6e1b-ddb3-4873-88ce-1a8586d33d9e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 5124, "installment_id": "91eaacd0-94b9-41de-b5c4-776fcfa5e979"}], "p_method": "Nakit", "p_rebalance": [{"amount": 5124, "installment_id": "91eaacd0-94b9-41de-b5c4-776fcfa5e979"}, {"amount": 7140, "installment_id": "65b5e1e0-9606-4772-bfe0-ed850c400b96"}, {"amount": 7140, "installment_id": "0b876055-1433-4393-83bf-27fb4d9ebdc9"}, {"amount": 7140, "installment_id": "df7e58ca-246c-4d4f-8188-c478c62c6030"}, {"amount": 7140, "installment_id": "1f216a8a-005d-4ce3-9437-24ebab50a12d"}, {"amount": 7140, "installment_id": "a30d528f-34da-4268-a47a-c5edb3a164b1"}, {"amount": 7140, "installment_id": "54d84878-91eb-41e5-a9c9-012b3ffd369d"}, {"amount": 7140, "installment_id": "b6bace02-2e0e-4dfc-b37b-67e914a78aa4"}], "p_student_id": "eca14bfd-cfda-455d-9b2d-d663a18bc4ff"}	{"payment_id": "9ad9fbc4-67c1-4321-8ad2-955491b16c5f", "receipt_no": "MKB-2026-O2-0307"}	2026-12-09 11:46:52.362763+00
acac64e6-e859-49b4-9165-000fdb91906b	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "fb6c0874-d009-4de2-8902-05cb9d97c427"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3145e5b1-e8aa-4a90-8c50-0497d77c5240"}	{"payment_id": "d284f1f3-82da-4c43-8242-a09626e66be5", "receipt_no": "MKB-2026-O2-0308"}	2026-12-09 12:13:22.249953+00
9eaa5d5b-a6a0-4860-af91-52906ea55f0f	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "ec4b28b4-c8c9-45eb-8f91-74a106256f18"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "3145e5b1-e8aa-4a90-8c50-0497d77c5240"}	{"payment_id": "fd843086-23d5-4f16-8cb6-56941dae9f66", "receipt_no": "MKB-2026-O2-0309"}	2026-12-09 12:13:30.726427+00
c51ba2d3-3118-4444-8d6d-af1344fe332f	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "761566ea-a158-439c-89d9-28bf88175560"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7e511a67-c816-48cd-a50e-c14e4fa8251d"}	{"payment_id": "b5371d98-f903-4247-adb3-d62525c40e6b", "receipt_no": "MKB-2026-O2-0310"}	2026-12-09 12:13:54.623045+00
8e79c681-b679-472c-844f-c6381bcc11ad	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 23000, "installment_id": "9a644000-6a64-46b1-b377-cc8a8c7cf13b"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7e511a67-c816-48cd-a50e-c14e4fa8251d"}	{"payment_id": "7e5b8d4b-31a4-47eb-92a6-622dfba7cb7a", "receipt_no": "MKB-2026-O2-0311"}	2026-12-09 12:14:06.256814+00
e5fe6c0a-e01c-43df-97c0-c4dd1c99235e	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "047bb0c9-bd1a-42d3-b4cd-adae3367da26"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7e511a67-c816-48cd-a50e-c14e4fa8251d"}	{"payment_id": "0cdfb2f1-6a02-41ea-8848-0d74f6585651", "receipt_no": "MKB-2026-O2-0312"}	2026-12-09 12:14:17.188789+00
fbfe98ea-72af-426b-8329-eb94c0e964ea	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "bab9d0ab-758e-4761-9c67-ca01e19f724d"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "7e511a67-c816-48cd-a50e-c14e4fa8251d"}	{"payment_id": "89015c86-d837-4880-bf22-6abb267214fb", "receipt_no": "MKB-2026-O2-0313"}	2026-12-09 12:14:26.897731+00
04bd9603-4c16-4837-a9ba-6232c86c83ea	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 17000, "installment_id": "ab4dbb70-1a5f-4594-bf62-ac3564ca13c4"}], "p_method": "Havale/EFT", "p_rebalance": [{"amount": 17000, "installment_id": "ab4dbb70-1a5f-4594-bf62-ac3564ca13c4"}, {"amount": 20500, "installment_id": "42295676-885b-4bac-86a9-dc4c150557e9"}, {"amount": 20500, "installment_id": "13c36a44-5212-40e1-9357-83dcbfa06f23"}, {"amount": 20500, "installment_id": "c471e6ce-ee1c-486b-a728-b3fb4fba0a47"}, {"amount": 20500, "installment_id": "8bb975b1-548b-40c6-9f77-4ca6908156aa"}, {"amount": 20500, "installment_id": "a36e1777-69ee-4d9d-8cbd-66c34a4338b4"}, {"amount": 20500, "installment_id": "333f3bd6-9798-48b5-a3a2-b0ba8da876c0"}], "p_student_id": "7e511a67-c816-48cd-a50e-c14e4fa8251d"}	{"payment_id": "aec2e121-d134-445c-b4fb-154345fa0c13", "receipt_no": "MKB-2026-O2-0314"}	2026-12-09 12:14:38.910817+00
e1b4d487-d92f-4e5b-a720-30dd4c6f021f	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 19487, "installment_id": "8fa59d5d-1215-4fc0-a249-70e25c11dbf2"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "96a43f71-3c0b-45d8-a9ae-4b1e897b40cd"}	{"payment_id": "84a85481-7199-479d-8ca7-03dcf98aaf1d", "receipt_no": "MKB-2026-O1-0297"}	2026-12-09 12:26:08.46843+00
efb621a9-579d-4e76-a4a9-787133a65360	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "yusuf başpınar", "p_lines": [{"amount": 4500, "installment_id": "08f65fbe-c5b6-4aa6-abf3-49341a115432"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c"}	{"payment_id": "faba2e18-107d-4733-bc0a-c47df9b62be2", "receipt_no": "MKB-2026-O1-0298"}	2026-12-09 12:27:02.865987+00
ffbe957d-0e6c-48e0-aef7-914ca190d6f2	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "vinov", "p_lines": [{"amount": 20500, "installment_id": "18b34731-beb5-49bf-8250-b50c7b95b69c"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "c327611a-8bd5-432d-9257-51ec9d20df20"}	{"payment_id": "dd4a5d31-ea0f-456d-aebe-47730b6f3434", "receipt_no": "MKB-2026-O1-0299"}	2026-12-09 12:40:48.715418+00
913a8e5f-4822-4c40-b7cd-41906290f0cc	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "vinov", "p_lines": [{"amount": 17225, "installment_id": "6b3dfc9b-a005-4623-98ad-979243b87b5d"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "4a92a110-d074-4159-81f7-52223d721bcf"}	{"payment_id": "a151cc1a-b4bb-4e9f-83e2-ee3e2648fea9", "receipt_no": "MKB-2026-O1-0300"}	2026-12-09 12:41:10.117696+00
fe2ffaa3-02ee-4e66-8fe1-9f4f758e18cd	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "vinov", "p_lines": [{"amount": 21000, "installment_id": "6dc7e814-f7a7-4ba2-8f23-9f8816a27fab"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0"}	{"payment_id": "a952a7f0-eb59-487c-bf51-67993c4e10db", "receipt_no": "MKB-2026-O2-0315"}	2026-12-09 12:44:15.24728+00
87a8cb3a-da47-4a76-8e09-d7ac34ce3fa3	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 5880, "installment_id": "e2f9e660-ac42-4e37-a4a5-c33fe2962998"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "8386b698-7fde-4f9b-91e5-f02329fb5b6f"}	{"payment_id": "731824fa-c274-4df6-86ae-345a0b451bfe", "receipt_no": "MKB-2026-O1-0302"}	2026-12-09 16:33:58.700415+00
83fbdb44-c6f4-4a64-b4e9-8eaedf321a94	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "ZİRAAT POS", "p_lines": [{"amount": 21000, "installment_id": "fc6c323c-8b87-47d2-bd2c-ac99bf9b640f"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "60614cac-4e0e-4901-9b0c-fc9669fc1367"}	{"payment_id": "6be1bb31-fd85-4f30-8ce2-f1d740d502b0", "receipt_no": "MKB-2026-O2-0316"}	2026-12-10 07:02:07.737366+00
8e4e43a4-95fd-4ba4-a83b-d381b5683ced	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	payment	{"p_note": "", "p_lines": [{"amount": 9640, "installment_id": "7b8100a9-00ea-436a-a4c9-8e9e54690020"}], "p_method": "Nakit", "p_rebalance": [{"amount": 9640, "installment_id": "7b8100a9-00ea-436a-a4c9-8e9e54690020"}, {"amount": 10900, "installment_id": "77bf243e-aa84-4e13-9fcd-6b781e1e53a3"}, {"amount": 10900, "installment_id": "a3059460-3a59-4989-9f1b-b7f4d5ece51f"}], "p_student_id": "003a81d5-bd31-4912-9da9-ab566a1e9719"}	{"payment_id": "d07083c6-5613-4480-b440-adb33306ffb9", "receipt_no": "MKB-2026-O2-0334"}	2026-12-11 16:25:09.544195+00
bb665313-3830-4303-8506-b7c873537a47	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 14000, "installment_id": "bc8c7af9-40b6-4404-ba84-8adddf99df78"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "773edc34-7fce-4eb2-bb67-9ebba94798ea"}	{"payment_id": "883fee49-bba6-4bd6-b83e-c5e096f1771f", "receipt_no": "MKB-2026-O1-0305"}	2026-12-11 16:57:14.680668+00
ed17d50a-f6a0-4a2d-8934-0f16e24caba4	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 7300, "installment_id": "3540d933-482e-4ef8-8b4b-b378a75474c7"}], "p_method": "Havale/EFT", "p_rebalance": [], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "60e8e0b0-6c4c-4078-985e-45f85a9911fa", "receipt_no": "MKB-2026-O1-0306"}	2026-12-11 16:57:43.600767+00
104aec87-ba07-4025-9044-66993a564e64	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "2700", "p_lines": [{"amount": 15000, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "a6536ab3-fbe2-43a0-84a9-651358d54a30", "receipt_no": "MKB-2026-O1-0307"}	2026-12-11 16:57:51.686269+00
9e8467a0-1e26-4d86-ac02-8fe9742a31e0	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 2700, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}], "p_method": "Nakit", "p_rebalance": [{"amount": 2700, "installment_id": "2b3381a7-7a84-4be7-b599-47a1107896ec"}, {"amount": 17050, "installment_id": "02f57c35-58fc-4c5d-b25c-26c7caca64f3"}, {"amount": 17050, "installment_id": "793b3ae2-e23e-4d39-87f3-b24ab36a09a1"}, {"amount": 17050, "installment_id": "7da84b38-e601-4eb3-ab99-e254f1e21e3a"}, {"amount": 17050, "installment_id": "54ae4cea-f9c1-481c-a1a0-4f0504dfae16"}, {"amount": 17050, "installment_id": "b8bf99c6-d835-4ca7-9aca-c1bf1986abe6"}, {"amount": 17050, "installment_id": "299fa74b-b9cc-4e65-8b1e-071afb769c7d"}], "p_student_id": "289e3911-43be-49ad-b121-42f85b8d52ca"}	{"payment_id": "18e8be53-ab82-41e2-961b-795518a34722", "receipt_no": "MKB-2026-O1-0308"}	2026-12-11 16:58:51.032338+00
db183ff4-b780-427a-83a0-02dc12f47142	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "DÜZELTME", "p_lines": [{"amount": 5880, "installment_id": "d8e264ce-2c70-4190-884f-487dacad596a"}], "p_method": "Kredi kartı", "p_rebalance": [], "p_student_id": "8c7745ba-9550-4e88-8cc9-b6416c7aaf51"}	{"payment_id": "75606357-30a2-475d-a39a-b8a94259795a", "receipt_no": "MKB-2026-O1-0309"}	2026-12-11 17:05:17.47916+00
b2d9afc2-6dda-46f5-94dc-a8076e798bce	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 1000, "installment_id": "26495732-4c95-4831-b19b-f0092f55567c"}], "p_method": "Nakit", "p_rebalance": [{"amount": 1000, "installment_id": "26495732-4c95-4831-b19b-f0092f55567c"}, {"amount": 17334, "installment_id": "d3b2926a-9e11-4e62-8143-9b645ba2a447"}, {"amount": 17334, "installment_id": "ff35ef6f-c878-4166-820e-7582a881f952"}, {"amount": 17333, "installment_id": "a11bce75-a9ad-4356-bb6b-bbf7d80ec580"}, {"amount": 17333, "installment_id": "68dec660-3006-40d4-bdf8-13af5647a076"}, {"amount": 17333, "installment_id": "2d287b72-e692-47c1-8987-e4b2438ecbd2"}, {"amount": 17333, "installment_id": "1e040ef0-391c-4c48-93db-cf6fdc551009"}], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "50d45203-ca20-4d33-958f-b1b25d80c4b2", "receipt_no": "MKB-2026-O1-0310"}	2026-12-12 17:05:12.997177+00
c0ed4118-39aa-408e-8c07-770e120db831	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 1000, "installment_id": "26495732-4c95-4831-b19b-f0092f55567c"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "9af036eb-31d9-42c8-8227-852917b50e78", "receipt_no": "MKB-2026-O1-0312"}	2026-12-12 17:10:40.141391+00
9deb02da-b8fc-423a-b29a-fb105044e090	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 1000, "installment_id": "26495732-4c95-4831-b19b-f0092f55567c"}], "p_method": "Nakit", "p_rebalance": [{"amount": 1000, "installment_id": "26495732-4c95-4831-b19b-f0092f55567c"}, {"amount": 17334, "installment_id": "d3b2926a-9e11-4e62-8143-9b645ba2a447"}, {"amount": 17334, "installment_id": "ff35ef6f-c878-4166-820e-7582a881f952"}, {"amount": 17333, "installment_id": "a11bce75-a9ad-4356-bb6b-bbf7d80ec580"}, {"amount": 17333, "installment_id": "68dec660-3006-40d4-bdf8-13af5647a076"}, {"amount": 17333, "installment_id": "2d287b72-e692-47c1-8987-e4b2438ecbd2"}, {"amount": 17333, "installment_id": "1e040ef0-391c-4c48-93db-cf6fdc551009"}], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "55015533-5290-4d57-acc0-5b074319fe96", "receipt_no": "MKB-2026-O1-0313"}	2026-12-12 17:11:07.65675+00
62a8b0c4-a3aa-46d7-b12a-771e330a569d	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 1000, "installment_id": "26495732-4c95-4831-b19b-f0092f55567c"}], "p_method": "Nakit", "p_rebalance": [{"amount": 1000, "installment_id": "26495732-4c95-4831-b19b-f0092f55567c"}, {"amount": 17334, "installment_id": "d3b2926a-9e11-4e62-8143-9b645ba2a447"}, {"amount": 17334, "installment_id": "ff35ef6f-c878-4166-820e-7582a881f952"}, {"amount": 17333, "installment_id": "a11bce75-a9ad-4356-bb6b-bbf7d80ec580"}, {"amount": 17333, "installment_id": "68dec660-3006-40d4-bdf8-13af5647a076"}, {"amount": 17333, "installment_id": "2d287b72-e692-47c1-8987-e4b2438ecbd2"}, {"amount": 17333, "installment_id": "1e040ef0-391c-4c48-93db-cf6fdc551009"}], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "49cab5ba-09d4-4606-8048-b3ec83d9883a", "receipt_no": "MKB-2026-O1-0314"}	2026-12-12 17:17:12.837325+00
12e84a5c-1e76-477c-ba36-b6d859ed5337	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 20000, "installment_id": "d3b2926a-9e11-4e62-8143-9b645ba2a447"}], "p_method": "Nakit", "p_rebalance": [{"amount": 20000, "installment_id": "d3b2926a-9e11-4e62-8143-9b645ba2a447"}, {"amount": 16800, "installment_id": "ff35ef6f-c878-4166-820e-7582a881f952"}, {"amount": 16800, "installment_id": "a11bce75-a9ad-4356-bb6b-bbf7d80ec580"}, {"amount": 16800, "installment_id": "68dec660-3006-40d4-bdf8-13af5647a076"}, {"amount": 16800, "installment_id": "2d287b72-e692-47c1-8987-e4b2438ecbd2"}, {"amount": 16800, "installment_id": "1e040ef0-391c-4c48-93db-cf6fdc551009"}], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "13fae9c0-662f-4c94-877f-0e042ece324a", "receipt_no": "MKB-2026-O1-0315"}	2026-12-12 17:17:25.033908+00
625fd0ac-4f8b-431c-ad18-a343a65e3046	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 1000, "installment_id": "26495732-4c95-4831-b19b-f0092f55567c"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "51651d7c-5d7f-4e82-9a41-27125810d0a8", "receipt_no": "MKB-2026-O1-0316"}	2026-12-12 17:23:33.16635+00
6012235c-1849-42da-8c5f-2d764d69e589	dca43f71-f24f-42e0-999b-6edd03615e32	payment	{"p_note": "", "p_lines": [{"amount": 14000, "installment_id": "26495732-4c95-4831-b19b-f0092f55567c"}, {"amount": 1000, "installment_id": "d3b2926a-9e11-4e62-8143-9b645ba2a447"}], "p_method": "Nakit", "p_rebalance": [], "p_student_id": "2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5"}	{"payment_id": "455012e2-aad4-4e3a-ab45-4cae9c16ed08", "receipt_no": "MKB-2026-O1-0317"}	2026-12-12 17:23:44.482308+00
\.


--
-- Data for Name: sync_revision; Type: TABLE DATA; Schema: app_private; Owner: -
--

COPY app_private.sync_revision (id, version) FROM stdin;
1	6530
\.


--
-- Data for Name: app_control; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.app_control (id, db_enabled, message, updated_at, updated_by) FROM stdin;
1	t		2026-09-05 01:10:37.82035+00	\N
\.


--
-- Data for Name: day_closures; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.day_closures (school_id, day, closed, version, closed_at, closed_by, closed_by_name, reopened_at, reopened_by) FROM stdin;
\.


--
-- Data for Name: installments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.installments (id, student_id, month_index, due_year, amount, type, note, created_at, updated_at) FROM stdin;
73269f57-02ad-4ea0-bfd4-3a0ece4b6aab	6634b65e-1e0e-4dfb-a5a2-bf872e04619b	9	2026	2000	tuition		2026-09-04 15:53:13.947427+00	2026-09-04 15:53:13.947427+00
21092d4d-61d5-4573-9e5c-250c0e537e98	6634b65e-1e0e-4dfb-a5a2-bf872e04619b	10	2026	2000	tuition		2026-09-04 15:53:13.947427+00	2026-09-04 15:53:13.947427+00
c71853a9-c9bb-4612-b676-d4fae24618ed	6634b65e-1e0e-4dfb-a5a2-bf872e04619b	11	2026	2000	tuition		2026-09-04 15:53:13.947427+00	2026-09-04 15:53:13.947427+00
aedc93e5-1adb-4c3b-a736-90090659d854	6634b65e-1e0e-4dfb-a5a2-bf872e04619b	0	2027	2000	tuition		2026-09-04 15:53:13.947427+00	2026-09-04 15:53:13.947427+00
5dbca106-e29f-49bc-98fd-ce1c64b3bfb4	6634b65e-1e0e-4dfb-a5a2-bf872e04619b	1	2027	2000	tuition		2026-09-04 15:53:13.947427+00	2026-09-04 15:53:13.947427+00
9406d5d8-2ab8-43ea-844f-683f1f2830ed	6634b65e-1e0e-4dfb-a5a2-bf872e04619b	2	2027	2000	tuition		2026-09-04 15:53:13.947427+00	2026-09-04 15:53:13.947427+00
e7121b58-832e-4dab-8939-db70250ed4d9	6634b65e-1e0e-4dfb-a5a2-bf872e04619b	3	2027	2000	tuition		2026-09-04 15:53:13.947427+00	2026-09-04 15:53:13.947427+00
3e466991-dc23-4486-bcbc-3ee71ac41565	6634b65e-1e0e-4dfb-a5a2-bf872e04619b	4	2027	2000	tuition		2026-09-04 15:53:13.947427+00	2026-09-04 15:53:13.947427+00
e92ac1ed-f5e9-44f1-892a-41471775fc48	6634b65e-1e0e-4dfb-a5a2-bf872e04619b	5	2027	2000	tuition		2026-09-04 15:53:13.947427+00	2026-09-04 15:53:13.947427+00
8c84f18c-bf11-4956-91a4-826047b02477	6634b65e-1e0e-4dfb-a5a2-bf872e04619b	6	2027	2000	tuition		2026-09-04 15:53:13.947427+00	2026-09-04 15:53:13.947427+00
68986e14-db8d-4528-a953-0028aa1142de	6634b65e-1e0e-4dfb-a5a2-bf872e04619b	9	2026	250000	stationery		2026-09-04 15:53:13.947427+00	2026-09-04 15:53:13.947427+00
4696637b-05cf-4edb-b245-8039245061e9	e46c5b83-eb14-4515-91c0-5d18e054a0b3	9	2026	25000	stationery		2026-09-04 16:57:38.26469+00	2026-09-04 16:57:38.26469+00
b5aaf0d8-f6b4-4138-adfe-1b6ac0724014	e46c5b83-eb14-4515-91c0-5d18e054a0b3	9	2026	20000	tuition		2026-09-04 16:57:38.26469+00	2026-09-04 17:03:23.884236+00
553d6197-6a44-4f98-ba79-c9ea5a7cb694	e46c5b83-eb14-4515-91c0-5d18e054a0b3	10	2026	0	tuition		2026-09-04 16:57:38.26469+00	2026-09-04 17:03:23.884236+00
3fbb9011-f8e2-4337-a9da-fd838471f529	e46c5b83-eb14-4515-91c0-5d18e054a0b3	11	2026	0	tuition		2026-09-04 16:57:38.26469+00	2026-09-04 17:03:23.884236+00
ea58de4b-f3b3-4ac6-bc46-9c839aa41c86	e46c5b83-eb14-4515-91c0-5d18e054a0b3	0	2027	0	tuition		2026-09-04 16:57:38.26469+00	2026-09-04 17:03:23.884236+00
766712b4-3f67-4ade-a807-09ef6aaec1e7	e46c5b83-eb14-4515-91c0-5d18e054a0b3	1	2027	0	tuition		2026-09-04 16:57:38.26469+00	2026-09-04 17:03:23.884236+00
df40475e-6eac-44d1-9b00-ace2e1bd1abd	e46c5b83-eb14-4515-91c0-5d18e054a0b3	2	2027	0	tuition		2026-09-04 16:57:38.26469+00	2026-09-04 17:03:23.884236+00
b70ab696-c525-4bfd-bf57-beb665a268ec	e46c5b83-eb14-4515-91c0-5d18e054a0b3	3	2027	0	tuition		2026-09-04 16:57:38.26469+00	2026-09-04 17:03:23.884236+00
3dd49043-b835-412f-b587-7884dd146f8f	e46c5b83-eb14-4515-91c0-5d18e054a0b3	4	2027	0	tuition		2026-09-04 16:57:38.26469+00	2026-09-04 17:03:23.884236+00
f7f0792c-03bd-4d69-a5e8-ef75e2be4b92	e46c5b83-eb14-4515-91c0-5d18e054a0b3	5	2027	0	tuition		2026-09-04 16:57:38.26469+00	2026-09-04 17:03:23.884236+00
293d453a-d345-47b3-9780-f9db970fa88e	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	8	2026	58800	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:41:56.248624+00
8cd54a00-4378-4c5f-a626-2bf820883041	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	9	2026	0	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:41:56.248624+00
3a3c551e-ca8a-4096-959e-7680bde7ab2b	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	10	2026	0	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:41:56.248624+00
0cecd8db-f5c1-407d-a8fb-5bd41067a6f6	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	11	2026	0	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:41:56.248624+00
d46f39f6-d321-4241-863b-86c2612a2843	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	0	2027	0	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:41:56.248624+00
5b91e709-6547-4980-b6b0-f71af52e4843	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	1	2027	0	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:41:56.248624+00
510089fa-a01b-48fa-a56c-bb15eb557b83	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	2	2027	0	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:41:56.248624+00
f184b9d4-0e80-4a49-b034-daf2debd469b	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	3	2027	0	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:41:56.248624+00
ccddc79d-e388-4b04-b8ba-3ece7fc5048d	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	4	2027	0	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:41:56.248624+00
96efbf54-3ce0-4f8d-8210-4c9ebae01e73	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	5	2027	0	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:41:56.248624+00
ee53d004-2d70-48c8-a519-3d27ab40513d	66d0aa41-9500-417d-a687-112f28724706	8	2026	21000	tuition		2026-09-04 17:37:22.463623+00	2026-09-04 17:39:12.024714+00
39c9974c-c765-4a10-8afd-8cc059435648	66d0aa41-9500-417d-a687-112f28724706	9	2026	21000	tuition		2026-09-04 17:37:22.463623+00	2026-09-04 17:39:12.024714+00
be3df8bc-3bd6-444b-8881-0c28fbce6cad	66d0aa41-9500-417d-a687-112f28724706	10	2026	21000	tuition		2026-09-04 17:37:22.463623+00	2026-09-04 17:39:12.024714+00
46a052c2-60cb-4721-bc68-e9124c749aa6	66d0aa41-9500-417d-a687-112f28724706	11	2026	21000	tuition		2026-09-04 17:37:22.463623+00	2026-09-04 17:39:12.024714+00
82d08440-71b3-4222-a7a9-438cbca92c63	66d0aa41-9500-417d-a687-112f28724706	0	2027	21000	tuition		2026-09-04 17:37:22.463623+00	2026-09-04 17:39:12.024714+00
e5c2694d-151a-4d17-a9a4-fb297b715d38	66d0aa41-9500-417d-a687-112f28724706	1	2027	21000	tuition		2026-09-04 17:37:22.463623+00	2026-09-04 17:39:12.024714+00
6324afbd-08ba-4d8a-b92d-16512a103ab7	66d0aa41-9500-417d-a687-112f28724706	2	2027	21000	tuition		2026-09-04 17:37:22.463623+00	2026-09-04 17:39:12.024714+00
8d610dbb-78fe-4ba9-8ab7-cc9362497e16	66d0aa41-9500-417d-a687-112f28724706	3	2027	21000	tuition		2026-09-04 17:37:22.463623+00	2026-09-04 17:39:12.024714+00
64834901-5a29-4c4b-9ba9-5cfc4fb222a8	66d0aa41-9500-417d-a687-112f28724706	4	2027	21000	tuition		2026-09-04 17:37:22.463623+00	2026-09-04 17:39:12.024714+00
2cbc6a7e-d69f-498a-bb46-84a34fc6317c	66d0aa41-9500-417d-a687-112f28724706	5	2027	21000	tuition		2026-09-04 17:37:22.463623+00	2026-09-04 17:39:12.024714+00
814c2404-3749-44c8-ad2d-e0297abfe239	ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	8	2026	21000	tuition		2026-09-04 17:37:20.19667+00	2026-09-04 17:39:18.367057+00
83f971db-b518-402c-806f-bc972d0f9358	ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	9	2026	21000	tuition		2026-09-04 17:37:20.19667+00	2026-09-04 17:39:18.367057+00
2e1b5cee-0cad-4b42-8e39-c4e08f1ca9b4	ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	10	2026	21000	tuition		2026-09-04 17:37:20.19667+00	2026-09-04 17:39:18.367057+00
c6cd33e2-b716-4cf2-a286-7ee55b3c901f	ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	11	2026	21000	tuition		2026-09-04 17:37:20.19667+00	2026-09-04 17:39:18.367057+00
1675e284-34ed-4259-b6bf-11c2c4b3d59f	ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	0	2027	21000	tuition		2026-09-04 17:37:20.19667+00	2026-09-04 17:39:18.367057+00
4deab492-c2f6-425d-98c5-7c4cf9209193	ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	1	2027	21000	tuition		2026-09-04 17:37:20.19667+00	2026-09-04 17:39:18.367057+00
24154586-853c-4b83-b62a-699e5640f2b8	ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	2	2027	21000	tuition		2026-09-04 17:37:20.19667+00	2026-09-04 17:39:18.367057+00
a94dc42a-732a-454a-bf4b-9c739dc13a89	ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	3	2027	21000	tuition		2026-09-04 17:37:20.19667+00	2026-09-04 17:39:18.367057+00
100f4142-98b0-4773-a3c6-24f19bea36b0	ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	4	2027	21000	tuition		2026-09-04 17:37:20.19667+00	2026-09-04 17:39:18.367057+00
436cd69e-0ef6-4805-95c1-9f5708335b17	ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	5	2027	21000	tuition		2026-09-04 17:37:20.19667+00	2026-09-04 17:39:18.367057+00
81034431-11ec-4ba4-855e-7ae79f0fbfe6	ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	8	2026	23000	stationery		2026-09-04 17:37:20.19667+00	2026-09-04 17:39:18.367057+00
8595c41e-9246-433a-995d-e59e9ae1d35d	de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	8	2026	15800	tuition		2026-09-04 17:37:21.43112+00	2026-09-04 17:39:22.169371+00
68a55652-a70d-45af-a0e4-5f8038155ab4	de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	9	2026	15800	tuition		2026-09-04 17:37:21.43112+00	2026-09-04 17:39:22.169371+00
bf188418-27eb-44e5-a909-905a252e0f29	de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	10	2026	15800	tuition		2026-09-04 17:37:21.43112+00	2026-09-04 17:39:22.169371+00
a00bee05-1b97-47d6-ba85-69e4d7fb3aa4	de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	11	2026	15800	tuition		2026-09-04 17:37:21.43112+00	2026-09-04 17:39:22.169371+00
c6465a01-a022-4c7b-998c-7ec46c7040f4	de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	0	2027	15800	tuition		2026-09-04 17:37:21.43112+00	2026-09-04 17:39:22.169371+00
3579ec1c-598b-4d3c-a4ef-bf5ba74eb31d	de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	1	2027	15800	tuition		2026-09-04 17:37:21.43112+00	2026-09-04 17:39:22.169371+00
481b37de-fec3-44d2-9ab5-3273c6125dc2	de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	2	2027	15800	tuition		2026-09-04 17:37:21.43112+00	2026-09-04 17:39:22.169371+00
9a78defa-b45b-4cdd-b629-af82adb17522	de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	3	2027	15800	tuition		2026-09-04 17:37:21.43112+00	2026-09-04 17:39:22.169371+00
60ae73b2-2f6e-4ef7-b3a7-05f79ac795df	de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	4	2027	15800	tuition		2026-09-04 17:37:21.43112+00	2026-09-04 17:39:22.169371+00
1b2b47c2-94bf-40b2-bc1d-17be5c0d00c4	de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	5	2027	15800	tuition		2026-09-04 17:37:21.43112+00	2026-09-04 17:39:22.169371+00
f3b9625c-02aa-4bbf-8797-fa9ca6549b6f	de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	8	2026	23000	stationery		2026-09-04 17:37:21.43112+00	2026-09-04 17:39:22.169371+00
5b94ff40-6f7a-4c14-88a4-f337607abee4	5adf38c8-7552-4578-b228-7a2e07b03c3e	8	2026	10480	tuition		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
a97890d0-d569-434b-b26d-ce7be9305835	5adf38c8-7552-4578-b228-7a2e07b03c3e	9	2026	10480	tuition		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
a1cfcd8e-bd64-4014-8757-8bdd42523d64	5adf38c8-7552-4578-b228-7a2e07b03c3e	10	2026	10480	tuition		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
2faba443-7d93-4edc-9b52-72d565313445	5adf38c8-7552-4578-b228-7a2e07b03c3e	11	2026	10480	tuition		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
ac50badf-112f-4ffd-af1c-db88e30fbcf6	5adf38c8-7552-4578-b228-7a2e07b03c3e	0	2027	10480	tuition		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
53c6d7f2-f40a-48bb-b57e-45629407276e	5adf38c8-7552-4578-b228-7a2e07b03c3e	1	2027	10480	tuition		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
50e79eb7-15dd-4932-b591-9dd4a2a6a782	5adf38c8-7552-4578-b228-7a2e07b03c3e	2	2027	10480	tuition		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
bcb367b0-c84d-4f40-b003-d87218ee1bf2	5adf38c8-7552-4578-b228-7a2e07b03c3e	3	2027	10480	tuition		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
d348e3f8-a430-4c9d-8531-d4b004165bb3	5adf38c8-7552-4578-b228-7a2e07b03c3e	4	2027	10480	tuition		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
2eafdedb-515d-46c6-a7fd-b253d655765c	5adf38c8-7552-4578-b228-7a2e07b03c3e	5	2027	10480	tuition		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
d77785d8-cd68-4b1f-bfd0-b07bd5342403	ab10bbdd-890e-44c0-abfe-86f9534c46bf	8	2026	16500	tuition		2026-09-04 17:37:24.906424+00	2026-09-04 17:39:53.192872+00
2c6cf166-806c-4414-9223-643a0ba4f000	ab10bbdd-890e-44c0-abfe-86f9534c46bf	9	2026	16500	tuition		2026-09-04 17:37:24.906424+00	2026-09-04 17:39:53.192872+00
a49a7c30-0305-43ef-adb5-ea66aba9ac4a	ab10bbdd-890e-44c0-abfe-86f9534c46bf	10	2026	16500	tuition		2026-09-04 17:37:24.906424+00	2026-09-04 17:39:53.192872+00
2659836c-e54d-41c0-b82b-db0594a9bfac	ab10bbdd-890e-44c0-abfe-86f9534c46bf	11	2026	16500	tuition		2026-09-04 17:37:24.906424+00	2026-09-04 17:39:53.192872+00
04b8035e-d8ab-4c6d-85aa-93fe6075d438	ab10bbdd-890e-44c0-abfe-86f9534c46bf	0	2027	16500	tuition		2026-09-04 17:37:24.906424+00	2026-09-04 17:39:53.192872+00
80331e87-7c0e-42df-b6d0-796633d36363	92160e35-cd9c-4dee-baef-5ab728f035bf	5	2027	17225	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:42:36.094622+00
85dea7b4-ef95-4479-ad38-9cb1fcea9a27	61049825-aeb0-4732-ba42-33068d173c73	8	2026	16000	tuition		2026-09-16 11:01:29.041352+00	2026-09-16 11:06:47.622385+00
48f04397-9042-4305-9866-2a48acf2d9f8	61049825-aeb0-4732-ba42-33068d173c73	9	2026	16000	tuition		2026-09-16 11:01:29.041352+00	2026-09-16 11:06:47.622385+00
ec5fbec8-3166-4ce6-a996-df82baf0eb2a	4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	8	2026	21000	tuition		2026-09-04 17:37:34.840618+00	2026-09-04 17:39:07.519811+00
907d20be-7cd0-4bf0-9b57-68087dc27f53	4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	9	2026	21000	tuition		2026-09-04 17:37:34.840618+00	2026-09-04 17:39:07.519811+00
4ab8a941-d58b-4876-86ac-56032002fb6b	4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	10	2026	21000	tuition		2026-09-04 17:37:34.840618+00	2026-09-04 17:39:07.519811+00
4813a7c2-8ef3-4f63-a56e-f3570fbd8f9e	4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	11	2026	21000	tuition		2026-09-04 17:37:34.840618+00	2026-09-04 17:39:07.519811+00
a60ea8d7-2219-4073-a87c-99531def3962	4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	0	2027	21000	tuition		2026-09-04 17:37:34.840618+00	2026-09-04 17:39:07.519811+00
47448787-bbd1-41bb-a71e-4f21e5aad870	4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	1	2027	21000	tuition		2026-09-04 17:37:34.840618+00	2026-09-04 17:39:07.519811+00
65e65344-959f-4b14-a82f-902d2fcbc3ba	4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	2	2027	21000	tuition		2026-09-04 17:37:34.840618+00	2026-09-04 17:39:07.519811+00
40ae01e4-c8e2-41ae-ba71-8a3af64c1445	4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	3	2027	21000	tuition		2026-09-04 17:37:34.840618+00	2026-09-04 17:39:07.519811+00
e5769539-cf77-454f-8fa6-80c745a80ac9	4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	4	2027	21000	tuition		2026-09-04 17:37:34.840618+00	2026-09-04 17:39:07.519811+00
2fc5ba17-8a12-4dbd-8eaa-b0ed07543b0e	4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	5	2027	21000	tuition		2026-09-04 17:37:34.840618+00	2026-09-04 17:39:07.519811+00
0c4b4374-44e2-4fd8-b50c-173572f9999a	4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	8	2026	23000	stationery		2026-09-04 17:37:34.840618+00	2026-09-04 17:39:07.519811+00
4c2bf100-bfa4-4eb2-9de9-b50779963a39	39abbb00-9c1f-47f2-acfd-b503ad5485e0	8	2026	6888	tuition		2026-09-04 17:37:50.500882+00	2026-09-04 17:39:24.514919+00
0448a6c9-8ad8-4dbf-afa8-198fd747a46c	39abbb00-9c1f-47f2-acfd-b503ad5485e0	9	2026	6888	tuition		2026-09-04 17:37:50.500882+00	2026-09-04 17:39:24.514919+00
17b43269-be6c-4dcb-a9b0-fe55abfcec25	39abbb00-9c1f-47f2-acfd-b503ad5485e0	10	2026	6888	tuition		2026-09-04 17:37:50.500882+00	2026-09-04 17:39:24.514919+00
7270579a-3bab-46ac-a32b-f0f442176850	39abbb00-9c1f-47f2-acfd-b503ad5485e0	11	2026	6888	tuition		2026-09-04 17:37:50.500882+00	2026-09-04 17:39:24.514919+00
f8ba86ec-a42d-44ac-98fa-b876fb4409b8	39abbb00-9c1f-47f2-acfd-b503ad5485e0	0	2027	6888	tuition		2026-09-04 17:37:50.500882+00	2026-09-04 17:39:24.514919+00
4e2e734f-2845-44c9-ab5a-bad64e719487	39abbb00-9c1f-47f2-acfd-b503ad5485e0	1	2027	6888	tuition		2026-09-04 17:37:50.500882+00	2026-09-04 17:39:24.514919+00
695b1bc6-640a-49bb-a478-5275ab4c73c5	39abbb00-9c1f-47f2-acfd-b503ad5485e0	2	2027	6888	tuition		2026-09-04 17:37:50.500882+00	2026-09-04 17:39:24.514919+00
75793b5e-cf19-4873-85d1-8f1faa26f3d8	39abbb00-9c1f-47f2-acfd-b503ad5485e0	3	2027	6888	tuition		2026-09-04 17:37:50.500882+00	2026-09-04 17:39:24.514919+00
37782e89-f357-4ed3-9efb-c5ca02e0f78e	39abbb00-9c1f-47f2-acfd-b503ad5485e0	4	2027	6888	tuition		2026-09-04 17:37:50.500882+00	2026-09-04 17:39:24.514919+00
282e3f3d-c437-4dcf-9983-a1f74aa59e90	39abbb00-9c1f-47f2-acfd-b503ad5485e0	5	2027	6888	tuition		2026-09-04 17:37:50.500882+00	2026-09-04 17:39:24.514919+00
cf7f5635-a1be-490b-97fd-3783de4aeb72	d11e2247-fdc4-493c-910f-b526aeaf09b5	8	2026	20000	tuition		2026-09-04 17:37:44.471554+00	2026-09-04 17:39:29.114896+00
2905234b-dee5-414f-aed7-2f08dfbd5160	d11e2247-fdc4-493c-910f-b526aeaf09b5	9	2026	20000	tuition		2026-09-04 17:37:44.471554+00	2026-09-04 17:39:29.114896+00
13ccce55-298e-47ad-b153-6dceabbba431	d11e2247-fdc4-493c-910f-b526aeaf09b5	10	2026	20000	tuition		2026-09-04 17:37:44.471554+00	2026-09-04 17:39:29.114896+00
70cc657a-c128-4130-8642-b3d0038cb705	d11e2247-fdc4-493c-910f-b526aeaf09b5	11	2026	20000	tuition		2026-09-04 17:37:44.471554+00	2026-09-04 17:39:29.114896+00
dac3d089-419b-4db2-8db5-3135ee7afbfe	d11e2247-fdc4-493c-910f-b526aeaf09b5	0	2027	20000	tuition		2026-09-04 17:37:44.471554+00	2026-09-04 17:39:29.114896+00
88477130-5980-4fa1-b0d4-fd362de5cf96	d11e2247-fdc4-493c-910f-b526aeaf09b5	1	2027	20000	tuition		2026-09-04 17:37:44.471554+00	2026-09-04 17:39:29.114896+00
292ea64d-0753-4557-b3db-5522ffcc51df	d11e2247-fdc4-493c-910f-b526aeaf09b5	2	2027	20000	tuition		2026-09-04 17:37:44.471554+00	2026-09-04 17:39:29.114896+00
e34e5de4-484b-4157-9a62-1b183e474fca	d11e2247-fdc4-493c-910f-b526aeaf09b5	3	2027	20000	tuition		2026-09-04 17:37:44.471554+00	2026-09-04 17:39:29.114896+00
27e53f9e-6645-48a7-b683-3e58b5a83d7d	d11e2247-fdc4-493c-910f-b526aeaf09b5	4	2027	20000	tuition		2026-09-04 17:37:44.471554+00	2026-09-04 17:39:29.114896+00
f94d40b1-4688-44b9-8575-107dfdfd124e	d11e2247-fdc4-493c-910f-b526aeaf09b5	5	2027	20000	tuition		2026-09-04 17:37:44.471554+00	2026-09-04 17:39:29.114896+00
c335fb0c-8f5e-4a4b-aa06-f08207fa1394	d11e2247-fdc4-493c-910f-b526aeaf09b5	8	2026	23000	stationery		2026-09-04 17:37:44.471554+00	2026-09-04 17:39:29.114896+00
15172ea3-132f-4f2f-9a98-3bd558bbb456	ab10bbdd-890e-44c0-abfe-86f9534c46bf	1	2027	16500	tuition		2026-09-04 17:37:24.906424+00	2026-09-04 17:39:53.192872+00
c08f92bc-dbde-4112-bdb6-8cd012de09f2	ab10bbdd-890e-44c0-abfe-86f9534c46bf	2	2027	16500	tuition		2026-09-04 17:37:24.906424+00	2026-09-04 17:39:53.192872+00
30e29e69-6ccc-4354-b8a1-7fb964a80af4	ab10bbdd-890e-44c0-abfe-86f9534c46bf	3	2027	16500	tuition		2026-09-04 17:37:24.906424+00	2026-09-04 17:39:53.192872+00
afca4e51-ed4d-4116-af3a-8a33a343acec	ab10bbdd-890e-44c0-abfe-86f9534c46bf	4	2027	16500	tuition		2026-09-04 17:37:24.906424+00	2026-09-04 17:39:53.192872+00
d1a5c6ca-8497-4d4d-be31-cc8b946d066f	ab10bbdd-890e-44c0-abfe-86f9534c46bf	5	2027	16500	tuition		2026-09-04 17:37:24.906424+00	2026-09-04 17:39:53.192872+00
081bff46-34af-4c41-8418-8959de1eaf1c	ab10bbdd-890e-44c0-abfe-86f9534c46bf	8	2026	23000	stationery		2026-09-04 17:37:24.906424+00	2026-09-04 17:39:53.192872+00
9168585c-1c1d-4719-89be-9f5c60364fed	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	8	2026	21000	tuition		2026-09-04 17:37:51.123551+00	2026-09-04 17:40:08.954813+00
66a25692-4904-42aa-8ca3-98448b79130c	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	9	2026	21000	tuition		2026-09-04 17:37:51.123551+00	2026-09-04 17:40:08.954813+00
ad6e2cae-bd31-4c05-ac67-116bd4b49f30	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	10	2026	21000	tuition		2026-09-04 17:37:51.123551+00	2026-09-04 17:40:08.954813+00
7032194f-c80c-4d98-884d-2236f2acefc7	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	11	2026	21000	tuition		2026-09-04 17:37:51.123551+00	2026-09-04 17:40:08.954813+00
7900e83a-3be1-4a72-85bb-60cc09407e16	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	0	2027	21000	tuition		2026-09-04 17:37:51.123551+00	2026-09-04 17:40:08.954813+00
4d841a37-7add-460a-9804-869df0c8bff9	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	1	2027	21000	tuition		2026-09-04 17:37:51.123551+00	2026-09-04 17:40:08.954813+00
e6ea8476-9b8b-437e-9e2b-cf0cc2e24788	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	2	2027	21000	tuition		2026-09-04 17:37:51.123551+00	2026-09-04 17:40:08.954813+00
61616771-9ff6-4dfa-831b-24a7624794d1	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	3	2027	21000	tuition		2026-09-04 17:37:51.123551+00	2026-09-04 17:40:08.954813+00
f7177d55-6042-42ce-a74e-1d3d7dda9efb	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	4	2027	21000	tuition		2026-09-04 17:37:51.123551+00	2026-09-04 17:40:08.954813+00
a0febd75-8e86-41bf-a87f-7d0094a294e0	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	8	2026	6888	tuition		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
897f3f71-6d72-49f9-82b2-1ec12ccafe65	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	9	2026	6888	tuition		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
c1037da0-08f9-4b19-8e25-8ad4dcdb2726	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	10	2026	6888	tuition		2026-09-04 17:37:30.121358+00	2026-11-24 14:10:55.969103+00
c8932a80-779a-4f2d-91d4-4975be3c041e	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	11	2026	6888	tuition		2026-09-04 17:37:30.121358+00	2026-11-24 14:10:55.969103+00
e9a87425-6e9b-485e-91f4-ba67459b9c45	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	0	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-11-24 14:10:55.969103+00
1d655849-529b-499e-ba02-ff172496bb23	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	1	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-11-24 14:10:55.969103+00
6c1fa4c2-0360-471c-9b4e-68e4fb3273f7	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	2	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-11-24 14:10:55.969103+00
b8b19c2f-2859-4aa9-b485-d5a26532f4a2	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	3	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-11-24 14:10:55.969103+00
19020577-8325-4618-a15e-f6a9473dda35	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	4	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-11-24 14:10:55.969103+00
2af9a2b0-fe74-484e-b0dc-198c9182a6ba	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	5	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-11-24 14:10:55.969103+00
4dd32ba4-9340-4db5-9b0c-3e77bb5d9a8b	eedb292f-fafc-443d-9206-ba5ff1fb9600	8	2026	6888	tuition		2026-09-04 17:37:39.44046+00	2026-11-25 15:05:35.778861+00
cf11464c-a7ce-4be7-aba5-f12b10980b5f	eedb292f-fafc-443d-9206-ba5ff1fb9600	9	2026	6888	tuition		2026-09-04 17:37:39.44046+00	2026-11-25 15:05:35.778861+00
56651e7e-83a6-4f76-bac9-de5d69df2be0	eedb292f-fafc-443d-9206-ba5ff1fb9600	10	2026	6888	tuition		2026-09-04 17:37:39.44046+00	2026-11-25 15:05:35.778861+00
79b22da7-1330-4c8b-8715-c3c1070665bc	eedb292f-fafc-443d-9206-ba5ff1fb9600	11	2026	6888	tuition		2026-09-04 17:37:39.44046+00	2026-11-25 15:05:35.778861+00
3689ef21-09fa-4a51-a19d-29c81834233b	eedb292f-fafc-443d-9206-ba5ff1fb9600	0	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-11-25 15:05:35.778861+00
e8cc116e-1658-4d21-ba77-145f0d462354	eedb292f-fafc-443d-9206-ba5ff1fb9600	1	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-11-25 15:05:35.778861+00
1a33285e-0c27-4668-9e48-aeac3ed6c4d0	eedb292f-fafc-443d-9206-ba5ff1fb9600	2	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-11-25 15:05:35.778861+00
5656e4f4-08e5-447e-9ced-bcc143de8476	eedb292f-fafc-443d-9206-ba5ff1fb9600	3	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-11-25 15:05:35.778861+00
bc742a75-78fc-4582-bad7-cf8fde8dd723	eedb292f-fafc-443d-9206-ba5ff1fb9600	4	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-11-25 15:05:35.778861+00
a910a9f0-1601-42fb-a919-5607413747a2	51d06f92-b878-41b8-91fb-6e645c42aae9	8	2026	200000	tuition		2026-09-04 17:37:35.858027+00	2026-09-05 15:33:09.829245+00
a513add1-4246-4d07-b38c-1b592999a72a	51d06f92-b878-41b8-91fb-6e645c42aae9	9	2026	0	tuition		2026-09-04 17:37:35.858027+00	2026-09-05 15:33:09.829245+00
0b122401-be40-4a7f-9661-d9ca5eb490a4	51d06f92-b878-41b8-91fb-6e645c42aae9	10	2026	0	tuition		2026-09-04 17:37:35.858027+00	2026-09-05 15:33:09.829245+00
d28ad45c-12c9-45e4-bffb-3a7e6e41f5f5	51d06f92-b878-41b8-91fb-6e645c42aae9	11	2026	0	tuition		2026-09-04 17:37:35.858027+00	2026-09-05 15:33:09.829245+00
4fafa776-40bd-4669-a592-c1a718d23aa8	51d06f92-b878-41b8-91fb-6e645c42aae9	0	2027	0	tuition		2026-09-04 17:37:35.858027+00	2026-09-05 15:33:09.829245+00
6add872c-4a20-4bc1-968f-f9aacdb1fa78	51d06f92-b878-41b8-91fb-6e645c42aae9	1	2027	0	tuition		2026-09-04 17:37:35.858027+00	2026-09-05 15:33:09.829245+00
49028419-363b-4dbb-8012-1aaae4823c79	51d06f92-b878-41b8-91fb-6e645c42aae9	2	2027	0	tuition		2026-09-04 17:37:35.858027+00	2026-09-05 15:33:09.829245+00
771d88a1-0fb1-4337-884d-f303a0ec94a9	51d06f92-b878-41b8-91fb-6e645c42aae9	3	2027	0	tuition		2026-09-04 17:37:35.858027+00	2026-09-05 15:33:09.829245+00
98cb41ea-dada-4b5e-9d96-57b95521d097	51d06f92-b878-41b8-91fb-6e645c42aae9	4	2027	0	tuition		2026-09-04 17:37:35.858027+00	2026-09-05 15:33:09.829245+00
a41e9a86-9e3d-4268-911c-dffe3943d24f	51d06f92-b878-41b8-91fb-6e645c42aae9	5	2027	0	tuition		2026-09-04 17:37:35.858027+00	2026-09-05 15:33:09.829245+00
e0bd0015-d967-42ef-bfc5-b8bd31aa2e35	88d33a87-485c-4478-8baf-36d36cd2eba5	8	2026	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
ff81b8e0-afeb-49f0-9145-82a5b91f0f6e	88d33a87-485c-4478-8baf-36d36cd2eba5	9	2026	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
7a60b584-d11a-4350-ab7b-b3b9b56143cc	88d33a87-485c-4478-8baf-36d36cd2eba5	10	2026	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
f3b55382-febe-4f00-94ea-9842bcf445a7	88d33a87-485c-4478-8baf-36d36cd2eba5	11	2026	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
8d64d280-8ec1-4f8a-8797-f51bd3435062	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	9	2026	6888	tuition		2026-09-04 17:37:26.130311+00	2026-10-12 07:57:24.1451+00
9cf1bdcb-f687-4710-b543-eecf532c08c3	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	10	2026	6888	tuition		2026-09-04 17:37:26.130311+00	2026-10-12 07:57:24.1451+00
2ce217cf-8bc1-42e0-8f15-f8dca812e123	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	11	2026	6888	tuition		2026-09-04 17:37:26.130311+00	2026-10-12 07:57:24.1451+00
ff0f6343-c98b-48ff-82da-2171b27f6581	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	0	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-10-12 07:57:24.1451+00
75d394c9-39df-429f-99dd-cd25ff501c29	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	1	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-10-12 07:57:24.1451+00
d7ca8363-4ce9-4c1e-8959-343d9f3121de	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	2	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-10-12 07:57:24.1451+00
e0c7daac-ce53-4a66-8c1a-287309d9ef02	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	3	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-10-12 07:57:24.1451+00
b579870a-ef22-4cec-942b-9da9f3f9fed9	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	4	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-10-12 07:57:24.1451+00
18fa0d7a-de3d-4595-b27d-99251f5876d0	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	5	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-10-12 07:57:24.1451+00
de1b8e6a-64a3-4c61-96d6-648a048eaadd	c4356507-a24c-4476-8058-028f3be92f62	10	2026	19000	tuition		2026-09-05 15:48:10.575134+00	2026-10-03 15:21:02.685416+00
d7617b2f-e5e2-452e-8689-8d07bc790f40	61049825-aeb0-4732-ba42-33068d173c73	10	2026	16000	tuition		2026-09-16 11:01:29.041352+00	2026-09-16 11:06:47.622385+00
18a0001c-07ca-4423-8891-cc9daf270f3e	3145e5b1-e8aa-4a90-8c50-0497d77c5240	8	2026	23000	tuition		2026-09-04 17:37:45.592975+00	2026-10-03 13:41:48.045536+00
7caf87a9-f69a-4e81-8ef7-77346a3b8bb6	3145e5b1-e8aa-4a90-8c50-0497d77c5240	9	2026	23000	tuition		2026-09-04 17:37:45.592975+00	2026-10-03 13:41:48.045536+00
fb6c0874-d009-4de2-8902-05cb9d97c427	3145e5b1-e8aa-4a90-8c50-0497d77c5240	10	2026	23000	tuition		2026-09-04 17:37:45.592975+00	2026-10-03 13:41:48.045536+00
d9b6e3d7-f057-4836-b687-eb4bc31be14c	51d06f92-b878-41b8-91fb-6e645c42aae9	8	2026	23000	stationery		2026-09-04 17:37:35.858027+00	2026-09-04 17:39:47.676644+00
1864afca-8709-4784-8d70-550a83708ec8	abb1a416-0c28-4a8e-a9af-b17c031d3629	8	2026	21000	tuition		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
b719e0b6-5370-4a10-ab70-058aec51d12d	abb1a416-0c28-4a8e-a9af-b17c031d3629	9	2026	21000	tuition		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
25da2127-42e2-4f22-a44e-f3480d2986f7	abb1a416-0c28-4a8e-a9af-b17c031d3629	10	2026	21000	tuition		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
50c78b59-a584-4ab1-8cd9-4330c9117a77	abb1a416-0c28-4a8e-a9af-b17c031d3629	11	2026	21000	tuition		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
792abcea-1545-4e47-a48c-f5e6c24df92d	abb1a416-0c28-4a8e-a9af-b17c031d3629	0	2027	21000	tuition		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
494646fc-39f5-411b-81e1-49af17b51b66	abb1a416-0c28-4a8e-a9af-b17c031d3629	1	2027	21000	tuition		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
4088cfa6-9bfc-47d7-a959-0da3d2254575	abb1a416-0c28-4a8e-a9af-b17c031d3629	2	2027	21000	tuition		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
3f5e975a-1b76-4ab9-bb4e-835607390fbf	abb1a416-0c28-4a8e-a9af-b17c031d3629	3	2027	21000	tuition		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
139292cb-73ab-4d9d-8170-8746556806d6	abb1a416-0c28-4a8e-a9af-b17c031d3629	4	2027	21000	tuition		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
392d8e70-ad96-48c2-9761-8958136163f8	abb1a416-0c28-4a8e-a9af-b17c031d3629	5	2027	21000	tuition		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
9c07d7d7-4ec7-4c36-8638-0f15375db561	d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	8	2026	21000	tuition		2026-09-04 17:37:40.578035+00	2026-09-04 17:40:30.965599+00
df5c3e1c-91ac-4e74-94f5-e578307cabcb	d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	9	2026	21000	tuition		2026-09-04 17:37:40.578035+00	2026-09-04 17:40:30.965599+00
fb53488c-e9c4-4f62-9616-9a34ccd4261e	d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	10	2026	21000	tuition		2026-09-04 17:37:40.578035+00	2026-09-04 17:40:30.965599+00
f043f9d0-d110-4b04-bdd3-583a603bdcac	d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	11	2026	21000	tuition		2026-09-04 17:37:40.578035+00	2026-09-04 17:40:30.965599+00
284e8ed2-ab4e-4fc8-8052-6cbc8c19816b	d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	0	2027	21000	tuition		2026-09-04 17:37:40.578035+00	2026-09-04 17:40:30.965599+00
88f92b47-d309-4854-bec2-61200159bac1	d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	1	2027	21000	tuition		2026-09-04 17:37:40.578035+00	2026-09-04 17:40:30.965599+00
e2512b61-c3b2-49df-817c-6f2203cdaaaa	d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	2	2027	21000	tuition		2026-09-04 17:37:40.578035+00	2026-09-04 17:40:30.965599+00
dda67f71-aa23-4a02-92de-2091f9c553a1	d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	3	2027	21000	tuition		2026-09-04 17:37:40.578035+00	2026-09-04 17:40:30.965599+00
147efdc8-8691-483a-93a4-a90a77ae9e22	d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	4	2027	21000	tuition		2026-09-04 17:37:40.578035+00	2026-09-04 17:40:30.965599+00
d25c3b4a-b52d-479d-ae8b-af157b58a551	d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	5	2027	21000	tuition		2026-09-04 17:37:40.578035+00	2026-09-04 17:40:30.965599+00
3d6d5099-3173-465b-8186-3fdb36cb1e9d	d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	8	2026	23000	stationery		2026-09-04 17:37:40.578035+00	2026-09-04 17:40:30.965599+00
ec4b28b4-c8c9-45eb-8f91-74a106256f18	3145e5b1-e8aa-4a90-8c50-0497d77c5240	11	2026	23000	tuition		2026-09-04 17:37:45.592975+00	2026-10-03 13:41:48.045536+00
59f39784-6bc9-4a34-b25b-51b9b3e8c834	3145e5b1-e8aa-4a90-8c50-0497d77c5240	0	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-10-03 13:41:48.045536+00
21fe0f33-f05a-4ec0-9960-9b082505c958	3145e5b1-e8aa-4a90-8c50-0497d77c5240	1	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-10-03 13:41:48.045536+00
714e8930-8732-4680-98b9-937be1f884c3	3145e5b1-e8aa-4a90-8c50-0497d77c5240	2	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-10-03 13:41:48.045536+00
7c55d161-201e-45ae-99ab-6b2fe76c8c18	3145e5b1-e8aa-4a90-8c50-0497d77c5240	3	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-10-03 13:41:48.045536+00
f882dc86-4a20-4692-8b6e-4b3b78c4a356	3145e5b1-e8aa-4a90-8c50-0497d77c5240	4	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-10-03 13:41:48.045536+00
4442a879-7ee7-4fd0-92de-c25921278127	3145e5b1-e8aa-4a90-8c50-0497d77c5240	5	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-10-03 13:41:48.045536+00
a858496d-ef98-4dc6-9142-9cf5a79cccc8	3145e5b1-e8aa-4a90-8c50-0497d77c5240	8	2026	23000	stationery		2026-09-04 17:37:45.592975+00	2026-10-03 13:41:48.045536+00
d2d430ae-ba05-43b2-b88b-3929bb043e4f	c4356507-a24c-4476-8058-028f3be92f62	11	2026	19000	tuition		2026-09-05 15:48:10.575134+00	2026-10-03 15:21:02.685416+00
a6ea1e99-eaa2-4a15-9822-8a1b8b42aeab	c4356507-a24c-4476-8058-028f3be92f62	0	2027	19000	tuition		2026-09-05 15:48:10.575134+00	2026-10-03 15:21:02.685416+00
1b1b5497-275f-4be0-a845-e89401c3b278	c4356507-a24c-4476-8058-028f3be92f62	1	2027	19000	tuition		2026-09-05 15:48:10.575134+00	2026-10-03 15:21:02.685416+00
5d6823d5-9b67-4788-86d4-6a19faab1c47	c4356507-a24c-4476-8058-028f3be92f62	2	2027	19000	tuition		2026-09-05 15:48:10.575134+00	2026-10-03 15:21:02.685416+00
e95f228f-8eb9-4050-81aa-61f6d7524d56	c4356507-a24c-4476-8058-028f3be92f62	3	2027	19000	tuition		2026-09-05 15:48:10.575134+00	2026-10-03 15:21:02.685416+00
0941a931-8010-4676-b2a5-51fcb1b18f4b	c4356507-a24c-4476-8058-028f3be92f62	4	2027	19000	tuition		2026-09-05 15:48:10.575134+00	2026-10-03 15:21:02.685416+00
ff3b1418-6b75-41e2-be60-bfdbe30e5102	c4356507-a24c-4476-8058-028f3be92f62	5	2027	19000	tuition		2026-09-05 15:48:10.575134+00	2026-10-03 15:21:02.685416+00
15637a0e-13f1-4567-8126-b689c268cfe5	c4356507-a24c-4476-8058-028f3be92f62	8	2026	20500	stationery		2026-09-05 15:48:10.575134+00	2026-10-03 15:21:02.685416+00
27948f28-b430-4134-b979-ab0c3a629fd5	c30dad44-5385-47a0-a91f-c2bbea984257	8	2026	22500	tuition		2026-09-04 17:37:32.585935+00	2026-10-02 07:09:47.968619+00
d98a07bc-d3c1-4299-9ce6-c56152f356e6	c30dad44-5385-47a0-a91f-c2bbea984257	9	2026	22500	tuition		2026-09-04 17:37:32.585935+00	2026-10-02 07:09:47.968619+00
02aaa596-c67c-4610-bb89-36197dcf375a	c30dad44-5385-47a0-a91f-c2bbea984257	10	2026	22500	tuition		2026-09-04 17:37:32.585935+00	2026-10-02 07:09:47.968619+00
b728ef10-1972-49b6-941e-d6586c2de67d	6de624ee-13ce-4017-9974-d10eeddbe0c9	8	2026	15800	tuition		2026-09-04 17:37:45.592976+00	2026-09-04 17:39:23.389383+00
18feb789-f803-47bf-a6eb-b6a43ef791c8	6de624ee-13ce-4017-9974-d10eeddbe0c9	9	2026	15800	tuition		2026-09-04 17:37:45.592976+00	2026-09-04 17:39:23.389383+00
bc13757d-c34a-4061-9822-a9430e73b644	6de624ee-13ce-4017-9974-d10eeddbe0c9	10	2026	15800	tuition		2026-09-04 17:37:45.592976+00	2026-09-04 17:39:23.389383+00
92281627-5687-465a-bac5-fe33d48aff6c	6de624ee-13ce-4017-9974-d10eeddbe0c9	11	2026	15800	tuition		2026-09-04 17:37:45.592976+00	2026-09-04 17:39:23.389383+00
f9ec6534-cd81-4a93-af5b-8f0c601ef6ed	6de624ee-13ce-4017-9974-d10eeddbe0c9	0	2027	15800	tuition		2026-09-04 17:37:45.592976+00	2026-09-04 17:39:23.389383+00
2229e4de-4cfb-4112-af8a-aaaa34b859fa	6de624ee-13ce-4017-9974-d10eeddbe0c9	1	2027	15800	tuition		2026-09-04 17:37:45.592976+00	2026-09-04 17:39:23.389383+00
3782eea6-84b9-4280-a805-b45189da68e2	6de624ee-13ce-4017-9974-d10eeddbe0c9	2	2027	15800	tuition		2026-09-04 17:37:45.592976+00	2026-09-04 17:39:23.389383+00
3aa53d17-3650-4953-a6dd-f7178394d86f	6de624ee-13ce-4017-9974-d10eeddbe0c9	3	2027	15800	tuition		2026-09-04 17:37:45.592976+00	2026-09-04 17:39:23.389383+00
10faa4b7-8fb4-41f0-ba00-ea700fbb0d62	6de624ee-13ce-4017-9974-d10eeddbe0c9	4	2027	15800	tuition		2026-09-04 17:37:45.592976+00	2026-09-04 17:39:23.389383+00
333f6a3b-c7ab-4f36-905d-03b3e6c15a04	6de624ee-13ce-4017-9974-d10eeddbe0c9	5	2027	15800	tuition		2026-09-04 17:37:45.592976+00	2026-09-04 17:39:23.389383+00
d37e4254-492e-4bcf-828d-b42347819dfe	6de624ee-13ce-4017-9974-d10eeddbe0c9	8	2026	23000	stationery		2026-09-04 17:37:45.592976+00	2026-09-04 17:39:23.389383+00
4eb89db6-a215-487f-beae-46cf802f630e	fda0d310-9183-4c6c-904d-ff5bba6793fc	10	2026	6900	tuition		2026-09-04 17:37:36.988439+00	2026-10-10 09:32:04.531016+00
b8dbbdf4-99ee-4711-8d87-1332a8185976	fda0d310-9183-4c6c-904d-ff5bba6793fc	9	2026	6900	tuition		2026-09-04 17:37:36.988439+00	2026-10-09 09:39:15.844738+00
56fc79ea-b098-4a21-b1eb-60ea0dbde4bb	fda0d310-9183-4c6c-904d-ff5bba6793fc	11	2026	6900	tuition		2026-09-04 17:37:36.988439+00	2026-12-04 09:25:41.838351+00
7b4cc89c-39bd-4be0-94e2-81eea53e60c0	3e631836-51c5-4de7-97bd-364a3a12224a	8	2026	17225	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:10:53.639317+00
9325ac5d-0e9e-41dc-aae8-019b23772774	fda0d310-9183-4c6c-904d-ff5bba6793fc	0	2027	6882	tuition		2026-09-04 17:37:36.988439+00	2026-12-04 09:25:41.838351+00
00cfe51a-dde7-4f16-a742-24fe53a6ec06	fda0d310-9183-4c6c-904d-ff5bba6793fc	1	2027	6882	tuition		2026-09-04 17:37:36.988439+00	2026-12-04 09:25:41.838351+00
2b3c28a4-db59-46f6-87fe-2deed7034b81	fda0d310-9183-4c6c-904d-ff5bba6793fc	2	2027	6882	tuition		2026-09-04 17:37:36.988439+00	2026-12-04 09:25:41.838351+00
35bb0dcc-8e30-4b27-94bd-fc7eb72f3bb6	fda0d310-9183-4c6c-904d-ff5bba6793fc	3	2027	6882	tuition		2026-09-04 17:37:36.988439+00	2026-12-04 09:25:41.838351+00
64e2cecc-2c72-41c2-b2ee-9b35e8e2f567	fda0d310-9183-4c6c-904d-ff5bba6793fc	4	2027	6882	tuition		2026-09-04 17:37:36.988439+00	2026-12-04 09:25:41.838351+00
8049b582-c3e5-4ee6-82ea-3c07743554ed	fda0d310-9183-4c6c-904d-ff5bba6793fc	5	2027	6882	tuition		2026-09-04 17:37:36.988439+00	2026-12-04 09:25:41.838351+00
6e13ee39-abfa-4e5f-bd2d-d93e6928352a	ddab46bf-4161-466a-9798-bf18ba05eabb	8	2026	22500	tuition		2026-09-04 17:37:55.528811+00	2026-09-04 17:39:43.143573+00
688dedd4-d404-43c3-a393-31091c572998	ddab46bf-4161-466a-9798-bf18ba05eabb	9	2026	22500	tuition		2026-09-04 17:37:55.528811+00	2026-09-04 17:39:43.143573+00
f53b316d-c069-4bb3-b107-08b35cae11fc	ddab46bf-4161-466a-9798-bf18ba05eabb	10	2026	22500	tuition		2026-09-04 17:37:55.528811+00	2026-09-04 17:39:43.143573+00
83b2a857-aab2-43e6-8721-ab291381cdbb	ddab46bf-4161-466a-9798-bf18ba05eabb	11	2026	22500	tuition		2026-09-04 17:37:55.528811+00	2026-09-04 17:39:43.143573+00
950da875-e76f-4c75-ada7-7c11105bec13	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	8	2026	22500	tuition		2026-09-04 17:37:41.797538+00	2026-09-04 17:39:50.931408+00
1ad0be50-1c4f-4a03-afe9-22547891a56a	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	9	2026	22500	tuition		2026-09-04 17:37:41.797538+00	2026-09-04 17:39:50.931408+00
5c00d4ce-0dd9-4302-ae14-a04df2615c0e	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	10	2026	22500	tuition		2026-09-04 17:37:41.797538+00	2026-09-04 17:39:50.931408+00
f0b16bf7-518e-48eb-aebb-101cc14382fd	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	11	2026	22500	tuition		2026-09-04 17:37:41.797538+00	2026-09-04 17:39:50.931408+00
1cf4ecf3-92c3-4d8e-9f88-92a13f0de068	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	0	2027	22500	tuition		2026-09-04 17:37:41.797538+00	2026-09-04 17:39:50.931408+00
5ece9b18-1c0f-4248-8f58-eea2bc9c4c5d	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	1	2027	22500	tuition		2026-09-04 17:37:41.797538+00	2026-09-04 17:39:50.931408+00
e4e78949-efad-45ea-98df-19616e58a4bf	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	2	2027	22500	tuition		2026-09-04 17:37:41.797538+00	2026-09-04 17:39:50.931408+00
96a652af-ecec-4f3a-bc8f-c6c9b2791640	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	3	2027	22500	tuition		2026-09-04 17:37:41.797538+00	2026-09-04 17:39:50.931408+00
07d3dfc2-3395-40db-8da4-da3ef63a0550	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	4	2027	22500	tuition		2026-09-04 17:37:41.797538+00	2026-09-04 17:39:50.931408+00
e605c14f-eaa5-4ba5-9ca8-10c630a70838	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	5	2027	22500	tuition		2026-09-04 17:37:41.797538+00	2026-09-04 17:39:50.931408+00
76c363db-e7f4-4c6f-b0a4-7f401fc8804c	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	8	2026	23000	stationery		2026-09-04 17:37:41.797538+00	2026-09-04 17:39:50.931408+00
8b278ee5-02d5-424e-95a2-4a7934caa94e	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	8	2026	16500	tuition		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
e875df9a-ef6e-492b-af71-9eac0b3c0d24	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	9	2026	16500	tuition		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
ee958a39-48b2-4165-9122-51f66aeddead	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	10	2026	16500	tuition		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
df73f1a8-0b75-4d45-8a53-a8360ffa6852	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	11	2026	16500	tuition		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
4d85708f-a42d-477b-a197-5d2bf9ba17f6	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	0	2027	16500	tuition		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
2036f03c-d048-43f9-a1a9-1f76bba6a245	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	1	2027	16500	tuition		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
d9bcc071-421a-4e00-a06e-cca4859d3126	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	2	2027	16500	tuition		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
7de2e6b3-d47e-4635-9bb1-f8284b48dd21	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	3	2027	16500	tuition		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
285ad526-2766-4b7e-bf9c-c4a5fecc2154	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	4	2027	16500	tuition		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
602d1b34-77df-44e5-b876-0424435ab153	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	5	2027	16500	tuition		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
fc2869db-0e57-417a-aa4f-e38a33e17b17	fda0d310-9183-4c6c-904d-ff5bba6793fc	8	2026	6888	tuition		2026-09-04 17:37:36.988439+00	2026-09-04 17:40:07.72642+00
bbcfec85-562e-451d-87b6-475012cc33ac	fda0d310-9183-4c6c-904d-ff5bba6793fc	8	2026	16100	stationery		2026-09-04 17:37:36.988439+00	2026-09-04 17:40:07.72642+00
931209a4-d6a2-4be0-b2f6-f45955702c2b	833fd3bc-5969-487b-bab2-1083d85a635e	8	2026	21000	tuition		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
305ee868-15f9-4c7b-9737-521db078a40d	833fd3bc-5969-487b-bab2-1083d85a635e	9	2026	21000	tuition		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
71b36c3b-28ba-43d5-92b9-3c3768335868	833fd3bc-5969-487b-bab2-1083d85a635e	10	2026	21000	tuition		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
f5575e01-e7c7-4316-a33f-a1141e8dd413	833fd3bc-5969-487b-bab2-1083d85a635e	11	2026	21000	tuition		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
20c1dff1-0497-489e-9383-a6d981761e91	833fd3bc-5969-487b-bab2-1083d85a635e	0	2027	21000	tuition		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
a0b9594b-2f96-421c-9fb7-4512d09d42ac	833fd3bc-5969-487b-bab2-1083d85a635e	1	2027	21000	tuition		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
de6b7969-8e69-4a44-9db7-92f9beb7a8e3	833fd3bc-5969-487b-bab2-1083d85a635e	2	2027	21000	tuition		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
42e8c0ee-a7db-4d09-ab1d-598cae5e4c2d	833fd3bc-5969-487b-bab2-1083d85a635e	3	2027	21000	tuition		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
1e7cc633-b72c-4b35-99a6-d740c3db4519	833fd3bc-5969-487b-bab2-1083d85a635e	4	2027	21000	tuition		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
a8a87aa8-e61f-414e-9edf-959303a3cb87	833fd3bc-5969-487b-bab2-1083d85a635e	5	2027	21000	tuition		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
d6d92270-5ef6-441c-baef-380e46a23eb7	c30dad44-5385-47a0-a91f-c2bbea984257	11	2026	22500	tuition		2026-09-04 17:37:32.585935+00	2026-10-02 07:09:47.968619+00
0a73d3df-ed81-4366-aee2-132a11912efd	c30dad44-5385-47a0-a91f-c2bbea984257	0	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-10-02 07:09:47.968619+00
af2d8eb0-23e3-43d2-801a-f2b80d7e6610	c30dad44-5385-47a0-a91f-c2bbea984257	1	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-10-02 07:09:47.968619+00
b8fd2be1-9533-46bc-89f6-842ab60fc060	c30dad44-5385-47a0-a91f-c2bbea984257	2	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-10-02 07:09:47.968619+00
1a9b770d-898c-4b9a-a6d1-5843a7b23cdf	c30dad44-5385-47a0-a91f-c2bbea984257	3	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-10-02 07:09:47.968619+00
65bb7c0c-0eb2-440c-823f-913ee71fc391	c30dad44-5385-47a0-a91f-c2bbea984257	4	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-10-02 07:09:47.968619+00
acae7fe9-8886-4658-a7b7-3b560b3e4db8	c30dad44-5385-47a0-a91f-c2bbea984257	5	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-10-02 07:09:47.968619+00
1c214eb7-34fe-40e3-a9ac-9ebdb7f6f9c1	003a81d5-bd31-4912-9da9-ab566a1e9719	8	2026	10480	tuition		2026-09-04 17:37:47.757172+00	2026-12-11 16:25:20.647405+00
10708949-697b-40a9-bcaa-0c5580881336	3e631836-51c5-4de7-97bd-364a3a12224a	9	2026	18775	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:10:53.639317+00
b158b6b0-182c-4b35-b090-3fa06656f57b	139186b1-c3cf-447e-bd3f-da13bb385d24	8	2026	16000	tuition		2026-09-04 17:37:42.929776+00	2026-09-04 17:39:26.871044+00
85a708fc-2ca1-4f75-bec3-fee1a8e3df37	139186b1-c3cf-447e-bd3f-da13bb385d24	9	2026	16000	tuition		2026-09-04 17:37:42.929776+00	2026-09-04 17:39:26.871044+00
6451d296-215c-471a-8ca1-ff74cfda66f1	139186b1-c3cf-447e-bd3f-da13bb385d24	10	2026	16000	tuition		2026-09-04 17:37:42.929776+00	2026-09-04 17:39:26.871044+00
2fdf7e2d-fa52-4583-ae9c-a4e1aa1f4dde	139186b1-c3cf-447e-bd3f-da13bb385d24	11	2026	16000	tuition		2026-09-04 17:37:42.929776+00	2026-09-04 17:39:26.871044+00
290e0690-577b-48d6-9df7-72f768b7ea33	139186b1-c3cf-447e-bd3f-da13bb385d24	0	2027	16000	tuition		2026-09-04 17:37:42.929776+00	2026-09-04 17:39:26.871044+00
ed3a1527-a5c2-47b3-abd4-0a2659c7495d	139186b1-c3cf-447e-bd3f-da13bb385d24	1	2027	16000	tuition		2026-09-04 17:37:42.929776+00	2026-09-04 17:39:26.871044+00
0618b07e-6a36-434c-a016-3ef8fe3e486a	139186b1-c3cf-447e-bd3f-da13bb385d24	2	2027	16000	tuition		2026-09-04 17:37:42.929776+00	2026-09-04 17:39:26.871044+00
d1b7094d-c663-4b25-86d5-363ba7c4e0a7	139186b1-c3cf-447e-bd3f-da13bb385d24	3	2027	16000	tuition		2026-09-04 17:37:42.929776+00	2026-09-04 17:39:26.871044+00
91bcac0f-b11a-4dfc-afb8-39c22e57c740	139186b1-c3cf-447e-bd3f-da13bb385d24	4	2027	16000	tuition		2026-09-04 17:37:42.929776+00	2026-09-04 17:39:26.871044+00
986874fb-e77f-48c9-9a90-4e46785c686e	139186b1-c3cf-447e-bd3f-da13bb385d24	5	2027	16000	tuition		2026-09-04 17:37:42.929776+00	2026-09-04 17:39:26.871044+00
fd0d2c5a-568e-4305-9ff7-65201aaf7ee3	139186b1-c3cf-447e-bd3f-da13bb385d24	8	2026	23000	stationery		2026-09-04 17:37:42.929776+00	2026-09-04 17:39:26.871044+00
7fd1ffd8-90e7-483e-9461-f2e0f3cd3781	22b5edc3-541d-4dbe-abe9-c1610045307a	8	2026	20000	tuition		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
82b569e6-50f9-428c-b42b-bc1099addfec	22b5edc3-541d-4dbe-abe9-c1610045307a	9	2026	20000	tuition		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
21aa15f5-a788-42ef-8737-acc2c8e77d15	22b5edc3-541d-4dbe-abe9-c1610045307a	10	2026	20000	tuition		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
4b6f88fd-d318-445e-a187-a17a1fa76108	22b5edc3-541d-4dbe-abe9-c1610045307a	11	2026	20000	tuition		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
6bf9d94d-db9e-4c39-8c2f-c93a6c90262f	22b5edc3-541d-4dbe-abe9-c1610045307a	0	2027	20000	tuition		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
6a32e9ee-73bf-4412-9815-632e4d4f302b	22b5edc3-541d-4dbe-abe9-c1610045307a	1	2027	20000	tuition		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
2ee3648c-5859-4ef7-ade5-4f81fa1c6f63	22b5edc3-541d-4dbe-abe9-c1610045307a	2	2027	20000	tuition		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
dfd4d3ea-aa1c-404e-99b3-e14413031433	22b5edc3-541d-4dbe-abe9-c1610045307a	3	2027	20000	tuition		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
525c94fc-d780-4e2a-822b-6621893a49c0	22b5edc3-541d-4dbe-abe9-c1610045307a	4	2027	20000	tuition		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
377d5745-8f16-47bf-be2a-c736c6481462	22b5edc3-541d-4dbe-abe9-c1610045307a	5	2027	20000	tuition		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
21369e09-2faa-4b28-b567-f5a5324a340b	003a81d5-bd31-4912-9da9-ab566a1e9719	9	2026	10480	tuition		2026-09-04 17:37:47.757172+00	2026-12-11 16:25:20.647405+00
6e8b59d1-f42e-4535-9355-b10f6851a7af	003a81d5-bd31-4912-9da9-ab566a1e9719	10	2026	10480	tuition		2026-09-04 17:37:47.757172+00	2026-12-11 16:25:20.647405+00
05e465a7-ac61-4e61-9d19-42b057e3e651	003a81d5-bd31-4912-9da9-ab566a1e9719	11	2026	10480	tuition		2026-09-04 17:37:47.757172+00	2026-12-11 16:25:20.647405+00
2b982b9f-3469-4c69-97a5-3e3fc44e4d58	5b80a4aa-0051-4eb7-810f-90454a0d3f93	8	2026	21000	tuition		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
d4491d02-aa82-49ea-acc5-c91a1924d444	5b80a4aa-0051-4eb7-810f-90454a0d3f93	9	2026	21000	tuition		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
e8809a93-5ec9-4bbb-a700-499403c00bcb	5b80a4aa-0051-4eb7-810f-90454a0d3f93	10	2026	21000	tuition		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
de9dded9-b0e7-49f7-914a-1b9558f7ba1f	5b80a4aa-0051-4eb7-810f-90454a0d3f93	11	2026	21000	tuition		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
9caa7194-f292-4e4f-a4bc-70b0f8476e22	5b80a4aa-0051-4eb7-810f-90454a0d3f93	0	2027	21000	tuition		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
12a050d1-5d6a-4e33-a30b-1cb53c8b1e44	5b80a4aa-0051-4eb7-810f-90454a0d3f93	1	2027	21000	tuition		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
f8cb43ca-f7b5-4e9d-b642-848047680d0a	5b80a4aa-0051-4eb7-810f-90454a0d3f93	2	2027	21000	tuition		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
b60b52e7-bc6a-4c5f-a57e-c8b53e99e2fe	5b80a4aa-0051-4eb7-810f-90454a0d3f93	3	2027	21000	tuition		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
ae71190b-fd11-4f4b-a2eb-dc2cd0866906	5b80a4aa-0051-4eb7-810f-90454a0d3f93	4	2027	21000	tuition		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
2e46e5f3-26ca-4586-b148-e77f2308ac49	5b80a4aa-0051-4eb7-810f-90454a0d3f93	5	2027	21000	tuition		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
43f1dd86-13d9-4fbf-9299-3e7bff452286	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	8	2026	6888	tuition		2026-09-04 17:37:29.07301+00	2026-09-04 17:40:16.628985+00
3f2eb391-cdc5-424c-8e29-30f5565432ae	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	9	2026	6888	tuition		2026-09-04 17:37:29.07301+00	2026-09-04 17:40:16.628985+00
66dc5207-d841-41a0-9bbb-91536f56e5a1	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	10	2026	6888	tuition		2026-09-04 17:37:29.07301+00	2026-09-04 17:40:16.628985+00
982c213a-ddb9-43b3-b72f-90ed21ecf7e0	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	11	2026	6888	tuition		2026-09-04 17:37:29.07301+00	2026-09-04 17:40:16.628985+00
50237677-d905-4eb6-b81c-f70476a68722	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	0	2027	6888	tuition		2026-09-04 17:37:29.07301+00	2026-09-04 17:40:16.628985+00
e43b38fb-10f9-4e9f-bb83-3f951f551af5	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	1	2027	6888	tuition		2026-09-04 17:37:29.07301+00	2026-09-04 17:40:16.628985+00
c74861e2-7fb8-4de5-bfc2-e846d656380e	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	2	2027	6888	tuition		2026-09-04 17:37:29.07301+00	2026-09-04 17:40:16.628985+00
c2b71078-7cf8-44fb-a827-754d208c18c2	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	3	2027	6888	tuition		2026-09-04 17:37:29.07301+00	2026-09-04 17:40:16.628985+00
4d83555e-375b-41fa-a0e8-0329df0fbf4b	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	4	2027	6888	tuition		2026-09-04 17:37:29.07301+00	2026-09-04 17:40:16.628985+00
47806b08-5175-4855-9c96-c3e2a8ac1cbc	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	5	2027	6888	tuition		2026-09-04 17:37:29.07301+00	2026-09-04 17:40:16.628985+00
0dfd8023-e971-4c9b-87ad-2bd5f1e18bdf	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	8	2026	16100	stationery		2026-09-04 17:37:29.07301+00	2026-09-04 17:40:16.628985+00
d3a0e0e8-cf1e-4612-a3f6-393e117d015e	0497efd0-0b65-43dd-b1f4-68adc74f0e0b	8	2026	6888	tuition		2026-09-04 17:37:38.217328+00	2026-09-04 17:40:22.276992+00
43265c66-bc76-4451-b374-af88bcc118bf	0497efd0-0b65-43dd-b1f4-68adc74f0e0b	9	2026	6888	tuition		2026-09-04 17:37:38.217328+00	2026-09-04 17:40:22.276992+00
fc5115cb-158d-4dfa-b54c-29c13456cb24	0497efd0-0b65-43dd-b1f4-68adc74f0e0b	10	2026	6888	tuition		2026-09-04 17:37:38.217328+00	2026-09-04 17:40:22.276992+00
f87870b2-52ee-4776-bd83-63475eed1e87	0497efd0-0b65-43dd-b1f4-68adc74f0e0b	11	2026	6888	tuition		2026-09-04 17:37:38.217328+00	2026-09-04 17:40:22.276992+00
8c7f817b-930b-4072-96ff-233f6f754c06	0497efd0-0b65-43dd-b1f4-68adc74f0e0b	0	2027	6888	tuition		2026-09-04 17:37:38.217328+00	2026-09-04 17:40:22.276992+00
42cd9f04-c747-4190-abe9-fbac77762d87	0497efd0-0b65-43dd-b1f4-68adc74f0e0b	1	2027	6888	tuition		2026-09-04 17:37:38.217328+00	2026-09-04 17:40:22.276992+00
86f0f9dc-aa92-4163-bdaf-63f5bfdcd46e	0497efd0-0b65-43dd-b1f4-68adc74f0e0b	2	2027	6888	tuition		2026-09-04 17:37:38.217328+00	2026-09-04 17:40:22.276992+00
fdb34c57-ff27-4872-8b6d-6456292d6f96	0497efd0-0b65-43dd-b1f4-68adc74f0e0b	3	2027	6888	tuition		2026-09-04 17:37:38.217328+00	2026-09-04 17:40:22.276992+00
a8c70e15-7158-49aa-8970-ad9c50c49193	0497efd0-0b65-43dd-b1f4-68adc74f0e0b	4	2027	6888	tuition		2026-09-04 17:37:38.217328+00	2026-09-04 17:40:22.276992+00
079b9abe-99fc-48a2-b8fb-b9226c283da3	0497efd0-0b65-43dd-b1f4-68adc74f0e0b	5	2027	6888	tuition		2026-09-04 17:37:38.217328+00	2026-09-04 17:40:22.276992+00
1c18c0a7-f507-40fd-8f7e-f06d78849f03	0497efd0-0b65-43dd-b1f4-68adc74f0e0b	8	2026	16100	stationery		2026-09-04 17:37:38.217328+00	2026-09-04 17:40:22.276992+00
2b560596-a473-4302-8603-787476000a34	8603d6ee-0683-47bf-8d9f-227c38914369	8	2026	21000	tuition		2026-09-04 17:37:54.399987+00	2026-09-04 17:40:33.057848+00
e40ddc53-8fc5-4495-bd65-689782fd2928	8603d6ee-0683-47bf-8d9f-227c38914369	9	2026	21000	tuition		2026-09-04 17:37:54.399987+00	2026-09-04 17:40:33.057848+00
836275a4-fea1-4b6d-b00f-45edfc001fac	8603d6ee-0683-47bf-8d9f-227c38914369	10	2026	21000	tuition		2026-09-04 17:37:54.399987+00	2026-09-04 17:40:33.057848+00
a013c1ae-5507-4214-b3dd-954bdfc6c222	8603d6ee-0683-47bf-8d9f-227c38914369	11	2026	21000	tuition		2026-09-04 17:37:54.399987+00	2026-09-04 17:40:33.057848+00
07d1d85e-4a34-449f-a916-84a059c5e392	003a81d5-bd31-4912-9da9-ab566a1e9719	0	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-12-11 16:25:20.647405+00
5a29a2c0-f3e8-46cd-9c8e-6f695708c8c5	003a81d5-bd31-4912-9da9-ab566a1e9719	1	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-12-11 16:25:20.647405+00
7a6c7226-453d-4876-8189-1062c3205504	003a81d5-bd31-4912-9da9-ab566a1e9719	2	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-12-11 16:25:20.647405+00
7b8100a9-00ea-436a-a4c9-8e9e54690020	003a81d5-bd31-4912-9da9-ab566a1e9719	3	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-12-11 16:25:20.647405+00
77bf243e-aa84-4e13-9fcd-6b781e1e53a3	003a81d5-bd31-4912-9da9-ab566a1e9719	4	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-12-11 16:25:20.647405+00
b94140ca-4677-49ba-a5de-b362108e9229	88d33a87-485c-4478-8baf-36d36cd2eba5	0	2027	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
42a3e5bb-7b14-49f8-bf7f-e6a4910575ee	88d33a87-485c-4478-8baf-36d36cd2eba5	1	2027	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
4787a947-1eba-46fe-8957-8d2a85a9cd98	88d33a87-485c-4478-8baf-36d36cd2eba5	2	2027	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
c6c767c1-be1c-4f67-b57a-a2cac652dbe2	88d33a87-485c-4478-8baf-36d36cd2eba5	3	2027	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
342d4c43-61f7-4d5b-9c9c-92327060816a	88d33a87-485c-4478-8baf-36d36cd2eba5	4	2027	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
b1a9f746-67eb-4b87-812a-11bf7ee7330e	88d33a87-485c-4478-8baf-36d36cd2eba5	5	2027	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
6ee421ff-c2b3-4030-9dc6-e3006750e384	88d33a87-485c-4478-8baf-36d36cd2eba5	8	2026	23000	stationery		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
077ddffc-c782-4207-9a25-18fb1e338a31	892d355c-8e96-48a6-a07b-41ae8d8d8991	8	2026	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
23c21783-8d53-4c00-8d13-30ec893923d8	892d355c-8e96-48a6-a07b-41ae8d8d8991	9	2026	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
5c1dff33-9386-42b9-900c-1b48beffb547	892d355c-8e96-48a6-a07b-41ae8d8d8991	10	2026	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
8440fdcf-a9d7-4cad-9f60-398bb478e12f	892d355c-8e96-48a6-a07b-41ae8d8d8991	11	2026	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
720eadf5-0514-46fb-9e58-f91f7036fcf1	892d355c-8e96-48a6-a07b-41ae8d8d8991	0	2027	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
2c3f47de-473d-4ba1-8b9f-86faed019789	892d355c-8e96-48a6-a07b-41ae8d8d8991	1	2027	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
a043cb57-8e0b-4c86-a182-9425f189e3d0	892d355c-8e96-48a6-a07b-41ae8d8d8991	2	2027	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
036bf03b-7e10-4ca4-9594-80390cbf4a21	892d355c-8e96-48a6-a07b-41ae8d8d8991	3	2027	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
4ad5c9dc-26c4-48f2-b8dd-b858829ff66d	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	9	2026	14300	stationery		2026-09-05 16:08:55.18036+00	2026-09-24 12:56:06.004079+00
4035bd4d-3684-4b66-a6d6-114ba57c545e	cbffbb02-9eaa-4147-a228-e48b67c87c3d	9	2026	10000	tuition		2026-09-04 17:37:51.546158+00	2026-10-06 16:02:00.716985+00
59234b59-0967-4369-924f-b886fda46e39	cbffbb02-9eaa-4147-a228-e48b67c87c3d	11	2026	10000	tuition		2026-09-04 17:37:51.546158+00	2026-12-07 10:44:08.966942+00
cd639a50-8248-4db3-ad21-0ae8ff6fa9f7	cbffbb02-9eaa-4147-a228-e48b67c87c3d	0	2027	9650	tuition		2026-09-04 17:37:51.546158+00	2026-12-07 10:44:08.966942+00
f25a20da-714a-4413-b9e3-da4fa5099c2b	cbffbb02-9eaa-4147-a228-e48b67c87c3d	1	2027	9650	tuition		2026-09-04 17:37:51.546158+00	2026-12-07 10:44:08.966942+00
9ab3f46e-79b0-4ef3-9c0e-ec8271607c92	cbffbb02-9eaa-4147-a228-e48b67c87c3d	2	2027	9650	tuition		2026-09-04 17:37:51.546158+00	2026-12-07 10:44:08.966942+00
b9b2c12c-6d3f-4e51-ae22-b70eb559f7cd	cbffbb02-9eaa-4147-a228-e48b67c87c3d	3	2027	9650	tuition		2026-09-04 17:37:51.546158+00	2026-12-07 10:44:08.966942+00
22a5d292-5f09-4586-9daf-a5da5dc901ca	cbffbb02-9eaa-4147-a228-e48b67c87c3d	4	2027	9650	tuition		2026-09-04 17:37:51.546158+00	2026-12-07 10:44:08.966942+00
317fe684-e324-47d7-8f78-4bc1d06647b0	546dcb16-c912-4af7-8a16-1538e66f5ec4	8	2026	6880	tuition		2026-09-04 17:38:01.268611+00	2026-12-13 12:12:47.317237+00
959a478f-9408-4c50-9bc0-fcfd2d3c9028	b3f1dc6f-f85a-45d8-bd2b-8750276118e0	8	2026	6888	tuition		2026-09-04 17:37:52.245702+00	2026-09-04 17:40:15.511802+00
8fb9516e-95a0-42ef-8987-a5d9bde9d477	b3f1dc6f-f85a-45d8-bd2b-8750276118e0	9	2026	6888	tuition		2026-09-04 17:37:52.245702+00	2026-09-04 17:40:15.511802+00
7766f9a7-57f6-4740-80e8-377b514445b4	b3f1dc6f-f85a-45d8-bd2b-8750276118e0	10	2026	6888	tuition		2026-09-04 17:37:52.245702+00	2026-09-04 17:40:15.511802+00
3018ba75-0614-4b8d-9753-8ab46479c858	b3f1dc6f-f85a-45d8-bd2b-8750276118e0	11	2026	6888	tuition		2026-09-04 17:37:52.245702+00	2026-09-04 17:40:15.511802+00
1ac55300-7b19-4f0c-a486-eaa7b3a94ae7	b3f1dc6f-f85a-45d8-bd2b-8750276118e0	0	2027	6888	tuition		2026-09-04 17:37:52.245702+00	2026-09-04 17:40:15.511802+00
04cc540d-dadd-4ec2-b552-d67cdf55091a	b3f1dc6f-f85a-45d8-bd2b-8750276118e0	1	2027	6888	tuition		2026-09-04 17:37:52.245702+00	2026-09-04 17:40:15.511802+00
49545afb-129f-4402-a493-a8fea3d9da16	b3f1dc6f-f85a-45d8-bd2b-8750276118e0	2	2027	6888	tuition		2026-09-04 17:37:52.245702+00	2026-09-04 17:40:15.511802+00
2ba7638c-f10c-4eaf-a713-12ee1a9c893d	b3f1dc6f-f85a-45d8-bd2b-8750276118e0	3	2027	6888	tuition		2026-09-04 17:37:52.245702+00	2026-09-04 17:40:15.511802+00
da64fb59-e124-4965-9d7d-d35f73192f6f	b3f1dc6f-f85a-45d8-bd2b-8750276118e0	4	2027	6888	tuition		2026-09-04 17:37:52.245702+00	2026-09-04 17:40:15.511802+00
b42c67c1-b1b1-4a92-9ccb-a805a820672e	b3f1dc6f-f85a-45d8-bd2b-8750276118e0	5	2027	6888	tuition		2026-09-04 17:37:52.245702+00	2026-09-04 17:40:15.511802+00
dc67b314-d332-4dc5-8c27-da0b5db87c98	b3f1dc6f-f85a-45d8-bd2b-8750276118e0	8	2026	16100	stationery		2026-09-04 17:37:52.245702+00	2026-09-04 17:40:15.511802+00
a6b86d15-2414-41e2-bf71-a6d00c01fc48	cbffbb02-9eaa-4147-a228-e48b67c87c3d	10	2026	10000	tuition		2026-09-04 17:37:51.546158+00	2026-11-05 10:58:23.032985+00
063f73ca-7499-4252-97ee-0b75d84440bd	922db9a0-e7c9-45c9-99c9-d8d260b35463	8	2026	9490	tuition		2026-09-04 17:37:59.018771+00	2026-10-07 11:58:40.192975+00
00b6404d-0232-438c-8c91-bacbc2dbf489	922db9a0-e7c9-45c9-99c9-d8d260b35463	9	2026	9490	tuition		2026-09-04 17:37:59.018771+00	2026-10-07 11:58:40.192975+00
1362c168-4ff8-4e2e-b38a-8d8664e0dd7d	546dcb16-c912-4af7-8a16-1538e66f5ec4	9	2026	3440	tuition		2026-09-04 17:38:01.268611+00	2026-12-13 12:12:47.317237+00
2df6099f-47d5-412e-9191-ae8692709d7d	546dcb16-c912-4af7-8a16-1538e66f5ec4	10	2026	6880	tuition		2026-09-04 17:38:01.268611+00	2026-12-13 12:12:47.317237+00
0c407d1b-a32f-44d5-8c1e-66c997bfbfa7	546dcb16-c912-4af7-8a16-1538e66f5ec4	11	2026	6890	tuition		2026-09-04 17:38:01.268611+00	2026-12-13 12:12:47.317237+00
3a088fd7-da78-4b30-a096-70dd4e0d2372	546dcb16-c912-4af7-8a16-1538e66f5ec4	0	2027	6890	tuition		2026-09-04 17:38:01.268611+00	2026-12-13 12:12:47.317237+00
322572e1-8630-425a-968c-b4bffa75ba04	546dcb16-c912-4af7-8a16-1538e66f5ec4	1	2027	6890	tuition		2026-09-04 17:38:01.268611+00	2026-12-13 12:12:47.317237+00
47434b36-6a53-4e97-ab65-5428ee10ee82	546dcb16-c912-4af7-8a16-1538e66f5ec4	2	2027	6890	tuition		2026-09-04 17:38:01.268611+00	2026-12-13 12:12:47.317237+00
26432125-ce0d-4660-91cb-a64b8f96e760	546dcb16-c912-4af7-8a16-1538e66f5ec4	3	2027	6890	tuition		2026-09-04 17:38:01.268611+00	2026-12-13 12:12:47.317237+00
8b160f7c-7611-473b-8166-54ce08583bbe	546dcb16-c912-4af7-8a16-1538e66f5ec4	4	2027	6890	tuition		2026-09-04 17:38:01.268611+00	2026-12-13 12:12:47.317237+00
220db7b9-e98d-4299-99b0-4a2e86f93c8e	546dcb16-c912-4af7-8a16-1538e66f5ec4	5	2027	6900	tuition		2026-09-04 17:38:01.268611+00	2026-12-13 12:12:47.317237+00
62211182-accc-41bc-bb95-c2102b0e4866	60614cac-4e0e-4901-9b0c-fc9669fc1367	8	2026	21000	tuition		2026-09-04 17:38:03.718062+00	2026-09-04 17:40:32.009377+00
f265b02a-d9df-4f45-9d40-ce4973481c6a	60614cac-4e0e-4901-9b0c-fc9669fc1367	9	2026	21000	tuition		2026-09-04 17:38:03.718062+00	2026-09-04 17:40:32.009377+00
fc6c323c-8b87-47d2-bd2c-ac99bf9b640f	60614cac-4e0e-4901-9b0c-fc9669fc1367	10	2026	21000	tuition		2026-09-04 17:38:03.718062+00	2026-09-04 17:40:32.009377+00
4b7e9174-78c7-4e81-967f-2656f15cb3e3	60614cac-4e0e-4901-9b0c-fc9669fc1367	11	2026	21000	tuition		2026-09-04 17:38:03.718062+00	2026-09-04 17:40:32.009377+00
964f8b50-47f0-4b84-a39f-d5ff25915e9c	60614cac-4e0e-4901-9b0c-fc9669fc1367	0	2027	21000	tuition		2026-09-04 17:38:03.718062+00	2026-09-04 17:40:32.009377+00
bed480e8-80be-4af7-9a17-ace27c746640	60614cac-4e0e-4901-9b0c-fc9669fc1367	1	2027	21000	tuition		2026-09-04 17:38:03.718062+00	2026-09-04 17:40:32.009377+00
f580ba4f-00e5-4e30-9ff8-098a7d6f5693	60614cac-4e0e-4901-9b0c-fc9669fc1367	2	2027	21000	tuition		2026-09-04 17:38:03.718062+00	2026-09-04 17:40:32.009377+00
21d546c9-6cee-4979-a742-652159b1ebdb	60614cac-4e0e-4901-9b0c-fc9669fc1367	3	2027	21000	tuition		2026-09-04 17:38:03.718062+00	2026-09-04 17:40:32.009377+00
7e02fe89-b32d-49cc-87bb-97266eef0185	60614cac-4e0e-4901-9b0c-fc9669fc1367	4	2027	21000	tuition		2026-09-04 17:38:03.718062+00	2026-09-04 17:40:32.009377+00
3a4b5fb8-1fb9-4df8-aa34-a4cc41e0cc68	60614cac-4e0e-4901-9b0c-fc9669fc1367	5	2027	21000	tuition		2026-09-04 17:38:03.718062+00	2026-09-04 17:40:32.009377+00
1a279c91-3dea-4f84-86b4-80308c3141be	60614cac-4e0e-4901-9b0c-fc9669fc1367	8	2026	23000	stationery		2026-09-04 17:38:03.718062+00	2026-09-04 17:40:32.009377+00
7b098283-c6d6-41cf-8202-5d4f5158ae89	cbffbb02-9eaa-4147-a228-e48b67c87c3d	8	2026	10000	tuition		2026-09-04 17:37:51.546158+00	2026-09-09 15:47:21.442194+00
ceb27db6-8ba7-4ef1-9bba-78be95217c5c	922db9a0-e7c9-45c9-99c9-d8d260b35463	10	2026	6000	tuition		2026-09-04 17:37:59.018771+00	2026-10-07 11:58:40.192975+00
74ac1249-d385-47cd-8f6b-dd8cf809acd4	922db9a0-e7c9-45c9-99c9-d8d260b35463	11	2026	6000	tuition		2026-09-04 17:37:59.018771+00	2026-10-07 11:58:40.192975+00
45f6fc8e-7d52-4334-92dc-0812ddb84480	922db9a0-e7c9-45c9-99c9-d8d260b35463	0	2027	6000	tuition		2026-09-04 17:37:59.018771+00	2026-10-07 11:58:40.192975+00
4c1f4d24-15f2-40a4-8e06-85e56d24ca6e	922db9a0-e7c9-45c9-99c9-d8d260b35463	1	2027	6000	tuition		2026-09-04 17:37:59.018771+00	2026-10-07 11:58:40.192975+00
79a4dcc1-6adc-4018-ab15-923ce74519d2	922db9a0-e7c9-45c9-99c9-d8d260b35463	2	2027	6000	tuition		2026-09-04 17:37:59.018771+00	2026-10-07 11:58:40.192975+00
55675a6a-545a-4f55-9f5d-0e7f4ebabcbc	922db9a0-e7c9-45c9-99c9-d8d260b35463	3	2027	6000	tuition		2026-09-04 17:37:59.018771+00	2026-10-07 11:58:40.192975+00
901c04cd-077b-4037-8495-f06586eaff34	922db9a0-e7c9-45c9-99c9-d8d260b35463	4	2027	6000	tuition		2026-09-04 17:37:59.018771+00	2026-10-07 11:58:40.192975+00
d01405cc-ffba-4f59-ab28-e251f0612ac1	922db9a0-e7c9-45c9-99c9-d8d260b35463	5	2027	7900	tuition		2026-09-04 17:37:59.018771+00	2026-10-07 11:58:40.192975+00
3c5a3579-1fb6-481d-b128-d553f49a9f2e	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	8	2026	21000	tuition		2026-09-04 17:37:56.647497+00	2026-10-15 08:47:43.289088+00
f088fa5d-0187-4fab-9006-d42b8e333689	61049825-aeb0-4732-ba42-33068d173c73	11	2026	16000	tuition		2026-09-16 11:01:29.041352+00	2026-09-16 11:06:47.622385+00
2f551f96-1143-4e56-b195-feaa141a3dbb	61049825-aeb0-4732-ba42-33068d173c73	0	2027	16000	tuition		2026-09-16 11:01:29.041352+00	2026-09-16 11:06:47.622385+00
d8f2a631-7c02-4173-b53a-2432f0902dc0	61049825-aeb0-4732-ba42-33068d173c73	1	2027	16000	tuition		2026-09-16 11:01:29.041352+00	2026-09-16 11:06:47.622385+00
38a21c23-32d2-4933-9603-70fc8e94c6d7	b5968ce5-f397-4d8b-b17b-74cdee83d837	8	2026	20000	tuition		2026-09-04 17:37:54.805591+00	2026-09-04 17:39:39.873192+00
29aa89db-d8c8-4b36-ba98-67de255623d2	b5968ce5-f397-4d8b-b17b-74cdee83d837	9	2026	20000	tuition		2026-09-04 17:37:54.805591+00	2026-09-04 17:39:39.873192+00
30ff9232-4a95-45d5-9734-5d5a8f9aacbc	b5968ce5-f397-4d8b-b17b-74cdee83d837	10	2026	20000	tuition		2026-09-04 17:37:54.805591+00	2026-09-04 17:39:39.873192+00
3f19dd47-aaba-49b8-b4d3-b59b75065fbd	b5968ce5-f397-4d8b-b17b-74cdee83d837	11	2026	20000	tuition		2026-09-04 17:37:54.805591+00	2026-09-04 17:39:39.873192+00
609086e1-0cc5-47d4-a37d-2a17298969c5	b5968ce5-f397-4d8b-b17b-74cdee83d837	0	2027	20000	tuition		2026-09-04 17:37:54.805591+00	2026-09-04 17:39:39.873192+00
812780a4-ac7c-4787-ba9e-3466930f39d5	b5968ce5-f397-4d8b-b17b-74cdee83d837	1	2027	20000	tuition		2026-09-04 17:37:54.805591+00	2026-09-04 17:39:39.873192+00
be816013-4d97-4aad-a57b-59cee2bcde55	b5968ce5-f397-4d8b-b17b-74cdee83d837	2	2027	20000	tuition		2026-09-04 17:37:54.805591+00	2026-09-04 17:39:39.873192+00
1b166c90-8324-4eab-89e6-447d858e446e	b5968ce5-f397-4d8b-b17b-74cdee83d837	3	2027	20000	tuition		2026-09-04 17:37:54.805591+00	2026-09-04 17:39:39.873192+00
26075d9d-7bcd-4274-9504-78acd455f4cd	b5968ce5-f397-4d8b-b17b-74cdee83d837	4	2027	20000	tuition		2026-09-04 17:37:54.805591+00	2026-09-04 17:39:39.873192+00
4ef3ec99-ff8c-45da-9753-9d5367b6389b	b5968ce5-f397-4d8b-b17b-74cdee83d837	5	2027	20000	tuition		2026-09-04 17:37:54.805591+00	2026-09-04 17:39:39.873192+00
492cb282-850e-4094-a8a9-e98421b42c93	b5968ce5-f397-4d8b-b17b-74cdee83d837	8	2026	23000	stationery		2026-09-04 17:37:54.805591+00	2026-09-04 17:39:39.873192+00
e3c1e541-9ba8-46e9-bafc-1f7baf5ee671	61049825-aeb0-4732-ba42-33068d173c73	2	2027	16000	tuition		2026-09-16 11:01:29.041352+00	2026-09-16 11:06:47.622385+00
cfcae8c7-a5ba-429f-abde-7170ae2509c7	61049825-aeb0-4732-ba42-33068d173c73	3	2027	16000	tuition		2026-09-16 11:01:29.041352+00	2026-09-16 11:06:47.622385+00
0e00af12-f86f-4e07-9dd1-4551baada454	61049825-aeb0-4732-ba42-33068d173c73	4	2027	16000	tuition		2026-09-16 11:01:29.041352+00	2026-09-16 11:06:47.622385+00
2de5e3ec-71ed-4147-8439-532f721d7ea3	61049825-aeb0-4732-ba42-33068d173c73	5	2027	16000	tuition		2026-09-16 11:06:47.622385+00	2026-09-16 11:06:47.622385+00
30df18af-8f21-40f0-9590-a91a822ec876	61049825-aeb0-4732-ba42-33068d173c73	8	2026	20500	stationery		2026-09-16 11:01:29.041352+00	2026-09-16 11:06:47.622385+00
754c8df7-e599-4d70-918a-c1b0c087da88	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	9	2026	5880	tuition		2026-09-05 16:08:55.18036+00	2026-09-24 12:56:06.004079+00
ba1038cd-71bf-429c-9bec-b0d086a06306	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	10	2026	5880	tuition		2026-09-05 16:08:55.18036+00	2026-09-24 12:56:06.004079+00
ad70eaa4-1bbd-4313-ba7c-403af7ad40ef	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	5	2027	21000	tuition		2026-09-04 17:37:51.123551+00	2026-09-04 17:40:08.954813+00
82c1d31c-4478-43cf-a36a-5487c2e5b006	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	8	2026	23000	stationery		2026-09-04 17:37:51.123551+00	2026-09-04 17:40:08.954813+00
690d8675-739c-4a61-b7fb-7b447d65560a	44bc66ea-43a9-4d4b-8384-109afdd6bc77	8	2026	6888	tuition		2026-09-04 17:37:52.668997+00	2026-09-04 17:40:11.203391+00
eb079357-e1fe-471a-8112-d828ca7669e7	44bc66ea-43a9-4d4b-8384-109afdd6bc77	9	2026	6888	tuition		2026-09-04 17:37:52.668997+00	2026-09-04 17:40:11.203391+00
419278c6-9973-4bbe-a42d-0a77ff1c5650	44bc66ea-43a9-4d4b-8384-109afdd6bc77	10	2026	6888	tuition		2026-09-04 17:37:52.668997+00	2026-09-04 17:40:11.203391+00
4c840476-83a4-4e6b-98eb-b4d3e8e1765d	44bc66ea-43a9-4d4b-8384-109afdd6bc77	11	2026	6888	tuition		2026-09-04 17:37:52.668997+00	2026-09-04 17:40:11.203391+00
4c68d1da-5a3f-4c5d-8396-a7d52a6f4bf3	44bc66ea-43a9-4d4b-8384-109afdd6bc77	0	2027	6888	tuition		2026-09-04 17:37:52.668997+00	2026-09-04 17:40:11.203391+00
5ac62a0d-df61-4336-9271-baed32510a22	44bc66ea-43a9-4d4b-8384-109afdd6bc77	1	2027	6888	tuition		2026-09-04 17:37:52.668997+00	2026-09-04 17:40:11.203391+00
ea5e78f3-07f0-4912-9c4d-33866df3af66	44bc66ea-43a9-4d4b-8384-109afdd6bc77	2	2027	6888	tuition		2026-09-04 17:37:52.668997+00	2026-09-04 17:40:11.203391+00
9d5bb594-a3fa-4303-ad83-fd4570c6d1f5	44bc66ea-43a9-4d4b-8384-109afdd6bc77	3	2027	6888	tuition		2026-09-04 17:37:52.668997+00	2026-09-04 17:40:11.203391+00
ce2a1920-c2f4-4de2-a870-e143e48c1cd2	44bc66ea-43a9-4d4b-8384-109afdd6bc77	4	2027	6888	tuition		2026-09-04 17:37:52.668997+00	2026-09-04 17:40:11.203391+00
7b6c4915-2733-4beb-b64f-ed73a12076a8	44bc66ea-43a9-4d4b-8384-109afdd6bc77	5	2027	6888	tuition		2026-09-04 17:37:52.668997+00	2026-09-04 17:40:11.203391+00
ec336fe3-16c2-4cb5-8d11-7f6cfc755073	44bc66ea-43a9-4d4b-8384-109afdd6bc77	8	2026	16100	stationery		2026-09-04 17:37:52.668997+00	2026-09-04 17:40:11.203391+00
8777ccee-5124-48e5-b023-fb6ffa0a878b	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	8	2026	21000	tuition		2026-09-04 17:38:00.132616+00	2026-09-04 17:40:21.142182+00
5419d607-a583-452d-b2d2-2839ad15a41d	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	9	2026	21000	tuition		2026-09-04 17:38:00.132616+00	2026-09-04 17:40:21.142182+00
cd942b7f-809a-4a96-8cf1-92e08f4d31e1	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	10	2026	21000	tuition		2026-09-04 17:38:00.132616+00	2026-09-04 17:40:21.142182+00
c58a87ce-7644-4e55-a469-1914a792c95a	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	11	2026	21000	tuition		2026-09-04 17:38:00.132616+00	2026-09-04 17:40:21.142182+00
da070be2-aaa4-40cd-9b83-4955c0914ecf	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	0	2027	21000	tuition		2026-09-04 17:38:00.132616+00	2026-09-04 17:40:21.142182+00
ea21a2fd-db9f-45c3-9e42-3ed44b0e44ec	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	1	2027	21000	tuition		2026-09-04 17:38:00.132616+00	2026-09-04 17:40:21.142182+00
c48aa6b0-8de6-4e25-9b47-6fc491cd0341	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	2	2027	21000	tuition		2026-09-04 17:38:00.132616+00	2026-09-04 17:40:21.142182+00
7f4361ee-9141-4796-975b-f8c16e7cbe31	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	3	2027	21000	tuition		2026-09-04 17:38:00.132616+00	2026-09-04 17:40:21.142182+00
92a3bf31-1008-4505-b1f6-c108108ad86d	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	4	2027	21000	tuition		2026-09-04 17:38:00.132616+00	2026-09-04 17:40:21.142182+00
7553bd03-ea48-4185-b8a4-18983715c72b	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	5	2027	21000	tuition		2026-09-04 17:38:00.132616+00	2026-09-04 17:40:21.142182+00
08470e38-7d9d-48b9-8a95-f81d70520983	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	8	2026	23000	stationery		2026-09-04 17:38:00.132616+00	2026-09-04 17:40:21.142182+00
8ce078c4-90a8-42b9-86bb-bd7541a3af20	9c434588-21de-41af-9407-9f4633482805	8	2026	6888	tuition		2026-09-04 17:37:53.380653+00	2026-09-04 17:40:25.33859+00
c22759e3-8014-47fe-b8f4-71fa93cb3577	9c434588-21de-41af-9407-9f4633482805	9	2026	6888	tuition		2026-09-04 17:37:53.380653+00	2026-09-04 17:40:25.33859+00
814b8cbb-7a24-4976-9741-23bc75d49895	9c434588-21de-41af-9407-9f4633482805	10	2026	6888	tuition		2026-09-04 17:37:53.380653+00	2026-09-04 17:40:25.33859+00
123d441b-69e8-4aaf-af94-830e08b9dc58	9c434588-21de-41af-9407-9f4633482805	11	2026	6888	tuition		2026-09-04 17:37:53.380653+00	2026-09-04 17:40:25.33859+00
e51e203e-8f11-4675-8234-175a756ef5c1	9c434588-21de-41af-9407-9f4633482805	0	2027	6888	tuition		2026-09-04 17:37:53.380653+00	2026-09-04 17:40:25.33859+00
ac21a6d4-ef9f-437b-84f6-c63dda825d39	9c434588-21de-41af-9407-9f4633482805	1	2027	6888	tuition		2026-09-04 17:37:53.380653+00	2026-09-04 17:40:25.33859+00
03be0e73-3ed5-43a2-b0bd-8577485bfa27	9c434588-21de-41af-9407-9f4633482805	2	2027	6888	tuition		2026-09-04 17:37:53.380653+00	2026-09-04 17:40:25.33859+00
4d042e2b-4216-44a1-820f-feb80d9b087f	9c434588-21de-41af-9407-9f4633482805	3	2027	6888	tuition		2026-09-04 17:37:53.380653+00	2026-09-04 17:40:25.33859+00
b774ee75-0773-4a92-95be-c4595442afde	9c434588-21de-41af-9407-9f4633482805	4	2027	6888	tuition		2026-09-04 17:37:53.380653+00	2026-09-04 17:40:25.33859+00
4229a127-99cf-4234-aef8-71ecba4b0781	9c434588-21de-41af-9407-9f4633482805	5	2027	6888	tuition		2026-09-04 17:37:53.380653+00	2026-09-04 17:40:25.33859+00
c4ecaf13-cfd3-4dd9-ba37-934946067bf0	9c434588-21de-41af-9407-9f4633482805	8	2026	16100	stationery		2026-09-04 17:37:53.380653+00	2026-09-04 17:40:25.33859+00
59b82c77-f826-4278-80f6-4581cfbf5691	f353d66c-ff94-4c4a-a24b-d2dd50eeb165	8	2026	6888	tuition		2026-09-04 17:38:02.486923+00	2026-09-04 17:40:28.614055+00
597f51f2-28d6-4ea6-b986-1cc97b3a0c0e	f353d66c-ff94-4c4a-a24b-d2dd50eeb165	9	2026	6888	tuition		2026-09-04 17:38:02.486923+00	2026-09-04 17:40:28.614055+00
452860b2-36c4-4833-8543-8c7f50b37b37	f353d66c-ff94-4c4a-a24b-d2dd50eeb165	10	2026	6888	tuition		2026-09-04 17:38:02.486923+00	2026-09-04 17:40:28.614055+00
76d94821-729a-413f-a99d-aede93976f87	f353d66c-ff94-4c4a-a24b-d2dd50eeb165	11	2026	6888	tuition		2026-09-04 17:38:02.486923+00	2026-09-04 17:40:28.614055+00
ba39a209-c857-4d17-b360-f4f5d823e0d3	f353d66c-ff94-4c4a-a24b-d2dd50eeb165	0	2027	6888	tuition		2026-09-04 17:38:02.486923+00	2026-09-04 17:40:28.614055+00
7b5918e7-4e46-4d7a-a421-2067dfffc7c2	f353d66c-ff94-4c4a-a24b-d2dd50eeb165	1	2027	6888	tuition		2026-09-04 17:38:02.486923+00	2026-09-04 17:40:28.614055+00
e9751005-79fa-463f-9e07-80f784fa275c	f353d66c-ff94-4c4a-a24b-d2dd50eeb165	2	2027	6888	tuition		2026-09-04 17:38:02.486923+00	2026-09-04 17:40:28.614055+00
446ee1bf-defe-4fc2-9a74-48a391385c25	f353d66c-ff94-4c4a-a24b-d2dd50eeb165	3	2027	6888	tuition		2026-09-04 17:38:02.486923+00	2026-09-04 17:40:28.614055+00
f52a6fe9-0d61-40c1-81c2-7d9182f24552	f353d66c-ff94-4c4a-a24b-d2dd50eeb165	4	2027	6888	tuition		2026-09-04 17:38:02.486923+00	2026-09-04 17:40:28.614055+00
e0ecf9d4-2c54-4293-9511-36ca42a0d0f8	f353d66c-ff94-4c4a-a24b-d2dd50eeb165	5	2027	6888	tuition		2026-09-04 17:38:02.486923+00	2026-09-04 17:40:28.614055+00
9db7cd1d-bc73-44ee-ba21-a9dcaa8dbc26	f353d66c-ff94-4c4a-a24b-d2dd50eeb165	8	2026	16100	stationery		2026-09-04 17:38:02.486923+00	2026-09-04 17:40:28.614055+00
cd89f871-4f3a-43a7-ae0f-e688c4c0a79e	7e35cbb5-286d-474d-b178-c5dcb0aaa690	8	2026	22500	tuition		2026-09-04 17:38:04.953684+00	2026-09-04 17:39:52.054643+00
07604362-2463-4183-8449-63ca8459a96f	7e35cbb5-286d-474d-b178-c5dcb0aaa690	9	2026	22500	tuition		2026-09-04 17:38:04.953684+00	2026-09-04 17:39:52.054643+00
c21a73cc-f1a3-410b-acc7-3eeb629b7a1c	7e35cbb5-286d-474d-b178-c5dcb0aaa690	10	2026	22500	tuition		2026-09-04 17:38:04.953684+00	2026-09-04 17:39:52.054643+00
720bd231-1468-4193-9981-faf52baf2d82	7e35cbb5-286d-474d-b178-c5dcb0aaa690	11	2026	22500	tuition		2026-09-04 17:38:04.953684+00	2026-09-04 17:39:52.054643+00
1a59689d-692b-4ac1-b53a-f6fcbb46cd9c	7e35cbb5-286d-474d-b178-c5dcb0aaa690	0	2027	22500	tuition		2026-09-04 17:38:04.953684+00	2026-09-04 17:39:52.054643+00
f1e90e7c-51a9-4110-a35b-bb09b8e2c8c1	7e35cbb5-286d-474d-b178-c5dcb0aaa690	1	2027	22500	tuition		2026-09-04 17:38:04.953684+00	2026-09-04 17:39:52.054643+00
711e7f03-6cbf-45c2-b468-069e50faa115	7e35cbb5-286d-474d-b178-c5dcb0aaa690	2	2027	22500	tuition		2026-09-04 17:38:04.953684+00	2026-09-04 17:39:52.054643+00
92e5eb94-5709-4722-b7c6-a24352877870	7e35cbb5-286d-474d-b178-c5dcb0aaa690	3	2027	22500	tuition		2026-09-04 17:38:04.953684+00	2026-09-04 17:39:52.054643+00
54aa6f7a-c030-49dc-be0f-d8f4a7dc5979	7e35cbb5-286d-474d-b178-c5dcb0aaa690	4	2027	22500	tuition		2026-09-04 17:38:04.953684+00	2026-09-04 17:39:52.054643+00
81b0c451-c954-443d-be59-8696faefb409	7e35cbb5-286d-474d-b178-c5dcb0aaa690	5	2027	22500	tuition		2026-09-04 17:38:04.953684+00	2026-09-04 17:39:52.054643+00
f139c4cc-a96f-4564-b63f-6405d81a88c3	7e35cbb5-286d-474d-b178-c5dcb0aaa690	8	2026	23000	stationery		2026-09-04 17:38:04.953684+00	2026-09-04 17:39:52.054643+00
aa2b3a38-827a-4d3c-bce9-a2e6f9e0118a	9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	8	2026	6888	tuition		2026-09-04 17:38:00.135557+00	2026-09-04 17:40:06.495232+00
08c8ebdf-122b-4514-b15e-89272ffec0fd	9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	9	2026	6888	tuition		2026-09-04 17:38:00.135557+00	2026-09-04 17:40:06.495232+00
7b93fe39-ecf5-4fcd-89e9-2d12c79cf013	9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	10	2026	6888	tuition		2026-09-04 17:38:00.135557+00	2026-09-04 17:40:06.495232+00
cb9a438f-0e2e-4fa0-969d-7f3199824e2a	9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	11	2026	6888	tuition		2026-09-04 17:38:00.135557+00	2026-09-04 17:40:06.495232+00
e2cb64e6-2fde-48ee-90fb-ffb7fae5267c	9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	0	2027	6888	tuition		2026-09-04 17:38:00.135557+00	2026-09-04 17:40:06.495232+00
b9ef21c5-59c8-4b13-8288-808a7843387f	9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	1	2027	6888	tuition		2026-09-04 17:38:00.135557+00	2026-09-04 17:40:06.495232+00
fdccbc1e-fab9-49b5-92a9-2c93815cf87e	9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	2	2027	6888	tuition		2026-09-04 17:38:00.135557+00	2026-09-04 17:40:06.495232+00
bcc3bb08-4689-4290-99da-738e8eea797b	9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	3	2027	6888	tuition		2026-09-04 17:38:00.135557+00	2026-09-04 17:40:06.495232+00
e48bebbf-b341-4a2a-89b8-983dd3deecb3	9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	4	2027	6888	tuition		2026-09-04 17:38:00.135557+00	2026-09-04 17:40:06.495232+00
033726f2-b0a5-481c-ae90-3d6578d9ae96	9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	5	2027	6888	tuition		2026-09-04 17:38:00.135557+00	2026-09-04 17:40:06.495232+00
fd764632-9d4e-4504-a88e-be279ae10b39	9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	8	2026	16100	stationery		2026-09-04 17:38:00.135557+00	2026-09-04 17:40:06.495232+00
7f485fa4-8934-453f-82fe-e944b19e0f25	904e4741-f119-43d7-af69-fb660cbef2da	8	2026	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
13ddffbc-a1ce-45e0-bcb6-3ad834ba4464	904e4741-f119-43d7-af69-fb660cbef2da	9	2026	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
5dad1257-6ed6-4a31-ae2d-ad57bef2610e	904e4741-f119-43d7-af69-fb660cbef2da	10	2026	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
7dd90dd2-18e0-4e26-82b3-b84891ddfa2b	904e4741-f119-43d7-af69-fb660cbef2da	11	2026	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
32d36d72-2147-4a05-991c-021da7f5b2bc	904e4741-f119-43d7-af69-fb660cbef2da	0	2027	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
b476354c-a8a7-424a-b64d-c6e1e6631664	904e4741-f119-43d7-af69-fb660cbef2da	1	2027	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
0582dc84-8d0c-4aa8-965e-e0d27f75a5d1	904e4741-f119-43d7-af69-fb660cbef2da	2	2027	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
07aa4f8a-2b09-4569-92dd-91e0fcc88c48	904e4741-f119-43d7-af69-fb660cbef2da	3	2027	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
d8faa370-de99-47f2-8eb6-62d3ad6894ac	8603d6ee-0683-47bf-8d9f-227c38914369	0	2027	21000	tuition		2026-09-04 17:37:54.399987+00	2026-09-04 17:40:33.057848+00
8545b01d-64cf-4207-8607-0185dcb02bc0	8603d6ee-0683-47bf-8d9f-227c38914369	1	2027	21000	tuition		2026-09-04 17:37:54.399987+00	2026-09-04 17:40:33.057848+00
552f8b37-a113-49a7-a4ac-d51b09728fdd	8603d6ee-0683-47bf-8d9f-227c38914369	2	2027	21000	tuition		2026-09-04 17:37:54.399987+00	2026-09-04 17:40:33.057848+00
cd8630e4-74d2-4367-98e0-e66e12f18148	8603d6ee-0683-47bf-8d9f-227c38914369	3	2027	21000	tuition		2026-09-04 17:37:54.399987+00	2026-09-04 17:40:33.057848+00
0bc7c418-6cae-4d48-8f83-9e1c27d01c1c	8603d6ee-0683-47bf-8d9f-227c38914369	4	2027	21000	tuition		2026-09-04 17:37:54.399987+00	2026-09-04 17:40:33.057848+00
151b6ec7-16de-4bc8-b3c0-10f132bce98f	8603d6ee-0683-47bf-8d9f-227c38914369	5	2027	21000	tuition		2026-09-04 17:37:54.399987+00	2026-09-04 17:40:33.057848+00
afb69a6c-8f81-41db-b52e-00988df295d3	8603d6ee-0683-47bf-8d9f-227c38914369	8	2026	23000	stationery		2026-09-04 17:37:54.399987+00	2026-09-04 17:40:33.057848+00
f3086900-4c67-4f46-ac52-35a9f5a1ea8f	888bafa8-04ef-4fe1-bd35-1641e3617464	8	2026	21000	tuition		2026-09-04 17:38:02.489737+00	2026-09-04 17:40:35.266259+00
67e7a950-571f-4b20-897f-39d157d851ad	888bafa8-04ef-4fe1-bd35-1641e3617464	9	2026	21000	tuition		2026-09-04 17:38:02.489737+00	2026-09-04 17:40:35.266259+00
8f4bece8-dfce-4c25-a168-14491eb91ac9	888bafa8-04ef-4fe1-bd35-1641e3617464	10	2026	21000	tuition		2026-09-04 17:38:02.489737+00	2026-09-04 17:40:35.266259+00
67a9fa16-8603-441c-b43c-6b1e0e9447ab	888bafa8-04ef-4fe1-bd35-1641e3617464	11	2026	21000	tuition		2026-09-04 17:38:02.489737+00	2026-09-04 17:40:35.266259+00
299e1d14-a09a-4784-84dd-19ad1aa013b9	888bafa8-04ef-4fe1-bd35-1641e3617464	0	2027	21000	tuition		2026-09-04 17:38:02.489737+00	2026-09-04 17:40:35.266259+00
c97b4a40-47b8-4d0b-a752-8c24c7aae5e7	888bafa8-04ef-4fe1-bd35-1641e3617464	1	2027	21000	tuition		2026-09-04 17:38:02.489737+00	2026-09-04 17:40:35.266259+00
02d0156e-e907-47d6-b77d-30014506dacb	888bafa8-04ef-4fe1-bd35-1641e3617464	2	2027	21000	tuition		2026-09-04 17:38:02.489737+00	2026-09-04 17:40:35.266259+00
ec36bacb-cb02-43f1-97fa-810f1602b9ca	888bafa8-04ef-4fe1-bd35-1641e3617464	3	2027	21000	tuition		2026-09-04 17:38:02.489737+00	2026-09-04 17:40:35.266259+00
f41ba9a1-1cfb-439f-bc27-4dee250af977	888bafa8-04ef-4fe1-bd35-1641e3617464	4	2027	21000	tuition		2026-09-04 17:38:02.489737+00	2026-09-04 17:40:35.266259+00
47f4ab7c-f23e-461c-9596-4297ec9f5c51	888bafa8-04ef-4fe1-bd35-1641e3617464	5	2027	21000	tuition		2026-09-04 17:38:02.489737+00	2026-09-04 17:40:35.266259+00
3718ad7d-bd8e-4cd5-901a-ccec23f586b6	888bafa8-04ef-4fe1-bd35-1641e3617464	8	2026	23000	stationery		2026-09-04 17:38:02.489737+00	2026-09-04 17:40:35.266259+00
b3ec9b13-a50a-4d0c-be92-f0a456f190bb	95c88255-2948-452e-8b8f-1133c8d7d156	8	2026	15000	tuition		2026-09-16 11:05:38.272742+00	2026-09-16 11:07:47.500117+00
ccb4ca2a-1c69-4e34-969f-db1a0c990b26	95c88255-2948-452e-8b8f-1133c8d7d156	9	2026	15000	tuition		2026-09-16 11:05:38.272742+00	2026-09-16 11:07:47.500117+00
6bcfd13b-94d2-4bb9-a794-ab36e38b9daf	95c88255-2948-452e-8b8f-1133c8d7d156	10	2026	15000	tuition		2026-09-16 11:05:38.272742+00	2026-09-16 11:07:47.500117+00
59724dbd-8aeb-49d3-96a5-c4de863721e8	95c88255-2948-452e-8b8f-1133c8d7d156	11	2026	15000	tuition		2026-09-16 11:05:38.272742+00	2026-09-16 11:07:47.500117+00
f191e2e0-475f-4735-9063-053f8b105b38	95c88255-2948-452e-8b8f-1133c8d7d156	0	2027	15000	tuition		2026-09-16 11:05:38.272742+00	2026-09-16 11:07:47.500117+00
2cfe80bc-8f5a-4f0b-877d-9e02d636e709	95c88255-2948-452e-8b8f-1133c8d7d156	1	2027	15000	tuition		2026-09-16 11:05:38.272742+00	2026-09-16 11:07:47.500117+00
a9033e93-4d9d-4c82-bc6f-5a2cffabc7ee	95c88255-2948-452e-8b8f-1133c8d7d156	2	2027	15000	tuition		2026-09-16 11:05:38.272742+00	2026-09-16 11:07:47.500117+00
bf9f4735-d747-4ed3-aeb5-c42705329a74	95c88255-2948-452e-8b8f-1133c8d7d156	3	2027	15000	tuition		2026-09-16 11:05:38.272742+00	2026-09-16 11:07:47.500117+00
882140e0-cbab-4992-9540-606cf16fe600	95c88255-2948-452e-8b8f-1133c8d7d156	4	2027	15000	tuition		2026-09-16 11:05:38.272742+00	2026-09-16 11:07:47.500117+00
71074b37-9af0-413f-ad73-e1ca57a4fb30	95c88255-2948-452e-8b8f-1133c8d7d156	5	2027	15000	tuition		2026-09-16 11:07:47.500117+00	2026-09-16 11:07:47.500117+00
3b51dccd-ec35-4f66-a5fd-a7a192ee41f4	95c88255-2948-452e-8b8f-1133c8d7d156	8	2026	20500	stationery		2026-09-16 11:05:38.272742+00	2026-09-16 11:07:47.500117+00
5e592a4e-164e-4a19-99bb-a2917cd756e3	7f975213-9adf-433d-bf98-abbebf3ce387	11	2026	5880	tuition		2026-09-16 11:04:35.806486+00	2026-10-03 15:24:31.08778+00
84d07aa8-8c64-4a6b-8e56-8b7fa1e2d7e2	7f975213-9adf-433d-bf98-abbebf3ce387	0	2027	5880	tuition		2026-09-16 11:04:35.806486+00	2026-10-03 15:24:31.08778+00
d7046c9f-0f85-458a-8f7c-24f5c9024e02	7f975213-9adf-433d-bf98-abbebf3ce387	1	2027	5880	tuition		2026-09-16 11:04:35.806486+00	2026-10-03 15:24:31.08778+00
621baa24-e8a4-4466-a724-b1126336c6bc	950fb397-6018-4373-9f43-6c028e8323a8	8	2026	16500	tuition		2026-09-30 10:46:32.312536+00	2026-11-13 10:52:17.513451+00
3b17a11e-45fd-4a5d-abc8-753fe482e052	950fb397-6018-4373-9f43-6c028e8323a8	9	2026	18000	tuition		2026-09-30 10:46:32.312536+00	2026-11-13 10:52:17.513451+00
5eafc97c-fada-45d4-bd9e-9e26cd1bad0e	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	9	2026	21000	tuition		2026-09-04 17:37:56.647497+00	2026-10-15 08:47:43.289088+00
71abefd6-8502-4298-ad64-e98aaf1934a6	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	10	2026	21000	tuition		2026-09-04 17:37:56.647497+00	2026-10-15 08:47:43.289088+00
45b06770-ea1b-409b-9a45-67c6cbedfc11	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	11	2026	21000	tuition		2026-09-04 17:37:56.647497+00	2026-10-15 08:47:43.289088+00
0af271a3-866d-428c-81e6-a0d0ce6e9573	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	0	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-10-15 08:47:43.289088+00
612657ab-6148-4c13-ba6e-b2f856d5c94a	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	1	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-10-15 08:47:43.289088+00
df41f47f-d09b-44b4-abda-939313cbd52d	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	2	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-10-15 08:47:43.289088+00
288a98d0-2f34-4a38-bd4f-fce2ebb250ee	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	3	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-10-15 08:47:43.289088+00
9a268e5b-ead4-4585-945e-4fea76fac91a	ddab46bf-4161-466a-9798-bf18ba05eabb	0	2027	22500	tuition		2026-09-04 17:37:55.528811+00	2026-09-04 17:39:43.143573+00
adcb9a7c-9138-4eab-b1cf-2c9de8325fcd	ddab46bf-4161-466a-9798-bf18ba05eabb	1	2027	22500	tuition		2026-09-04 17:37:55.528811+00	2026-09-04 17:39:43.143573+00
4f5cf020-16ab-497c-91fe-2e0368d434b2	ddab46bf-4161-466a-9798-bf18ba05eabb	2	2027	22500	tuition		2026-09-04 17:37:55.528811+00	2026-09-04 17:39:43.143573+00
86ccd5c5-0057-4e37-b3c4-b01ca8b62e88	ddab46bf-4161-466a-9798-bf18ba05eabb	3	2027	22500	tuition		2026-09-04 17:37:55.528811+00	2026-09-04 17:39:43.143573+00
069c3d4c-117e-4070-be78-0247db2fdabc	ddab46bf-4161-466a-9798-bf18ba05eabb	4	2027	22500	tuition		2026-09-04 17:37:55.528811+00	2026-09-04 17:39:43.143573+00
a0f8401b-9e56-4d7b-b535-38a68d3f2c0c	ddab46bf-4161-466a-9798-bf18ba05eabb	5	2027	22500	tuition		2026-09-04 17:37:55.528811+00	2026-09-04 17:39:43.143573+00
fa9c37b1-c181-4c9b-af3e-588c1a1010ce	ddab46bf-4161-466a-9798-bf18ba05eabb	8	2026	23000	stationery		2026-09-04 17:37:55.528811+00	2026-09-04 17:39:43.143573+00
7124d3f9-4147-41ae-a0c6-a01c237ee257	7fdf808b-82aa-4449-97de-bb0a35ea4bfe	8	2026	20000	tuition		2026-09-04 17:37:59.014875+00	2026-09-04 17:39:46.014927+00
10a728a7-75a9-4902-a2f7-8c436a1d4191	7fdf808b-82aa-4449-97de-bb0a35ea4bfe	9	2026	20000	tuition		2026-09-04 17:37:59.014875+00	2026-09-04 17:39:46.014927+00
580ce6d5-c1fd-4e95-85f0-14e608c15abe	7fdf808b-82aa-4449-97de-bb0a35ea4bfe	10	2026	20000	tuition		2026-09-04 17:37:59.014875+00	2026-09-04 17:39:46.014927+00
2093675b-c518-4790-a524-5cbafa205dd8	7fdf808b-82aa-4449-97de-bb0a35ea4bfe	11	2026	20000	tuition		2026-09-04 17:37:59.014875+00	2026-09-04 17:39:46.014927+00
12a92ea1-8f44-4e9a-89fb-08092cb73aaa	7fdf808b-82aa-4449-97de-bb0a35ea4bfe	0	2027	20000	tuition		2026-09-04 17:37:59.014875+00	2026-09-04 17:39:46.014927+00
ab86a634-9515-438f-af8c-182dc130b884	7fdf808b-82aa-4449-97de-bb0a35ea4bfe	1	2027	20000	tuition		2026-09-04 17:37:59.014875+00	2026-09-04 17:39:46.014927+00
d25fe42b-438f-4304-86b6-4f03a47fde48	7fdf808b-82aa-4449-97de-bb0a35ea4bfe	2	2027	20000	tuition		2026-09-04 17:37:59.014875+00	2026-09-04 17:39:46.014927+00
4ea49051-b6d0-447a-b977-451170531234	7fdf808b-82aa-4449-97de-bb0a35ea4bfe	3	2027	20000	tuition		2026-09-04 17:37:59.014875+00	2026-09-04 17:39:46.014927+00
6dc6ede6-7e9b-426c-b757-fc4d34eac62f	7fdf808b-82aa-4449-97de-bb0a35ea4bfe	4	2027	20000	tuition		2026-09-04 17:37:59.014875+00	2026-09-04 17:39:46.014927+00
eb5868fb-dde8-4c4a-9957-35509d5331ce	7fdf808b-82aa-4449-97de-bb0a35ea4bfe	5	2027	20000	tuition		2026-09-04 17:37:59.014875+00	2026-09-04 17:39:46.014927+00
f2d3e8fd-7604-4b22-9bde-7948e53563dc	7fdf808b-82aa-4449-97de-bb0a35ea4bfe	8	2026	23000	stationery		2026-09-04 17:37:59.014875+00	2026-09-04 17:39:46.014927+00
d20c6bac-29c6-4f64-88e0-411e4d85b8c5	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	8	2026	20000	tuition		2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00
ef3311cf-3f35-4271-ae37-ae59595853c1	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	9	2026	20500	tuition		2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00
fe27fa3e-fb2f-404e-a411-b04476af9604	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	10	2026	20000	tuition		2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00
9ca3f8a2-374b-499a-9955-166bfe7d4478	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	11	2026	19929	tuition		2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00
a9985473-0ca4-43e7-9a3c-73cecf0c36bf	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	0	2027	19929	tuition		2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00
bf96d857-f92e-480b-b406-398ac27db1a4	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	1	2027	19929	tuition		2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00
b99f1aa1-600e-49c8-b1bd-197575d86da3	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	2	2027	19929	tuition		2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00
1b65a0aa-907d-457e-896a-3bc7172b4984	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	3	2027	19928	tuition		2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00
fcda0618-2511-43f1-9340-d4f19c11fc60	950fb397-6018-4373-9f43-6c028e8323a8	10	2026	21000	tuition		2026-09-30 10:46:32.312536+00	2026-11-13 10:52:17.513451+00
77103486-7fc8-4873-b349-35c6b538d9a3	950fb397-6018-4373-9f43-6c028e8323a8	11	2026	21000	tuition		2026-09-30 10:46:32.312536+00	2026-11-13 10:52:17.513451+00
3a36bcf4-0d17-46d8-a93b-0b4b1b84382d	11464874-f02c-49e7-83a1-d32b9d1d6c48	8	2026	21000	tuition		2026-09-04 17:37:56.343338+00	2026-09-04 17:40:03.634551+00
27d58e96-c2c0-40ab-8326-e94847def47a	11464874-f02c-49e7-83a1-d32b9d1d6c48	9	2026	21000	tuition		2026-09-04 17:37:56.343338+00	2026-09-04 17:40:03.634551+00
af7ec51a-aee2-44a4-9a4c-65f1f4671686	11464874-f02c-49e7-83a1-d32b9d1d6c48	10	2026	21000	tuition		2026-09-04 17:37:56.343338+00	2026-09-04 17:40:03.634551+00
5ce1574e-b2f6-4a70-b4d5-dba16d6c335d	11464874-f02c-49e7-83a1-d32b9d1d6c48	11	2026	21000	tuition		2026-09-04 17:37:56.343338+00	2026-09-04 17:40:03.634551+00
34464cb1-fba6-4941-8115-d2a6540c6916	11464874-f02c-49e7-83a1-d32b9d1d6c48	0	2027	21000	tuition		2026-09-04 17:37:56.343338+00	2026-09-04 17:40:03.634551+00
5534fbb8-826d-475f-8421-b966934c879f	11464874-f02c-49e7-83a1-d32b9d1d6c48	1	2027	21000	tuition		2026-09-04 17:37:56.343338+00	2026-09-04 17:40:03.634551+00
f8e33e13-a31f-4103-840c-b38848a9dc86	11464874-f02c-49e7-83a1-d32b9d1d6c48	2	2027	21000	tuition		2026-09-04 17:37:56.343338+00	2026-09-04 17:40:03.634551+00
6e559c39-990e-4698-a2a4-5d98209d5f9f	11464874-f02c-49e7-83a1-d32b9d1d6c48	3	2027	21000	tuition		2026-09-04 17:37:56.343338+00	2026-09-04 17:40:03.634551+00
f4c43f96-22c7-42b2-b76f-ce16ad39745f	11464874-f02c-49e7-83a1-d32b9d1d6c48	4	2027	21000	tuition		2026-09-04 17:37:56.343338+00	2026-09-04 17:40:03.634551+00
9609c874-6bbb-4a09-88cb-e5147c05eff8	11464874-f02c-49e7-83a1-d32b9d1d6c48	5	2027	21000	tuition		2026-09-04 17:37:56.343338+00	2026-09-04 17:40:03.634551+00
6a929b2b-39af-4875-8ebe-693f15629231	11464874-f02c-49e7-83a1-d32b9d1d6c48	8	2026	23000	stationery		2026-09-04 17:37:56.343338+00	2026-09-04 17:40:03.634551+00
de0ee76e-cc45-4069-8ad8-573793ff1e79	3e07bf2e-3802-4f8a-83ce-bc022c18da32	8	2026	21000	tuition		2026-09-04 17:38:01.266355+00	2026-09-04 17:40:29.738663+00
7478e85d-592e-4109-bab0-0e68d8652595	3e07bf2e-3802-4f8a-83ce-bc022c18da32	9	2026	21000	tuition		2026-09-04 17:38:01.266355+00	2026-09-04 17:40:29.738663+00
c82e3c51-8c14-4aaa-a4d2-ea5c3ec8125b	3e07bf2e-3802-4f8a-83ce-bc022c18da32	10	2026	21000	tuition		2026-09-04 17:38:01.266355+00	2026-09-04 17:40:29.738663+00
38b5ae4b-44c0-4d0d-925b-d2e69dcbde13	3e07bf2e-3802-4f8a-83ce-bc022c18da32	11	2026	21000	tuition		2026-09-04 17:38:01.266355+00	2026-09-04 17:40:29.738663+00
0c21ecf9-2eca-48e3-baff-344c1f9535af	3e07bf2e-3802-4f8a-83ce-bc022c18da32	0	2027	21000	tuition		2026-09-04 17:38:01.266355+00	2026-09-04 17:40:29.738663+00
5df833d9-fb90-4603-b163-547deb47a57e	3e07bf2e-3802-4f8a-83ce-bc022c18da32	1	2027	21000	tuition		2026-09-04 17:38:01.266355+00	2026-09-04 17:40:29.738663+00
12ffb147-968d-49e4-8992-aff20630c580	3e07bf2e-3802-4f8a-83ce-bc022c18da32	2	2027	21000	tuition		2026-09-04 17:38:01.266355+00	2026-09-04 17:40:29.738663+00
14a27b96-e169-468f-aab2-78598e9bbc66	3e07bf2e-3802-4f8a-83ce-bc022c18da32	3	2027	21000	tuition		2026-09-04 17:38:01.266355+00	2026-09-04 17:40:29.738663+00
5aceff6b-d1db-4de2-930a-c1e229d42b42	3e07bf2e-3802-4f8a-83ce-bc022c18da32	4	2027	21000	tuition		2026-09-04 17:38:01.266355+00	2026-09-04 17:40:29.738663+00
a7611f46-b76e-4351-9a8f-6cdd38a4bc45	3e07bf2e-3802-4f8a-83ce-bc022c18da32	5	2027	21000	tuition		2026-09-04 17:38:01.266355+00	2026-09-04 17:40:29.738663+00
f29e72ed-80fa-4c45-a6ae-f88c44b5d4a0	3e07bf2e-3802-4f8a-83ce-bc022c18da32	8	2026	23000	stationery		2026-09-04 17:38:01.266355+00	2026-09-04 17:40:29.738663+00
f1c3fcab-45c4-4b00-80da-2de7f355ebb2	c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	9	2026	21000	tuition		2026-09-08 07:34:00.930477+00	2026-09-08 07:34:00.930477+00
f472d38f-bf70-41dd-9483-e7386ff2e047	c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	10	2026	21000	tuition		2026-09-08 07:34:00.930477+00	2026-09-08 07:34:00.930477+00
48138e8a-d40e-4c9a-ab8c-0f31618cabfd	c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	11	2026	21000	tuition		2026-09-08 07:34:00.930477+00	2026-09-08 07:34:00.930477+00
715b46c1-ffa1-4908-8b4a-e4e3143705a1	c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	0	2027	21000	tuition		2026-09-08 07:34:00.930477+00	2026-09-08 07:34:00.930477+00
277e88a5-bdb2-44ae-8a91-7af8774152d1	c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	1	2027	21000	tuition		2026-09-08 07:34:00.930477+00	2026-09-08 07:34:00.930477+00
4a89ab7c-5d00-44b7-8847-96e14418af93	c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	2	2027	21000	tuition		2026-09-08 07:34:00.930477+00	2026-09-08 07:34:00.930477+00
a96afaf3-61f1-4623-b25f-314515cf90bf	c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	3	2027	21000	tuition		2026-09-08 07:34:00.930477+00	2026-09-08 07:34:00.930477+00
493ee26e-bcce-4e51-b80e-5028681e063a	c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	4	2027	21000	tuition		2026-09-08 07:34:00.930477+00	2026-09-08 07:34:00.930477+00
89ceedaf-7a89-4abd-a992-687eb4d42b4f	c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	5	2027	21000	tuition		2026-09-08 07:34:00.930477+00	2026-09-08 07:34:00.930477+00
09cddc39-2f96-49e3-9e3d-6dd4bed7aa62	c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	6	2027	21000	tuition		2026-09-08 07:34:00.930477+00	2026-09-08 07:34:00.930477+00
db97fd82-ea53-49d8-9359-9fcbfe7b23ab	c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	9	2026	23000	stationery		2026-09-08 07:34:00.930477+00	2026-09-08 07:34:00.930477+00
b9515a20-626f-4f8b-8e11-acea9a37c2aa	950fb397-6018-4373-9f43-6c028e8323a8	0	2027	21000	tuition		2026-09-30 10:46:32.312536+00	2026-11-13 10:52:17.513451+00
d6a4fe89-3c87-4e2d-a2c8-390194ed4b20	950fb397-6018-4373-9f43-6c028e8323a8	1	2027	21000	tuition		2026-09-30 10:46:32.312536+00	2026-11-13 10:52:17.513451+00
c1df9c66-e40b-4996-a9d9-fe513e6f4e12	950fb397-6018-4373-9f43-6c028e8323a8	2	2027	21000	tuition		2026-09-30 10:46:32.312536+00	2026-11-13 10:52:17.513451+00
d0f012fc-952e-4403-8024-512f49feed58	950fb397-6018-4373-9f43-6c028e8323a8	3	2027	21000	tuition		2026-09-30 10:46:32.312536+00	2026-11-13 10:52:17.513451+00
e1587012-a42d-41b7-b954-ecfb6c6a5695	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	4	2027	19928	tuition		2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00
bf5fcb0e-71d4-41fa-a553-39d24d0e5125	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	5	2027	19928	tuition		2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00
0c140091-4d2f-48f5-b41a-ba02c4b8bab1	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	8	2026	20500	stationery		2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00
65b343e7-7a1e-4895-8682-43102fe45fd7	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	11	2026	17000	tuition		2026-09-04 17:38:08.081138+00	2026-10-15 08:05:07.909849+00
22b42446-38a1-44bd-9bed-963716cc7ddc	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	0	2027	20500	tuition		2026-09-04 17:38:08.081138+00	2026-10-15 08:05:07.909849+00
3b7e3e30-bfca-40c2-b7d1-59d7ab0ef531	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	1	2027	20500	tuition		2026-09-04 17:38:08.081138+00	2026-10-15 08:05:07.909849+00
8a0ac814-dad2-4edb-a231-68d681af0407	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	2	2027	20500	tuition		2026-09-04 17:38:08.081138+00	2026-10-15 08:05:07.909849+00
622044a3-4eae-4e89-8ab5-a7e89f988016	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	3	2027	20500	tuition		2026-09-04 17:38:08.081138+00	2026-10-15 08:05:07.909849+00
7892b32c-2100-40c3-936c-c382ab5a882a	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	4	2027	20500	tuition		2026-09-04 17:38:08.081138+00	2026-10-15 08:05:07.909849+00
9da9454c-4de8-4194-8240-eb2d088bec5f	cbffbb02-9eaa-4147-a228-e48b67c87c3d	5	2027	9650	tuition		2026-09-04 17:37:51.546158+00	2026-12-07 10:44:08.966942+00
efa916bc-d79e-4988-891a-68b143103cb1	357f9e5e-181f-4b06-95db-252eb581ae04	10	2026	23000	tuition		2026-09-04 17:38:06.073279+00	2026-11-18 19:59:57.551286+00
33920f92-6d13-411e-afdd-b1881a55d188	357f9e5e-181f-4b06-95db-252eb581ae04	11	2026	15000	tuition		2026-09-04 17:38:06.073279+00	2026-11-18 19:59:57.551286+00
ae99a61b-10bf-4616-8b21-c6ce4d7c97ce	357f9e5e-181f-4b06-95db-252eb581ae04	0	2027	15000	tuition		2026-09-04 17:38:06.073279+00	2026-11-18 19:59:57.551286+00
8d09b7c4-3b8c-402f-87bd-f75788b14223	4d796185-e24d-49df-8542-ae0dd4b5be3d	8	2026	23000	tuition		2026-09-04 17:38:09.241773+00	2026-09-04 17:39:11.009492+00
033f1e05-ce1b-4aa8-8432-16bb2e332e27	4d796185-e24d-49df-8542-ae0dd4b5be3d	9	2026	23000	tuition		2026-09-04 17:38:09.241773+00	2026-09-04 17:39:11.009492+00
b6918e39-e250-4478-8d4e-9fe9bc6dca88	4d796185-e24d-49df-8542-ae0dd4b5be3d	10	2026	23000	tuition		2026-09-04 17:38:09.241773+00	2026-09-04 17:39:11.009492+00
cc77e0ff-3103-4dc2-9f47-4904d142a2a9	4d796185-e24d-49df-8542-ae0dd4b5be3d	11	2026	23000	tuition		2026-09-04 17:38:09.241773+00	2026-09-04 17:39:11.009492+00
b32f6e56-023e-4a5d-b90f-29c7187b06a2	4d796185-e24d-49df-8542-ae0dd4b5be3d	0	2027	23000	tuition		2026-09-04 17:38:09.241773+00	2026-09-04 17:39:11.009492+00
c62c9141-9cc7-4d84-8b8a-8be6057a530d	4d796185-e24d-49df-8542-ae0dd4b5be3d	1	2027	23000	tuition		2026-09-04 17:38:09.241773+00	2026-09-04 17:39:11.009492+00
c8e017dd-ca4f-49c6-a87e-beafd1999719	4d796185-e24d-49df-8542-ae0dd4b5be3d	2	2027	23000	tuition		2026-09-04 17:38:09.241773+00	2026-09-04 17:39:11.009492+00
93caefbe-eecb-4851-9869-96d205ebeb6e	4d796185-e24d-49df-8542-ae0dd4b5be3d	3	2027	23000	tuition		2026-09-04 17:38:09.241773+00	2026-09-04 17:39:11.009492+00
078e2376-ca66-49f7-aaf6-a7bdc07d8674	4d796185-e24d-49df-8542-ae0dd4b5be3d	4	2027	23000	tuition		2026-09-04 17:38:09.241773+00	2026-09-04 17:39:11.009492+00
dc9f007d-9fc6-4235-9860-85ccfd48a4e3	4d796185-e24d-49df-8542-ae0dd4b5be3d	5	2027	23000	tuition		2026-09-04 17:38:09.241773+00	2026-09-04 17:39:11.009492+00
fb751ffb-7904-496c-b357-025d1268663e	4d796185-e24d-49df-8542-ae0dd4b5be3d	8	2026	23000	stationery		2026-09-04 17:38:09.241773+00	2026-09-04 17:39:11.009492+00
761566ea-a158-439c-89d9-28bf88175560	7e511a67-c816-48cd-a50e-c14e4fa8251d	8	2026	20000	tuition		2026-09-04 17:38:09.265005+00	2026-12-09 12:14:54.276043+00
047bb0c9-bd1a-42d3-b4cd-adae3367da26	7e511a67-c816-48cd-a50e-c14e4fa8251d	9	2026	20000	tuition		2026-09-04 17:38:09.265005+00	2026-12-09 12:14:54.276043+00
bab9d0ab-758e-4761-9c67-ca01e19f724d	7e511a67-c816-48cd-a50e-c14e4fa8251d	10	2026	20000	tuition		2026-09-04 17:38:09.265005+00	2026-12-09 12:14:54.276043+00
ab4dbb70-1a5f-4594-bf62-ac3564ca13c4	7e511a67-c816-48cd-a50e-c14e4fa8251d	11	2026	20000	tuition		2026-09-04 17:38:09.265005+00	2026-12-09 12:14:54.276043+00
42295676-885b-4bac-86a9-dc4c150557e9	7e511a67-c816-48cd-a50e-c14e4fa8251d	0	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-12-09 12:14:54.276043+00
2312efdf-c7df-44ee-8b95-5ba09f20346c	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	8	2026	6888	tuition		2026-09-04 17:38:07.10008+00	2026-12-09 11:47:04.087079+00
cb286e0c-8ae5-4dbb-a208-3fd6f5c8178b	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	9	2026	6888	tuition		2026-09-04 17:38:07.10008+00	2026-12-09 11:47:04.087079+00
91eaacd0-94b9-41de-b5c4-776fcfa5e979	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	10	2026	6888	tuition		2026-09-04 17:38:07.10008+00	2026-12-09 11:47:04.087079+00
65b5e1e0-9606-4772-bfe0-ed850c400b96	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	11	2026	6888	tuition		2026-09-04 17:38:07.10008+00	2026-12-09 11:47:04.087079+00
0e599a59-9e13-4d19-8137-1ba375cbd607	9e6c7b72-866a-4112-aa81-d46c33c924af	8	2026	22000	tuition		2026-09-04 17:38:08.218599+00	2026-09-04 17:39:21.087261+00
98fd1aad-c49f-42e1-a634-fc2a901f2290	9e6c7b72-866a-4112-aa81-d46c33c924af	9	2026	22000	tuition		2026-09-04 17:38:08.218599+00	2026-09-04 17:39:21.087261+00
ed36c8ee-0076-44df-89c5-8f713d854334	9e6c7b72-866a-4112-aa81-d46c33c924af	10	2026	22000	tuition		2026-09-04 17:38:08.218599+00	2026-09-04 17:39:21.087261+00
28303e09-5e44-4cc6-84d1-9e8481105f04	9e6c7b72-866a-4112-aa81-d46c33c924af	11	2026	22000	tuition		2026-09-04 17:38:08.218599+00	2026-09-04 17:39:21.087261+00
cd0b732e-f888-4901-b829-811dd86d9ebc	9e6c7b72-866a-4112-aa81-d46c33c924af	0	2027	22000	tuition		2026-09-04 17:38:08.218599+00	2026-09-04 17:39:21.087261+00
4478c596-f58a-4e54-b6c5-1b078fea0f53	9e6c7b72-866a-4112-aa81-d46c33c924af	1	2027	22000	tuition		2026-09-04 17:38:08.218599+00	2026-09-04 17:39:21.087261+00
ef3f0c90-b58c-43c9-ac37-0634b66bd022	9e6c7b72-866a-4112-aa81-d46c33c924af	2	2027	22000	tuition		2026-09-04 17:38:08.218599+00	2026-09-04 17:39:21.087261+00
b1fff334-c455-4042-9a4b-9f243345e9a9	9e6c7b72-866a-4112-aa81-d46c33c924af	3	2027	22000	tuition		2026-09-04 17:38:08.218599+00	2026-09-04 17:39:21.087261+00
2b7eac02-f12e-45e6-b447-0b7f8da44ba6	9e6c7b72-866a-4112-aa81-d46c33c924af	4	2027	22000	tuition		2026-09-04 17:38:08.218599+00	2026-09-04 17:39:21.087261+00
440560f7-353d-475b-a1ba-87cfc0c1557a	9e6c7b72-866a-4112-aa81-d46c33c924af	5	2027	22000	tuition		2026-09-04 17:38:08.218599+00	2026-09-04 17:39:21.087261+00
4cd2cefc-8027-4738-917e-f185d2752b57	9e6c7b72-866a-4112-aa81-d46c33c924af	8	2026	23000	stationery		2026-09-04 17:38:08.218599+00	2026-09-04 17:39:21.087261+00
3b4080d8-bff6-4b89-b7c3-8f63799eca7b	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	5	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-10-07 10:10:38.038964+00
bff1425a-b9db-45cf-b027-a9d60c472515	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	8	2026	20000	tuition		2026-09-04 17:38:08.081138+00	2026-10-15 07:59:11.5451+00
259f9464-c722-4c14-b2a8-124021d68ecf	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	9	2026	20000	tuition		2026-09-04 17:38:08.081138+00	2026-10-15 07:59:11.5451+00
34e25207-666b-40bd-93cf-4b3d0847255a	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	10	2026	20000	tuition		2026-09-04 17:38:08.081138+00	2026-10-15 07:59:11.5451+00
0b876055-1433-4393-83bf-27fb4d9ebdc9	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	0	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-12-09 11:47:04.087079+00
988fc31d-b8c0-4360-b48e-4c903f26c426	950fb397-6018-4373-9f43-6c028e8323a8	4	2027	4500	tuition		2026-09-30 10:46:32.312536+00	2026-11-13 10:52:17.513451+00
2283a580-d7b3-4a0f-aa55-2c0d1b6de254	950fb397-6018-4373-9f43-6c028e8323a8	8	2026	23000	stationery		2026-09-30 10:46:32.312536+00	2026-11-13 10:52:17.513451+00
13c36a44-5212-40e1-9357-83dcbfa06f23	7e511a67-c816-48cd-a50e-c14e4fa8251d	1	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-12-09 12:14:54.276043+00
15c2ccce-f711-4d54-9876-3c1722a0a3d2	357f9e5e-181f-4b06-95db-252eb581ae04	1	2027	15000	tuition		2026-09-04 17:38:06.073279+00	2026-11-18 19:59:57.551286+00
d200a0c1-2a8b-48fb-bf2c-ee7530072184	357f9e5e-181f-4b06-95db-252eb581ae04	8	2026	16000	tuition		2026-09-04 17:38:06.073279+00	2026-10-15 14:33:59.67115+00
a1fbeecb-025e-4a14-9bbb-12b5ec06d2c8	357f9e5e-181f-4b06-95db-252eb581ae04	9	2026	16000	tuition		2026-09-04 17:38:06.073279+00	2026-10-15 14:33:59.67115+00
df7e58ca-246c-4d4f-8188-c478c62c6030	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	1	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-12-09 11:47:04.087079+00
bf527f1f-074b-4b0d-9c02-b63e409097c9	197ae36d-fefc-48eb-a2e3-0d9599186354	8	2026	20500	tuition		2026-09-30 10:38:45.486785+00	2026-11-19 15:01:17.848638+00
8757f16a-5ea8-42ea-a444-a4352a0cf244	197ae36d-fefc-48eb-a2e3-0d9599186354	9	2026	20500	tuition		2026-09-30 10:38:45.486785+00	2026-11-19 15:01:17.848638+00
f5efbc5c-98f3-4877-b8cb-e090ac605566	197ae36d-fefc-48eb-a2e3-0d9599186354	10	2026	20500	tuition		2026-09-30 10:38:45.486785+00	2026-11-19 15:01:17.848638+00
6eb6f2ce-1340-44b1-b076-903d54cb473b	197ae36d-fefc-48eb-a2e3-0d9599186354	11	2026	20500	tuition		2026-09-30 10:38:45.486785+00	2026-11-19 15:01:17.848638+00
99f941af-30d9-41e8-a3e3-23246e5ac066	357f9e5e-181f-4b06-95db-252eb581ae04	2	2027	15000	tuition		2026-09-04 17:38:06.073279+00	2026-11-18 19:59:57.551286+00
a290f8ca-de1d-4018-baf8-ccc1db591a34	357f9e5e-181f-4b06-95db-252eb581ae04	3	2027	15000	tuition		2026-09-04 17:38:06.073279+00	2026-11-18 19:59:57.551286+00
51e59874-df6a-4c3d-b3e9-8204a9c2a4d4	197ae36d-fefc-48eb-a2e3-0d9599186354	0	2027	20500	tuition		2026-09-30 10:38:45.486785+00	2026-11-19 15:01:17.848638+00
cf18f618-df72-414a-a75b-bd2ce98872c5	197ae36d-fefc-48eb-a2e3-0d9599186354	1	2027	20500	tuition		2026-09-30 10:38:45.486785+00	2026-11-19 15:01:17.848638+00
1f216a8a-005d-4ce3-9437-24ebab50a12d	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	2	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-12-09 11:47:04.087079+00
a30d528f-34da-4268-a47a-c5edb3a164b1	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	3	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-12-09 11:47:04.087079+00
54d84878-91eb-41e5-a9c9-012b3ffd369d	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	4	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-12-09 11:47:04.087079+00
b6bace02-2e0e-4dfc-b37b-67e914a78aa4	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	5	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-12-09 11:47:04.087079+00
c471e6ce-ee1c-486b-a728-b3fb4fba0a47	7e511a67-c816-48cd-a50e-c14e4fa8251d	2	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-12-09 12:14:54.276043+00
8bb975b1-548b-40c6-9f77-4ca6908156aa	7e511a67-c816-48cd-a50e-c14e4fa8251d	3	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-12-09 12:14:54.276043+00
a36e1777-69ee-4d9d-8cbd-66c34a4338b4	7e511a67-c816-48cd-a50e-c14e4fa8251d	4	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-12-09 12:14:54.276043+00
333f3bd6-9798-48b5-a3a2-b0ba8da876c0	7e511a67-c816-48cd-a50e-c14e4fa8251d	5	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-12-09 12:14:54.276043+00
f84b80b4-f527-4dee-bf2e-c4acc264af5a	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	5	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-12-10 14:12:34.503951+00
e872c2b5-55c6-4e20-9cc5-fe7a822fce4b	acffe226-c8c6-4479-8995-805625673b97	8	2026	18000	tuition		2026-09-04 17:38:11.338104+00	2026-09-04 17:39:36.293116+00
3ae30728-ad58-4cb8-8062-e03eb74962a5	acffe226-c8c6-4479-8995-805625673b97	9	2026	18000	tuition		2026-09-04 17:38:11.338104+00	2026-09-04 17:39:36.293116+00
377b7c30-1933-4bee-be64-aca37e72055c	acffe226-c8c6-4479-8995-805625673b97	10	2026	18000	tuition		2026-09-04 17:38:11.338104+00	2026-09-04 17:39:36.293116+00
be58dc7b-2617-4f57-9eaf-d3809de5f090	acffe226-c8c6-4479-8995-805625673b97	11	2026	18000	tuition		2026-09-04 17:38:11.338104+00	2026-09-04 17:39:36.293116+00
d828670f-6c5f-403f-9e22-62640063b7e7	acffe226-c8c6-4479-8995-805625673b97	0	2027	18000	tuition		2026-09-04 17:38:11.338104+00	2026-09-04 17:39:36.293116+00
8eb6a3fa-2765-402b-8334-8dbf21886c92	acffe226-c8c6-4479-8995-805625673b97	1	2027	18000	tuition		2026-09-04 17:38:11.338104+00	2026-09-04 17:39:36.293116+00
b8c272b9-f0ed-45bf-944f-3b329af81612	acffe226-c8c6-4479-8995-805625673b97	2	2027	18000	tuition		2026-09-04 17:38:11.338104+00	2026-09-04 17:39:36.293116+00
72249600-8988-4cfa-b353-71f571d13e0f	acffe226-c8c6-4479-8995-805625673b97	3	2027	18000	tuition		2026-09-04 17:38:11.338104+00	2026-09-04 17:39:36.293116+00
43c02b26-e603-4d52-9755-f2af17f9e4ec	acffe226-c8c6-4479-8995-805625673b97	4	2027	18000	tuition		2026-09-04 17:38:11.338104+00	2026-09-04 17:39:36.293116+00
e5a09c82-f79a-4050-916f-084f6d0ac050	acffe226-c8c6-4479-8995-805625673b97	5	2027	18000	tuition		2026-09-04 17:38:11.338104+00	2026-09-04 17:39:36.293116+00
0372b233-3bd8-4143-8368-7814f16db3e9	acffe226-c8c6-4479-8995-805625673b97	8	2026	23000	stationery		2026-09-04 17:38:11.338104+00	2026-09-04 17:39:36.293116+00
fb394e37-ebfb-42da-89c6-205cda56383f	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	8	2026	20000	tuition		2026-09-04 17:38:18.258537+00	2026-11-18 17:15:58.763165+00
3949b818-03af-4b2c-aba6-f4e0461305ee	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	9	2026	20000	tuition		2026-09-04 17:38:18.258537+00	2026-11-18 17:15:58.763165+00
de05d136-edd7-492b-ace5-53dd5ed50e90	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	10	2026	20000	tuition		2026-09-04 17:38:18.258537+00	2026-11-18 17:15:58.763165+00
d9dc3665-933a-4bd4-8867-c4903e2ae38a	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	11	2026	20000	tuition		2026-09-04 17:38:18.258537+00	2026-11-18 17:15:58.763165+00
676fe6d1-104b-4cb4-b7bc-80b9b88793f0	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	0	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-11-18 17:15:58.763165+00
d2340468-504a-4933-a4b9-085b33953716	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	8	2026	23000	stationery		2026-09-04 17:38:18.258537+00	2026-11-18 17:15:58.763165+00
bf1df1a5-d71d-4874-b4be-638d4eac3619	197ae36d-fefc-48eb-a2e3-0d9599186354	2	2027	20500	tuition		2026-09-30 10:38:45.486785+00	2026-11-19 15:01:17.848638+00
3dc56837-87d2-4a64-a013-9748aa1ff99c	3b7b7040-8851-4651-9b39-bb41f8af71de	8	2026	19000	tuition		2026-09-04 17:38:20.610054+00	2026-09-04 17:40:14.407593+00
8406a82f-dced-49eb-8b47-c86c948a32fb	3b7b7040-8851-4651-9b39-bb41f8af71de	9	2026	19000	tuition		2026-09-04 17:38:20.610054+00	2026-09-04 17:40:14.407593+00
da50b390-228d-459a-a268-76abd0f31e0e	3b7b7040-8851-4651-9b39-bb41f8af71de	10	2026	19000	tuition		2026-09-04 17:38:20.610054+00	2026-09-04 17:40:14.407593+00
86910020-56b0-4653-894b-3516b638a32c	3b7b7040-8851-4651-9b39-bb41f8af71de	11	2026	19000	tuition		2026-09-04 17:38:20.610054+00	2026-09-04 17:40:14.407593+00
ae4ea775-5090-4b0f-bf93-6e8b2c82aeab	3b7b7040-8851-4651-9b39-bb41f8af71de	0	2027	19000	tuition		2026-09-04 17:38:20.610054+00	2026-09-04 17:40:14.407593+00
dbdf8a69-db38-44bc-8685-acfee3a83eb3	3b7b7040-8851-4651-9b39-bb41f8af71de	1	2027	19000	tuition		2026-09-04 17:38:20.610054+00	2026-09-04 17:40:14.407593+00
8ba6cf62-ca13-4a72-a3e1-f56fc08063cf	3b7b7040-8851-4651-9b39-bb41f8af71de	2	2027	19000	tuition		2026-09-04 17:38:20.610054+00	2026-09-04 17:40:14.407593+00
795ca447-fe68-4f6b-883f-956446bfa2fe	3b7b7040-8851-4651-9b39-bb41f8af71de	3	2027	19000	tuition		2026-09-04 17:38:20.610054+00	2026-09-04 17:40:14.407593+00
3bb28c10-f9a9-4fd6-bb83-5ed561794077	3b7b7040-8851-4651-9b39-bb41f8af71de	4	2027	19000	tuition		2026-09-04 17:38:20.610054+00	2026-09-04 17:40:14.407593+00
3910009d-99e9-48b6-a19d-0718d526cfce	3b7b7040-8851-4651-9b39-bb41f8af71de	5	2027	19000	tuition		2026-09-04 17:38:20.610054+00	2026-09-04 17:40:14.407593+00
074e91b5-92de-47cf-a875-cf94630695ce	3b7b7040-8851-4651-9b39-bb41f8af71de	8	2026	23000	stationery		2026-09-04 17:38:20.610054+00	2026-09-04 17:40:14.407593+00
b88ee29b-2d91-4af1-970a-74e1ff2e68b4	8be32c92-92cd-487e-9075-e7190b0c15ef	8	2026	21000	tuition		2026-09-04 17:38:13.666781+00	2026-09-04 17:40:17.768478+00
0394f766-a045-48ec-b27d-a5a9dca3aa01	8be32c92-92cd-487e-9075-e7190b0c15ef	9	2026	21000	tuition		2026-09-04 17:38:13.666781+00	2026-09-04 17:40:17.768478+00
9f3230b7-0c40-4d4d-8a67-561df1ed36ad	8be32c92-92cd-487e-9075-e7190b0c15ef	10	2026	21000	tuition		2026-09-04 17:38:13.666781+00	2026-09-04 17:40:17.768478+00
66c18302-4836-4f67-91a6-b16b415eefaa	8be32c92-92cd-487e-9075-e7190b0c15ef	11	2026	21000	tuition		2026-09-04 17:38:13.666781+00	2026-09-04 17:40:17.768478+00
763620b5-8169-4c83-9b82-20b3f939e99f	8be32c92-92cd-487e-9075-e7190b0c15ef	0	2027	21000	tuition		2026-09-04 17:38:13.666781+00	2026-09-04 17:40:17.768478+00
fd96f3d5-f3c4-4b50-ba83-5f9ff75e7587	8be32c92-92cd-487e-9075-e7190b0c15ef	1	2027	21000	tuition		2026-09-04 17:38:13.666781+00	2026-09-04 17:40:17.768478+00
771d497a-81ae-4d45-ac29-e3d111091c25	8be32c92-92cd-487e-9075-e7190b0c15ef	2	2027	21000	tuition		2026-09-04 17:38:13.666781+00	2026-09-04 17:40:17.768478+00
89eec14c-d7ee-495b-af1e-f26a15d045a1	8be32c92-92cd-487e-9075-e7190b0c15ef	3	2027	21000	tuition		2026-09-04 17:38:13.666781+00	2026-09-04 17:40:17.768478+00
20e90bc7-2eeb-4276-a4db-5863cf54ad74	8be32c92-92cd-487e-9075-e7190b0c15ef	4	2027	21000	tuition		2026-09-04 17:38:13.666781+00	2026-09-04 17:40:17.768478+00
804dbbfc-ab27-4ddb-95bf-bf8589796073	8be32c92-92cd-487e-9075-e7190b0c15ef	5	2027	21000	tuition		2026-09-04 17:38:13.666781+00	2026-09-04 17:40:17.768478+00
7191d475-b70e-40a5-bca9-89d6493a554a	8be32c92-92cd-487e-9075-e7190b0c15ef	8	2026	23000	stationery		2026-09-04 17:38:13.666781+00	2026-09-04 17:40:17.768478+00
23cf0eb3-bccb-4172-9272-d0f9f7271db0	43d820cf-eece-4c4b-9ce7-82e308231cb9	8	2026	22500	tuition		2026-09-30 10:50:19.407277+00	2026-09-30 10:50:19.407277+00
6779b81e-980b-48af-9ed7-1d3fc90d4bed	43d820cf-eece-4c4b-9ce7-82e308231cb9	9	2026	22500	tuition		2026-09-30 10:50:19.407277+00	2026-09-30 10:50:19.407277+00
89ee402f-2140-4c23-be21-d509851d1d98	43d820cf-eece-4c4b-9ce7-82e308231cb9	10	2026	22500	tuition		2026-09-30 10:50:19.407277+00	2026-09-30 10:50:19.407277+00
f5b6a875-4285-44e8-ad68-74b28d18f3e3	43d820cf-eece-4c4b-9ce7-82e308231cb9	11	2026	22500	tuition		2026-09-30 10:50:19.407277+00	2026-09-30 10:50:19.407277+00
630c8099-daca-4df9-adc3-22a69e2fe0d3	43d820cf-eece-4c4b-9ce7-82e308231cb9	0	2027	22500	tuition		2026-09-30 10:50:19.407277+00	2026-09-30 10:50:19.407277+00
ede4121e-f9ff-4ad5-8031-c47daeb0cdf6	43d820cf-eece-4c4b-9ce7-82e308231cb9	1	2027	22500	tuition		2026-09-30 10:50:19.407277+00	2026-09-30 10:50:19.407277+00
4a499018-07d3-4941-a1d5-73549cc7117c	43d820cf-eece-4c4b-9ce7-82e308231cb9	2	2027	22500	tuition		2026-09-30 10:50:19.407277+00	2026-09-30 10:50:19.407277+00
eb5ba13d-5d26-451c-905e-a893ff566ad3	43d820cf-eece-4c4b-9ce7-82e308231cb9	3	2027	22500	tuition		2026-09-30 10:50:19.407277+00	2026-09-30 10:50:19.407277+00
f195d2c6-c6c5-46e4-b9c5-5a318874fad6	43d820cf-eece-4c4b-9ce7-82e308231cb9	4	2027	22500	tuition		2026-09-30 10:50:19.407277+00	2026-09-30 10:50:19.407277+00
e879a52c-80ea-4b3b-a2c5-0f21ff8b9482	43d820cf-eece-4c4b-9ce7-82e308231cb9	5	2027	22500	tuition		2026-09-30 10:50:19.407277+00	2026-09-30 10:50:19.407277+00
d6cc303c-3c43-4007-9e63-468c75c1ab7b	43d820cf-eece-4c4b-9ce7-82e308231cb9	8	2026	23000	stationery		2026-09-30 10:50:19.407277+00	2026-09-30 10:50:19.407277+00
8ba0edd8-cdd2-45fc-a586-41f44146fa83	20ab2728-e05c-4561-b9ce-3787fc436b5d	8	2026	6888	tuition		2026-09-30 10:51:26.971464+00	2026-09-30 10:51:26.971464+00
465735b3-1505-4f1f-b1aa-a5e071a47d90	20ab2728-e05c-4561-b9ce-3787fc436b5d	9	2026	6888	tuition		2026-09-30 10:51:26.971464+00	2026-09-30 10:51:26.971464+00
3daf0574-487b-49e7-b86f-e3018e1d7544	20ab2728-e05c-4561-b9ce-3787fc436b5d	10	2026	6888	tuition		2026-09-30 10:51:26.971464+00	2026-09-30 10:51:26.971464+00
dc67d8bf-a354-4eef-bc2b-305638490092	20ab2728-e05c-4561-b9ce-3787fc436b5d	11	2026	6888	tuition		2026-09-30 10:51:26.971464+00	2026-09-30 10:51:26.971464+00
54d04192-a02c-4c4f-b157-011e12410cd6	20ab2728-e05c-4561-b9ce-3787fc436b5d	0	2027	6888	tuition		2026-09-30 10:51:26.971464+00	2026-09-30 10:51:26.971464+00
a5e30bd4-faac-44e7-939d-a398a0856440	20ab2728-e05c-4561-b9ce-3787fc436b5d	1	2027	6888	tuition		2026-09-30 10:51:26.971464+00	2026-09-30 10:51:26.971464+00
b903fd77-3a17-4a33-a84e-0de724830cf4	20ab2728-e05c-4561-b9ce-3787fc436b5d	2	2027	6888	tuition		2026-09-30 10:51:26.971464+00	2026-09-30 10:51:26.971464+00
30d1c392-0ebf-4ad0-ac67-3ca271d35e7b	20ab2728-e05c-4561-b9ce-3787fc436b5d	3	2027	6888	tuition		2026-09-30 10:51:26.971464+00	2026-09-30 10:51:26.971464+00
45fbd958-c0aa-45fe-b5d5-0ded4957ecb1	20ab2728-e05c-4561-b9ce-3787fc436b5d	4	2027	6888	tuition		2026-09-30 10:51:26.971464+00	2026-09-30 10:51:26.971464+00
970e4b48-4773-4cb8-b36e-ef302df62d02	20ab2728-e05c-4561-b9ce-3787fc436b5d	5	2027	6888	tuition		2026-09-30 10:51:26.971464+00	2026-09-30 10:51:26.971464+00
8c9f9130-d861-41f1-9959-a712e355227c	20ab2728-e05c-4561-b9ce-3787fc436b5d	8	2026	16100	stationery		2026-09-30 10:51:26.971464+00	2026-09-30 10:51:26.971464+00
27199db7-ddc2-42a4-8843-35c862b5c290	7568dfe1-b7fa-417a-8211-8c875cf61d95	9	2026	9442	tuition		2026-09-30 10:55:26.964948+00	2026-10-28 19:04:55.570048+00
cd99208e-6329-460e-9e79-71632f896682	197ae36d-fefc-48eb-a2e3-0d9599186354	3	2027	20500	tuition		2026-09-30 10:38:45.486785+00	2026-11-19 15:01:17.848638+00
1b5d893f-786b-4e5d-833c-73e1e0bf5abc	197ae36d-fefc-48eb-a2e3-0d9599186354	4	2027	20500	tuition		2026-09-30 10:38:45.486785+00	2026-11-19 15:01:17.848638+00
b8a569e8-2b59-4f27-aa26-474d16209a2b	197ae36d-fefc-48eb-a2e3-0d9599186354	5	2027	20500	tuition		2026-09-30 10:38:45.486785+00	2026-11-19 15:01:17.848638+00
9a644000-6a64-46b1-b377-cc8a8c7cf13b	7e511a67-c816-48cd-a50e-c14e4fa8251d	8	2026	23000	stationery		2026-09-04 17:38:09.265005+00	2026-12-09 12:14:54.276043+00
4e9ab90b-7605-4615-a6cb-460d1c9188d5	7a5e4817-975f-486c-8ef7-682154e664c9	8	2026	190000	tuition		2026-09-04 17:38:10.276847+00	2026-09-05 15:32:53.675781+00
beed6c86-f5e2-4dc7-8784-19e73db13e1c	7a5e4817-975f-486c-8ef7-682154e664c9	9	2026	0	tuition		2026-09-04 17:38:10.276847+00	2026-09-05 15:32:53.675781+00
dedb9845-7447-43f0-b388-b520ed7b73dd	7a5e4817-975f-486c-8ef7-682154e664c9	10	2026	0	tuition		2026-09-04 17:38:10.276847+00	2026-09-05 15:32:53.675781+00
10944442-ee84-4e39-a3fd-76aea70d3921	7a5e4817-975f-486c-8ef7-682154e664c9	11	2026	0	tuition		2026-09-04 17:38:10.276847+00	2026-09-05 15:32:53.675781+00
1c247365-be8f-4907-a41a-e18038031dd2	7a5e4817-975f-486c-8ef7-682154e664c9	0	2027	0	tuition		2026-09-04 17:38:10.276847+00	2026-09-05 15:32:53.675781+00
3aca1523-e62e-48d5-acf4-910cb0b2f40f	7a5e4817-975f-486c-8ef7-682154e664c9	1	2027	0	tuition		2026-09-04 17:38:10.276847+00	2026-09-05 15:32:53.675781+00
b52f523b-1427-4cd7-8df9-d3e616ca15cc	7a5e4817-975f-486c-8ef7-682154e664c9	2	2027	0	tuition		2026-09-04 17:38:10.276847+00	2026-09-05 15:32:53.675781+00
4841ea91-597e-430b-adb8-89f2397f0e2d	7a5e4817-975f-486c-8ef7-682154e664c9	3	2027	0	tuition		2026-09-04 17:38:10.276847+00	2026-09-05 15:32:53.675781+00
35fa49bb-41c9-4843-9ff3-f1cf8ee7e4f6	7a5e4817-975f-486c-8ef7-682154e664c9	4	2027	0	tuition		2026-09-04 17:38:10.276847+00	2026-09-05 15:32:53.675781+00
881b621a-c05f-4d2a-a8b0-9ff540c742d8	7a5e4817-975f-486c-8ef7-682154e664c9	5	2027	0	tuition		2026-09-04 17:38:10.276847+00	2026-09-05 15:32:53.675781+00
35f0b6c0-a008-402c-8aa1-cd1f51d141ec	eedb292f-fafc-443d-9206-ba5ff1fb9600	5	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-11-25 15:05:35.778861+00
14b79f11-ec45-41d8-b771-050e3bb969f2	4ff328f0-d7c0-4e05-86a4-e693291f4441	8	2026	9790	tuition		2026-09-04 17:38:14.879522+00	2026-09-04 17:39:31.606949+00
877c8e0c-e6ef-4883-982a-71a4f091934c	4ff328f0-d7c0-4e05-86a4-e693291f4441	9	2026	9790	tuition		2026-09-04 17:38:14.879522+00	2026-09-04 17:39:31.606949+00
bf55edd5-4fcb-4ca6-b496-d95c610c830d	4ff328f0-d7c0-4e05-86a4-e693291f4441	10	2026	9790	tuition		2026-09-04 17:38:14.879522+00	2026-09-04 17:39:31.606949+00
5d9969c3-c0ca-4c1a-8ffe-ae81edec033f	4ff328f0-d7c0-4e05-86a4-e693291f4441	11	2026	9790	tuition		2026-09-04 17:38:14.879522+00	2026-09-04 17:39:31.606949+00
c4563cfc-115e-4b1e-86b2-257bf70dcbd6	4ff328f0-d7c0-4e05-86a4-e693291f4441	0	2027	9790	tuition		2026-09-04 17:38:14.879522+00	2026-09-04 17:39:31.606949+00
8e91c210-1299-4c28-8d9f-87c80c375c6e	4ff328f0-d7c0-4e05-86a4-e693291f4441	1	2027	9790	tuition		2026-09-04 17:38:14.879522+00	2026-09-04 17:39:31.606949+00
c3f078d5-bdb8-49fc-836e-fc08b454795e	4ff328f0-d7c0-4e05-86a4-e693291f4441	2	2027	9790	tuition		2026-09-04 17:38:14.879522+00	2026-09-04 17:39:31.606949+00
a4c7a0da-1b39-4128-aca0-ab2298e857f5	4ff328f0-d7c0-4e05-86a4-e693291f4441	3	2027	9790	tuition		2026-09-04 17:38:14.879522+00	2026-09-04 17:39:31.606949+00
2c82b892-54a6-4c73-a83f-226fa565feff	4ff328f0-d7c0-4e05-86a4-e693291f4441	4	2027	9790	tuition		2026-09-04 17:38:14.879522+00	2026-09-04 17:39:31.606949+00
515a56f4-aba2-43cb-a534-9e6329a47ae8	4ff328f0-d7c0-4e05-86a4-e693291f4441	5	2027	9790	tuition		2026-09-04 17:38:14.879522+00	2026-09-04 17:39:31.606949+00
78547d5c-1a07-45dc-9588-199b91b0665d	4ff328f0-d7c0-4e05-86a4-e693291f4441	8	2026	23000	stationery		2026-09-04 17:38:14.879522+00	2026-09-04 17:39:31.606949+00
318b473c-a3f6-4b0c-941b-173e1c752a26	87c4c0c7-c177-4185-853d-c50eb808b8a2	8	2026	23000	tuition		2026-09-04 17:37:31.363455+00	2026-09-23 19:10:01.905878+00
db529897-d80f-4fbf-a72c-d528cd0fdc17	7a5e4817-975f-486c-8ef7-682154e664c9	8	2026	23000	stationery		2026-09-04 17:38:10.276847+00	2026-09-04 17:39:35.167632+00
84ace204-2cde-4d4c-849a-505fe00c9438	8cf4a0a4-035c-4431-815d-0d361ac3cd92	8	2026	18864	tuition		2026-09-04 17:37:18.983315+00	2026-09-04 17:40:07.212713+00
a7f86194-7f25-4a74-b505-247cbc86b8a1	8cf4a0a4-035c-4431-815d-0d361ac3cd92	9	2026	18864	tuition		2026-09-04 17:37:18.983315+00	2026-09-04 17:40:07.212713+00
7debc715-584c-4dfe-a00f-f26a98aba89c	8cf4a0a4-035c-4431-815d-0d361ac3cd92	10	2026	18864	tuition		2026-09-04 17:37:18.983315+00	2026-09-04 17:40:07.212713+00
dcaf48c6-6008-4a89-ba45-5f0d7b19019a	8cf4a0a4-035c-4431-815d-0d361ac3cd92	11	2026	18864	tuition		2026-09-04 17:37:18.983315+00	2026-09-04 17:40:07.212713+00
40ce93ab-6c39-4449-b179-ec0482fd11da	8cf4a0a4-035c-4431-815d-0d361ac3cd92	0	2027	18864	tuition		2026-09-04 17:37:18.983315+00	2026-09-04 17:40:07.212713+00
db623e07-2444-4f0f-89fe-d7ef015b08a5	8cf4a0a4-035c-4431-815d-0d361ac3cd92	1	2027	18864	tuition		2026-09-04 17:37:18.983315+00	2026-09-04 17:40:07.212713+00
b2d05f37-3d27-4cab-840f-5b3145335c81	8cf4a0a4-035c-4431-815d-0d361ac3cd92	2	2027	18864	tuition		2026-09-04 17:37:18.983315+00	2026-09-04 17:40:07.212713+00
83df273a-ef32-4caa-85ad-923226d7f822	8cf4a0a4-035c-4431-815d-0d361ac3cd92	3	2027	18864	tuition		2026-09-04 17:37:18.983315+00	2026-09-04 17:40:07.212713+00
64e00c13-4d68-4dab-b186-b64b7059a1df	8cf4a0a4-035c-4431-815d-0d361ac3cd92	4	2027	18864	tuition		2026-09-04 17:37:18.983315+00	2026-09-04 17:40:07.212713+00
c77ff54c-ed26-4778-91ed-135e8cd8fb64	8cf4a0a4-035c-4431-815d-0d361ac3cd92	5	2027	18864	tuition		2026-09-04 17:37:18.983315+00	2026-09-04 17:40:07.212713+00
018aa141-b9d2-4bbe-972a-12263fc499f5	8cf4a0a4-035c-4431-815d-0d361ac3cd92	8	2026	23000	stationery		2026-09-04 17:37:18.983315+00	2026-09-04 17:40:07.212713+00
5041cb53-994a-4725-bf51-735478a2b15d	e954bdbb-68cf-4137-8cbf-48db1499b633	8	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-15 14:56:04.049605+00
8769f12a-4c7a-4c11-9ca7-528d4faaf675	e954bdbb-68cf-4137-8cbf-48db1499b633	9	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-15 14:56:04.049605+00
fd5f1214-25d5-4502-ba99-159cf52e0acc	e954bdbb-68cf-4137-8cbf-48db1499b633	10	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-15 14:56:04.049605+00
18310901-ae5e-4a7f-90e6-1840dbdb8e43	e954bdbb-68cf-4137-8cbf-48db1499b633	11	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-15 14:56:04.049605+00
6a3d30a9-aea5-458e-aca4-364c9cfb884a	e954bdbb-68cf-4137-8cbf-48db1499b633	0	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-15 14:56:04.049605+00
19d049eb-fd5f-46e4-90d9-d08e66908a51	e954bdbb-68cf-4137-8cbf-48db1499b633	1	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-15 14:56:04.049605+00
5d9a254c-0b0b-438b-88d7-ba7ce61dcecd	e954bdbb-68cf-4137-8cbf-48db1499b633	2	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-15 14:56:04.049605+00
4ea43b11-0c66-48ea-a25e-a8ced1fd944a	e954bdbb-68cf-4137-8cbf-48db1499b633	3	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-15 14:56:04.049605+00
9ea6832d-c2a0-4289-86b6-0c39423592e7	e954bdbb-68cf-4137-8cbf-48db1499b633	4	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-15 14:56:04.049605+00
feb544e6-099b-4c5a-9670-674ff6535aa4	e954bdbb-68cf-4137-8cbf-48db1499b633	5	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-15 14:56:04.049605+00
0cafec87-a718-4d99-936a-fd508163c6ef	e85e7f7f-1def-4285-8988-fbf8bf7f5146	5	2026	23000	stationery		2026-09-04 17:38:12.54388+00	2026-10-30 08:31:11.523717+00
cfe805ad-c6f6-4321-9263-cdb61ab356cf	87c4c0c7-c177-4185-853d-c50eb808b8a2	9	2026	23000	tuition		2026-09-04 17:37:31.363455+00	2026-10-07 11:47:14.855704+00
08f32eed-7c4e-4eea-88df-56617df67af2	87c4c0c7-c177-4185-853d-c50eb808b8a2	10	2026	23000	tuition		2026-09-04 17:37:31.363455+00	2026-11-04 13:49:02.535442+00
ad40555a-9d06-4676-99c2-b58224c8169c	7568dfe1-b7fa-417a-8211-8c875cf61d95	0	2027	9442	tuition		2026-09-30 10:55:26.964948+00	2026-10-28 19:04:55.570048+00
f008b46b-e4ab-4614-9288-baa1e9720e25	7568dfe1-b7fa-417a-8211-8c875cf61d95	1	2027	9442	tuition		2026-09-30 10:55:26.964948+00	2026-10-28 19:04:55.570048+00
2b4fef97-14b9-4d80-b837-030d5f32dabf	7568dfe1-b7fa-417a-8211-8c875cf61d95	2	2027	9442	tuition		2026-09-30 10:55:26.964948+00	2026-10-28 19:04:55.570048+00
82b0ab76-f9d0-43b5-9831-b7018d94085e	7568dfe1-b7fa-417a-8211-8c875cf61d95	3	2027	9442	tuition		2026-09-30 10:55:26.964948+00	2026-10-28 19:04:55.570048+00
f650ad05-8164-473a-ac07-5389b7148381	7568dfe1-b7fa-417a-8211-8c875cf61d95	4	2027	9442	tuition		2026-09-30 10:55:26.964948+00	2026-10-28 19:04:55.570048+00
af8bb6b3-26c9-487d-9aa1-6d4c10c83c47	7568dfe1-b7fa-417a-8211-8c875cf61d95	11	2026	9443	tuition		2026-09-30 10:55:26.964948+00	2026-10-28 19:05:06.018979+00
02842786-9888-4437-958f-de801ab6d785	7568dfe1-b7fa-417a-8211-8c875cf61d95	5	2027	9442	tuition		2026-09-30 10:55:26.964948+00	2026-10-28 19:05:06.018979+00
05c51828-ffc0-4b18-8031-f64adae22e3e	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	8	2026	19500	tuition		2026-09-04 17:38:04.948579+00	2026-10-30 07:40:47.987503+00
9cf198ad-1808-4d22-a7c5-338330856b4e	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	9	2026	19500	tuition		2026-09-04 17:38:04.948579+00	2026-10-30 07:40:47.987503+00
2d925dc3-15b6-4b68-b3e9-6949310e80f4	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	10	2026	19500	tuition		2026-09-04 17:38:04.948579+00	2026-10-30 07:40:47.987503+00
b0067cce-da26-47e2-bb97-5ebdf811f74f	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	11	2026	5880	tuition		2026-09-05 16:08:55.18036+00	2026-09-24 12:56:06.004079+00
e6785939-abc1-42bd-a382-9beec9a6cae4	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	0	2027	5880	tuition		2026-09-05 16:08:55.18036+00	2026-09-24 12:56:06.004079+00
3ac8ea8c-b7b1-4a2e-a1fc-be2e13fc3bf7	49ff4553-e25d-415d-8dd9-4543f8fba045	8	2026	20000	tuition		2026-09-04 17:37:48.255898+00	2026-09-04 17:39:01.681035+00
01b74141-6179-4611-bbd1-49a7b4b68ce3	49ff4553-e25d-415d-8dd9-4543f8fba045	9	2026	20000	tuition		2026-09-04 17:37:48.255898+00	2026-09-04 17:39:01.681035+00
fce65ff0-5b0f-4529-897c-41e309c9b9c2	49ff4553-e25d-415d-8dd9-4543f8fba045	10	2026	20000	tuition		2026-09-04 17:37:48.255898+00	2026-09-04 17:39:01.681035+00
3527c615-7354-4b80-b141-a45c4cfe94d3	49ff4553-e25d-415d-8dd9-4543f8fba045	11	2026	20000	tuition		2026-09-04 17:37:48.255898+00	2026-09-04 17:39:01.681035+00
ce641b8c-f470-4668-9071-00dc42306a15	49ff4553-e25d-415d-8dd9-4543f8fba045	0	2027	20000	tuition		2026-09-04 17:37:48.255898+00	2026-09-04 17:39:01.681035+00
5f40a091-51d3-4b7e-9cb2-da865c7a52af	49ff4553-e25d-415d-8dd9-4543f8fba045	1	2027	20000	tuition		2026-09-04 17:37:48.255898+00	2026-09-04 17:39:01.681035+00
1fc329ff-0657-4995-987d-0e69172267e1	49ff4553-e25d-415d-8dd9-4543f8fba045	2	2027	20000	tuition		2026-09-04 17:37:48.255898+00	2026-09-04 17:39:01.681035+00
5fb3daa9-7c00-4a1c-b624-5b7b8dc0c9e4	49ff4553-e25d-415d-8dd9-4543f8fba045	3	2027	20000	tuition		2026-09-04 17:37:48.255898+00	2026-09-04 17:39:01.681035+00
50d580db-aa98-4fcb-882a-bad7e39eb4c6	49ff4553-e25d-415d-8dd9-4543f8fba045	4	2027	20000	tuition		2026-09-04 17:37:48.255898+00	2026-09-04 17:39:01.681035+00
04f87472-49a7-483c-958f-dec2cf683cbb	49ff4553-e25d-415d-8dd9-4543f8fba045	5	2027	20000	tuition		2026-09-04 17:37:48.255898+00	2026-09-04 17:39:01.681035+00
f35eda6b-83a2-4d48-9a4a-93c2ec930209	49ff4553-e25d-415d-8dd9-4543f8fba045	8	2026	23000	stationery		2026-09-04 17:37:48.255898+00	2026-09-04 17:39:01.681035+00
476b701e-55be-4116-b390-35a162be7c8a	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	8	2026	6888	tuition		2026-09-04 17:38:12.531385+00	2026-12-04 15:34:33.829728+00
6f3ce474-2ceb-4e89-8b04-09dff39775d8	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	9	2026	7000	tuition		2026-09-04 17:38:12.531385+00	2026-12-04 15:34:33.829728+00
ac73ccd4-3eb7-4611-b327-c10088e5eac2	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	10	2026	6800	tuition		2026-09-04 17:38:12.531385+00	2026-12-04 15:34:33.829728+00
aa3b24a3-cd14-43f1-9bda-cfa906b07a08	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	11	2026	7200	tuition		2026-09-04 17:38:12.531385+00	2026-12-04 15:34:33.829728+00
b2652de7-8f9a-460f-ae8e-e5439867176c	357f9e5e-181f-4b06-95db-252eb581ae04	5	2027	15000	tuition		2026-09-04 17:38:06.073279+00	2026-11-18 19:59:57.551286+00
ae834367-c01f-4c91-98ff-47fc560cb245	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	0	2027	7000	tuition		2026-09-04 17:38:12.531385+00	2026-12-04 15:34:33.829728+00
3bc1dbba-c579-4267-8c68-2a74a64c30c2	c5386f4e-6c75-482e-9a05-9499092c0731	8	2026	21000	tuition		2026-09-04 17:38:10.279808+00	2026-09-04 17:39:57.893482+00
6a3a970e-fa1a-4e53-a7d1-d21e0adb7ad4	c5386f4e-6c75-482e-9a05-9499092c0731	9	2026	21000	tuition		2026-09-04 17:38:10.279808+00	2026-09-04 17:39:57.893482+00
2725ab4b-0e08-4172-b332-5f7ac76a7d1e	c5386f4e-6c75-482e-9a05-9499092c0731	10	2026	21000	tuition		2026-09-04 17:38:10.279808+00	2026-09-04 17:39:57.893482+00
41651c6f-b623-42a1-9ee4-aa77bb76a562	c5386f4e-6c75-482e-9a05-9499092c0731	11	2026	21000	tuition		2026-09-04 17:38:10.279808+00	2026-09-04 17:39:57.893482+00
1f9c6f4c-e0d9-4e37-a4cb-8d092b3945e1	c5386f4e-6c75-482e-9a05-9499092c0731	0	2027	21000	tuition		2026-09-04 17:38:10.279808+00	2026-09-04 17:39:57.893482+00
8967e418-41b5-43e4-abb7-0297721de73f	c5386f4e-6c75-482e-9a05-9499092c0731	1	2027	21000	tuition		2026-09-04 17:38:10.279808+00	2026-09-04 17:39:57.893482+00
2cdb6c26-cca7-4a87-bdda-6796ed509003	c5386f4e-6c75-482e-9a05-9499092c0731	2	2027	21000	tuition		2026-09-04 17:38:10.279808+00	2026-09-04 17:39:57.893482+00
4cbae7f1-c80f-4557-aaf0-c5a5fe45dec3	c5386f4e-6c75-482e-9a05-9499092c0731	3	2027	21000	tuition		2026-09-04 17:38:10.279808+00	2026-09-04 17:39:57.893482+00
a0aeb0fd-bff7-430e-acd2-9eeb9e06f982	c5386f4e-6c75-482e-9a05-9499092c0731	4	2027	21000	tuition		2026-09-04 17:38:10.279808+00	2026-09-04 17:39:57.893482+00
b28a8659-ea8e-4f2c-8d72-49cf29587bed	c5386f4e-6c75-482e-9a05-9499092c0731	5	2027	21000	tuition		2026-09-04 17:38:10.279808+00	2026-09-04 17:39:57.893482+00
eded5ff5-8127-4b8f-b3a6-5bfdf59d5737	c5386f4e-6c75-482e-9a05-9499092c0731	8	2026	23000	stationery		2026-09-04 17:38:10.279808+00	2026-09-04 17:39:57.893482+00
8e24b1d3-df74-4e54-9934-8490a57508a2	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	5	2027	16000	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 14:56:31.548327+00
3ff3e197-8a42-4fa8-9310-c141445c6d03	9baa20c6-4f65-49d3-9e46-8f19d6334329	8	2026	18864	tuition		2026-09-04 17:37:43.43747+00	2026-09-04 17:40:05.818036+00
477c865b-adce-4de2-9ff7-5646fa726b70	9baa20c6-4f65-49d3-9e46-8f19d6334329	9	2026	18864	tuition		2026-09-04 17:37:43.43747+00	2026-09-04 17:40:05.818036+00
18316af6-ba54-4e8d-bf83-dfdc2e02e2d2	9baa20c6-4f65-49d3-9e46-8f19d6334329	10	2026	18864	tuition		2026-09-04 17:37:43.43747+00	2026-09-04 17:40:05.818036+00
dec6d3d3-80d6-415a-81b4-1294c3128947	9baa20c6-4f65-49d3-9e46-8f19d6334329	11	2026	18864	tuition		2026-09-04 17:37:43.43747+00	2026-09-04 17:40:05.818036+00
7f3932d5-3f09-4486-8630-e396ade41667	9baa20c6-4f65-49d3-9e46-8f19d6334329	0	2027	18864	tuition		2026-09-04 17:37:43.43747+00	2026-09-04 17:40:05.818036+00
91197f97-0ce9-4603-acc2-b976ef615cde	9baa20c6-4f65-49d3-9e46-8f19d6334329	1	2027	18864	tuition		2026-09-04 17:37:43.43747+00	2026-09-04 17:40:05.818036+00
468659ef-088c-48c1-b014-0e509cd9c198	9baa20c6-4f65-49d3-9e46-8f19d6334329	2	2027	18864	tuition		2026-09-04 17:37:43.43747+00	2026-09-04 17:40:05.818036+00
311239ac-7275-44b9-abd4-ee385901279f	9baa20c6-4f65-49d3-9e46-8f19d6334329	3	2027	18864	tuition		2026-09-04 17:37:43.43747+00	2026-09-04 17:40:05.818036+00
8a1350ac-785e-4ae1-83b8-e55aaae8271c	9baa20c6-4f65-49d3-9e46-8f19d6334329	4	2027	18864	tuition		2026-09-04 17:37:43.43747+00	2026-09-04 17:40:05.818036+00
44a21b74-3f8a-44ec-9776-dbd239b47ee7	9baa20c6-4f65-49d3-9e46-8f19d6334329	5	2027	18864	tuition		2026-09-04 17:37:43.43747+00	2026-09-04 17:40:05.818036+00
dc3f1636-5014-4ba9-9dbd-f17495090fe7	9baa20c6-4f65-49d3-9e46-8f19d6334329	8	2026	23000	stationery		2026-09-04 17:37:43.43747+00	2026-09-04 17:40:05.818036+00
5b8ccdaf-3c58-4057-a472-9190eecaaf7d	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	1	2027	5880	tuition		2026-09-05 16:08:55.18036+00	2026-09-24 12:56:06.004079+00
7e95b591-b4ac-43d7-ba51-9c0d484241af	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	2	2027	5880	tuition		2026-09-05 16:08:55.18036+00	2026-09-24 12:56:06.004079+00
5ca05731-5a86-4571-b25d-972608354fa2	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	3	2027	5880	tuition		2026-09-05 16:08:55.18036+00	2026-09-24 12:56:06.004079+00
233a0f6b-4889-4a07-8465-af5c666c7433	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	4	2027	5880	tuition		2026-09-05 16:08:55.18036+00	2026-09-24 12:56:06.004079+00
818fba24-0086-41c4-9ed4-b7d816c3b7bd	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	5	2027	5880	tuition		2026-09-05 16:08:55.18036+00	2026-09-24 12:56:06.004079+00
e674f072-1290-458f-bda3-b75c065b9c09	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	6	2027	5880	tuition		2026-09-05 16:08:55.18036+00	2026-09-24 12:56:06.004079+00
45ce0ce6-d084-435d-bcd5-0396fb51435b	47578f5f-4362-4af4-b445-92c18c416a5c	4	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-30 15:03:30.273536+00
077c53cb-fb20-40cf-be6b-eef820f59e55	47578f5f-4362-4af4-b445-92c18c416a5c	5	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-30 15:03:30.273536+00
39fb752b-8c99-491e-ba77-87b1f557f2c8	47578f5f-4362-4af4-b445-92c18c416a5c	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-30 15:03:30.273536+00
8ad631fe-d9d0-446f-ac22-573554f7224e	53436d14-e337-463e-af78-280914b287f5	8	2026	21000	tuition		2026-09-04 17:38:14.878814+00	2026-10-01 09:54:33.447806+00
60178a8f-7faf-426d-a236-136989e39fa0	53436d14-e337-463e-af78-280914b287f5	9	2026	21000	tuition		2026-09-04 17:38:14.878814+00	2026-10-01 09:54:33.447806+00
0008c0da-45f6-48c9-b924-76a8d23c785a	53436d14-e337-463e-af78-280914b287f5	10	2026	21000	tuition		2026-09-04 17:38:14.878814+00	2026-10-01 09:54:33.447806+00
b4558e8f-87e8-44f7-aa88-eed043af3909	53436d14-e337-463e-af78-280914b287f5	11	2026	21000	tuition		2026-09-04 17:38:14.878814+00	2026-10-01 09:54:33.447806+00
9f7f12cd-c550-4c5c-be2b-a9739f576073	53436d14-e337-463e-af78-280914b287f5	0	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-10-01 09:54:33.447806+00
7f651774-83d8-4aa5-89dc-4f81d7c54345	53436d14-e337-463e-af78-280914b287f5	1	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-10-01 09:54:33.447806+00
6b2cda6f-a1c1-4447-ac85-5bc62929cce1	53436d14-e337-463e-af78-280914b287f5	2	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-10-01 09:54:33.447806+00
1769d751-11a5-4a37-a7a5-656032c7a3cc	53436d14-e337-463e-af78-280914b287f5	3	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-10-01 09:54:33.447806+00
7e736cb6-ebe0-44ec-aad7-19b596bb0d2e	53436d14-e337-463e-af78-280914b287f5	4	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-10-01 09:54:33.447806+00
862c0774-feb0-4398-b52f-e4c67d28599c	53436d14-e337-463e-af78-280914b287f5	5	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-10-01 09:54:33.447806+00
0fe68e2d-d262-493e-a269-968e0789534d	53436d14-e337-463e-af78-280914b287f5	8	2026	23000	stationery		2026-09-04 17:38:14.878814+00	2026-10-01 09:54:33.447806+00
fabd81e9-cfef-431a-bab0-f2d6fe976af0	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	1	2027	7000	tuition		2026-09-04 17:38:12.531385+00	2026-12-04 15:34:33.829728+00
bf59aff5-02c7-4682-a922-1314aea44442	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	2	2027	7000	tuition		2026-09-04 17:38:12.531385+00	2026-12-04 15:34:33.829728+00
5a9e627f-e128-4154-9b09-d1697295d279	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	3	2027	7000	tuition		2026-09-04 17:38:12.531385+00	2026-12-04 15:34:33.829728+00
a73c2f8d-1d51-43b7-bb64-36247795b320	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	4	2027	7000	tuition		2026-09-04 17:38:12.531385+00	2026-12-04 15:34:33.829728+00
d390d62c-2d60-4d36-bf88-f7f0bbfafeeb	b03bceea-2579-43a0-9c08-3a92a6a464b4	8	2026	20000	tuition		2026-09-04 17:38:11.323692+00	2026-10-06 07:46:52.652934+00
058b4c06-fff4-4b78-bd42-60e74f144cc9	b03bceea-2579-43a0-9c08-3a92a6a464b4	9	2026	36889	tuition		2026-09-04 17:38:11.323692+00	2026-10-06 07:46:52.652934+00
414060e0-6ec0-42b0-af04-efc45fa78ed8	b03bceea-2579-43a0-9c08-3a92a6a464b4	10	2026	17889	tuition		2026-09-04 17:38:11.323692+00	2026-10-06 07:46:52.652934+00
8c837d78-67e1-4d0e-b98b-271be1de7976	b03bceea-2579-43a0-9c08-3a92a6a464b4	11	2026	17889	tuition		2026-09-04 17:38:11.323692+00	2026-10-06 07:46:52.652934+00
a44ba6fa-8ef8-408c-9224-5f64aab9f81a	b03bceea-2579-43a0-9c08-3a92a6a464b4	0	2027	17889	tuition		2026-09-04 17:38:11.323692+00	2026-10-06 07:46:52.652934+00
6c3486dc-bc6b-4229-ac43-f3074a3df3cf	b03bceea-2579-43a0-9c08-3a92a6a464b4	1	2027	17889	tuition		2026-09-04 17:38:11.323692+00	2026-10-06 07:46:52.652934+00
971c05f6-3040-4d73-ba47-6b5ab1d0eb36	b03bceea-2579-43a0-9c08-3a92a6a464b4	2	2027	17889	tuition		2026-09-04 17:38:11.323692+00	2026-10-06 07:46:52.652934+00
723189bf-863c-403c-ad9b-840ae608aa35	b03bceea-2579-43a0-9c08-3a92a6a464b4	3	2027	17889	tuition		2026-09-04 17:38:11.323692+00	2026-10-06 07:46:52.652934+00
fa6fb362-3d2a-41e5-bda8-faa9da990a34	b03bceea-2579-43a0-9c08-3a92a6a464b4	4	2027	17889	tuition		2026-09-04 17:38:11.323692+00	2026-10-06 07:46:52.652934+00
e8cf884e-4bfc-43b6-9af3-392a7e240845	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	8	2026	21000	tuition		2026-09-04 17:38:19.481498+00	2026-10-07 10:10:38.038964+00
b163ce10-e22f-48c0-80e0-2bf87c403cc5	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	11	2026	6888	tuition		2026-09-04 17:38:06.072335+00	2026-12-11 15:52:53.021421+00
f48c22a3-b8a9-48bc-85ac-ea7c4d6ebd0e	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	0	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-12-11 15:52:53.021421+00
cd6b8233-f018-4e47-b621-3f7d92abca6d	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	9	2026	21000	tuition		2026-09-04 17:38:19.481498+00	2026-10-07 10:10:38.038964+00
40099787-bb65-499f-8c94-621e7467a487	94e211f8-a3de-4212-9a5b-28c49efa70ee	8	2026	21000	tuition		2026-09-04 17:37:57.877386+00	2026-09-04 17:39:08.633627+00
03132757-136e-4f75-89c7-d8e2d269a729	94e211f8-a3de-4212-9a5b-28c49efa70ee	9	2026	21000	tuition		2026-09-04 17:37:57.877386+00	2026-09-04 17:39:08.633627+00
69411f38-f125-4517-898b-19fad8eba1d8	94e211f8-a3de-4212-9a5b-28c49efa70ee	10	2026	21000	tuition		2026-09-04 17:37:57.877386+00	2026-09-04 17:39:08.633627+00
5edcfe13-0df4-4f1d-ab9a-fbe5180be6f7	94e211f8-a3de-4212-9a5b-28c49efa70ee	11	2026	21000	tuition		2026-09-04 17:37:57.877386+00	2026-09-04 17:39:08.633627+00
09e158a3-6112-4dab-a787-e6e049d5cfb1	94e211f8-a3de-4212-9a5b-28c49efa70ee	0	2027	21000	tuition		2026-09-04 17:37:57.877386+00	2026-09-04 17:39:08.633627+00
ed103e01-97a7-4a6b-be4c-865213c15817	94e211f8-a3de-4212-9a5b-28c49efa70ee	1	2027	21000	tuition		2026-09-04 17:37:57.877386+00	2026-09-04 17:39:08.633627+00
b6cbe0e3-79be-4951-8efe-58eac10379c2	94e211f8-a3de-4212-9a5b-28c49efa70ee	2	2027	21000	tuition		2026-09-04 17:37:57.877386+00	2026-09-04 17:39:08.633627+00
3e33324a-5167-458c-a1dc-5842374a59a1	94e211f8-a3de-4212-9a5b-28c49efa70ee	3	2027	21000	tuition		2026-09-04 17:37:57.877386+00	2026-09-04 17:39:08.633627+00
70d32563-5597-4ebd-a2d1-be2181c7a65e	94e211f8-a3de-4212-9a5b-28c49efa70ee	4	2027	21000	tuition		2026-09-04 17:37:57.877386+00	2026-09-04 17:39:08.633627+00
dd2f95a1-975c-4a18-9404-7511d635dfd2	94e211f8-a3de-4212-9a5b-28c49efa70ee	5	2027	21000	tuition		2026-09-04 17:37:57.877386+00	2026-09-04 17:39:08.633627+00
ca3f653a-678b-43ac-b2ba-d020ea65a95e	94e211f8-a3de-4212-9a5b-28c49efa70ee	8	2026	23000	stationery		2026-09-04 17:37:57.877386+00	2026-09-04 17:39:08.633627+00
052134ab-b26d-4726-8ab1-e30bc06d5458	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	8	2026	6888	tuition		2026-09-04 17:38:15.904561+00	2026-12-10 14:12:34.503951+00
b4a2ccbb-44cf-4271-a086-a1d2faaf2bfd	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	9	2026	6888	tuition		2026-09-04 17:38:15.904561+00	2026-12-10 14:12:34.503951+00
e2e751ef-eb13-4172-9beb-5f2cc868d427	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	10	2026	6888	tuition		2026-09-04 17:38:15.904561+00	2026-12-10 14:12:34.503951+00
ecda8abc-d1cc-4abc-ade2-06ef5c215919	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	11	2026	6888	tuition		2026-09-04 17:38:15.904561+00	2026-12-10 14:12:34.503951+00
6e0a500d-ebbd-431b-a9cb-b1f979bb7842	949be70b-9eb9-433f-a57f-5183e064b10b	8	2026	6880	tuition		2026-09-04 17:38:13.656897+00	2026-12-04 17:29:31.81632+00
96db4e56-efef-42aa-b636-d244e86ff93d	949be70b-9eb9-433f-a57f-5183e064b10b	9	2026	6888	tuition		2026-09-04 17:38:13.656897+00	2026-12-04 17:29:31.81632+00
3cd0dd0e-18e9-48a7-aee4-6bff4099fe4f	949be70b-9eb9-433f-a57f-5183e064b10b	10	2026	6888	tuition		2026-09-04 17:38:13.656897+00	2026-12-04 17:29:31.81632+00
808188d3-72a5-48cf-9543-7f5c6ce987ae	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	8	2026	20000	tuition		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
80bb6701-7aa4-4adf-a95f-7300f6ae6442	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	9	2026	20000	tuition		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
f533b257-2397-49d1-b470-aaa56ff9943f	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	10	2026	20000	tuition		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
60183398-7c04-4f86-872d-c7c7a2eab7b2	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	11	2026	20000	tuition		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
ac99282a-dfbb-4689-a223-0924431b7ee4	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	0	2027	20000	tuition		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
4859626b-fd81-4c1e-9324-15c53baee77f	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	1	2027	20000	tuition		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
d574f2e0-dfe9-46c8-9e7a-665c05ea2b36	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	2	2027	20000	tuition		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
58389ac7-2d47-4249-bdb6-2dbd2db8e1b7	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	3	2027	20000	tuition		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
4ee1de6b-dd40-431d-9214-5f5b2e237f1f	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	4	2027	20000	tuition		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
217aeb19-d1df-4f5e-93a9-cde986a5e40c	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	5	2027	20000	tuition		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
320e2f55-3e12-47bf-a5dc-5520dea08667	949be70b-9eb9-433f-a57f-5183e064b10b	11	2026	6888	tuition		2026-09-04 17:38:13.656897+00	2026-12-04 17:29:31.81632+00
f665f479-d044-488f-9e65-861ceeaade2f	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	0	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-12-10 14:12:34.503951+00
15afd867-ff76-49c2-8e16-cb1f2270a8da	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	1	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-12-10 14:12:34.503951+00
21de7bdf-f73d-45ff-ad78-f1bf4bda1890	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	2	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-12-10 14:12:34.503951+00
52b3f62c-6108-47b5-8e40-b0b2cd44c3c1	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	3	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-12-10 14:12:34.503951+00
2ea806d3-d849-4eaa-8d31-942ea58457d3	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	4	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-12-10 14:12:34.503951+00
ef7d541d-8ec8-4351-98f3-d71b5f39429b	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	1	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-12-11 15:52:53.021421+00
28d85fe7-9adf-4408-aa51-f4a0798e215d	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	8	2026	6888	tuition		2026-09-04 17:38:06.072335+00	2026-10-07 10:55:25.724311+00
9c57684f-fde2-4391-859e-ac6607020c9b	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	10	2026	21000	tuition		2026-09-04 17:38:19.481498+00	2026-10-07 10:10:38.038964+00
be861667-268c-483a-9a97-9f3b3a907d19	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	2	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-12-11 15:52:53.021421+00
57be4b81-59e9-4037-af2e-d252bd807531	9d7d79be-1083-4370-b139-df51584d53b9	9	2026	5880	tuition		2026-09-15 15:07:24.355182+00	2026-09-15 15:16:23.84933+00
16eced84-d9ad-4c58-9896-bf7d3242a0eb	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	9	2026	6888	tuition		2026-09-04 17:38:06.072335+00	2026-10-07 10:55:25.724311+00
a2e77c5a-ed4e-487a-bae0-a2f6cb183f6d	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	10	2026	6888	tuition		2026-09-04 17:38:06.072335+00	2026-10-07 10:55:25.724311+00
1292014e-31b1-4fc5-99cf-f139dd011eb0	9d7d79be-1083-4370-b139-df51584d53b9	9	2026	14350	stationery		2026-09-15 15:07:24.355182+00	2026-09-15 15:16:23.84933+00
302de1c4-f51b-4551-999c-7a1b55e0c087	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	3	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-12-11 15:52:53.021421+00
0bb65cea-acdc-4971-a56d-83c5c781bb65	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	4	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-12-11 15:52:53.021421+00
631713ee-131f-4d91-9a30-3cbfeecf859a	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	5	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-12-11 15:52:53.021421+00
6dc7e814-f7a7-4ba2-8f23-9f8816a27fab	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	11	2026	21000	tuition		2026-09-04 17:38:19.481498+00	2026-10-07 10:10:38.038964+00
6bc5f81c-f0ea-4ac4-936e-fd2335d88ccb	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	0	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-10-07 10:10:38.038964+00
e5008d1a-6e72-47e5-b0a8-a7bc2b3bc6a8	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	1	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-10-07 10:10:38.038964+00
1823433f-c448-4fa8-a45e-61f2e6d66e02	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	2	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-10-07 10:10:38.038964+00
db772aef-2f2a-4d9b-96b8-f82c117ffa74	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	3	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-10-07 10:10:38.038964+00
631e1717-6255-43b9-b979-c6526ee0dc0e	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	4	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-10-07 10:10:38.038964+00
21f918ff-26d3-44c0-b3ec-087bdf210942	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	8	2026	23000	stationery		2026-09-04 17:38:19.481498+00	2026-10-07 10:10:38.038964+00
31b673bd-09a4-4626-916c-519489dc3d2b	b03bceea-2579-43a0-9c08-3a92a6a464b4	5	2027	17888	tuition		2026-09-04 17:38:11.323692+00	2026-10-06 07:46:52.652934+00
c189540f-1fc0-4f38-bfcf-fa045ee1348c	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	8	2026	16100	stationery		2026-09-04 17:38:06.072335+00	2026-10-07 10:55:25.724311+00
eb8938b4-5f05-4353-93eb-158a81e5a54f	eedb292f-fafc-443d-9206-ba5ff1fb9600	8	2026	16100	stationery		2026-09-04 17:37:39.44046+00	2026-11-25 15:05:35.778861+00
920b123a-ce21-48ba-9301-73b3ff196865	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	8	2026	16100	stationery		2026-09-04 17:38:07.10008+00	2026-12-09 11:47:04.087079+00
40e64da5-8af3-4dbb-b72c-b77c5e6d0638	4e6e62aa-2a80-404e-b569-03a44e186fea	9	2026	12000	tuition		2026-09-04 17:39:09.788473+00	2026-09-04 17:39:11.719446+00
6cc88cc7-1b1f-462e-96c0-d30de91ea77b	4e6e62aa-2a80-404e-b569-03a44e186fea	10	2026	12000	tuition		2026-09-04 17:39:09.788473+00	2026-09-04 17:39:11.719446+00
86c67fa2-5f75-48c6-bfbb-06ca2699385c	4e6e62aa-2a80-404e-b569-03a44e186fea	11	2026	12000	tuition		2026-09-04 17:39:09.788473+00	2026-09-04 17:39:11.719446+00
875a41a3-9134-4323-8e2b-4bc08d7781a2	4e6e62aa-2a80-404e-b569-03a44e186fea	0	2027	12000	tuition		2026-09-04 17:39:09.788473+00	2026-09-04 17:39:11.719446+00
cd4ed6c5-526d-46aa-aae1-8f21a7e683c1	4e6e62aa-2a80-404e-b569-03a44e186fea	1	2027	12000	tuition		2026-09-04 17:39:09.788473+00	2026-09-04 17:39:11.719446+00
28429d66-c2aa-4854-ac1d-da97f6422d68	4e6e62aa-2a80-404e-b569-03a44e186fea	2	2027	12000	tuition		2026-09-04 17:39:09.788473+00	2026-09-04 17:39:11.719446+00
1ebee2d0-70cb-49b7-a560-4bd89894ddb8	4e6e62aa-2a80-404e-b569-03a44e186fea	3	2027	12000	tuition		2026-09-04 17:39:09.788473+00	2026-09-04 17:39:11.719446+00
11b8fca6-d0ff-4438-a920-767163523821	4e6e62aa-2a80-404e-b569-03a44e186fea	4	2027	12000	tuition		2026-09-04 17:39:09.788473+00	2026-09-04 17:39:11.719446+00
310e0b52-e10c-444f-a3d2-d52b4cfd11e1	4e6e62aa-2a80-404e-b569-03a44e186fea	5	2027	12000	tuition		2026-09-04 17:39:09.788473+00	2026-09-04 17:39:11.719446+00
ae14d185-4c03-46a7-acab-88e681ce4c81	4e6e62aa-2a80-404e-b569-03a44e186fea	6	2027	12000	tuition		2026-09-04 17:39:09.788473+00	2026-09-04 17:39:11.719446+00
e180e826-fac2-4ed6-9da9-2d8bd3c00f85	66d0aa41-9500-417d-a687-112f28724706	8	2026	23000	stationery		2026-09-04 17:37:22.463623+00	2026-09-04 17:39:12.024714+00
eab99fbb-e03c-4608-a98e-445370cae05c	077249db-e348-4116-98b2-95f106ca5714	8	2026	21000	tuition		2026-09-04 17:37:46.615147+00	2026-09-04 17:39:13.714879+00
a5e55ea5-6d76-4409-b720-19615535abc3	077249db-e348-4116-98b2-95f106ca5714	9	2026	21000	tuition		2026-09-04 17:37:46.615147+00	2026-09-04 17:39:13.714879+00
ae29844f-806a-4f08-bac0-7b2f9acc2beb	077249db-e348-4116-98b2-95f106ca5714	10	2026	21000	tuition		2026-09-04 17:37:46.615147+00	2026-09-04 17:39:13.714879+00
f7001574-ef24-436b-a2a0-0fb9f7a2f2ce	077249db-e348-4116-98b2-95f106ca5714	11	2026	21000	tuition		2026-09-04 17:37:46.615147+00	2026-09-04 17:39:13.714879+00
b95474b9-1a44-4639-ac0f-c9af3d33d911	077249db-e348-4116-98b2-95f106ca5714	0	2027	21000	tuition		2026-09-04 17:37:46.615147+00	2026-09-04 17:39:13.714879+00
4fd70651-47d2-488d-b3b3-9dc7ca48cdbf	077249db-e348-4116-98b2-95f106ca5714	1	2027	21000	tuition		2026-09-04 17:37:46.615147+00	2026-09-04 17:39:13.714879+00
12530fc3-dcac-408c-9927-937527fa0e31	077249db-e348-4116-98b2-95f106ca5714	2	2027	21000	tuition		2026-09-04 17:37:46.615147+00	2026-09-04 17:39:13.714879+00
83e290b0-1bef-47ce-98ff-040fe15bedb4	077249db-e348-4116-98b2-95f106ca5714	3	2027	21000	tuition		2026-09-04 17:37:46.615147+00	2026-09-04 17:39:13.714879+00
d83ee6d5-6b42-439f-b779-7a2f83bbaabc	077249db-e348-4116-98b2-95f106ca5714	4	2027	21000	tuition		2026-09-04 17:37:46.615147+00	2026-09-04 17:39:13.714879+00
8a8377c4-e1dd-4846-b0de-475bd9848e4b	077249db-e348-4116-98b2-95f106ca5714	5	2027	21000	tuition		2026-09-04 17:37:46.615147+00	2026-09-04 17:39:13.714879+00
f51fe847-e54d-4ef6-b78e-f10af7dfb002	077249db-e348-4116-98b2-95f106ca5714	8	2026	23000	stationery		2026-09-04 17:37:46.615147+00	2026-09-04 17:39:13.714879+00
dd4b8624-6cf1-41e5-adaa-42a148590edb	892d355c-8e96-48a6-a07b-41ae8d8d8991	4	2027	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
5a2cc847-920b-48ac-9784-e304dac52406	892d355c-8e96-48a6-a07b-41ae8d8d8991	5	2027	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
7a0c169d-87f1-42e3-a1cc-2470a77424d0	892d355c-8e96-48a6-a07b-41ae8d8d8991	8	2026	16100	stationery		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
8ac0698d-58f7-4992-8250-be9f282d2489	64f005d1-2733-493e-ac45-096a92e4ce99	8	2026	21000	tuition		2026-09-04 17:37:44.483058+00	2026-09-04 17:39:19.511874+00
f96bba3f-be11-4aaf-996d-30c750b1d56a	64f005d1-2733-493e-ac45-096a92e4ce99	9	2026	21000	tuition		2026-09-04 17:37:44.483058+00	2026-09-04 17:39:19.511874+00
c76503bc-4568-41ba-a38e-45c1b998d49a	64f005d1-2733-493e-ac45-096a92e4ce99	10	2026	21000	tuition		2026-09-04 17:37:44.483058+00	2026-09-04 17:39:19.511874+00
5baa5fbb-40ab-4780-b31a-c577be14113b	64f005d1-2733-493e-ac45-096a92e4ce99	11	2026	21000	tuition		2026-09-04 17:37:44.483058+00	2026-09-04 17:39:19.511874+00
d34b7450-c9a1-4439-be41-3e2387436aef	64f005d1-2733-493e-ac45-096a92e4ce99	0	2027	21000	tuition		2026-09-04 17:37:44.483058+00	2026-09-04 17:39:19.511874+00
e572d6ff-3405-4e8d-b1df-8c450ef75835	64f005d1-2733-493e-ac45-096a92e4ce99	1	2027	21000	tuition		2026-09-04 17:37:44.483058+00	2026-09-04 17:39:19.511874+00
6cf5884e-32b5-4277-9e59-c5ec92dea9e7	64f005d1-2733-493e-ac45-096a92e4ce99	2	2027	21000	tuition		2026-09-04 17:37:44.483058+00	2026-09-04 17:39:19.511874+00
d0a63d30-091b-4a45-acf0-a2ca116bc6d0	64f005d1-2733-493e-ac45-096a92e4ce99	3	2027	21000	tuition		2026-09-04 17:37:44.483058+00	2026-09-04 17:39:19.511874+00
91b96abb-db81-4ace-b253-272c6569d881	64f005d1-2733-493e-ac45-096a92e4ce99	4	2027	21000	tuition		2026-09-04 17:37:44.483058+00	2026-09-04 17:39:19.511874+00
665ccfc1-c875-47d6-bb31-13ae9be8c698	64f005d1-2733-493e-ac45-096a92e4ce99	5	2027	21000	tuition		2026-09-04 17:37:44.483058+00	2026-09-04 17:39:19.511874+00
a8499ff6-a782-499e-ad01-79a3750793d5	64f005d1-2733-493e-ac45-096a92e4ce99	8	2026	23000	stationery		2026-09-04 17:37:44.483058+00	2026-09-04 17:39:19.511874+00
726fd195-ee9b-4c2e-80b8-c5f3b2b2d936	39abbb00-9c1f-47f2-acfd-b503ad5485e0	8	2026	16100	stationery		2026-09-04 17:37:50.500882+00	2026-09-04 17:39:24.514919+00
17566eb1-7491-490f-af90-214c9afccec6	cbffbb02-9eaa-4147-a228-e48b67c87c3d	8	2026	23000	stationery		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
ddc8c0e5-7cd5-4a33-afd0-6fd5b1136091	22b5edc3-541d-4dbe-abe9-c1610045307a	8	2026	23000	stationery		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
adbb20d1-d9cd-481a-97eb-b9faa1292783	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	8	2026	23000	stationery		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
c4cc5a91-bf5f-4953-b36c-f6586d391061	5adf38c8-7552-4578-b228-7a2e07b03c3e	8	2026	23000	stationery		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
ba294110-0f66-44c4-88b6-f5c78f30474c	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	8	2026	23000	stationery		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
d5bc3556-c8af-4442-bf84-7f77764c616b	abb1a416-0c28-4a8e-a9af-b17c031d3629	8	2026	23000	stationery		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
62933fe1-52fc-4f20-96e4-5298bcc0bde7	5b80a4aa-0051-4eb7-810f-90454a0d3f93	8	2026	23000	stationery		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
6da8dd4a-7db2-4213-a9a0-baad481c6f10	833fd3bc-5969-487b-bab2-1083d85a635e	8	2026	23000	stationery		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
9a0cfb7d-b968-411a-ab5c-37d84589d837	904e4741-f119-43d7-af69-fb660cbef2da	4	2027	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
94314f13-ed62-4e2a-ab60-380fe0f56edc	904e4741-f119-43d7-af69-fb660cbef2da	5	2027	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
ea6024e7-63a3-4fcf-8438-4c38d5f23341	904e4741-f119-43d7-af69-fb660cbef2da	8	2026	23000	stationery		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
e6848835-1aba-45a0-a82e-aa51af979af2	c737ac9f-9b0e-4d94-9120-cd782dbe6840	8	2026	16100	stationery		2026-09-04 17:40:18.787149+00	2026-09-04 17:40:18.787149+00
003065a1-3673-4d50-9f22-a2e00ffb755b	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	8	2026	16100	stationery		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
91eb7c4f-54a1-4df7-b675-5df9b0be6df9	87c4c0c7-c177-4185-853d-c50eb808b8a2	8	2026	23000	stationery		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
5c32a5b2-b86f-43c5-a91a-f96fc378af71	c30dad44-5385-47a0-a91f-c2bbea984257	8	2026	23000	stationery		2026-09-04 17:37:32.585935+00	2026-10-02 07:09:47.968619+00
bb450393-c686-49dd-b4f7-fcf9c44b7473	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	4	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-10-15 08:47:43.289088+00
ad3b7765-0546-4aa7-a05a-4e55ac933d16	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	9	2026	16100	stationery		2026-09-04 17:37:26.130311+00	2026-10-12 07:57:24.1451+00
3d886b1f-e4f3-4b14-9302-ea847c5b14a8	9d7d79be-1083-4370-b139-df51584d53b9	10	2026	5880	tuition		2026-09-15 15:07:24.355182+00	2026-09-15 15:16:23.84933+00
89cab3d6-a1a5-4ff2-9c1e-91b046566867	9d7d79be-1083-4370-b139-df51584d53b9	11	2026	5880	tuition		2026-09-15 15:07:24.355182+00	2026-09-15 15:16:23.84933+00
29de7561-3482-4f97-b26a-c626803346e4	9d7d79be-1083-4370-b139-df51584d53b9	0	2027	5880	tuition		2026-09-15 15:07:24.355182+00	2026-09-15 15:16:23.84933+00
374cd7f4-cc4f-47f7-9834-fa6252b0bf6c	357f9e5e-181f-4b06-95db-252eb581ae04	8	2026	23000	stationery		2026-09-04 17:38:06.073279+00	2026-10-15 14:33:59.67115+00
957073a1-51a3-4bb5-9897-3d994528823b	b47d41a7-0b9c-438b-a0be-b998b121cb72	8	2026	18620	tuition		2026-09-05 14:40:55.836647+00	2026-09-05 14:43:35.280161+00
b527cebd-32a8-4869-b4f2-8819116d1dfc	b47d41a7-0b9c-438b-a0be-b998b121cb72	9	2026	18620	tuition		2026-09-05 14:40:55.836647+00	2026-09-05 14:43:35.280161+00
79141f07-901c-4fc6-90cb-64234a213b2c	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	5	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-10-15 08:47:43.289088+00
c3aa1c47-0313-45b0-8f24-45f75a89aac4	949be70b-9eb9-433f-a57f-5183e064b10b	0	2027	6888	tuition		2026-09-04 17:38:13.656897+00	2026-12-04 17:29:31.81632+00
eba530ac-c7d9-478e-ba85-e9b6f35863a4	949be70b-9eb9-433f-a57f-5183e064b10b	1	2027	6888	tuition		2026-09-04 17:38:13.656897+00	2026-12-04 17:29:31.81632+00
c44940b1-e26b-484f-ad45-4c24327999fe	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	8	2026	23000	stationery		2026-09-04 17:37:56.647497+00	2026-10-15 08:47:43.289088+00
9145f79f-bba8-4816-9d4c-8e522d640337	949be70b-9eb9-433f-a57f-5183e064b10b	2	2027	6888	tuition		2026-09-04 17:38:13.656897+00	2026-12-04 17:29:31.81632+00
17587a5b-83ff-4008-8be6-3675fcdb4167	949be70b-9eb9-433f-a57f-5183e064b10b	3	2027	6888	tuition		2026-09-04 17:38:13.656897+00	2026-12-04 17:29:31.81632+00
f7bee750-1092-4e13-9d66-a5f5ab97a36c	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	8	2026	16100	stationery		2026-09-04 17:38:15.904561+00	2026-12-10 14:12:34.503951+00
64692ae8-15da-4515-94a5-6d224bdc987d	546dcb16-c912-4af7-8a16-1538e66f5ec4	8	2026	16100	stationery		2026-09-04 17:38:01.268611+00	2026-12-13 12:12:47.317237+00
1ccc59d2-480f-473a-8d2d-04debb26985b	949be70b-9eb9-433f-a57f-5183e064b10b	4	2027	6888	tuition		2026-09-04 17:38:13.656897+00	2026-12-04 17:29:31.81632+00
b66f02bf-a006-4ca3-bc24-6a6ada65a14b	949be70b-9eb9-433f-a57f-5183e064b10b	5	2027	6896	tuition		2026-09-04 17:38:13.656897+00	2026-12-04 17:29:31.81632+00
b96843f4-0739-4956-9448-4beb0ddb6281	949be70b-9eb9-433f-a57f-5183e064b10b	8	2026	16100	stationery		2026-09-04 17:38:13.656897+00	2026-12-04 17:29:31.81632+00
171bee9e-9ba6-4f6f-aad7-e6a9f03555b7	b03bceea-2579-43a0-9c08-3a92a6a464b4	8	2026	23000	stationery		2026-09-04 17:38:11.323692+00	2026-10-06 07:46:52.652934+00
5a0bf35b-f60c-4eeb-b78f-787f0920fb3f	718b8915-9a42-49ac-a144-31f204d587e6	8	2026	20500	stationery		2026-09-05 14:41:02.296076+00	2026-10-06 15:04:45.725122+00
804009dd-6fb7-45b8-8e5b-f7e8148da8a4	b47d41a7-0b9c-438b-a0be-b998b121cb72	10	2026	18620	tuition		2026-09-05 14:40:55.836647+00	2026-09-05 14:43:35.280161+00
ea91b0f0-5d01-4495-a919-6467a4ee2945	b47d41a7-0b9c-438b-a0be-b998b121cb72	11	2026	18620	tuition		2026-09-05 14:40:55.836647+00	2026-09-05 14:43:35.280161+00
8f2b1cc3-7ddd-48e4-ac17-9c635fd767e3	b47d41a7-0b9c-438b-a0be-b998b121cb72	0	2027	18620	tuition		2026-09-05 14:40:55.836647+00	2026-09-05 14:43:35.280161+00
fa19fa6a-e922-46d9-9e62-90e37ec693ef	b47d41a7-0b9c-438b-a0be-b998b121cb72	1	2027	18620	tuition		2026-09-05 14:40:55.836647+00	2026-09-05 14:43:35.280161+00
34b94fb9-0e73-492e-8165-a2f7e8f086c2	b47d41a7-0b9c-438b-a0be-b998b121cb72	2	2027	18620	tuition		2026-09-05 14:40:55.836647+00	2026-09-05 14:43:35.280161+00
cdf0f4a6-14dc-4523-bce3-afac628b7152	b47d41a7-0b9c-438b-a0be-b998b121cb72	3	2027	18620	tuition		2026-09-05 14:40:55.836647+00	2026-09-05 14:43:35.280161+00
4f5c4de6-6b9b-4b59-86ea-ddcd19f0391e	b47d41a7-0b9c-438b-a0be-b998b121cb72	4	2027	18620	tuition		2026-09-05 14:40:55.836647+00	2026-09-05 14:43:35.280161+00
84e0aa17-92a9-4f11-83ee-5fb98341a250	b47d41a7-0b9c-438b-a0be-b998b121cb72	5	2027	18620	tuition		2026-09-05 14:40:55.836647+00	2026-09-05 14:43:35.280161+00
a1bf6c88-d9c0-4aba-a409-b396e387a1f7	b47d41a7-0b9c-438b-a0be-b998b121cb72	8	2026	20500	stationery		2026-09-05 14:40:55.836647+00	2026-09-05 14:43:35.280161+00
922bc1b6-42d5-429c-9dab-4516b87aae6d	cce1587f-e4f2-46c7-830b-d96adcd23564	8	2026	20500	stationery		2026-09-05 14:40:56.759159+00	2026-10-02 10:03:27.191311+00
0b802a90-cad3-4b30-9ce5-1ba4398f0996	59826de4-31c1-4871-b184-15614016d6f8	8	2026	18000	tuition		2026-09-05 14:40:57.677978+00	2026-09-05 14:43:39.101749+00
3c65cbfb-9f3c-40d0-9e84-a88803d762cd	59826de4-31c1-4871-b184-15614016d6f8	9	2026	18000	tuition		2026-09-05 14:40:57.677978+00	2026-09-05 14:43:39.101749+00
d2fcac25-6767-4697-b9bf-76f0aea45f0a	59826de4-31c1-4871-b184-15614016d6f8	10	2026	18000	tuition		2026-09-05 14:40:57.677978+00	2026-09-05 14:43:39.101749+00
ccad43ae-f122-46f1-a194-406515db73a1	59826de4-31c1-4871-b184-15614016d6f8	11	2026	18000	tuition		2026-09-05 14:40:57.677978+00	2026-09-05 14:43:39.101749+00
a5e2e1cc-1711-43f4-a50c-19a826031754	59826de4-31c1-4871-b184-15614016d6f8	0	2027	18000	tuition		2026-09-05 14:40:57.677978+00	2026-09-05 14:43:39.101749+00
1246f992-74fc-487e-8643-ac597a3a9922	59826de4-31c1-4871-b184-15614016d6f8	1	2027	18000	tuition		2026-09-05 14:40:57.677978+00	2026-09-05 14:43:39.101749+00
00a1d851-c21d-4ef9-a8e7-757084c12dbb	59826de4-31c1-4871-b184-15614016d6f8	2	2027	18000	tuition		2026-09-05 14:40:57.677978+00	2026-09-05 14:43:39.101749+00
89a0b38f-10ba-4d54-9136-144633080490	59826de4-31c1-4871-b184-15614016d6f8	3	2027	18000	tuition		2026-09-05 14:40:57.677978+00	2026-09-05 14:43:39.101749+00
b5d9f8fe-107b-480f-8530-4dcbe81e20ac	59826de4-31c1-4871-b184-15614016d6f8	4	2027	18000	tuition		2026-09-05 14:40:57.677978+00	2026-09-05 14:43:39.101749+00
c8688938-00aa-452b-aa73-3e039ba25f85	59826de4-31c1-4871-b184-15614016d6f8	5	2027	18000	tuition		2026-09-05 14:40:57.677978+00	2026-09-05 14:43:39.101749+00
7a158a6c-608e-41dc-b7d2-2113f95914cc	59826de4-31c1-4871-b184-15614016d6f8	8	2026	20500	stationery		2026-09-05 14:40:57.677978+00	2026-09-05 14:43:39.101749+00
0f7450af-ca7d-4d2f-8517-ccc13b91fd2a	f40f64fe-7e03-4b60-b97e-7ed2493d5051	8	2026	18620	tuition		2026-09-05 14:40:59.93762+00	2026-09-05 14:43:43.781168+00
121a75ce-7714-4739-b9ba-d7203061dcf8	f40f64fe-7e03-4b60-b97e-7ed2493d5051	9	2026	18620	tuition		2026-09-05 14:40:59.93762+00	2026-09-05 14:43:43.781168+00
e57ece84-21f9-4d76-8c98-fc72311ce55d	f40f64fe-7e03-4b60-b97e-7ed2493d5051	10	2026	18620	tuition		2026-09-05 14:40:59.93762+00	2026-09-05 14:43:43.781168+00
5d7456d0-5b6d-4c3e-b4cb-b565c89e61bf	f40f64fe-7e03-4b60-b97e-7ed2493d5051	11	2026	18620	tuition		2026-09-05 14:40:59.93762+00	2026-09-05 14:43:43.781168+00
5983cccb-778a-454b-b617-a270c6cd13e9	f40f64fe-7e03-4b60-b97e-7ed2493d5051	0	2027	18620	tuition		2026-09-05 14:40:59.93762+00	2026-09-05 14:43:43.781168+00
240bca93-dea9-4af6-b96b-d8cb7d69a962	f40f64fe-7e03-4b60-b97e-7ed2493d5051	1	2027	18620	tuition		2026-09-05 14:40:59.93762+00	2026-09-05 14:43:43.781168+00
cc94c2c8-215e-4a16-b2bb-8b7c1de68519	f40f64fe-7e03-4b60-b97e-7ed2493d5051	2	2027	18620	tuition		2026-09-05 14:40:59.93762+00	2026-09-05 14:43:43.781168+00
83e31358-93bf-4d3e-9f8f-e6e7f7228011	f40f64fe-7e03-4b60-b97e-7ed2493d5051	3	2027	18620	tuition		2026-09-05 14:40:59.93762+00	2026-09-05 14:43:43.781168+00
05f7b6a5-00cb-4d33-82b7-ffd84f7b3f41	690aee73-19b3-4249-90b3-178fb230d179	5	2027	14250	tuition		2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00
b12e89fa-9a42-45a9-b31e-51806afacbeb	197ae36d-fefc-48eb-a2e3-0d9599186354	8	2026	23000	stationery		2026-09-30 10:38:45.486785+00	2026-11-19 15:01:17.848638+00
dee5887f-2ee4-410a-b63b-fb45f0eff280	690aee73-19b3-4249-90b3-178fb230d179	8	2026	20500	stationery		2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00
e1a11d2e-9af3-4b6d-a438-886607337728	c4356507-a24c-4476-8058-028f3be92f62	8	2026	19000	tuition		2026-10-03 15:21:02.685416+00	2026-10-03 15:21:02.685416+00
5f12e1fb-ad14-45f6-aef7-29b6f0190da9	c4356507-a24c-4476-8058-028f3be92f62	9	2026	19000	tuition		2026-09-05 15:48:10.575134+00	2026-10-03 15:21:02.685416+00
d320281a-f286-429c-be6b-9c3c10ba4527	7f975213-9adf-433d-bf98-abbebf3ce387	2	2027	5880	tuition		2026-09-16 11:04:35.806486+00	2026-10-03 15:24:31.08778+00
a7f780b6-ed81-4556-beaa-05bdc7be7ac7	9d7d79be-1083-4370-b139-df51584d53b9	1	2027	5880	tuition		2026-09-15 15:07:24.355182+00	2026-09-15 15:16:23.84933+00
c10ddbc7-5fd2-4803-a63d-a2fefd8dbbb7	9d7d79be-1083-4370-b139-df51584d53b9	2	2027	5880	tuition		2026-09-15 15:07:24.355182+00	2026-09-15 15:16:23.84933+00
80a69787-5f6c-4c7f-a355-2a81578197ec	9d7d79be-1083-4370-b139-df51584d53b9	3	2027	5880	tuition		2026-09-15 15:07:24.355182+00	2026-09-15 15:16:23.84933+00
8e02c860-0c4a-455d-9585-1d8000731ad7	9d7d79be-1083-4370-b139-df51584d53b9	4	2027	5880	tuition		2026-09-15 15:07:24.355182+00	2026-09-15 15:16:23.84933+00
e5fb7ea0-58a4-496b-a211-8fdde93724cd	9d7d79be-1083-4370-b139-df51584d53b9	5	2027	5880	tuition		2026-09-15 15:07:24.355182+00	2026-09-15 15:16:23.84933+00
5deacee2-7c2e-4b56-8a60-eaa2bd170e9e	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	3	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 09:07:22.331808+00
f39c1d38-cb12-4693-a43f-6f32ab7d1595	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	4	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 09:07:22.331808+00
01347982-482e-4935-8582-7e7d21b29d52	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	5	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 09:07:22.331808+00
ca25fd7b-1433-4263-a279-b188fc01a923	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	8	2026	14350	stationery		2026-09-05 15:28:42.658365+00	2026-10-01 09:07:22.331808+00
689357d1-71cd-4edc-9a78-98e267c6229e	7c90052b-1a44-4e33-a39f-8d19eba7ab76	8	2026	15000	tuition		2026-10-01 14:59:22.913827+00	2026-10-01 14:59:22.913827+00
c5d6d46d-57c6-4a29-8de2-2b48c77d9995	7c90052b-1a44-4e33-a39f-8d19eba7ab76	9	2026	15000	tuition		2026-10-01 14:59:16.102212+00	2026-10-01 14:59:22.913827+00
142b8fac-12d1-489d-ab82-f356c5dbd18e	7c90052b-1a44-4e33-a39f-8d19eba7ab76	10	2026	15000	tuition		2026-10-01 14:59:16.102212+00	2026-10-01 14:59:22.913827+00
dc4d968a-6991-4b72-9dfe-aebed7b5078e	7c90052b-1a44-4e33-a39f-8d19eba7ab76	11	2026	15000	tuition		2026-10-01 14:59:16.102212+00	2026-10-01 14:59:22.913827+00
e79a32c9-9e06-4614-bc29-26e30577e311	7c90052b-1a44-4e33-a39f-8d19eba7ab76	0	2027	15000	tuition		2026-10-01 14:59:16.102212+00	2026-10-01 14:59:22.913827+00
989efa46-48b3-486d-a33b-2037299aa898	7c90052b-1a44-4e33-a39f-8d19eba7ab76	1	2027	15000	tuition		2026-10-01 14:59:16.102212+00	2026-10-01 14:59:22.913827+00
4f7e4a84-2014-4874-ba34-53c50e7a3fd1	7c90052b-1a44-4e33-a39f-8d19eba7ab76	2	2027	15000	tuition		2026-10-01 14:59:16.102212+00	2026-10-01 14:59:22.913827+00
d62bf639-f2e0-4741-bcb3-e25bef19e827	7c90052b-1a44-4e33-a39f-8d19eba7ab76	3	2027	15000	tuition		2026-10-01 14:59:16.102212+00	2026-10-01 14:59:22.913827+00
b443a4b5-5339-47ce-b11f-52b08af95a6c	7c90052b-1a44-4e33-a39f-8d19eba7ab76	4	2027	15000	tuition		2026-10-01 14:59:16.102212+00	2026-10-01 14:59:22.913827+00
d5ba3108-b0c9-4e74-918f-37d4f4035a36	7c90052b-1a44-4e33-a39f-8d19eba7ab76	5	2027	15000	tuition		2026-10-01 14:59:16.102212+00	2026-10-01 14:59:22.913827+00
e10d2e22-b3df-45a9-8d01-579651c8a513	7c90052b-1a44-4e33-a39f-8d19eba7ab76	8	2026	20500	stationery		2026-10-01 14:59:16.102212+00	2026-10-01 14:59:22.913827+00
406c819a-c1dc-4659-9648-f5dacc804e9e	7f975213-9adf-433d-bf98-abbebf3ce387	3	2027	5880	tuition		2026-09-16 11:04:35.806486+00	2026-10-03 15:24:31.08778+00
32154d16-5f00-40dd-85c5-2e89fb8dc317	7f975213-9adf-433d-bf98-abbebf3ce387	4	2027	5880	tuition		2026-09-16 11:04:35.806486+00	2026-10-03 15:24:31.08778+00
7f48dd79-5e72-4050-83b6-48cc1d286476	7f975213-9adf-433d-bf98-abbebf3ce387	5	2027	5880	tuition		2026-09-16 11:07:08.714375+00	2026-10-03 15:24:31.08778+00
5774f812-4446-4efb-a22a-3533fc7d321d	7f975213-9adf-433d-bf98-abbebf3ce387	8	2026	14350	stationery		2026-09-16 11:04:35.806486+00	2026-10-03 15:24:31.08778+00
39eeff4e-7580-4112-bf7f-d2357e5ea7ba	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	11	2026	19500	tuition		2026-09-04 17:38:04.948579+00	2026-10-30 07:40:47.987503+00
6b736795-9419-40ad-aed0-6521bfe5d868	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	0	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-10-30 07:40:47.987503+00
f48805b2-e515-43a1-9977-b2686ea3ed2c	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	1	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-10-30 07:40:47.987503+00
8fa80527-cf0c-49d1-920f-c5f5d3832513	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	2	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-10-30 07:40:47.987503+00
de3deac6-b69a-45ab-961a-211f04538db1	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	3	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-10-30 07:40:47.987503+00
bfed4abe-75a7-4684-8a91-8659caabd819	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	4	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-10-30 07:40:47.987503+00
11566c8a-edd8-4632-a8c7-e703527cdc01	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	5	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-10-30 07:40:47.987503+00
f3bdc02c-590c-426f-a563-1b011b5bd836	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	8	2026	23000	stationery		2026-09-04 17:38:04.948579+00	2026-10-30 07:40:47.987503+00
66afe040-ef31-4400-9478-8d18c7be1d11	e081d721-9a20-4ca4-835a-f4cce87d0c02	8	2026	120000	tuition		2026-09-05 14:40:54.72916+00	2026-09-05 15:41:20.46017+00
7212b999-c29a-40ff-b1db-c0ac61249191	7f975213-9adf-433d-bf98-abbebf3ce387	8	2026	5880	tuition		2026-09-16 11:04:35.806486+00	2026-10-03 15:24:31.08778+00
ee651d3d-b88d-4764-adec-3c799ed913ca	7f975213-9adf-433d-bf98-abbebf3ce387	9	2026	5880	tuition		2026-09-16 11:04:35.806486+00	2026-10-03 15:24:31.08778+00
70f7d26d-0e79-49c6-b8eb-499cdee0af7b	690aee73-19b3-4249-90b3-178fb230d179	8	2026	14250	tuition		2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00
eac1440d-18dc-454d-89d0-2491fdd2cbdd	690aee73-19b3-4249-90b3-178fb230d179	9	2026	14250	tuition		2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00
3b070c77-bf8a-48f8-82d8-8bc8eac81e34	690aee73-19b3-4249-90b3-178fb230d179	10	2026	14250	tuition		2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00
b895573a-c293-4871-adb0-6a6db8cbaf5c	bde922ac-a850-452b-b665-13806341773b	8	2026	18620	tuition		2026-09-05 14:40:58.817391+00	2026-09-05 14:43:40.304967+00
fdf23c97-ea76-4ff7-a86f-9f8035e1cade	bde922ac-a850-452b-b665-13806341773b	9	2026	18620	tuition		2026-09-05 14:40:58.817391+00	2026-09-05 14:43:40.304967+00
7eecfbbe-947b-4098-9e71-b09db58d1026	bde922ac-a850-452b-b665-13806341773b	10	2026	18620	tuition		2026-09-05 14:40:58.817391+00	2026-09-05 14:43:40.304967+00
da930496-9d7f-48a8-91e2-e5d84df157ac	bde922ac-a850-452b-b665-13806341773b	11	2026	18620	tuition		2026-09-05 14:40:58.817391+00	2026-09-05 14:43:40.304967+00
99595108-a78e-4bd1-838c-155190791c99	bde922ac-a850-452b-b665-13806341773b	0	2027	18620	tuition		2026-09-05 14:40:58.817391+00	2026-09-05 14:43:40.304967+00
ae174c25-95a6-4e69-8fbb-550a0f185ba2	bde922ac-a850-452b-b665-13806341773b	1	2027	18620	tuition		2026-09-05 14:40:58.817391+00	2026-09-05 14:43:40.304967+00
e42e9c49-3a18-47e7-957f-cfce447f0386	bde922ac-a850-452b-b665-13806341773b	2	2027	18620	tuition		2026-09-05 14:40:58.817391+00	2026-09-05 14:43:40.304967+00
c064e488-9c58-465d-8286-af452f376908	bde922ac-a850-452b-b665-13806341773b	3	2027	18620	tuition		2026-09-05 14:40:58.817391+00	2026-09-05 14:43:40.304967+00
a4eabd57-87f3-4592-8c56-9eb75da086cd	bde922ac-a850-452b-b665-13806341773b	4	2027	18620	tuition		2026-09-05 14:40:58.817391+00	2026-09-05 14:43:40.304967+00
ffbaa7e8-94f8-49da-ac08-3ba919787606	bde922ac-a850-452b-b665-13806341773b	5	2027	18620	tuition		2026-09-05 14:40:58.817391+00	2026-09-05 14:43:40.304967+00
2ad74adc-fa5e-4ecc-9531-3cd9cb5bcf1b	bde922ac-a850-452b-b665-13806341773b	8	2026	20500	stationery		2026-09-05 14:40:58.817391+00	2026-09-05 14:43:40.304967+00
9287b3b8-5602-4113-ac13-2f87e0a04878	cf696750-c053-406f-8dcd-bd7e32597a5c	8	2026	5880	tuition		2026-09-05 14:41:03.433554+00	2026-09-05 14:43:42.672672+00
feb5ab51-828f-4c0d-b963-61058b333fbd	cf696750-c053-406f-8dcd-bd7e32597a5c	9	2026	5880	tuition		2026-09-05 14:41:03.433554+00	2026-09-05 14:43:42.672672+00
6885fe64-f00d-4873-a1bb-0ccb2481012f	cf696750-c053-406f-8dcd-bd7e32597a5c	10	2026	5880	tuition		2026-09-05 14:41:03.433554+00	2026-09-05 14:43:42.672672+00
792b53f0-4c24-469e-bf3a-7270872eb6cd	cf696750-c053-406f-8dcd-bd7e32597a5c	11	2026	5880	tuition		2026-09-05 14:41:03.433554+00	2026-09-05 14:43:42.672672+00
391dc649-6141-43a8-bcd1-586cfd7420cc	cf696750-c053-406f-8dcd-bd7e32597a5c	0	2027	5880	tuition		2026-09-05 14:41:03.433554+00	2026-09-05 14:43:42.672672+00
b7154300-d103-48e8-b443-663e2469ba9c	cf696750-c053-406f-8dcd-bd7e32597a5c	1	2027	5880	tuition		2026-09-05 14:41:03.433554+00	2026-09-05 14:43:42.672672+00
64040bf5-f399-4cae-b7c4-cbb911f9fe30	cf696750-c053-406f-8dcd-bd7e32597a5c	2	2027	5880	tuition		2026-09-05 14:41:03.433554+00	2026-09-05 14:43:42.672672+00
d6134b02-f2e5-417a-9639-0cd070643c47	cf696750-c053-406f-8dcd-bd7e32597a5c	3	2027	5880	tuition		2026-09-05 14:41:03.433554+00	2026-09-05 14:43:42.672672+00
c0136f72-3872-4a39-8fe8-0ad783a72a7b	cf696750-c053-406f-8dcd-bd7e32597a5c	4	2027	5880	tuition		2026-09-05 14:41:03.433554+00	2026-09-05 14:43:42.672672+00
68600ebd-15d4-4d4e-8f9f-80bc1e62fa86	cf696750-c053-406f-8dcd-bd7e32597a5c	5	2027	5880	tuition		2026-09-05 14:41:03.433554+00	2026-09-05 14:43:42.672672+00
9d1a45b1-b21b-40c5-849c-68bd9fd6c013	cf696750-c053-406f-8dcd-bd7e32597a5c	8	2026	14350	stationery		2026-09-05 14:41:03.433554+00	2026-09-05 14:43:42.672672+00
8765cb2f-3803-4c75-ab86-f48825fa99e3	f40f64fe-7e03-4b60-b97e-7ed2493d5051	4	2027	18620	tuition		2026-09-05 14:40:59.93762+00	2026-09-05 14:43:43.781168+00
30a4b179-d610-4430-aa0d-e6f2afe855fc	f40f64fe-7e03-4b60-b97e-7ed2493d5051	5	2027	18620	tuition		2026-09-05 14:40:59.93762+00	2026-09-05 14:43:43.781168+00
0e461e97-2a5c-4c6e-b1ec-7bd20301c3a7	f40f64fe-7e03-4b60-b97e-7ed2493d5051	8	2026	20500	stationery		2026-09-05 14:40:59.93762+00	2026-09-05 14:43:43.781168+00
9b86a761-b585-438a-a3d3-e45b0ad14715	8386b698-7fde-4f9b-91e5-f02329fb5b6f	8	2026	5880	tuition		2026-09-05 14:41:01.067785+00	2026-09-05 14:43:45.732601+00
1da279ce-7f84-4254-b3b1-5286eca3db29	8386b698-7fde-4f9b-91e5-f02329fb5b6f	9	2026	5880	tuition		2026-09-05 14:41:01.067785+00	2026-09-05 14:43:45.732601+00
e2f9e660-ac42-4e37-a4a5-c33fe2962998	8386b698-7fde-4f9b-91e5-f02329fb5b6f	10	2026	5880	tuition		2026-09-05 14:41:01.067785+00	2026-09-05 14:43:45.732601+00
291f4e6c-6be5-4789-928a-07126e34c62b	8386b698-7fde-4f9b-91e5-f02329fb5b6f	11	2026	5880	tuition		2026-09-05 14:41:01.067785+00	2026-09-05 14:43:45.732601+00
50965ea7-dfca-4bda-a7f1-4a001f6f7cbc	8386b698-7fde-4f9b-91e5-f02329fb5b6f	0	2027	5880	tuition		2026-09-05 14:41:01.067785+00	2026-09-05 14:43:45.732601+00
23ec18c9-0362-47b7-aa81-3d5ed1981af1	8386b698-7fde-4f9b-91e5-f02329fb5b6f	1	2027	5880	tuition		2026-09-05 14:41:01.067785+00	2026-09-05 14:43:45.732601+00
71c09011-fca3-47fb-a14d-a03d70d585d6	8386b698-7fde-4f9b-91e5-f02329fb5b6f	2	2027	5880	tuition		2026-09-05 14:41:01.067785+00	2026-09-05 14:43:45.732601+00
8b56dc87-c180-4b1f-bcec-a085b92927cc	8386b698-7fde-4f9b-91e5-f02329fb5b6f	3	2027	5880	tuition		2026-09-05 14:41:01.067785+00	2026-09-05 14:43:45.732601+00
ec2321cb-bb59-4ad8-b6fd-87964abbc225	8386b698-7fde-4f9b-91e5-f02329fb5b6f	4	2027	5880	tuition		2026-09-05 14:41:01.067785+00	2026-09-05 14:43:45.732601+00
7dd3049b-e75d-426e-8d81-1ba34bc97328	8386b698-7fde-4f9b-91e5-f02329fb5b6f	5	2027	5880	tuition		2026-09-05 14:41:01.067785+00	2026-09-05 14:43:45.732601+00
6bc6b220-1a75-41d7-bdef-962cde04c4fd	5e2d8a32-c689-45dd-96ac-9a69c388ef46	8	2026	20500	stationery		2026-09-05 14:43:44.815331+00	2026-09-05 14:49:56.421659+00
b62de39f-56a9-4cfe-9890-a20a22dee7bf	e081d721-9a20-4ca4-835a-f4cce87d0c02	9	2026	13000	tuition		2026-09-05 14:40:54.72916+00	2026-09-05 15:59:53.651061+00
ecc46b2c-dc2e-4ba9-adff-5dbfe70c5aa4	e081d721-9a20-4ca4-835a-f4cce87d0c02	10	2026	0	tuition		2026-09-05 14:40:54.72916+00	2026-09-05 15:59:53.651061+00
5731b9d6-9c82-489d-982d-de55fe88e6d6	e081d721-9a20-4ca4-835a-f4cce87d0c02	11	2026	0	tuition		2026-09-05 14:40:54.72916+00	2026-09-05 15:59:53.651061+00
bfb1109f-a4c5-42d4-b327-d139c1fae37d	e081d721-9a20-4ca4-835a-f4cce87d0c02	0	2027	0	tuition		2026-09-05 14:40:54.72916+00	2026-09-05 15:59:53.651061+00
4fd19d9f-513a-4950-a10b-22dac9047e00	e081d721-9a20-4ca4-835a-f4cce87d0c02	1	2027	0	tuition		2026-09-05 14:40:54.72916+00	2026-09-05 15:59:53.651061+00
72d6d4d7-2784-45a7-9444-388816e5a88b	e081d721-9a20-4ca4-835a-f4cce87d0c02	2	2027	0	tuition		2026-09-05 14:40:54.72916+00	2026-09-05 15:59:53.651061+00
f2af192f-b2c0-4651-9c3f-2b73559642c6	e081d721-9a20-4ca4-835a-f4cce87d0c02	3	2027	0	tuition		2026-09-05 14:40:54.72916+00	2026-09-05 15:59:53.651061+00
70b40490-553a-42d0-b237-d3c7427a6372	e081d721-9a20-4ca4-835a-f4cce87d0c02	4	2027	0	tuition		2026-09-05 14:40:54.72916+00	2026-09-05 15:59:53.651061+00
39bd6c47-4d93-4bd5-92cd-c390b7a8c876	690aee73-19b3-4249-90b3-178fb230d179	11	2026	14250	tuition		2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00
57b5845e-2bdc-426f-a459-8c528cca525b	690aee73-19b3-4249-90b3-178fb230d179	0	2027	14250	tuition		2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00
df6b75df-18c6-4bfe-8df7-6e98e725cc76	cce1587f-e4f2-46c7-830b-d96adcd23564	8	2026	18620	tuition		2026-09-05 14:40:56.759159+00	2026-10-02 10:03:27.191311+00
66dd1e8f-7ae1-40a0-b2ce-978ebd0b1d6d	cce1587f-e4f2-46c7-830b-d96adcd23564	9	2026	18620	tuition		2026-09-05 14:40:56.759159+00	2026-10-02 10:03:27.191311+00
e44494b7-c442-4367-a6f2-e958d6668944	cce1587f-e4f2-46c7-830b-d96adcd23564	10	2026	18620	tuition		2026-09-05 14:40:56.759159+00	2026-10-02 10:03:27.191311+00
7f2a441f-d11f-4fa1-bbbc-f4f3b7f8b085	cce1587f-e4f2-46c7-830b-d96adcd23564	11	2026	18620	tuition		2026-09-05 14:40:56.759159+00	2026-10-02 10:03:27.191311+00
f547c0e2-b7d3-40f9-b895-993a06230082	cce1587f-e4f2-46c7-830b-d96adcd23564	0	2027	18620	tuition		2026-09-05 14:40:56.759159+00	2026-10-02 10:03:27.191311+00
5ba5ba67-1b1f-4c02-85c9-d0fae38ea5b7	cce1587f-e4f2-46c7-830b-d96adcd23564	1	2027	18620	tuition		2026-09-05 14:40:56.759159+00	2026-10-02 10:03:27.191311+00
58d08891-c83d-40fd-b47a-d8220cff7a54	cce1587f-e4f2-46c7-830b-d96adcd23564	2	2027	18620	tuition		2026-09-05 14:40:56.759159+00	2026-10-02 10:03:27.191311+00
a688c67e-7b7d-45d9-8f34-5a6d20f52aff	cce1587f-e4f2-46c7-830b-d96adcd23564	3	2027	18620	tuition		2026-09-05 14:40:56.759159+00	2026-10-02 10:03:27.191311+00
cf8992ec-855c-441d-8aa0-ed4121363144	cce1587f-e4f2-46c7-830b-d96adcd23564	4	2027	18620	tuition		2026-09-05 14:40:56.759159+00	2026-10-02 10:03:27.191311+00
84b805f1-51e5-4814-ba37-35a77a5e540c	cce1587f-e4f2-46c7-830b-d96adcd23564	5	2027	18620	tuition		2026-09-05 14:40:56.759159+00	2026-10-02 10:03:27.191311+00
c1c0cf81-1239-4514-8146-10db160b1272	690aee73-19b3-4249-90b3-178fb230d179	1	2027	14250	tuition		2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00
ccedbcca-1b29-4e6a-99de-09c8a1f0d3ff	690aee73-19b3-4249-90b3-178fb230d179	2	2027	14250	tuition		2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00
b7bb2870-3abe-4fff-8864-b12f0cdb36b5	690aee73-19b3-4249-90b3-178fb230d179	3	2027	14250	tuition		2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00
470d6e04-a3b6-4a7d-9cc3-d8c9f391fb85	690aee73-19b3-4249-90b3-178fb230d179	4	2027	14250	tuition		2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00
b2791487-ffe1-4241-846a-3b71bc128f9b	8386b698-7fde-4f9b-91e5-f02329fb5b6f	8	2026	14350	stationery		2026-09-05 14:41:01.067785+00	2026-09-05 14:43:45.732601+00
335372f2-c657-4cb0-9d04-b08712fb57c1	6ce6682d-c330-47fc-a025-20a8a224e578	9	2026	13334	tuition		2026-09-05 14:43:51.358915+00	2026-09-05 14:43:51.358915+00
83be9ade-36f7-443a-a0ff-6ae7ca7323a0	6ce6682d-c330-47fc-a025-20a8a224e578	10	2026	13334	tuition		2026-09-05 14:43:51.358915+00	2026-09-05 14:43:51.358915+00
6404264f-d085-43e4-915f-10dacf08ec4d	6ce6682d-c330-47fc-a025-20a8a224e578	11	2026	13334	tuition		2026-09-05 14:43:51.358915+00	2026-09-05 14:43:51.358915+00
b92ef9d2-4512-49ac-8565-b6d7d54fa733	6ce6682d-c330-47fc-a025-20a8a224e578	0	2027	13333	tuition		2026-09-05 14:43:51.358915+00	2026-09-05 14:43:51.358915+00
8d9c447e-81ad-42b6-b249-57c839792fff	6ce6682d-c330-47fc-a025-20a8a224e578	1	2027	13333	tuition		2026-09-05 14:43:51.358915+00	2026-09-05 14:43:51.358915+00
31aafd26-9c30-4815-aec7-3def15bc9029	6ce6682d-c330-47fc-a025-20a8a224e578	2	2027	13333	tuition		2026-09-05 14:43:51.358915+00	2026-09-05 14:43:51.358915+00
0abe6373-20ba-46ae-9309-241487de5102	6ce6682d-c330-47fc-a025-20a8a224e578	3	2027	13333	tuition		2026-09-05 14:43:51.358915+00	2026-09-05 14:43:51.358915+00
8faf31cb-4513-467c-8fd2-1f66791a3566	6ce6682d-c330-47fc-a025-20a8a224e578	4	2027	13333	tuition		2026-09-05 14:43:51.358915+00	2026-09-05 14:43:51.358915+00
e898daba-390a-4890-bd8b-5d3a020e4bd1	6ce6682d-c330-47fc-a025-20a8a224e578	5	2027	13333	tuition		2026-09-05 14:43:51.358915+00	2026-09-05 14:43:51.358915+00
745750bc-3e3e-4d7b-b088-de6cab424572	e081d721-9a20-4ca4-835a-f4cce87d0c02	5	2027	0	tuition		2026-09-05 14:40:54.72916+00	2026-09-05 15:59:53.651061+00
8d362149-07b9-4bde-8053-08767ae3bd07	55f118bb-377c-4f03-b63a-ec93d93165fd	1	2027	9480	tuition		2026-09-05 15:28:42.658365+00	2026-09-07 08:22:45.866921+00
b841ff15-0c47-494a-b25a-90d16816ff6d	55f118bb-377c-4f03-b63a-ec93d93165fd	2	2027	4980	tuition		2026-09-05 15:28:42.658365+00	2026-09-07 08:22:45.866921+00
a2246e28-38d9-4636-9762-14f0c7181178	55f118bb-377c-4f03-b63a-ec93d93165fd	3	2027	4980	tuition		2026-09-05 15:28:42.658365+00	2026-09-07 08:22:45.866921+00
fc2dc52d-18c8-45d2-b00e-3a7537c5ac50	f3d10499-2d4e-46f7-9861-8ef76f9c2c04	9	2026	22223	tuition		2026-09-05 14:48:53.248243+00	2026-09-05 14:48:54.375721+00
1dce9fbe-d378-4fea-a7e2-0e259dcbe515	f3d10499-2d4e-46f7-9861-8ef76f9c2c04	10	2026	22223	tuition		2026-09-05 14:48:53.248243+00	2026-09-05 14:48:54.375721+00
e7ddce71-6ce8-49f5-9930-f4fd1d7e01cf	f3d10499-2d4e-46f7-9861-8ef76f9c2c04	11	2026	22222	tuition		2026-09-05 14:48:53.248243+00	2026-09-05 14:48:54.375721+00
f6bd685b-cc48-4f4a-a8d9-cd2d52089db6	f3d10499-2d4e-46f7-9861-8ef76f9c2c04	0	2027	22222	tuition		2026-09-05 14:48:53.248243+00	2026-09-05 14:48:54.375721+00
1249e121-8c2e-491d-838f-85135fa22266	f3d10499-2d4e-46f7-9861-8ef76f9c2c04	1	2027	22222	tuition		2026-09-05 14:48:53.248243+00	2026-09-05 14:48:54.375721+00
675bb5f1-0a03-40a5-b949-a47b9a54a4a6	f3d10499-2d4e-46f7-9861-8ef76f9c2c04	2	2027	22222	tuition		2026-09-05 14:48:53.248243+00	2026-09-05 14:48:54.375721+00
95f9f41c-21a8-498c-9110-00d6e89ce0e3	f3d10499-2d4e-46f7-9861-8ef76f9c2c04	3	2027	22222	tuition		2026-09-05 14:48:53.248243+00	2026-09-05 14:48:54.375721+00
1a2ef64a-3823-4b59-baa7-d38bc109dd86	f3d10499-2d4e-46f7-9861-8ef76f9c2c04	4	2027	22222	tuition		2026-09-05 14:48:53.248243+00	2026-09-05 14:48:54.375721+00
a6a1379c-74d2-4938-85cd-16e6c7330621	f3d10499-2d4e-46f7-9861-8ef76f9c2c04	5	2027	22222	tuition		2026-09-05 14:48:53.248243+00	2026-09-05 14:48:54.375721+00
97805f94-b301-4eb0-ad2f-f9a8b295d773	5e2d8a32-c689-45dd-96ac-9a69c388ef46	8	2026	16000	tuition		2026-09-05 14:49:56.421659+00	2026-09-05 14:49:56.421659+00
fc0cb33a-740b-4a1d-8431-9a76f279bedc	5e2d8a32-c689-45dd-96ac-9a69c388ef46	9	2026	16000	tuition		2026-09-05 14:49:56.421659+00	2026-09-05 14:49:56.421659+00
7c51bfbf-4502-4279-8a2c-345df21962f4	5e2d8a32-c689-45dd-96ac-9a69c388ef46	10	2026	16000	tuition		2026-09-05 14:49:56.421659+00	2026-09-05 14:49:56.421659+00
0c4f3228-eba5-4a4f-a9c9-5dc4654f5301	5e2d8a32-c689-45dd-96ac-9a69c388ef46	11	2026	16000	tuition		2026-09-05 14:49:56.421659+00	2026-09-05 14:49:56.421659+00
8e59edb6-b4e1-43fa-9974-8a59d1b37bf0	5e2d8a32-c689-45dd-96ac-9a69c388ef46	0	2027	16000	tuition		2026-09-05 14:49:56.421659+00	2026-09-05 14:49:56.421659+00
4551bf9f-8a3b-4eeb-80e6-78da9b495c03	5e2d8a32-c689-45dd-96ac-9a69c388ef46	1	2027	16000	tuition		2026-09-05 14:49:56.421659+00	2026-09-05 14:49:56.421659+00
f454cdda-93f1-41f4-ad08-23d536ee9d73	5e2d8a32-c689-45dd-96ac-9a69c388ef46	2	2027	16000	tuition		2026-09-05 14:49:56.421659+00	2026-09-05 14:49:56.421659+00
26fdef25-c9e5-4ce0-a0fc-93cdb2e48407	5e2d8a32-c689-45dd-96ac-9a69c388ef46	3	2027	16000	tuition		2026-09-05 14:49:56.421659+00	2026-09-05 14:49:56.421659+00
f78b1cfc-ee64-4f3f-ac81-bca919c6a205	5e2d8a32-c689-45dd-96ac-9a69c388ef46	4	2027	16000	tuition		2026-09-05 14:49:56.421659+00	2026-09-05 14:49:56.421659+00
64d63b31-a8db-4047-be8c-a2fec53f8bb6	5e2d8a32-c689-45dd-96ac-9a69c388ef46	5	2027	16000	tuition		2026-09-05 14:49:56.421659+00	2026-09-05 14:49:56.421659+00
ed11628c-75c8-4168-b7d0-4ac8be437a6d	e081d721-9a20-4ca4-835a-f4cce87d0c02	8	2026	20500	stationery		2026-09-05 14:40:54.72916+00	2026-09-05 14:50:57.263786+00
8c9aaaaa-a79f-4511-a33a-234abc8dea32	f7124766-a3c0-4cb4-9832-52cd0dd4f661	8	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
79e81ecb-d152-4c9a-b4d5-21b6ba279eba	f7124766-a3c0-4cb4-9832-52cd0dd4f661	9	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
a1401771-dcc3-4252-8b9e-1666de9e2001	f7124766-a3c0-4cb4-9832-52cd0dd4f661	10	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
4e2b84ae-c092-4dab-a3df-f15382054f37	f7124766-a3c0-4cb4-9832-52cd0dd4f661	11	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
1c9c6efc-c891-4b44-b246-d6cea8d4b797	f7124766-a3c0-4cb4-9832-52cd0dd4f661	0	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
74af1a87-1ce2-4671-a1e1-92bf7b66b813	f7124766-a3c0-4cb4-9832-52cd0dd4f661	1	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
37d99a58-2560-4b08-af0c-66947d35e0b5	f7124766-a3c0-4cb4-9832-52cd0dd4f661	2	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
e1912801-33d0-4303-8ec5-ace9f6d40c36	f7124766-a3c0-4cb4-9832-52cd0dd4f661	3	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
e567b275-88bc-4822-a61a-5f10ed4b7d9e	f7124766-a3c0-4cb4-9832-52cd0dd4f661	4	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
26ee0dda-71d4-487c-99e7-6376129be50a	f7124766-a3c0-4cb4-9832-52cd0dd4f661	5	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
90367f31-16d4-4360-9838-5009224248d2	f7124766-a3c0-4cb4-9832-52cd0dd4f661	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
2a5c91ff-888c-4147-bec8-49415725e16c	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	8	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
61f3990a-91c8-4273-bd34-0c5f4a73a9e4	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	9	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
4d9ebcce-fb5c-44da-9906-dfec4d0db765	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	10	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
caa0f8a9-bf40-4aaa-a0d7-f5dbb70c11fd	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	11	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
88a982e6-9ada-4053-8488-2632b640d467	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	0	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
9f68ffc8-8069-4cab-815f-b203eb7acdd5	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	1	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
fa8cc342-4086-4d69-b519-4e33446e3122	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	2	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
12073937-e325-49bb-b1c9-aed948dc2ce7	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	3	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
eb9ed826-d627-456c-9a8c-9fa3b960f50a	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	4	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
a2d61a82-69d9-4b43-835d-414e0adeaaae	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	5	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
32a0b134-d278-4e7b-9456-9cedb01a0356	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
eefe5656-76cc-4c12-bbb5-6b8b4ef17e89	55f118bb-377c-4f03-b63a-ec93d93165fd	8	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
353cffae-e23a-4e3e-b85b-3ef439273082	55f118bb-377c-4f03-b63a-ec93d93165fd	9	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
afdfad1d-8cc0-41e2-ab78-620e01b757f7	55f118bb-377c-4f03-b63a-ec93d93165fd	10	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
7d8d804b-c2a8-4b9c-9856-d62a9aa37590	55f118bb-377c-4f03-b63a-ec93d93165fd	11	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
1ca1d683-f7ae-4b40-bc26-ddfbea02af2d	55f118bb-377c-4f03-b63a-ec93d93165fd	0	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
5563ac04-40e9-4ddb-83db-fa8ae9b66493	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	8	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 09:07:22.331808+00
d8e264ce-2c70-4190-884f-487dacad596a	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	9	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 09:07:22.331808+00
b22640b9-2cf2-499a-9070-f0687600933f	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	10	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 09:07:22.331808+00
5d6779ea-3e9c-466a-bebb-dc32d4a3bfc2	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	11	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 09:07:22.331808+00
6c1a1fc4-20bf-4032-9712-e141b46f84be	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	0	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 09:07:22.331808+00
6d557e0f-2d64-492d-b7d4-b8176e6c28a6	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	1	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 09:07:22.331808+00
2429cc15-a5d7-411a-8851-567e48444a9e	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	2	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 09:07:22.331808+00
360e89d9-aa15-407f-929d-8a16a71d42c8	7f975213-9adf-433d-bf98-abbebf3ce387	10	2026	5880	tuition		2026-09-16 11:04:35.806486+00	2026-10-03 15:24:31.08778+00
30edc022-5679-4378-95f4-f70ccee4858c	55f118bb-377c-4f03-b63a-ec93d93165fd	8	2026	14350	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
4745250f-6eb2-4f76-84ec-941c8e0f44ce	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	8	2026	14350	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
05612910-33ef-450f-93d2-c0932e6c336b	92160e35-cd9c-4dee-baef-5ab728f035bf	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
9783c01c-82bc-4c09-93f4-9bbb1c827be2	16f83d50-1deb-4f6a-b995-31d14cafcf20	8	2026	21000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
ca60d7d0-f774-441e-922f-a5440d6d3aa1	16f83d50-1deb-4f6a-b995-31d14cafcf20	9	2026	21000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
8c076735-0e5e-4bdb-97a7-114078219d02	16f83d50-1deb-4f6a-b995-31d14cafcf20	10	2026	21000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
cdfa78fc-df99-4a85-a033-8101e71a76ef	16f83d50-1deb-4f6a-b995-31d14cafcf20	11	2026	21000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
f105d8b6-f7f8-4a64-9f02-55a0366efdb3	16f83d50-1deb-4f6a-b995-31d14cafcf20	0	2027	21000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
03f6b9c4-34c5-43b2-8437-dd33425611f9	16f83d50-1deb-4f6a-b995-31d14cafcf20	1	2027	21000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
96327406-8dbb-4644-8bc7-fbfec245f6b4	16f83d50-1deb-4f6a-b995-31d14cafcf20	2	2027	21000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
b29d301e-ab58-4609-9b35-fd9be7f80284	16f83d50-1deb-4f6a-b995-31d14cafcf20	3	2027	21000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
91ad397c-22f8-4e50-a8a0-da21b9075c3f	16f83d50-1deb-4f6a-b995-31d14cafcf20	4	2027	21000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
45a44242-9ce8-4c71-bfd9-60e79083c66d	16f83d50-1deb-4f6a-b995-31d14cafcf20	5	2027	21000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
faa81ceb-bc2a-4c1a-a807-0fcb45a956cc	16f83d50-1deb-4f6a-b995-31d14cafcf20	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
9e213fb5-e421-4eef-bb50-759c9cb3188b	78a7918a-99b8-4960-bff0-90077d5d9bd7	8	2026	17640	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
db20790f-0374-46f2-bafe-467e0d683ab3	78a7918a-99b8-4960-bff0-90077d5d9bd7	9	2026	17640	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
ca562797-0589-43f5-b182-242c24918346	78a7918a-99b8-4960-bff0-90077d5d9bd7	10	2026	17640	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
49bd6fa1-495d-408c-8ab6-5875b7edb8bd	78a7918a-99b8-4960-bff0-90077d5d9bd7	11	2026	17640	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
b5e1646f-a0e8-4771-9f78-09fb0b1139ac	78a7918a-99b8-4960-bff0-90077d5d9bd7	0	2027	17640	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
90e68172-2fe6-4163-ae38-9d1f33416062	78a7918a-99b8-4960-bff0-90077d5d9bd7	1	2027	17640	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
0779273e-591e-40a5-8964-156dfc371288	78a7918a-99b8-4960-bff0-90077d5d9bd7	2	2027	17640	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
e524f528-1e46-4004-af5a-506bf5d179ec	78a7918a-99b8-4960-bff0-90077d5d9bd7	3	2027	17640	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
282ac7f1-aefc-42f0-8b1d-e7617ea0df5c	78a7918a-99b8-4960-bff0-90077d5d9bd7	4	2027	17640	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
0675b009-c373-46d9-8a0f-0e4735920853	78a7918a-99b8-4960-bff0-90077d5d9bd7	5	2027	17640	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
8a64a35d-9f66-40db-aa0e-77015901868d	78a7918a-99b8-4960-bff0-90077d5d9bd7	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
d084d6b5-1e67-42f2-a7f6-2f913a0f4df5	babf0588-52fd-477d-8aab-9b82d08f29f4	8	2026	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
a8491e61-6c87-46d6-bc5c-61157a508e37	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	9	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:27:31.7558+00
4544d1e1-9bb4-4201-8633-64340eaa1c99	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	10	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:27:31.7558+00
011735a3-9bbb-4183-8074-842f2fcd34b3	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	11	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:27:31.7558+00
09c741db-01df-490d-8fe7-1e38a3df2c84	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	0	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:27:31.7558+00
cac208c5-6e95-4f7e-8326-9e436d33eff4	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	1	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:27:31.7558+00
68bb0304-c267-44ef-a02a-9799f1b81fcd	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	2	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:27:31.7558+00
ef7af522-f8d0-4041-a303-e49d054e5c80	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	3	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:27:31.7558+00
d3ce9924-23bf-4dbc-9d5c-b52ebd8cfb67	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	4	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:27:31.7558+00
0d465655-5094-4174-b50e-af0a6f222a36	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	5	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:27:31.7558+00
6b316f18-0802-4220-86fe-eebd735e7356	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	9	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-10-06 14:27:31.7558+00
b653d2d4-29b5-4088-b335-b6a2e61774f9	92160e35-cd9c-4dee-baef-5ab728f035bf	8	2026	31175	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:42:36.094622+00
b7704c6b-05ba-424b-8a67-452240a3c8b6	92160e35-cd9c-4dee-baef-5ab728f035bf	9	2026	17225	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:42:36.094622+00
5d7bf44b-73cd-487d-a6e1-967924646a50	92160e35-cd9c-4dee-baef-5ab728f035bf	10	2026	17225	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:42:36.094622+00
74d702e7-45cd-4936-8c95-982af21c4395	92160e35-cd9c-4dee-baef-5ab728f035bf	11	2026	17225	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:42:36.094622+00
401e3cf6-9422-4d2f-925b-8b8878ce78a9	92160e35-cd9c-4dee-baef-5ab728f035bf	0	2027	17225	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:42:36.094622+00
249333d0-95f9-4418-add3-6146730e0598	92160e35-cd9c-4dee-baef-5ab728f035bf	1	2027	17225	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:42:36.094622+00
fff3337d-4ede-4ff2-ad1a-33ceb14544ab	92160e35-cd9c-4dee-baef-5ab728f035bf	2	2027	17225	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:42:36.094622+00
de24f25d-74f3-4eff-966a-36a92c8f0c03	92160e35-cd9c-4dee-baef-5ab728f035bf	3	2027	17225	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:42:36.094622+00
ac86a0bc-f7b2-4b0c-8f4d-9748c19afd5b	92160e35-cd9c-4dee-baef-5ab728f035bf	4	2027	17225	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:42:36.094622+00
94e060dd-a52a-449f-928b-950aeb5780bb	55f118bb-377c-4f03-b63a-ec93d93165fd	4	2027	4980	tuition		2026-09-05 15:28:42.658365+00	2026-09-07 08:22:45.866921+00
4168261b-78c1-4d35-b187-e3886c156d0e	55f118bb-377c-4f03-b63a-ec93d93165fd	5	2027	4980	tuition		2026-09-05 15:28:42.658365+00	2026-09-07 08:22:45.866921+00
689f0477-0cab-4c68-af1d-f7205079c2a4	47578f5f-4362-4af4-b445-92c18c416a5c	8	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-30 15:03:30.273536+00
ce2159b5-c945-428e-806b-10f13ed2dd25	47578f5f-4362-4af4-b445-92c18c416a5c	9	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-30 15:03:30.273536+00
aadac3dc-bea3-4994-a5f3-8b7f09fae73a	47578f5f-4362-4af4-b445-92c18c416a5c	10	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-30 15:03:30.273536+00
c692aeee-78b5-4f73-89f0-d10f37eb5693	47578f5f-4362-4af4-b445-92c18c416a5c	11	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-30 15:03:30.273536+00
352072c4-2dec-4aa4-a373-04350fddd791	47578f5f-4362-4af4-b445-92c18c416a5c	0	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-30 15:03:30.273536+00
4bea9c06-a18a-4e32-a6a1-eb6a911028ee	47578f5f-4362-4af4-b445-92c18c416a5c	1	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-30 15:03:30.273536+00
d794066d-3169-44b6-bb99-fe982081a322	47578f5f-4362-4af4-b445-92c18c416a5c	2	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-30 15:03:30.273536+00
b422807a-70f0-45f5-9d72-8136365f6a44	47578f5f-4362-4af4-b445-92c18c416a5c	3	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-30 15:03:30.273536+00
258f302d-88fc-4e9c-9c84-d63723ba77a5	77054410-bff0-4d0c-af21-dab690de16b4	8	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00
5b9b1170-b9ce-4cf5-aa16-663a4f8680a4	77054410-bff0-4d0c-af21-dab690de16b4	9	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00
d0a900ca-d537-4d47-becf-23833c3800f6	77054410-bff0-4d0c-af21-dab690de16b4	10	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00
f1c5caef-d9cf-43f0-ae0c-8a3c3fda8023	77054410-bff0-4d0c-af21-dab690de16b4	11	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00
ef20587a-bdcd-4d5a-96d6-7d3a19edca5e	77054410-bff0-4d0c-af21-dab690de16b4	0	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00
30cec0c2-a55c-452e-88d6-66cbf93ac61e	77054410-bff0-4d0c-af21-dab690de16b4	1	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00
5125c75d-0f57-40fc-ad27-efcc58e32680	77054410-bff0-4d0c-af21-dab690de16b4	2	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00
04e76faf-96da-43c3-b445-103cbba61173	77054410-bff0-4d0c-af21-dab690de16b4	3	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00
e0b10ffa-cae5-4057-9893-8a9e55d21525	77054410-bff0-4d0c-af21-dab690de16b4	4	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00
d6d504d7-f60f-4122-a9ea-747542107653	77054410-bff0-4d0c-af21-dab690de16b4	5	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00
62eb15ff-83d9-4753-adfd-c6e2cc747508	77054410-bff0-4d0c-af21-dab690de16b4	8	2026	14350	stationery		2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00
97a05d31-d11b-42da-9e90-322abe955b8c	babf0588-52fd-477d-8aab-9b82d08f29f4	9	2026	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
babda9cf-11b1-4431-b556-3650f16fd8f3	babf0588-52fd-477d-8aab-9b82d08f29f4	10	2026	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
3ca439a3-20d3-4353-9937-81a69efa6a2c	babf0588-52fd-477d-8aab-9b82d08f29f4	11	2026	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
c18d87f5-bdf3-4d64-9759-d20daa723d74	babf0588-52fd-477d-8aab-9b82d08f29f4	0	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
c65dc302-b852-482b-b984-0dedfd8e126f	babf0588-52fd-477d-8aab-9b82d08f29f4	1	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
5f0f0fad-2dc2-4d1a-98ae-a74db7635226	babf0588-52fd-477d-8aab-9b82d08f29f4	2	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
92c6d015-61c6-4c5f-8ca7-175318ff4693	babf0588-52fd-477d-8aab-9b82d08f29f4	3	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
e2d94e0a-c187-433e-80b2-d3612a8e6637	babf0588-52fd-477d-8aab-9b82d08f29f4	4	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
0a3bdd72-776d-4541-826c-de81cccbbc11	babf0588-52fd-477d-8aab-9b82d08f29f4	5	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
ee8155d7-df75-4886-9a12-f05caf181280	babf0588-52fd-477d-8aab-9b82d08f29f4	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
176322e9-69ca-4840-94b2-0fa5ccde9f26	41344c23-5f72-4ed1-8f56-53770eff4f45	8	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
aa946cb3-d055-44d0-8c5a-3aafdb5b2224	41344c23-5f72-4ed1-8f56-53770eff4f45	9	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
bd936c1d-937d-4141-aa97-a7ce9a6dc834	41344c23-5f72-4ed1-8f56-53770eff4f45	10	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
eb05c19d-8026-4b95-a8a3-918da041ed0c	41344c23-5f72-4ed1-8f56-53770eff4f45	11	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
cdbd3942-d057-4fd8-85cb-30962cead364	41344c23-5f72-4ed1-8f56-53770eff4f45	0	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
32a161cf-08cb-43e9-a7e2-a4cc189d8823	41344c23-5f72-4ed1-8f56-53770eff4f45	1	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
a5b683b4-3875-46ca-9bc4-419a59c2acc2	41344c23-5f72-4ed1-8f56-53770eff4f45	2	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
08a62583-6f1f-4347-86bd-3e0744d105ec	41344c23-5f72-4ed1-8f56-53770eff4f45	3	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
c78ea2a8-ced2-471a-b866-0771a62d525e	41344c23-5f72-4ed1-8f56-53770eff4f45	4	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
5acd6f6b-3c94-4640-935a-f25b3e0f9024	41344c23-5f72-4ed1-8f56-53770eff4f45	5	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
5f8b04cd-e446-47b0-82a6-e3725cd6b85a	41344c23-5f72-4ed1-8f56-53770eff4f45	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
c7e83d28-42d7-4b22-9229-60c9541c27dc	902205cf-820f-46db-ac33-e3949d352771	8	2026	14700	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
ffd732e1-b56f-43ad-ab3f-fc27ed942c24	902205cf-820f-46db-ac33-e3949d352771	9	2026	14700	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
deefb9da-92d1-4605-8003-1b9036329720	902205cf-820f-46db-ac33-e3949d352771	10	2026	14700	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
be150e4d-e7ec-4b64-b22e-293006a99681	902205cf-820f-46db-ac33-e3949d352771	11	2026	14700	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
6887741c-e8da-45a7-ab7a-73cc70c947bd	902205cf-820f-46db-ac33-e3949d352771	0	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
5cd8abb4-d4ab-4d2f-8447-dc5cb9f5d2f3	902205cf-820f-46db-ac33-e3949d352771	1	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
add68dd4-c052-48e4-a6e0-d4177217a74d	902205cf-820f-46db-ac33-e3949d352771	2	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
40291a68-a8fc-4bb6-b5a0-419c813a603c	902205cf-820f-46db-ac33-e3949d352771	3	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
800749cd-2cb2-4ff4-a401-18269458354d	902205cf-820f-46db-ac33-e3949d352771	4	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
9cf28494-6cc6-4d88-8567-1d9e1d7b6fbc	902205cf-820f-46db-ac33-e3949d352771	5	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
566266ba-509b-4b5f-8e6e-a202fceecadd	902205cf-820f-46db-ac33-e3949d352771	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
211be7c9-53b5-43cd-a557-c0802f7df525	d7737ce0-f55d-4136-b8bf-2a3b5179829c	8	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
77ca58a3-7bb8-4c38-b250-fa12ff5b23c3	d7737ce0-f55d-4136-b8bf-2a3b5179829c	9	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
44362609-ebac-4519-a018-4825185f9bb5	d7737ce0-f55d-4136-b8bf-2a3b5179829c	10	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
e545f50c-1ae2-49e7-8e6f-04bd48068432	d7737ce0-f55d-4136-b8bf-2a3b5179829c	11	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
85478af0-fee6-46bb-8009-2be65564d6d4	d7737ce0-f55d-4136-b8bf-2a3b5179829c	0	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
9bbbe8c9-d4a2-4af1-b2ee-d48deeeee121	d7737ce0-f55d-4136-b8bf-2a3b5179829c	1	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
d548ddfe-0d78-4d32-9ba1-cd509ff79fa1	d7737ce0-f55d-4136-b8bf-2a3b5179829c	2	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
3c02f87e-b107-459f-8ca6-606145cfd3c1	d7737ce0-f55d-4136-b8bf-2a3b5179829c	3	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
a3d159b2-01bf-452c-8da3-4ff73fb43c4b	d7737ce0-f55d-4136-b8bf-2a3b5179829c	4	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
1e517ddb-cbd0-4731-a2be-d5d82158965c	d7737ce0-f55d-4136-b8bf-2a3b5179829c	5	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
0146e23d-a2d4-4871-920a-76682098b1c3	d7737ce0-f55d-4136-b8bf-2a3b5179829c	8	2026	14350	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
29858834-ebea-4db7-9e93-60a7db212014	773edc34-7fce-4eb2-bb67-9ebba94798ea	8	2026	14000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
95356fcd-5e46-465b-8c63-77f018ec761b	773edc34-7fce-4eb2-bb67-9ebba94798ea	9	2026	14000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
37948ad5-a129-43e2-87ee-c5feb738a1c1	773edc34-7fce-4eb2-bb67-9ebba94798ea	10	2026	14000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
bc8c7af9-40b6-4404-ba84-8adddf99df78	773edc34-7fce-4eb2-bb67-9ebba94798ea	11	2026	14000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
5e40f047-e6fd-4e3f-b913-378772adf720	773edc34-7fce-4eb2-bb67-9ebba94798ea	0	2027	14000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
c6a38876-774f-4898-963d-77ee50b020ae	773edc34-7fce-4eb2-bb67-9ebba94798ea	1	2027	14000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
9dfc657c-8824-48f1-8e8b-71664bb8d84f	773edc34-7fce-4eb2-bb67-9ebba94798ea	2	2027	14000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
d974aa89-88c3-42ab-9de5-6ba425f66077	773edc34-7fce-4eb2-bb67-9ebba94798ea	3	2027	14000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
fb955824-ae02-4a9b-b0e9-e078d3aa92c4	773edc34-7fce-4eb2-bb67-9ebba94798ea	4	2027	14000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
26bc4f3f-2407-4686-bb4b-c3b6984a222f	773edc34-7fce-4eb2-bb67-9ebba94798ea	5	2027	14000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
eca5505c-fdc5-427a-ba9c-fa862b6f9d93	773edc34-7fce-4eb2-bb67-9ebba94798ea	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
cca27a8b-774f-40f8-9057-4266130d11b5	6f55d900-4c0a-4c87-b24e-2025b25ac257	8	2026	18000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
d1963ea1-4420-4e78-9b83-dc7527606e25	6f55d900-4c0a-4c87-b24e-2025b25ac257	9	2026	18000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
99bfb887-037e-4ffc-9a9c-fe8c238fda04	6f55d900-4c0a-4c87-b24e-2025b25ac257	10	2026	18000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
6bce5077-ace3-4caa-8063-49c42f9ce384	6f55d900-4c0a-4c87-b24e-2025b25ac257	11	2026	18000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
9585faa7-3d2c-4b17-8b67-1312d617fdda	6f55d900-4c0a-4c87-b24e-2025b25ac257	0	2027	18000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
c77d150e-e9c8-4d76-839f-2bb8731dfed1	3e631836-51c5-4de7-97bd-364a3a12224a	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-10-06 14:10:53.639317+00
a02eea72-03c8-44d5-beb7-2b8615a1380a	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	8	2026	16000	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 14:56:31.548327+00
a4f57dac-d56c-4beb-940b-a0c7056a041f	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	9	2026	16000	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 14:56:31.548327+00
50b80fb3-64e2-4c31-b4f0-ec137e471b08	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	10	2026	16000	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 14:56:31.548327+00
704d9377-bde2-498a-930a-604312c2f057	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	11	2026	16000	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 14:56:31.548327+00
01f0588a-8096-4b6f-8cda-613ca2f7d4c5	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	0	2027	16000	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 14:56:31.548327+00
76ac1f56-3bd5-402c-a7d3-20b0010b3eb1	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	1	2027	16000	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 14:56:31.548327+00
9552bf92-70a8-442e-80a5-4cf398b52966	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	2	2027	16000	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 14:56:31.548327+00
d7c3e281-77ff-4d03-91fe-e0d9a487a531	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	3	2027	16000	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 14:56:31.548327+00
c3cf5fa2-2050-45b2-9c47-d1feed8b0351	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	4	2027	16000	tuition		2026-09-05 15:28:42.658365+00	2026-10-01 14:56:31.548327+00
4432d944-fa52-42d5-964f-bb576487ea72	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-10-01 14:56:31.548327+00
0358b511-beaf-44bc-a7b7-4d5d294873b2	6f55d900-4c0a-4c87-b24e-2025b25ac257	1	2027	18000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
614a1a19-0279-448a-b853-db7cb96d35b0	6f55d900-4c0a-4c87-b24e-2025b25ac257	2	2027	18000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
8d4ddb5b-188f-43ae-b2d2-4abb6a339fbb	6f55d900-4c0a-4c87-b24e-2025b25ac257	3	2027	18000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
cab93e42-c702-42d4-bc3e-9ed80f23b553	6f55d900-4c0a-4c87-b24e-2025b25ac257	4	2027	18000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
2e2f6c4a-7e1a-41f7-8391-421e19fb6bf6	6f55d900-4c0a-4c87-b24e-2025b25ac257	5	2027	18000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
19d65a20-6165-4cb7-9744-b1d3336c95b4	6f55d900-4c0a-4c87-b24e-2025b25ac257	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
58bd2900-5397-48b1-8cad-41b00f1206f0	11b85357-3ae9-434f-99f0-b1dbb10655f3	8	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
d06f8f1b-a904-4bf6-b7f0-bd1d930f51bd	11b85357-3ae9-434f-99f0-b1dbb10655f3	9	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
a6cfaadc-2121-4b72-9cac-b2c0fb39aeed	11b85357-3ae9-434f-99f0-b1dbb10655f3	10	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
9be1f046-ea3f-47b4-8db9-581136ba63aa	11b85357-3ae9-434f-99f0-b1dbb10655f3	11	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
7303d3af-42f0-455d-b24c-5134525c67b8	11b85357-3ae9-434f-99f0-b1dbb10655f3	0	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
73cb7f18-b961-4d48-93d1-01eb207b9db0	11b85357-3ae9-434f-99f0-b1dbb10655f3	1	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
0324a382-b632-4433-b733-f0083c99509f	11b85357-3ae9-434f-99f0-b1dbb10655f3	2	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
8b90c5b9-0c49-4c6f-8140-a9820120fc80	11b85357-3ae9-434f-99f0-b1dbb10655f3	3	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
bfc8d135-457f-466c-83a7-e7a0fd1e7648	11b85357-3ae9-434f-99f0-b1dbb10655f3	4	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
4bbb05a3-39d6-4a35-94a0-ec5a00fe76bc	11b85357-3ae9-434f-99f0-b1dbb10655f3	5	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
95c16162-5985-4c83-be78-3d53c9f25fdf	11b85357-3ae9-434f-99f0-b1dbb10655f3	8	2026	14350	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
bf104ac2-56d7-46c8-a9c6-c198a6da8299	59765618-dba6-41d7-837e-03d8f5786570	8	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
97d7dbbe-9bfa-46bd-9e42-8a482fee7b55	59765618-dba6-41d7-837e-03d8f5786570	9	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
61a9f149-a6fc-4d1b-aebe-c478ddc32959	59765618-dba6-41d7-837e-03d8f5786570	10	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
fa654b2e-7307-4479-a133-8e6b5dafff43	59765618-dba6-41d7-837e-03d8f5786570	11	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
af4a93e4-f09d-4d7e-844b-e5e6ee68dfc9	59765618-dba6-41d7-837e-03d8f5786570	0	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
44428340-3893-4093-9cfc-7eff41073ca7	59765618-dba6-41d7-837e-03d8f5786570	1	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
60816f79-dc86-467b-9042-bc4aa85ac021	59765618-dba6-41d7-837e-03d8f5786570	2	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
6e85573e-7e0e-42d9-a8d5-e1030bab1a0f	59765618-dba6-41d7-837e-03d8f5786570	3	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
3a6f7d88-5dc0-448a-a00c-7a73bcc896f0	59765618-dba6-41d7-837e-03d8f5786570	4	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
35f149f2-5b51-48b4-8680-f4aab8fdf9b5	59765618-dba6-41d7-837e-03d8f5786570	5	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
a6a596f9-7c80-4415-a388-b457ff2dd66f	59765618-dba6-41d7-837e-03d8f5786570	8	2026	14350	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
3149c29b-5869-4414-8725-ab673c4d2fe4	727ef462-56bf-4891-8706-4b1820e46600	8	2026	20500	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
be18bbc4-d36d-45df-ab80-deda9f7af064	727ef462-56bf-4891-8706-4b1820e46600	9	2026	20500	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
0d058be9-f323-4334-9ee0-36b49a09739f	727ef462-56bf-4891-8706-4b1820e46600	10	2026	20500	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
67895e7b-960f-4fb7-9081-b87344f0038c	727ef462-56bf-4891-8706-4b1820e46600	11	2026	20500	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
f17ad782-74d5-42e6-af48-200fefe66e36	727ef462-56bf-4891-8706-4b1820e46600	0	2027	20500	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
321c695c-9c4a-4268-94d8-8b31a27aef6b	727ef462-56bf-4891-8706-4b1820e46600	1	2027	20500	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
fdb43c72-142a-478d-9b21-247736f26a92	727ef462-56bf-4891-8706-4b1820e46600	2	2027	20500	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
04d23c63-e535-480f-9faf-8ef22e91d436	727ef462-56bf-4891-8706-4b1820e46600	3	2027	20500	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
4afb5de3-9ddf-47b9-9062-f983dfe9a119	727ef462-56bf-4891-8706-4b1820e46600	4	2027	20500	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
e95af4d0-1cae-4d30-91e2-a5f2e5e24e89	727ef462-56bf-4891-8706-4b1820e46600	5	2027	20500	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
0d0c5268-94bd-4340-85b1-6e916d468c67	727ef462-56bf-4891-8706-4b1820e46600	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
d41fe332-1140-4184-9939-1737d5a34adf	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	8	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
1b285032-288e-4d90-ad75-d032a6c4b145	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	9	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
de9da291-9186-4d48-9df9-04d162ad63fe	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	10	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
f0cc8c78-82c4-406a-9007-986ef01f9344	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	11	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
ddc4dc26-2ed0-44ce-8399-9da309cc9913	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	0	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
64557782-c2ca-45c7-98ff-07d1c21ce3bb	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	1	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
379a86dd-548c-4272-9fa4-dd0ebad9f45f	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	2	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
ca0a0a8b-e070-4d95-bfa0-6b273ef406cc	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	3	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
7a3a7fa7-3ca0-48e0-961d-c711730cd809	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	4	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
75a3536d-9576-4949-a83e-14b1681b5609	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	5	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
56087e78-33cf-4548-a6ac-9764bf6e3a35	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	8	2026	14350	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
1d176867-a93b-45bb-a82a-a3cee4acc822	ea0b2527-174f-43ec-a15a-de07d37a88ff	8	2026	15000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
4fb547ec-d862-42e1-ade9-0f0b584303f3	ea0b2527-174f-43ec-a15a-de07d37a88ff	9	2026	15000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
a091615b-060d-4475-a0e9-3d9afc408999	ea0b2527-174f-43ec-a15a-de07d37a88ff	10	2026	15000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
0fc80f4f-7057-4b50-997e-3fd2bfed75b9	ea0b2527-174f-43ec-a15a-de07d37a88ff	11	2026	15000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
50d34b98-e535-42c5-907f-8fe702663aff	ea0b2527-174f-43ec-a15a-de07d37a88ff	0	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
68460901-26b1-413f-b0c7-f04055230026	ea0b2527-174f-43ec-a15a-de07d37a88ff	1	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
5ee0d2c1-b634-48d1-a956-11ea348dacc6	ea0b2527-174f-43ec-a15a-de07d37a88ff	2	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
13ab089b-8e0c-45dd-a476-ed7b14cfe2d8	ea0b2527-174f-43ec-a15a-de07d37a88ff	3	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
6d901070-0848-4022-995b-e49a5cf93c43	ea0b2527-174f-43ec-a15a-de07d37a88ff	4	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
e630831e-87fb-4141-9872-57be1ae1c2ae	e954bdbb-68cf-4137-8cbf-48db1499b633	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-15 14:56:04.049605+00
d4176803-f5fd-4b50-bde8-b66ec025ef0f	ea0b2527-174f-43ec-a15a-de07d37a88ff	5	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
77218145-d941-4926-b12b-af8718c20176	ea0b2527-174f-43ec-a15a-de07d37a88ff	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
11068d23-890d-4506-9741-427816dd20eb	0e29a922-e989-4b76-922d-fe68fe139d52	8	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
b85fd9fc-42e7-4fcc-8d81-f00abc945764	0e29a922-e989-4b76-922d-fe68fe139d52	9	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
d3e86583-8aa5-4f43-9a1a-0df27b957a53	0e29a922-e989-4b76-922d-fe68fe139d52	10	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
94cf1a48-0cfb-47f3-af71-a962309a1a9b	0e29a922-e989-4b76-922d-fe68fe139d52	11	2026	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
7584ddb2-0595-4785-afb6-f362492b5801	0e29a922-e989-4b76-922d-fe68fe139d52	0	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
bbbe6ab7-5010-42f3-be5f-fccb0ab9f7ee	0e29a922-e989-4b76-922d-fe68fe139d52	1	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
259c8940-84d2-4f3b-b936-d5ca17d252c2	0e29a922-e989-4b76-922d-fe68fe139d52	2	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
9c46c558-3e79-4efb-a108-2bb4f91714e3	0e29a922-e989-4b76-922d-fe68fe139d52	3	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
e2a206ee-e3a9-4e5a-b3d0-650f7817dec7	0e29a922-e989-4b76-922d-fe68fe139d52	4	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
f83d829d-99de-4bb4-b8bc-2df5327ce7dd	0e29a922-e989-4b76-922d-fe68fe139d52	5	2027	5880	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
a0894425-5b15-4501-82cc-539f5e18653f	0e29a922-e989-4b76-922d-fe68fe139d52	8	2026	14350	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
4cbb6758-96c0-4d3b-b73e-928d88bd5223	2d9ba7dc-f54c-4769-b698-578ba1b485df	8	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
24e1c7e9-b5b4-491a-bcca-6c899a30776c	2d9ba7dc-f54c-4769-b698-578ba1b485df	9	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
fd3e774b-283d-453d-86fd-c9b949394d40	2d9ba7dc-f54c-4769-b698-578ba1b485df	10	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
cec6e7f7-c347-44d0-a0a6-d6c61dd0bb45	2d9ba7dc-f54c-4769-b698-578ba1b485df	11	2026	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
1acdeace-73a2-4181-9ab6-b8ea535bcb05	2d9ba7dc-f54c-4769-b698-578ba1b485df	0	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
593c683e-b83d-4391-a694-da7b3203cd62	2d9ba7dc-f54c-4769-b698-578ba1b485df	1	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
5f92871d-a288-4f54-ae77-d0c8d95d832d	2d9ba7dc-f54c-4769-b698-578ba1b485df	2	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
ea92f450-782b-4895-a3d8-5046abda3425	2d9ba7dc-f54c-4769-b698-578ba1b485df	3	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
77778149-a0d2-4110-b285-a36a041759b7	2d9ba7dc-f54c-4769-b698-578ba1b485df	4	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
2b60d948-9736-43e6-8da7-c597b44443aa	2d9ba7dc-f54c-4769-b698-578ba1b485df	5	2027	18620	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
0fe73e2d-9fc5-48e8-8cb0-1ea4dce1f300	2d9ba7dc-f54c-4769-b698-578ba1b485df	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
d4e20b7f-884d-4722-914c-e3e213d09293	e5430362-1cd4-47e0-b72a-9da1ee357fb0	8	2026	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
37c8c0a0-f228-49bc-98e7-bbffa67951d5	e5430362-1cd4-47e0-b72a-9da1ee357fb0	9	2026	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
65850b41-b44d-4ea8-ad8f-2019fc6ca3b9	e5430362-1cd4-47e0-b72a-9da1ee357fb0	10	2026	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
5fe6e937-d096-48ef-8f7d-0d32f5b2ce70	e5430362-1cd4-47e0-b72a-9da1ee357fb0	11	2026	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
248176e6-712e-44fa-9b31-1ee05c891be8	e5430362-1cd4-47e0-b72a-9da1ee357fb0	0	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
48b3d6b5-a9e4-4777-a36d-01e247d404f0	e5430362-1cd4-47e0-b72a-9da1ee357fb0	1	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
87e79479-2898-4807-b250-53ebf84179ec	e5430362-1cd4-47e0-b72a-9da1ee357fb0	2	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
ee6544af-5621-4c24-b310-4b1bb21a9c19	e5430362-1cd4-47e0-b72a-9da1ee357fb0	3	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
b48c4958-65a8-4652-af56-7c4fadc21c09	e5430362-1cd4-47e0-b72a-9da1ee357fb0	4	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
cc464337-f498-4537-8080-ef655dda32b5	e5430362-1cd4-47e0-b72a-9da1ee357fb0	5	2027	19000	tuition		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
392ff2fb-c040-4988-a059-a4bfb755181e	e5430362-1cd4-47e0-b72a-9da1ee357fb0	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00
2b3381a7-7a84-4be7-b599-47a1107896ec	289e3911-43be-49ad-b121-42f85b8d52ca	11	2026	2700	tuition		2026-09-05 15:28:42.658365+00	2026-12-11 16:58:51.032338+00
02f57c35-58fc-4c5d-b25c-26c7caca64f3	289e3911-43be-49ad-b121-42f85b8d52ca	0	2027	17050	tuition		2026-09-05 15:28:42.658365+00	2026-12-11 16:58:51.032338+00
793b3ae2-e23e-4d39-87f3-b24ab36a09a1	289e3911-43be-49ad-b121-42f85b8d52ca	1	2027	17050	tuition		2026-09-05 15:28:42.658365+00	2026-12-11 16:58:51.032338+00
7da84b38-e601-4eb3-ab99-e254f1e21e3a	289e3911-43be-49ad-b121-42f85b8d52ca	2	2027	17050	tuition		2026-09-05 15:28:42.658365+00	2026-12-11 16:58:51.032338+00
54ae4cea-f9c1-481c-a1a0-4f0504dfae16	289e3911-43be-49ad-b121-42f85b8d52ca	3	2027	17050	tuition		2026-09-05 15:28:42.658365+00	2026-12-11 16:58:51.032338+00
b8bf99c6-d835-4ca7-9aca-c1bf1986abe6	289e3911-43be-49ad-b121-42f85b8d52ca	4	2027	17050	tuition		2026-09-05 15:28:42.658365+00	2026-12-11 16:58:51.032338+00
299fa74b-b9cc-4e65-8b1e-071afb769c7d	289e3911-43be-49ad-b121-42f85b8d52ca	5	2027	17050	tuition		2026-09-05 15:28:42.658365+00	2026-12-11 16:58:51.032338+00
93fe1aed-e383-4fb6-ac63-8225de13b8bb	289e3911-43be-49ad-b121-42f85b8d52ca	8	2026	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-02 09:50:23.848667+00
2552afbf-f34c-4704-be6a-64a631af58de	289e3911-43be-49ad-b121-42f85b8d52ca	9	2026	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-02 09:50:23.848667+00
5c4bc6c5-1ebe-43c9-aaef-b909663d71f2	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	8	2026	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-12 17:19:40.631793+00
d60c0928-019d-44bd-bec3-7c609fcb4216	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	9	2026	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-12 17:19:40.631793+00
3540d933-482e-4ef8-8b4b-b378a75474c7	289e3911-43be-49ad-b121-42f85b8d52ca	10	2026	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-02 09:50:23.848667+00
7dc8d6e8-4f46-425b-b6f0-aa595eee6858	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	10	2026	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-12 17:19:40.631793+00
26495732-4c95-4831-b19b-f0092f55567c	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	11	2026	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-12 17:19:40.631793+00
d3b2926a-9e11-4e62-8143-9b645ba2a447	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	0	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-12 17:19:40.631793+00
ff35ef6f-c878-4166-820e-7582a881f952	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	1	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-12 17:19:40.631793+00
a3eb01b1-1c05-474b-94d7-3e44926fec60	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	9	2026	4500	tuition		2026-09-05 15:28:42.658365+00	2026-11-05 11:19:46.987963+00
08f65fbe-c5b6-4aa6-abf3-49341a115432	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	10	2026	4500	tuition		2026-09-05 15:28:42.658365+00	2026-11-05 11:19:46.987963+00
5ed229fd-52ba-4ec0-97eb-c644cdabae13	2e89fa15-0cf5-4996-beac-a9440bd2835c	9	2026	24950	tuition		2026-09-05 15:28:42.658365+00	2026-11-07 11:37:29.464331+00
cc93a01a-5577-4e72-9093-a0908cff740c	2e89fa15-0cf5-4996-beac-a9440bd2835c	10	2026	24950	tuition		2026-09-05 15:28:42.658365+00	2026-11-07 11:37:29.464331+00
7f2cfe95-b37a-4ff9-b39b-aa1be9f21a37	2e89fa15-0cf5-4996-beac-a9440bd2835c	11	2026	14700	tuition		2026-09-05 15:28:42.658365+00	2026-11-07 11:37:29.464331+00
6cd66a79-0f25-4646-a52f-a2c2a2cb21c1	2e89fa15-0cf5-4996-beac-a9440bd2835c	0	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-11-07 11:37:29.464331+00
f09d825c-7536-4ce6-8871-f2a881a80d05	2e89fa15-0cf5-4996-beac-a9440bd2835c	1	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-11-07 11:37:29.464331+00
58103a58-1aab-42fd-aeef-e88340bb8669	2e89fa15-0cf5-4996-beac-a9440bd2835c	2	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-11-07 11:37:29.464331+00
0028fc14-4512-4e5f-b0d8-3e1a0c2aa344	2e89fa15-0cf5-4996-beac-a9440bd2835c	3	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-11-07 11:37:29.464331+00
2eed37c9-3dd8-4a24-a384-c242abcc368e	2e89fa15-0cf5-4996-beac-a9440bd2835c	4	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-11-07 11:37:29.464331+00
38744a5d-747a-46be-838f-37284e67101b	2e89fa15-0cf5-4996-beac-a9440bd2835c	5	2027	14700	tuition		2026-09-05 15:28:42.658365+00	2026-11-07 11:37:29.464331+00
a11bce75-a9ad-4356-bb6b-bbf7d80ec580	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	2	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-12 17:19:40.631793+00
68dec660-3006-40d4-bdf8-13af5647a076	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	3	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-12 17:19:40.631793+00
2d287b72-e692-47c1-8987-e4b2438ecbd2	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	4	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-12 17:19:40.631793+00
1e040ef0-391c-4c48-93db-cf6fdc551009	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	5	2027	15000	tuition		2026-09-05 15:28:42.658365+00	2026-12-12 17:19:40.631793+00
10fb0423-8a00-4719-a29e-d79ee8ca7bc1	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-12-12 17:19:40.631793+00
5577dec7-527c-4fb0-a242-326644b1153d	b23aa57f-6e7c-40d7-a44c-fb6682790b13	9	2026	18620	tuition		2026-10-06 14:11:16.00792+00	2026-10-06 16:12:18.720499+00
cd61bde3-3393-41e6-bce3-b1f7bb694ef9	bec92b21-7088-4fc5-8317-0c761e50b122	9	2026	19000	tuition		2026-10-07 09:39:47.203674+00	2026-10-07 09:39:47.203674+00
6630e437-5c3f-4568-9189-96e301363db4	bec92b21-7088-4fc5-8317-0c761e50b122	10	2026	19000	tuition		2026-10-07 09:39:47.203674+00	2026-10-07 09:39:47.203674+00
213ccefb-e731-41cd-af80-7b60401de404	bec92b21-7088-4fc5-8317-0c761e50b122	11	2026	19000	tuition		2026-10-07 09:39:47.203674+00	2026-10-07 09:39:47.203674+00
22859eec-1047-46ab-abb2-c35595ade723	bec92b21-7088-4fc5-8317-0c761e50b122	0	2027	19000	tuition		2026-10-07 09:39:47.203674+00	2026-10-07 09:39:47.203674+00
489a87ec-a1c1-420c-be40-6aba7ec3e3fd	bec92b21-7088-4fc5-8317-0c761e50b122	1	2027	19000	tuition		2026-10-07 09:39:47.203674+00	2026-10-07 09:39:47.203674+00
2961113d-c05b-40b4-93da-260eb7343de0	bec92b21-7088-4fc5-8317-0c761e50b122	2	2027	19000	tuition		2026-10-07 09:39:47.203674+00	2026-10-07 09:39:47.203674+00
47ed0c95-2ee7-4718-9e6f-493125a8bb14	bec92b21-7088-4fc5-8317-0c761e50b122	3	2027	19000	tuition		2026-10-07 09:39:47.203674+00	2026-10-07 09:39:47.203674+00
bb002276-51cb-49d8-bfa4-c12e18e99db4	bec92b21-7088-4fc5-8317-0c761e50b122	4	2027	19000	tuition		2026-10-07 09:39:47.203674+00	2026-10-07 09:39:47.203674+00
8d18fa6b-d0e2-4daf-b635-1b8218729d57	bec92b21-7088-4fc5-8317-0c761e50b122	5	2027	19000	tuition		2026-10-07 09:39:47.203674+00	2026-10-07 09:39:47.203674+00
fd3b8af6-3794-42c5-ae60-6f1655f0a385	bec92b21-7088-4fc5-8317-0c761e50b122	9	2026	20500	stationery		2026-10-07 09:39:47.203674+00	2026-10-07 09:39:47.203674+00
2005d45f-f792-4017-a6a6-52266fc53d75	6698786a-e915-4423-a52a-973fc6ff840d	10	2026	20000	tuition		2026-10-08 06:38:09.036248+00	2026-10-08 06:38:09.036248+00
587bcbc4-1b46-4bb9-b1ed-8902099b87e4	6698786a-e915-4423-a52a-973fc6ff840d	11	2026	20000	tuition		2026-10-08 06:38:09.036248+00	2026-10-08 06:38:09.036248+00
dcd31aa5-edbf-43e6-854a-60bdf31fcfd3	6698786a-e915-4423-a52a-973fc6ff840d	0	2027	20000	tuition		2026-10-08 06:38:09.036248+00	2026-10-08 06:38:09.036248+00
161ea2d2-0531-403d-bb80-d2d21267e0f1	6698786a-e915-4423-a52a-973fc6ff840d	1	2027	20000	tuition		2026-10-08 06:38:09.036248+00	2026-10-08 06:38:09.036248+00
aa12e51c-2d76-40c4-93fb-c7c7a03cf7dd	6698786a-e915-4423-a52a-973fc6ff840d	2	2027	20000	tuition		2026-10-08 06:38:09.036248+00	2026-10-08 06:38:09.036248+00
2b4e92b9-bff6-4bfb-bfb7-e1db88ffd1fb	6698786a-e915-4423-a52a-973fc6ff840d	3	2027	20000	tuition		2026-10-08 06:38:09.036248+00	2026-10-08 06:38:09.036248+00
25e23759-9ead-4d50-b48f-f14824c29b8b	6698786a-e915-4423-a52a-973fc6ff840d	4	2027	20000	tuition		2026-10-08 06:38:09.036248+00	2026-10-08 06:38:09.036248+00
5b79df8c-aad3-49aa-9754-3e0a51c107ed	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	6	2027	18620	tuition		2026-10-06 14:27:31.7558+00	2026-10-06 14:27:31.7558+00
a38c5a51-34d6-4adc-bc3b-2ef9183890f8	b23aa57f-6e7c-40d7-a44c-fb6682790b13	11	2026	18620	tuition		2026-10-06 14:11:16.00792+00	2026-11-06 12:43:04.966403+00
3eb1b81d-3894-4f9a-8605-e7f356e6e86c	6698786a-e915-4423-a52a-973fc6ff840d	5	2027	20000	tuition		2026-10-08 06:38:09.036248+00	2026-10-08 06:38:09.036248+00
b82ff6aa-2311-4ce8-a4aa-b68db218ddda	6698786a-e915-4423-a52a-973fc6ff840d	10	2026	23000	stationery		2026-10-08 06:38:09.036248+00	2026-10-08 06:38:09.036248+00
03f82d0e-7f49-48a7-a278-43c324954a02	b23aa57f-6e7c-40d7-a44c-fb6682790b13	8	2026	17225	tuition		2026-10-06 14:11:16.00792+00	2026-10-06 16:12:38.57832+00
512de559-7456-4c76-82a3-f67877c4bc88	b23aa57f-6e7c-40d7-a44c-fb6682790b13	0	2027	16827	tuition		2026-10-06 14:11:16.00792+00	2026-11-06 12:43:04.966403+00
a381f766-f353-4ad3-b15f-8ef5b49bc8c0	718b8915-9a42-49ac-a144-31f204d587e6	8	2026	18000	tuition		2026-09-05 14:41:02.296076+00	2026-10-20 09:13:03.825813+00
016216dd-9e9a-449b-84ea-fd5ccfadfcd9	718b8915-9a42-49ac-a144-31f204d587e6	10	2026	18775	tuition		2026-09-05 14:41:02.296076+00	2026-10-20 09:13:03.825813+00
f199d018-c328-444a-8b09-c613d96c3597	718b8915-9a42-49ac-a144-31f204d587e6	11	2026	18775	tuition		2026-09-05 14:41:02.296076+00	2026-10-20 09:13:03.825813+00
7e2d9187-d5ca-4e07-baeb-21d51a6130e9	718b8915-9a42-49ac-a144-31f204d587e6	9	2026	18000	tuition		2026-09-05 14:41:02.296076+00	2026-10-06 15:13:24.769398+00
0391c2e1-5945-49f5-88ce-a5d61436192d	b23aa57f-6e7c-40d7-a44c-fb6682790b13	1	2027	16827	tuition		2026-10-06 14:11:16.00792+00	2026-11-06 12:43:04.966403+00
d10544be-c66a-4950-a245-c6e1079e2cf9	b23aa57f-6e7c-40d7-a44c-fb6682790b13	2	2027	16827	tuition		2026-10-06 14:11:16.00792+00	2026-11-06 12:43:04.966403+00
186cea02-9996-4833-82df-08751ded0d15	b23aa57f-6e7c-40d7-a44c-fb6682790b13	3	2027	16826	tuition		2026-10-06 14:11:16.00792+00	2026-11-06 12:43:04.966403+00
7609cf14-6676-466f-82f6-2dabc36ae911	3e631836-51c5-4de7-97bd-364a3a12224a	10	2026	18775	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:10:53.639317+00
d13be986-f847-4c26-8115-5b942016d509	3e631836-51c5-4de7-97bd-364a3a12224a	11	2026	18775	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:10:53.639317+00
61e702e9-e4c1-4fed-9f1d-435f1fab487e	3e631836-51c5-4de7-97bd-364a3a12224a	0	2027	18775	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:10:53.639317+00
fc28d557-3fa9-4e73-8569-a79570ece87e	3e631836-51c5-4de7-97bd-364a3a12224a	1	2027	18775	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:10:53.639317+00
57d45654-4714-41cc-a8f3-b9a8868ae951	3e631836-51c5-4de7-97bd-364a3a12224a	2	2027	18775	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:10:53.639317+00
bb9a0c09-8aa4-415f-b02e-898a1b84216d	3e631836-51c5-4de7-97bd-364a3a12224a	3	2027	18775	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:10:53.639317+00
f2015ab2-69d7-4358-acc3-26ed872796e0	3e631836-51c5-4de7-97bd-364a3a12224a	4	2027	18775	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:10:53.639317+00
01e1708b-3dfa-4d48-9018-3041de1ed2b3	3e631836-51c5-4de7-97bd-364a3a12224a	5	2027	18775	tuition		2026-09-05 15:28:42.658365+00	2026-10-06 14:10:53.639317+00
223afd2b-7e0d-4f97-8c63-66ef9835ff19	b23aa57f-6e7c-40d7-a44c-fb6682790b13	4	2027	16826	tuition		2026-10-06 14:11:16.00792+00	2026-11-06 12:43:04.966403+00
8ac06251-fcd0-45f6-9a23-3ffcbdb91b4d	b23aa57f-6e7c-40d7-a44c-fb6682790b13	5	2027	16826	tuition		2026-10-06 14:11:16.00792+00	2026-11-06 12:43:04.966403+00
02e2e599-1b63-4597-b2e1-a4d64694bccb	87c4c0c7-c177-4185-853d-c50eb808b8a2	11	2026	23000	tuition		2026-09-04 17:37:31.363455+00	2026-11-04 13:52:32.762075+00
8e948c50-4f7d-4870-b17a-017d20e34501	87c4c0c7-c177-4185-853d-c50eb808b8a2	0	2027	19667	tuition		2026-09-04 17:37:31.363455+00	2026-11-04 13:52:32.762075+00
3483adcf-3bca-45f8-821e-9f06b1eb74c5	87c4c0c7-c177-4185-853d-c50eb808b8a2	1	2027	19667	tuition		2026-09-04 17:37:31.363455+00	2026-11-04 13:52:32.762075+00
63ab7323-f55a-499b-8602-46bbdab5274e	b23aa57f-6e7c-40d7-a44c-fb6682790b13	7	2026	17225	tuition		2026-10-06 14:11:16.00792+00	2026-10-06 16:12:09.859401+00
c5c407be-0126-4620-bbaf-eb6feaaf7f7a	922db9a0-e7c9-45c9-99c9-d8d260b35463	8	2026	16100	stationery		2026-09-04 17:37:59.018771+00	2026-10-07 11:58:40.192975+00
aae99efc-71cf-4336-acc9-d9b39c4b996c	8824cfa4-08a1-4663-9c27-1eb06f954ff3	9	2026	8880	tuition		2026-10-07 12:22:31.392765+00	2026-10-07 12:22:31.392765+00
398f7a33-7604-48bb-81f4-1e8dd14a6a79	8824cfa4-08a1-4663-9c27-1eb06f954ff3	10	2026	6000	tuition		2026-10-07 12:22:31.392765+00	2026-10-07 12:22:31.392765+00
ad56a8d3-d155-45ba-9f85-ad219d52f52e	8824cfa4-08a1-4663-9c27-1eb06f954ff3	11	2026	6000	tuition		2026-10-07 12:22:31.392765+00	2026-10-07 12:22:31.392765+00
cf3dd80e-cf62-431e-9071-58754cfdd053	8824cfa4-08a1-4663-9c27-1eb06f954ff3	0	2027	6000	tuition		2026-10-07 12:22:31.392765+00	2026-10-07 12:22:31.392765+00
c7825fe3-c859-48b1-971c-8693d2b8511a	8824cfa4-08a1-4663-9c27-1eb06f954ff3	1	2027	6000	tuition		2026-10-07 12:22:31.392765+00	2026-10-07 12:22:31.392765+00
e2162be3-0990-47e4-bd9f-2ec2e347db82	8824cfa4-08a1-4663-9c27-1eb06f954ff3	2	2027	6000	tuition		2026-10-07 12:22:31.392765+00	2026-10-07 12:22:31.392765+00
e4514a78-c66d-4e39-8151-31ae01e3a39b	8824cfa4-08a1-4663-9c27-1eb06f954ff3	3	2027	6000	tuition		2026-10-07 12:22:31.392765+00	2026-10-07 12:22:31.392765+00
96a084b2-84ac-4924-a5d6-4a8cd692f6c8	718b8915-9a42-49ac-a144-31f204d587e6	0	2027	18775	tuition		2026-09-05 14:41:02.296076+00	2026-10-20 09:13:03.825813+00
c71cf713-1095-4548-a55e-eee1a79067b1	718b8915-9a42-49ac-a144-31f204d587e6	1	2027	18775	tuition		2026-09-05 14:41:02.296076+00	2026-10-20 09:13:03.825813+00
540b37eb-a011-4807-8771-ea2f31c37ff4	718b8915-9a42-49ac-a144-31f204d587e6	2	2027	18775	tuition		2026-09-05 14:41:02.296076+00	2026-10-20 09:13:03.825813+00
843727f4-50b6-4f25-b52b-31990f1237e2	718b8915-9a42-49ac-a144-31f204d587e6	3	2027	18775	tuition		2026-09-05 14:41:02.296076+00	2026-10-20 09:13:03.825813+00
9a8bb804-0f3f-4bff-9019-c28540f8032e	8824cfa4-08a1-4663-9c27-1eb06f954ff3	4	2027	6000	tuition		2026-10-07 12:22:31.392765+00	2026-10-07 12:22:31.392765+00
fef5ba5d-5034-4a6d-87ab-de2f1deb3328	8824cfa4-08a1-4663-9c27-1eb06f954ff3	5	2027	6000	tuition		2026-10-07 12:22:31.392765+00	2026-10-07 12:22:31.392765+00
8762d952-36eb-4702-aff2-1b6e891c0114	8824cfa4-08a1-4663-9c27-1eb06f954ff3	6	2027	6000	tuition		2026-10-07 12:22:31.392765+00	2026-10-07 12:22:31.392765+00
ef7a7353-ae34-4f5e-b6e5-5d20030ed5bb	8824cfa4-08a1-4663-9c27-1eb06f954ff3	9	2026	16100	stationery		2026-10-07 12:22:31.392765+00	2026-10-07 12:22:31.392765+00
5005ede5-d29b-4eb5-a877-ba6b70689e9d	b23aa57f-6e7c-40d7-a44c-fb6682790b13	10	2026	17225	tuition		2026-10-06 14:11:16.00792+00	2026-10-09 19:57:58.053376+00
b87e6576-5cb4-4674-b31d-871e5c5ad205	357f9e5e-181f-4b06-95db-252eb581ae04	4	2027	15000	tuition		2026-09-04 17:38:06.073279+00	2026-11-18 19:59:57.551286+00
1880766a-0dcf-4b9e-9f01-85849120d737	718b8915-9a42-49ac-a144-31f204d587e6	4	2027	18775	tuition		2026-09-05 14:41:02.296076+00	2026-10-20 09:13:03.825813+00
87119a7d-0237-4983-b822-0a39d0f077a2	87c4c0c7-c177-4185-853d-c50eb808b8a2	2	2027	19667	tuition		2026-09-04 17:37:31.363455+00	2026-11-04 13:52:32.762075+00
b5508f22-46a7-4e49-8b77-fdc4986f72c8	87c4c0c7-c177-4185-853d-c50eb808b8a2	3	2027	19667	tuition		2026-09-04 17:37:31.363455+00	2026-11-04 13:52:32.762075+00
7bfa2560-3a83-474a-b295-6f43c2ad5d50	87c4c0c7-c177-4185-853d-c50eb808b8a2	4	2027	19666	tuition		2026-09-04 17:37:31.363455+00	2026-11-04 13:52:32.762075+00
58575a90-a6df-411a-b76d-996750b1d2e4	87c4c0c7-c177-4185-853d-c50eb808b8a2	5	2027	19666	tuition		2026-09-04 17:37:31.363455+00	2026-11-04 13:52:32.762075+00
9780598e-f53b-4d0c-9e53-8080b8939332	e85e7f7f-1def-4285-8988-fbf8bf7f5146	5	2026	96000	tuition		2026-10-30 08:31:11.523717+00	2026-10-30 08:31:11.523717+00
0c5f9f36-8189-4706-88e6-1da1706a6a10	f9757803-cf60-4b40-9251-eae885b4c80f	9	2026	20000	tuition		2026-09-04 17:38:03.717537+00	2026-10-10 14:34:28.800115+00
9fc7bc2e-82a7-42de-a144-ddb3161d9356	f9757803-cf60-4b40-9251-eae885b4c80f	10	2026	20000	tuition		2026-09-04 17:38:03.717537+00	2026-10-10 14:34:28.800115+00
f1ba3788-aa52-41ae-9b7e-3fcbc6d1d91f	f9757803-cf60-4b40-9251-eae885b4c80f	11	2026	20000	tuition		2026-09-04 17:38:03.717537+00	2026-10-10 14:34:28.800115+00
897d7d81-1fb8-4830-9f55-e6da729f5d26	f9757803-cf60-4b40-9251-eae885b4c80f	0	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-10-10 14:34:28.800115+00
5f3cafd8-27eb-4182-9772-75b4b0754bb0	f9757803-cf60-4b40-9251-eae885b4c80f	1	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-10-10 14:34:28.800115+00
fb520109-4489-461d-a0fc-cd52c77dfa10	f9757803-cf60-4b40-9251-eae885b4c80f	2	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-10-10 14:34:28.800115+00
a75fedf1-54a5-4861-b3d1-f7bfe0af879b	f9757803-cf60-4b40-9251-eae885b4c80f	3	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-10-10 14:34:28.800115+00
451987a2-73d8-4883-a43d-31139d0cb7d0	f9757803-cf60-4b40-9251-eae885b4c80f	4	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-10-10 14:34:28.800115+00
d3d65d39-84a7-4587-9b30-54a3efc15f2b	f9757803-cf60-4b40-9251-eae885b4c80f	5	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-10-10 14:34:28.800115+00
e37d06be-5a2c-48fe-ad06-505cb41c1cf4	f9757803-cf60-4b40-9251-eae885b4c80f	6	2027	20000	tuition		2026-10-10 14:34:28.800115+00	2026-10-10 14:34:28.800115+00
c00d209b-1d38-4c07-a7b3-184c6c1f1e98	f9757803-cf60-4b40-9251-eae885b4c80f	9	2026	23000	stationery		2026-09-04 17:38:03.717537+00	2026-10-10 14:34:28.800115+00
04698cbc-9cbe-495d-a738-01ccefdae8c8	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	6	2027	6888	tuition		2026-10-12 07:57:24.1451+00	2026-10-12 07:57:24.1451+00
eda0e521-86b6-4fb2-ba0c-089376de47d9	dcd36606-a3b5-4594-a400-29c42e93355a	9	2026	21000	tuition		2026-10-12 08:01:38.017028+00	2026-10-12 08:01:38.017028+00
decfc123-bb0c-476f-aa51-cfa76511874f	dcd36606-a3b5-4594-a400-29c42e93355a	10	2026	21000	tuition		2026-10-12 08:01:38.017028+00	2026-10-12 08:01:38.017028+00
d2bf5ea6-53a1-46db-b215-ac660eba5991	dcd36606-a3b5-4594-a400-29c42e93355a	11	2026	21000	tuition		2026-10-12 08:01:38.017028+00	2026-10-12 08:01:38.017028+00
61c3380f-3a8b-4a46-811f-3f91ac6e899d	dcd36606-a3b5-4594-a400-29c42e93355a	0	2027	21000	tuition		2026-10-12 08:01:38.017028+00	2026-10-12 08:01:38.017028+00
80d501ab-4850-4233-bb79-b44476366a79	dcd36606-a3b5-4594-a400-29c42e93355a	1	2027	21000	tuition		2026-10-12 08:01:38.017028+00	2026-10-12 08:01:38.017028+00
408b94c2-0c6e-46b8-a0bf-e9b62c33eb45	dcd36606-a3b5-4594-a400-29c42e93355a	2	2027	21000	tuition		2026-10-12 08:01:38.017028+00	2026-10-12 08:01:38.017028+00
d80a6456-3b44-4877-a032-a05eff564fb5	dcd36606-a3b5-4594-a400-29c42e93355a	3	2027	21000	tuition		2026-10-12 08:01:38.017028+00	2026-10-12 08:01:38.017028+00
cb275f0e-d1ea-4055-a59f-b9bc4fc4b5cc	dcd36606-a3b5-4594-a400-29c42e93355a	4	2027	21000	tuition		2026-10-12 08:01:38.017028+00	2026-10-12 08:01:38.017028+00
4b9b8fa7-2517-46d1-8c92-23c43b14c01a	dcd36606-a3b5-4594-a400-29c42e93355a	5	2027	21000	tuition		2026-10-12 08:01:38.017028+00	2026-10-12 08:01:38.017028+00
33e5ddfc-5cf6-4761-ac07-6c0caf396f19	dcd36606-a3b5-4594-a400-29c42e93355a	6	2027	21000	tuition		2026-10-12 08:01:38.017028+00	2026-10-12 08:01:38.017028+00
685b7454-6a6a-4611-b791-d9411c551bda	dcd36606-a3b5-4594-a400-29c42e93355a	9	2026	23000	stationery		2026-10-12 08:01:38.017028+00	2026-10-12 08:01:38.017028+00
8118dc98-e3f8-4db0-85d1-fd386d61162e	4a92a110-d074-4159-81f7-52223d721bcf	6	2026	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
cefb4ad1-f3b1-47ee-ae1a-4c34610eab91	4a92a110-d074-4159-81f7-52223d721bcf	7	2026	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
e971bb0a-e364-4311-9ad2-a99fc7b31892	4a92a110-d074-4159-81f7-52223d721bcf	8	2026	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
9163127c-28c6-429d-b103-1b372b7402a2	4a92a110-d074-4159-81f7-52223d721bcf	9	2026	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
f8c2f539-14cd-4deb-871f-6b2d54618252	4a92a110-d074-4159-81f7-52223d721bcf	10	2026	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
85f07c45-425c-4d2e-886e-c051cb1dbe32	4a92a110-d074-4159-81f7-52223d721bcf	11	2026	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
928c9126-8e65-44b5-adb1-a330fb9775b5	4a92a110-d074-4159-81f7-52223d721bcf	0	2027	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
6b3dfc9b-a005-4623-98ad-979243b87b5d	4a92a110-d074-4159-81f7-52223d721bcf	1	2027	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
991ee123-fac3-4c0f-a7fa-865cffe922e6	4a92a110-d074-4159-81f7-52223d721bcf	2	2027	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
3d1def8a-60f3-4d65-b60f-8e304423e25c	4a92a110-d074-4159-81f7-52223d721bcf	3	2027	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
ce36fb36-345e-44ba-9fa3-83dd7ff9c2f1	4a92a110-d074-4159-81f7-52223d721bcf	4	2027	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
2308d6e6-bba8-4854-a437-545fa3eba058	4a92a110-d074-4159-81f7-52223d721bcf	5	2027	17225	tuition		2026-10-12 09:05:26.112412+00	2026-10-12 09:05:26.112412+00
75a7bdd3-58be-49da-bbc3-3376e3cc56b8	c327611a-8bd5-432d-9257-51ec9d20df20	8	2026	20500	tuition		2026-10-12 09:09:26.193339+00	2026-10-12 09:09:26.193339+00
18baf5ae-f536-4740-9dc8-eeb37bf095fa	c327611a-8bd5-432d-9257-51ec9d20df20	9	2026	20500	tuition		2026-10-12 09:09:26.193339+00	2026-10-12 09:09:26.193339+00
5e407453-c13b-48fc-81b4-d8ca7af1ab87	c327611a-8bd5-432d-9257-51ec9d20df20	10	2026	20500	tuition		2026-10-12 09:09:26.193339+00	2026-10-12 09:09:26.193339+00
016a4b1b-51a0-49ef-905e-578429d0daab	c327611a-8bd5-432d-9257-51ec9d20df20	11	2026	20500	tuition		2026-10-12 09:09:26.193339+00	2026-10-12 09:09:26.193339+00
18b34731-beb5-49bf-8250-b50c7b95b69c	c327611a-8bd5-432d-9257-51ec9d20df20	0	2027	20500	tuition		2026-10-12 09:09:26.193339+00	2026-10-12 09:09:26.193339+00
4eda1c85-73d1-42bf-9c3e-8266e485972e	c327611a-8bd5-432d-9257-51ec9d20df20	1	2027	20500	tuition		2026-10-12 09:09:26.193339+00	2026-10-12 09:09:26.193339+00
bae89b47-24ca-4efe-9fc2-56231b0bf841	c327611a-8bd5-432d-9257-51ec9d20df20	2	2027	20500	tuition		2026-10-12 09:09:26.193339+00	2026-10-12 09:09:26.193339+00
c2d396cd-2353-43f5-ac0b-e174c6a5e1b4	c327611a-8bd5-432d-9257-51ec9d20df20	3	2027	20500	tuition		2026-10-12 09:09:26.193339+00	2026-10-12 09:09:26.193339+00
546e130a-ccb5-4298-ac88-4cb7db022d1c	c327611a-8bd5-432d-9257-51ec9d20df20	4	2027	20500	tuition		2026-10-12 09:09:26.193339+00	2026-10-12 09:09:26.193339+00
cf83359e-67c9-453f-aab6-8ae1f52f72c2	c327611a-8bd5-432d-9257-51ec9d20df20	5	2027	20500	tuition		2026-10-12 09:09:26.193339+00	2026-10-12 09:09:26.193339+00
346fd7a5-f86c-4e57-ac57-86a052b8b316	c327611a-8bd5-432d-9257-51ec9d20df20	6	2027	20500	tuition		2026-10-12 09:09:26.193339+00	2026-10-12 09:09:26.193339+00
84abe795-3c90-49be-9691-71e0a851e0a6	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	8	2026	23000	stationery		2026-09-04 17:38:08.081138+00	2026-10-15 07:59:11.5451+00
ad2cfac2-23aa-4637-8dbe-7ff03c9113b6	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	5	2027	20500	tuition		2026-09-04 17:38:08.081138+00	2026-10-15 08:05:07.909849+00
dbdd6106-e512-4999-81a7-88935f88fe28	718b8915-9a42-49ac-a144-31f204d587e6	5	2027	18775	tuition		2026-09-05 14:41:02.296076+00	2026-10-20 09:13:03.825813+00
6db0a0c8-9451-4aba-8e83-87c9443a6b77	7568dfe1-b7fa-417a-8211-8c875cf61d95	10	2026	9443	tuition		2026-09-30 10:55:26.964948+00	2026-10-28 19:05:06.018979+00
a58ccf2a-134e-4690-adab-0e037ce0f881	289e3911-43be-49ad-b121-42f85b8d52ca	8	2026	20500	stationery		2026-09-05 15:28:42.658365+00	2026-12-02 09:50:23.848667+00
ab8647e3-d381-45d5-8c86-bf20f84d743e	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	11	2026	4500	tuition		2026-09-05 15:28:42.658365+00	2026-11-05 11:19:46.987963+00
71fbf904-90cf-42d4-a876-5054a2ed60d3	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	0	2027	4500	tuition		2026-09-05 15:28:42.658365+00	2026-11-05 11:19:46.987963+00
a358e291-de44-4651-9565-2aad2fbaabca	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	1	2027	4500	tuition		2026-09-05 15:28:42.658365+00	2026-11-05 11:19:46.987963+00
c8711e4e-aff3-4845-982d-5b1f36b6903c	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	2	2027	4500	tuition		2026-09-05 15:28:42.658365+00	2026-11-05 11:19:46.987963+00
1050d54e-ac46-4c12-a27f-544485bef5ae	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	3	2027	4500	tuition		2026-09-05 15:28:42.658365+00	2026-11-05 11:19:46.987963+00
e8e7f0a9-164a-4cf4-bce1-569ca4c0d3b1	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	8	2026	21000	tuition		2026-10-12 08:23:06.938629+00	2026-10-15 13:17:32.774823+00
12828e7d-6fa1-46eb-a208-114ae95c5c08	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	9	2026	21000	tuition		2026-10-12 08:23:06.938629+00	2026-10-15 13:17:32.774823+00
52a916f5-e6cb-4a94-99a9-7f6f10e15a92	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	10	2026	21000	tuition		2026-10-12 08:23:06.938629+00	2026-10-15 13:17:32.774823+00
916a8d9c-e115-45bf-b82e-49ee34aed2d0	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	11	2026	21000	tuition		2026-10-12 08:23:06.938629+00	2026-10-15 13:17:32.774823+00
e0eb4a72-f02e-41a9-9a2f-0b384684e44c	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	0	2027	21000	tuition		2026-10-12 08:23:06.938629+00	2026-10-15 13:17:32.774823+00
48f76d03-53e9-4cce-932d-c69f6c68f38f	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	1	2027	21000	tuition		2026-10-12 08:23:06.938629+00	2026-10-15 13:17:32.774823+00
9a3d1c15-185b-4a68-a21e-d3ee940a28ab	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	2	2027	21000	tuition		2026-10-12 08:23:06.938629+00	2026-10-15 13:17:32.774823+00
ba86b750-fc9a-400e-bda5-c29c35244a97	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	3	2027	21000	tuition		2026-10-12 08:23:06.938629+00	2026-10-15 13:17:32.774823+00
afbdc486-3f3c-4244-8a61-b8732e7d8aee	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	4	2027	21000	tuition		2026-10-12 08:23:06.938629+00	2026-10-15 13:17:32.774823+00
69d818bb-5acf-41b4-9896-281ea3e75882	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	5	2027	21000	tuition		2026-10-12 08:23:06.938629+00	2026-10-15 13:17:32.774823+00
bbc5a121-763b-495e-a314-436ba34b08ba	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	8	2026	23000	stationery		2026-10-12 08:23:06.938629+00	2026-10-15 13:17:32.774823+00
24fb3032-a371-420a-bdf1-3378f01a56fd	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	4	2027	4500	tuition		2026-09-05 15:28:42.658365+00	2026-11-05 11:19:46.987963+00
854b4e89-ad6d-4d42-a536-5fb985e4aad0	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	5	2027	4500	tuition		2026-09-05 15:28:42.658365+00	2026-11-05 11:19:46.987963+00
25674db6-c0d8-4ebc-aee4-ce899342c42b	b23aa57f-6e7c-40d7-a44c-fb6682790b13	6	2027	16826	tuition		2026-10-06 14:11:16.00792+00	2026-11-06 12:43:04.966403+00
4187da1f-f6e9-4ee1-83a3-3f75f7f2f579	2e89fa15-0cf5-4996-beac-a9440bd2835c	6	2027	14700	tuition		2026-10-12 09:15:12.783245+00	2026-11-07 11:37:29.464331+00
25e66d14-5a48-44e8-b0ba-8f3e840f163c	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	9	2026	14350	stationery		2026-09-05 15:28:42.658365+00	2026-11-05 11:19:46.987963+00
a7b98b6f-fb90-4f40-b239-955361d129d4	656c3637-a7ca-4377-aac5-791f7f3187f6	5	2026	1	tuition		2026-11-12 14:39:07.627837+00	2026-11-12 14:39:07.627837+00
faff97ff-1328-4746-b23f-00c6fd132fd7	cf4f02ea-55a2-432a-abd4-7a2f57858300	8	2026	16500	tuition		2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00
2ca22936-e4f7-42d0-a797-207ebb10bac8	cf4f02ea-55a2-432a-abd4-7a2f57858300	9	2026	18000	tuition		2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00
cb0e8599-efb9-40bb-a723-471bf001b96c	cf4f02ea-55a2-432a-abd4-7a2f57858300	10	2026	21000	tuition		2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00
668d9abf-5dcd-499a-858b-01639ba13df7	cf4f02ea-55a2-432a-abd4-7a2f57858300	11	2026	21000	tuition		2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00
fe60671b-dab8-42f3-83e8-97dc4f9475c9	cf4f02ea-55a2-432a-abd4-7a2f57858300	0	2027	21000	tuition		2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00
a50205c9-2263-4048-bfc1-42c5bb3e6219	cf4f02ea-55a2-432a-abd4-7a2f57858300	1	2027	21000	tuition		2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00
2642e650-66f7-4b3f-bbd7-2a6fcbbaff1a	dac4f41f-19a2-46da-aa62-4cb267bf420d	10	2026	14047	tuition		2026-11-26 11:13:32.790572+00	2026-12-02 10:33:13.598757+00
9a06a0cd-57a2-474b-8638-ceb412430f19	dac4f41f-19a2-46da-aa62-4cb267bf420d	11	2026	14047	tuition		2026-11-26 11:13:32.790572+00	2026-12-02 10:33:13.598757+00
cc91b4ce-4d22-4d5b-8384-104d76edbb3d	cf4f02ea-55a2-432a-abd4-7a2f57858300	2	2027	21000	tuition		2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00
b2e424cc-57f2-4130-9c11-d1d56c123618	dac4f41f-19a2-46da-aa62-4cb267bf420d	0	2027	14047	tuition		2026-11-26 11:13:32.790572+00	2026-12-02 10:33:13.598757+00
8cb8ec2d-65c1-4b70-ae8d-7b1bd4ced77d	cf4f02ea-55a2-432a-abd4-7a2f57858300	3	2027	21000	tuition		2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00
fd649db8-c59c-44b2-97d4-393778c417e0	dac4f41f-19a2-46da-aa62-4cb267bf420d	1	2027	14047	tuition		2026-11-26 11:13:32.790572+00	2026-12-02 10:33:13.598757+00
8e7da87f-aff1-40d0-b033-75c2cfd6cf42	dac4f41f-19a2-46da-aa62-4cb267bf420d	2	2027	14047	tuition		2026-11-26 11:13:32.790572+00	2026-12-02 10:33:13.598757+00
1ba185a7-1aab-407b-8edb-c48d1aa64d38	dac4f41f-19a2-46da-aa62-4cb267bf420d	3	2027	14047	tuition		2026-11-26 11:13:32.790572+00	2026-12-02 10:33:13.598757+00
173adcec-7669-4998-aa24-f5846794b06b	dac4f41f-19a2-46da-aa62-4cb267bf420d	4	2027	14047	tuition		2026-11-26 11:13:32.790572+00	2026-12-02 10:33:13.598757+00
770add31-1420-4fcc-ab0c-dee502ec4137	dac4f41f-19a2-46da-aa62-4cb267bf420d	5	2027	14046	tuition		2026-11-26 11:13:32.790572+00	2026-12-02 10:33:13.598757+00
e117d19e-5fd3-41d3-8b9e-f18ac674f64a	cf4f02ea-55a2-432a-abd4-7a2f57858300	4	2027	21000	tuition		2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00
c6e75b8c-5c42-4734-a803-e0fb1277bc06	cf4f02ea-55a2-432a-abd4-7a2f57858300	5	2027	21000	tuition		2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00
8e6a7b1a-9335-471c-985e-1e1470bbbac3	cf4f02ea-55a2-432a-abd4-7a2f57858300	8	2026	23000	stationery		2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00
7bbb37b0-f922-408a-b6a8-e622a0214387	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	1	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-11-18 17:15:58.763165+00
b76d838e-ef01-43d4-ba7f-252a2966e1be	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	2	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-11-18 17:15:58.763165+00
30974636-3bb4-449b-80bc-157ee282d875	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	3	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-11-18 17:15:58.763165+00
1643d269-b154-4611-bfc2-e9a7e720dea4	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	4	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-11-18 17:15:58.763165+00
040a7a2c-9ce5-44a1-89fe-f052bda862a1	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	5	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-11-18 17:15:58.763165+00
48d3fa3f-5dbf-4907-a30d-d864fabb81e2	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	7	2026	17225	tuition		2026-11-13 09:48:36.400369+00	2026-11-20 13:07:07.90784+00
b0c15797-81d2-435b-add1-6fc98359a4bc	dac4f41f-19a2-46da-aa62-4cb267bf420d	10	2026	18000	stationery		2026-11-26 11:13:32.790572+00	2026-12-02 10:33:13.598757+00
e88c70c1-2987-4105-9dfa-504aa7f74088	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	8	2026	17225	tuition		2026-11-13 09:48:36.400369+00	2026-11-20 13:07:07.90784+00
9a54ddf5-0818-4cbf-9a07-03b566b6fdbe	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	9	2026	18620	tuition		2026-11-13 09:48:36.400369+00	2026-11-20 13:07:07.90784+00
7d2abbca-0174-4840-9648-39279891a523	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	10	2026	17225	tuition		2026-11-13 09:48:36.400369+00	2026-11-20 13:07:07.90784+00
8fa59d5d-1215-4fc0-a249-70e25c11dbf2	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	11	2026	19487	tuition		2026-11-13 09:48:36.400369+00	2026-11-20 13:07:07.90784+00
f1b90bb9-51cc-4613-a23f-39610a6a2647	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	0	2027	19487	tuition		2026-11-13 09:48:36.400369+00	2026-11-20 13:07:07.90784+00
5a0814e7-fd5f-4305-a701-5e7d14e1ded0	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	1	2027	19487	tuition		2026-11-13 09:48:36.400369+00	2026-11-20 13:07:07.90784+00
61540e7f-d5d9-44c7-bd1c-9347dae51d2f	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	2	2027	19486	tuition		2026-11-13 09:48:36.400369+00	2026-11-20 13:07:07.90784+00
0c7ccbb0-8826-423c-a32d-86f061458828	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	3	2027	19486	tuition		2026-11-13 09:48:36.400369+00	2026-11-20 13:07:07.90784+00
6567e226-e687-4146-9343-b6f18fcd9ef1	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	4	2027	19486	tuition		2026-11-13 09:48:36.400369+00	2026-11-20 13:07:07.90784+00
75caa9dd-f24d-4755-a0c2-b27259fba037	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	5	2027	19486	tuition		2026-11-13 09:48:36.400369+00	2026-11-20 13:07:07.90784+00
e27d6715-5e7a-42db-ae12-91e703750595	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	5	2027	5992	tuition		2026-09-04 17:38:12.531385+00	2026-12-04 15:34:33.829728+00
ec058089-3fe0-4e67-a263-a4c9a5333bde	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	8	2026	16100	stationery		2026-09-04 17:38:12.531385+00	2026-12-04 15:34:33.829728+00
a3059460-3a59-4989-9f1b-b7f4d5ece51f	003a81d5-bd31-4912-9da9-ab566a1e9719	5	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-12-11 16:25:20.647405+00
09dff2b7-6641-40c6-9f4a-167e5f0e8cdf	003a81d5-bd31-4912-9da9-ab566a1e9719	8	2026	23000	stationery		2026-09-04 17:37:47.757172+00	2026-12-11 16:25:20.647405+00
\.


--
-- Data for Name: payment_lines; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payment_lines (id, payment_id, installment_id, amount) FROM stdin;
ab8d9eb1-9d78-48b8-8a30-de46f311eb63	286ffecc-caa1-4fdd-8a10-b96a8f9aeea6	b5aaf0d8-f6b4-4138-adfe-1b6ac0724014	20000
519c1970-a0f1-41c7-8d82-c43cac131ff5	8c719c79-6e5c-4cef-9b7a-645308678eb0	476b701e-55be-4116-b390-35a162be7c8a	6888
f5f85e10-b6ab-4871-9980-1c370b98b662	9a0df7e6-7001-437d-8fc7-ccf930c7454b	c189540f-1fc0-4f38-bfcf-fa045ee1348c	16100
ae4b5081-21a7-4eb7-af8a-deda7ee09c38	51f73b66-7274-42c0-b66c-769a11ca7f68	0cafec87-a718-4d99-936a-fd508163c6ef	23000
61c162f9-bca1-4c9a-96c7-70bcf9165a18	a1627892-d172-4ae4-9f9d-fd8d7a79c1ad	4cd2cefc-8027-4738-917e-f185d2752b57	11500
bfab5ade-cdc8-47bc-b3c4-62208bb152b5	7152d589-d33c-4969-a06e-1c3522e6afc1	d37e4254-492e-4bcf-828d-b42347819dfe	23000
d5dc38d4-cabd-4b30-bd7c-916478e158c5	0df118c9-ee1b-41aa-8bb3-fb7e19152c91	f3bdc02c-590c-426f-a563-1b011b5bd836	6000
3d3bfb97-02cb-4e5a-a96e-68c2fb22de0d	8ff5ee66-638e-4f37-8db0-e7a50f4c2f90	d9b6e3d7-f057-4836-b687-eb4bc31be14c	23000
e331e2fa-077e-42cf-9462-5da7da6b391e	30898ed2-682b-401c-b126-9e60ca489423	adbb20d1-d9cd-481a-97eb-b9faa1292783	23000
5cac5922-2d90-43f2-94f9-e549d89c4b98	989f9618-32e9-4461-b8c4-8ee30a53f1ae	081bff46-34af-4c41-8418-8959de1eaf1c	13000
cec4a5ef-ebbe-4d36-96a8-4b4676e61629	f060a57c-4386-4b95-9f29-651a0903c70b	ec058089-3fe0-4e67-a263-a4c9a5333bde	16100
72300f48-5432-4bf7-93f9-defad1c1beff	c588c76b-51f2-43fa-bb27-4a6697533216	0fe68e2d-d262-493e-a269-968e0789534d	23000
a0cb5d86-ad1c-4231-abed-f2cf129ca48a	eb54bfd2-ce89-4471-a27e-c47201855741	bbcfec85-562e-451d-87b6-475012cc33ac	6000
8b7a2408-bf4a-4a73-aaa0-ee46fa44a4b5	8e2427fe-bc2a-40e8-b5ba-be040d9d0e41	82c1d31c-4478-43cf-a36a-5487c2e5b006	12000
9f1a245b-71b7-4d72-9f49-fd87af1bc1ed	b49e47d1-580d-46be-b18c-37a982b9857c	7191d475-b70e-40a5-bca9-89d6493a554a	11500
314225c9-d645-4b15-8c3e-476ce42df188	8ce4020c-c757-45a1-b1e8-5ed4a14808bb	08470e38-7d9d-48b9-8a95-f81d70520983	12000
94495521-0581-453c-84ac-1416a3b91629	d2dd4f7b-65ba-49ab-a90f-40143a434eed	1a279c91-3dea-4f84-86b4-80308c3141be	23000
40803302-a64a-4487-a8d0-042dd7d9e546	2881ed28-12ff-4495-90a9-964f65b2eb87	91eb7c4f-54a1-4df7-b675-5df9b0be6df9	23000
60d64ff4-4a29-48ff-92d9-c4e37cbf9939	cfd00b22-b250-4483-859f-954332da8aea	3718ad7d-bd8e-4cd5-901a-ccec23f586b6	23000
f70b7877-616b-4ccb-b26c-08f5487378af	aa56423b-5b95-45d7-ba86-583fa6f72199	b728ef10-1972-49b6-941e-d6586c2de67d	15800
0c7e98fd-6ebd-4813-a091-b4f73f3aa2a4	f6cc0c8d-0091-43e3-807e-61a8ab255136	bff1425a-b9db-45cf-b027-a9d60c472515	100000
7dae2827-a94f-4381-981b-569474d737e2	959e9232-4dd4-4fa8-a96d-0c89e17a2bfd	4e9ab90b-7605-4615-a6cb-460d1c9188d5	190000
b53b5d49-6cbc-4f80-be78-4044a7b9b53a	71eed40a-7702-402a-9ebf-393a0e7fdf84	a910a9f0-1601-42fb-a919-5607413747a2	200000
0aa0b650-0f2d-4ec9-9dce-b88421aee390	3761d521-f414-4af9-94b6-e589ea9dbe45	e8cf884e-4bfc-43b6-9af3-392a7e240845	14000
e2616f3d-115c-46be-b370-0ea3850dae43	ed17df6b-573f-40dd-b044-8b314c7a7b3a	a6a596f9-7c80-4415-a388-b457ff2dd66f	14350
2b07502f-7320-4a1a-a73d-b0b8f30bba6a	773240f3-2b33-416b-9a7e-a680bcc19d89	5a0bf35b-f60c-4eeb-b78f-787f0920fb3f	7500
c816c25a-84b4-451f-b1df-0909f0ed556b	33f529c6-a8d3-4106-a9db-8397255fc855	0146e23d-a2d4-4871-920a-76682098b1c3	14350
640d6ad1-0b2b-4c24-9199-4edf62345757	1cc3ab2c-10ae-4fb4-ae4d-1675a63594d3	30edc022-5679-4378-95f4-f70ccee4858c	14350
73780f2a-f43a-444e-9819-208e1422b643	59b8837f-18f6-490e-9695-556ced9979bd	2ad74adc-fa5e-4ecc-9531-3cd9cb5bcf1b	10250
9dcc3d05-aea6-485e-9639-b6edc52693ef	99c3be67-5051-4b41-8af6-7599deeb79ea	4745250f-6eb2-4f76-84ec-941c8e0f44ce	14350
eac3cc7c-709e-4e00-b2c4-7ef5161b344b	406c973a-6bde-4c0a-84ff-6fa9d7548828	39fb752b-8c99-491e-ba77-87b1f557f2c8	20500
624e8b8b-17ba-4da5-b735-5eda78cc561e	a680bcd5-f701-4147-bb41-958022d73de3	05612910-33ef-450f-93d2-c0932e6c336b	20500
f3d57bc6-52e9-4288-b389-57136b806c45	2484ed44-5a84-4dd0-a5e5-4617e9db1d51	ee8155d7-df75-4886-9a12-f05caf181280	20500
9d7518f4-397c-4d0c-8d65-6f330b97cefa	2482ebf7-03ef-4622-9e38-38947860ce5b	66afe040-ef31-4400-9478-8d18c7be1d11	120000
b39e1189-f21e-4118-bd4f-aa1f99ea8111	90bb8102-a6ab-4f49-b25c-f5a8ff82045d	a381f766-f353-4ad3-b15f-8ef5b49bc8c0	4270
22db1741-7b63-48e0-a32e-5c314e01e818	d4647337-1e01-415d-add0-d7c31cb7c01b	293d453a-d345-47b3-9780-f9db970fa88e	58800
449ff48f-10ea-4ef4-8036-57047ca91cfc	78a81f3f-658c-4a82-ae83-4dc2673ddaed	689f0477-0cab-4c68-af1d-f7205079c2a4	18000
b5417dea-bea5-4222-8e91-d825327d2b69	7cc751fd-7f02-4c3b-a99d-88f7f057fdf0	b653d2d4-29b5-4088-b335-b6a2e61774f9	31175
5a1555f4-52a4-4e26-8266-f4d1250216b0	cf725035-12b8-4deb-b942-8efc667d574a	15637a0e-13f1-4567-8126-b689c268cfe5	13500
cced07dc-1675-438a-b141-eb6006b64e05	51403f52-5ac5-4808-8636-4236c96ef25f	a58ccf2a-134e-4690-adab-0e037ce0f881	10250
903341e4-bdb7-4958-8d08-c4a3d79e8121	1e10d5dd-103c-4c63-a1e7-5931cdba9777	b62de39f-56a9-4cfe-9890-a20a22dee7bf	13000
27e4155a-459b-483a-aa00-b8bfbf421f80	eff9a3c4-0d38-42e5-927d-2b875b80e3a9	e630831e-87fb-4141-9872-57be1ae1c2ae	20500
7335f93b-d2c0-44e5-8309-8863b426a803	07e5328b-665d-4b80-bf7e-cd2b3bccd1c5	5041cb53-994a-4725-bf51-735478a2b15d	7750
1e1fdc77-8169-43c5-849a-f1b3cd6805e1	b8017983-ceb1-4e97-a1ac-6e1c91035200	392ff2fb-c040-4988-a059-a4bfb755181e	20500
bb6ff26e-1546-4f64-a445-21f701133ec0	4be97fc2-838c-4f2a-a5cf-c706e5f86310	7b4cc89c-39bd-4be0-94e2-81eea53e60c0	17225
ba2f0235-f3bd-4a62-9cbc-b626516053ff	81987038-ecb3-48ce-ac47-8c8e15a3bd0a	a0894425-5b15-4501-82cc-539f5e18653f	14350
eb64419a-3d3c-4de3-b17e-439c4484ce30	237477e5-0430-4006-ba01-1b013f2b865b	4ad5c9dc-26c4-48f2-b8dd-b858829ff66d	5300
870381ce-f703-4e66-bdb7-7745c97d4934	55cd48fe-507a-4080-a833-b9881dffb3e1	754c8df7-e599-4d70-918a-c1b0c087da88	2200
82ea6b93-d896-4b37-89de-c9e0ab41dcf6	33eb0d2a-641b-4ebb-a1a1-7dcfc0b581ef	19d65a20-6165-4cb7-9744-b1d3336c95b4	10250
29808d78-e621-4a0a-ad9d-b24d25844794	6dd90234-4368-41e5-8be7-5a6322965667	0d0c5268-94bd-4340-85b1-6e916d468c67	20500
7f1976cf-f392-46b4-a5eb-f0d30d1b8bbe	50d5e7f7-590a-4ffe-b2c1-5f7be0a4ac68	56087e78-33cf-4548-a6ac-9764bf6e3a35	14350
23aeba1a-7778-4a31-981a-e4959b7b180a	c9a2622a-77ae-450e-bd06-c815cb527553	c5c407be-0126-4620-bbaf-eb6feaaf7f7a	9490
38657dde-0461-429c-9cdb-2577a9a7d78f	1c48121a-245a-4932-8b9d-57f075a2d003	4cd2cefc-8027-4738-917e-f185d2752b57	11500
2a27d236-dd70-4a47-872d-3963342a3568	71ac2659-d28c-4cdf-bbed-a938266cfee5	17566eb1-7491-490f-af90-214c9afccec6	23000
54c959f9-e173-4517-a667-90c01d1fe01e	b7ea67e6-67be-4718-9c7e-3e38e3797634	7191d475-b70e-40a5-bca9-89d6493a554a	11500
1ea4f1db-5a0a-4ef2-b505-245293058e7b	271df5b8-674f-4021-b90a-e11d40bb58b4	d2340468-504a-4933-a4b9-085b33953716	13000
400e0c28-b892-4767-a008-dc98ef022707	d60116b7-242d-4034-8b27-5cdb7fcf84f0	5c32a5b2-b86f-43c5-a91a-f96fc378af71	11500
e732825f-cf49-4b8a-be69-14f427fcaf0c	8eee38e3-881b-4c6c-80ec-2bcab064e1cd	0dfd8023-e971-4c9b-87ad-2bd5f1e18bdf	8100
cafc998f-8666-445a-92a8-7f2616768fa4	aeece0b8-e43a-480d-84f5-6a2e8f314c03	e180e826-fac2-4ed6-9da9-2d8bd3c00f85	23000
72367b7a-f8d7-4b14-8a54-def715300763	62d447c8-3534-4d37-a371-87207c0c2c17	a8499ff6-a782-499e-ad01-79a3750793d5	23000
8b26e4f4-e35a-41b2-ba28-0e54070766a8	b1bb1e9d-4218-43c3-b307-6be9d33a4776	063f73ca-7499-4252-97ee-0b75d84440bd	6888
46742113-225c-492a-ae64-8e726aef26e7	8331f2ab-e8f9-48cb-95e0-1766caad3fc8	c5c407be-0126-4620-bbaf-eb6feaaf7f7a	2602
34ba458c-65a6-4930-ba1e-78d5ddcb5c94	525f075b-1ed1-4234-b362-2a97d2bf1d39	074e91b5-92de-47cf-a875-cf94630695ce	23000
feadc5e3-1fc3-4b0b-928a-e033cb25407c	900117fe-998d-459b-a7ba-ba2614ef4a48	21f918ff-26d3-44c0-b3ec-087bdf210942	23000
54899621-7373-4038-af7c-07f067ea7b9b	4d4fc1ee-d0c9-4fbc-aae5-bd2a16bea02a	76c363db-e7f4-4c6f-b0a4-7f401fc8804c	23000
f782b8f5-2244-425b-a3bd-37d6cc0af4b9	1587156e-d1c4-4bba-9a42-f21cf3b9a74f	82c1d31c-4478-43cf-a36a-5487c2e5b006	11000
f75d2073-6828-4073-8d50-fc790c996660	178a3fbd-ce3e-423a-9ac6-67a5bfe2b0ff	922bc1b6-42d5-429c-9dab-4516b87aae6d	20500
061ec248-ea89-4c82-a81a-43670c72a6fb	ccdb20f4-ffc1-48cc-b154-2748f9ad4a21	19d65a20-6165-4cb7-9744-b1d3336c95b4	10250
3fcc0783-9ef2-42aa-ab77-dadcbb9b69c4	2adc5be2-1f90-4793-bec0-a2d5dafcc486	90367f31-16d4-4360-9838-5009224248d2	20500
44e86881-e91c-4bbd-b1ed-5b2cbddfcaf8	b01bb89e-dcd0-43f8-82ea-d960f52d9f34	eefe5656-76cc-4c12-bbb5-6b8b4ef17e89	5880
0bb817ff-823c-4074-b482-271bf8f23476	fbb1fccf-8da5-4b09-972b-bd214ca4a7c6	353cffae-e23a-4e3e-b85b-3ef439273082	5880
90311c70-d33b-4f4a-99ce-547ddd5eab27	224ca8a0-eff2-4705-a184-8b172996c034	afdfad1d-8cc0-41e2-ab78-620e01b757f7	5880
1709eb2b-4771-4abf-b62c-3f15cd641097	e3628ace-d633-413f-b4ac-b179a1c8f982	7d8d804b-c2a8-4b9c-9856-d62a9aa37590	5880
8a56cf95-956b-4c81-bd1f-3415a3f036ce	23867556-49eb-49df-babb-44642a8cb3cc	1ca1d683-f7ae-4b40-bc26-ddfbea02af2d	5880
c693f0b8-64c6-4f60-a1e0-fe18d6a0072d	90c92f2c-8d55-44f6-826f-014e7b67044d	8d362149-07b9-4bde-8053-08767ae3bd07	4500
a81ba0e7-5fed-4683-b45c-2ab99b6d3c36	13c49523-dbb2-4cfe-9c93-041b8a877f4a	6b316f18-0802-4220-86fe-eebd735e7356	20500
ad89237b-41c9-49bd-a752-27d83aad7b4b	c0c6ee3b-1fbb-4c0d-bb0b-580c39b560cf	eca5505c-fdc5-427a-ba9c-fa862b6f9d93	20500
69698b0b-1107-4f19-a4ae-a5421ae22441	ed37a1de-ed6f-4f1e-8d3c-5dfd40563fda	29858834-ebea-4db7-9e93-60a7db212014	14000
0c5471ca-85c3-4628-934b-5c8beaf52a22	089bbe5e-bb87-41c9-baa1-85e91b7a68e3	081bff46-34af-4c41-8418-8959de1eaf1c	10000
7b7fe5fb-f7cd-4897-b222-5b19bba9dbd8	28b9efa2-c1ac-4227-983e-4334a126c167	ed11628c-75c8-4168-b7d0-4ac8be437a6d	11500
c1e08e19-1f7c-4cd6-a7f1-89942f7dd897	eebeb2a3-e0c4-40a3-8d92-b13d2b6dfbb1	c44940b1-e26b-484f-ad45-4c24327999fe	23000
6ab26051-64e8-4489-99c2-e69f4b6b761b	7ed6b928-bf76-4593-9708-d7ab576ca679	3c5a3579-1fb6-481d-b128-d553f49a9f2e	1000
002c3aef-9e8c-4492-a475-f09ea0582539	53d4086c-0f9b-4c03-8a11-c581862ec6b6	920b123a-ce21-48ba-9301-73b3ff196865	10000
d9a8e53a-56ea-479a-b11c-9e89104c15b2	943e769d-6ca1-42dc-9549-14774e123f23	0dfd8023-e971-4c9b-87ad-2bd5f1e18bdf	8000
1440e93c-91af-4628-bc69-a2fc16ff6efd	a1cca443-645e-474c-8bbf-51f4517de302	0372b233-3bd8-4143-8368-7814f16db3e9	23000
bc83aa9a-8a80-4261-a908-c8451610401e	f2093e26-21bc-4e60-bba9-e54acc50cee2	28d85fe7-9adf-4408-aa51-f4a0798e215d	6880
fc77aebf-a8e6-4d1e-baba-a0ab4211e8c3	75501b12-b883-4ec5-8a39-43ef9cccfd92	7b098283-c6d6-41cf-8202-5d4f5158ae89	10000
d5346083-9bf1-464a-b814-f25fbc38cdd7	ef056314-73d6-46fd-b99f-25f4adf94190	081bff46-34af-4c41-8418-8959de1eaf1c	10000
a018eaf1-c35a-4f06-b99a-a9f514c0d41f	f96d21e1-a0aa-46e9-b6c0-4c0da86d2b03	c00d209b-1d38-4c07-a7b3-184c6c1f1e98	23000
fecf272d-0735-401e-938f-8701fea47341	41656f13-a36c-4334-825a-b21628c38a68	c00d209b-1d38-4c07-a7b3-184c6c1f1e98	23000
f8b84006-c75c-4d3b-a42a-e06693330705	63e7d7c8-2808-47b7-ac15-4ab9d117a9c4	a02eea72-03c8-44d5-beb7-2b8615a1380a	15000
86c1e03f-fd09-4f03-9428-96b12130253c	3b3b0077-5573-4af6-b9f1-616d2066d519	a02eea72-03c8-44d5-beb7-2b8615a1380a	20500
9f29305c-458a-46e0-b093-3cdb0eecf068	e9150e5c-3e22-46b9-9feb-680be42ed6d4	4432d944-fa52-42d5-964f-bb576487ea72	20500
150f3376-ea0c-48e2-ac54-45d11f0ed364	43bd7875-97c0-47d4-9e67-12b47ff1ff76	a02eea72-03c8-44d5-beb7-2b8615a1380a	15000
1bb1a332-e575-456b-aa3b-b5ace99564b7	0526fff6-e08c-4b48-b960-a093b0528004	566266ba-509b-4b5f-8e6e-a202fceecadd	15000
8afc3d67-1297-4203-98ec-34d802666bb6	32360433-edfd-4639-863a-eda133dda6d5	ca25fd7b-1433-4263-a279-b188fc01a923	7350
cb4ea57a-f36b-4625-bf48-fa1df7e8662f	87f351c6-4e3e-4d0b-ae36-02143200503c	9783c01c-82bc-4c09-93f4-9bbb1c827be2	21000
d9741682-3c8f-40f7-be60-d19bd17a4b6a	1f0de800-9dc0-4d4f-81b9-76af023d2b0f	15637a0e-13f1-4567-8126-b689c268cfe5	7000
f8338731-bef7-4157-abb2-6b8e9d8a6fc2	b3c5138e-cb89-4cf9-8307-6c2a3c0518e1	5f8b04cd-e446-47b0-82a6-e3725cd6b85a	20500
78aac62e-e49b-4c2f-a63d-87ee9fb18f0d	e75166ac-3d12-48f2-be4f-0c9d311ee626	176322e9-69ca-4840-94b2-0fa5ccde9f26	18620
253c6e95-a861-4c9e-92e5-009faa0a3be1	595b6076-408e-4292-992e-127821ff1c57	ee53d004-2d70-48c8-a519-3d27ab40513d	21000
3708eded-203b-4694-8eed-20bc06f34e6e	a3ef0ea9-ae7c-4cd3-9369-bee4fe07a3ad	5041cb53-994a-4725-bf51-735478a2b15d	23750
a50078cb-f677-4427-9a73-551d1a325ff7	370c9c42-bb75-4c3e-a497-f5ea72390365	374cd7f4-cc4f-47f7-9834-fa6252b0bf6c	23000
c2eae254-40a7-48a7-be00-1940045b29c7	d06e73f8-bc71-4849-b378-00c7ac951209	d200a0c1-2a8b-48fb-bf2c-ee7530072184	4500
e5207a8e-72db-4809-8b32-bc7aff0599d6	d770a635-0189-4501-8fe6-47cbdd16ff2c	db529897-d80f-4fbf-a72c-d528cd0fdc17	23000
5d615f43-f69f-4dec-a653-d0d0e69ea430	e5c3d451-c2a2-4cb5-8302-fd31d7aa3b3d	9168585c-1c1d-4719-89be-9f5c60364fed	21000
18f09bc3-7d91-4282-98bc-f885eaddc2cc	4d99237a-faa9-48d3-8ed7-977724af8542	28d85fe7-9adf-4408-aa51-f4a0798e215d	6880
5b66e758-d9f6-41b7-9a6b-2d4657e46eca	d4cb199b-4172-43db-8b50-87f90491725a	3149c29b-5869-4414-8725-ab673c4d2fe4	20500
539b33fb-a07f-4a7d-8ded-8524be16871f	fab969c6-db6d-428f-8ca4-c30172f6ce93	b7704c6b-05ba-424b-8a67-452240a3c8b6	17225
08072531-d951-4743-b382-2c155af3a84e	97d97eef-4941-4dcb-9162-cd1a4c979e7f	1292014e-31b1-4fc5-99cf-f139dd011eb0	14350
764f0250-baa4-4933-9da3-d33f5a94a5fb	6a8907e2-f8d5-4fae-959e-ee9a9ad8d4e7	1292014e-31b1-4fc5-99cf-f139dd011eb0	14350
2cc98a1c-5ee3-4eda-b195-e8e33b0eff26	56e85f52-fcc4-47d9-a357-80aabfe283d1	57be4b81-59e9-4037-af2e-d252bd807531	33000
16449249-4263-4113-8e20-ee7ec5b62303	8f2db033-5359-4260-aca8-71dad157c3b6	57be4b81-59e9-4037-af2e-d252bd807531	5880
e6215549-a3aa-486f-a701-ed5f53f2c6df	105c114e-b403-44e2-9695-3d910e6672d3	3d886b1f-e4f3-4b14-9302-ea847c5b14a8	5880
d30af90e-134b-4fc2-9237-d50d836e0d67	d0b2d21f-13e8-4c25-bd5a-339bbaf19158	89cab3d6-a1a5-4ff2-9c1e-91b046566867	5880
167943c1-1b39-401f-bac2-9155b59cf8fb	30263c94-f224-45d3-a436-b986512271bc	29de7561-3482-4f97-b26a-c626803346e4	5880
8e5c72df-2d70-4203-baf6-5a0eb57f502c	9f429290-63f7-434e-9fe9-a01dfe030d64	a7f780b6-ed81-4556-beaa-05bdc7be7ac7	5880
c5a9082a-ccbb-458a-8435-31fa7ad15cd7	597f9a03-9927-4c58-9530-3a8434d2b259	c10ddbc7-5fd2-4803-a63d-a2fefd8dbbb7	3600
2e184b5d-4ebf-4826-be57-9960607b67a4	fce12070-dd84-447d-a0c8-1ee30a75b3d7	10fb0423-8a00-4719-a29e-d79ee8ca7bc1	20500
a024c28b-bce5-48bb-a425-d8e265d53743	7073e0d5-297b-4cb5-b89a-9423e906b736	3b51dccd-ec35-4f66-a5fd-a7a192ee41f4	20500
9e592477-7f06-4521-9f94-47cc4a72e2eb	22237cea-c606-4b2f-973b-9fddf52cb66f	f29e72ed-80fa-4c45-a6ae-f88c44b5d4a0	23000
cacced96-da54-44ef-a27b-1b26a298dc21	be34aae1-1236-4039-8182-4df0e32fb37e	64692ae8-15da-4515-94a5-6d224bdc987d	16100
e693e650-e443-41d1-90d8-58d5d0f55035	5e88574f-c61c-495a-be6b-9c4cf142ed95	62211182-accc-41bc-bb95-c2102b0e4866	21000
8281c9ed-1cfa-4fe0-b0e8-62eb43824b22	c8a920b7-328f-4cfd-8052-56720505d482	808188d3-72a5-48cf-9543-7f5c6ce987ae	20000
4040a14b-668b-442f-af2b-e56cc7c57dd3	00631b86-0060-4d43-841a-756dc5bcba77	d77785d8-cd68-4b1f-bfd0-b07bd5342403	16500
8df3dc31-9373-4f45-9dbe-4df37f3e0e80	cb62890d-56ee-4182-8b2e-1fcd2375e506	b3ec9b13-a50a-4d0c-be92-f0a456f190bb	15000
dcb08595-78f4-45d3-8017-3d142950b5f9	bc1a6892-62d8-43a1-976c-334960bc07de	ccb4ca2a-1c69-4e34-969f-db1a0c990b26	15000
6dbe013c-7ead-4bf6-909c-a73e809e85ca	eb3ca0ea-4d31-4393-9c66-536d2c2947c7	6bcfd13b-94d2-4bb9-a794-ab36e38b9daf	15000
616d461e-bc0c-4ebb-8886-14268172ee26	7479efc2-ed42-41c2-a66a-4df2cecc87de	59724dbd-8aeb-49d3-96a5-c4de863721e8	15000
cb1f044f-1507-4f50-9b90-1d44b8d3a134	fdb7abd8-4f75-488a-88f9-88b6db956364	f191e2e0-475f-4735-9063-053f8b105b38	15000
ea8920e0-4c5a-4acf-965c-f64042509fab	217c8bb9-bff3-48d9-b5fa-cdbcee29d3a3	b96843f4-0739-4956-9448-4beb0ddb6281	16100
83523c4e-7e15-4554-a3a6-93d859681c21	3305323d-7627-40bc-97de-0c2acb051771	b96843f4-0739-4956-9448-4beb0ddb6281	15000
03f76a1d-4fe3-4104-bbcb-cd40df081199	13d83a1d-4e19-47df-8f0c-bb5d2ad8542f	fc2869db-0e57-417a-aa4f-e38a33e17b17	6888
6a1c76c3-1b1e-462f-bbde-64a3b0f34461	1f1f1106-29a6-4d80-b979-9adbcb6d5d2b	e8cf884e-4bfc-43b6-9af3-392a7e240845	21000
fba1489a-5871-4582-96a7-983dcbdc1741	8b787785-284d-463f-91bb-cbb73a57b891	43f1dd86-13d9-4fbf-9299-3e7bff452286	6888
31289284-536a-4456-86e5-29da025a7764	974a615c-8c01-42d0-9d70-00841653b05d	8ac0698d-58f7-4992-8250-be9f282d2489	21000
d46abad5-9323-4fcc-b8a9-4e00856efd37	23789493-659b-459c-92d2-a025be0193f1	e872c2b5-55c6-4e20-9cc5-fe7a822fce4b	18000
813864f5-5df3-4836-b3c8-7736f8440b8b	afa1a911-1147-46e7-ae04-7e4dbb5cb6a9	b88ee29b-2d91-4af1-970a-74e1ff2e68b4	21000
e09615e4-f0ad-4503-90e4-fdd16cf36853	d8f42b0e-e126-4ebd-aab9-5b41ce33784f	eb8938b4-5f05-4353-93eb-158a81e5a54f	16100
40e6eab6-2df3-4d9d-88c1-31c7ee17f072	0bf07615-7ba9-43f9-aba7-cda97f05ddc0	eb8938b4-5f05-4353-93eb-158a81e5a54f	9100
53d6fb6a-5912-4eea-ae2d-66a9e960c172	7b66f7d6-419b-489c-b83c-407d858ebe70	f3086900-4c67-4f46-ac52-35a9f5a1ea8f	21000
c8d44a47-5892-47aa-8142-f42f3da49c0c	9fbac8ba-3dbd-4130-91aa-1cfaa058a3d4	f7bee750-1092-4e13-9d66-a5f5ab97a36c	16100
5b6c6a5e-8628-4e34-8638-227ae5a36860	bdc973d8-be21-4de6-9e76-2ae6fd851af1	052134ab-b26d-4726-8ab1-e30bc06d5458	3900
f99ebc6e-7c93-4a49-b5d5-c81d09c58e3b	cd1d66b5-bbb2-4af1-846a-6860fdad20f1	5c32a5b2-b86f-43c5-a91a-f96fc378af71	11500
0bf7ca0e-48f2-48dc-b871-99af60c9bb52	65016fb7-6aea-4363-aac4-3d14ac401cdd	27948f28-b430-4134-b979-ab0c3a629fd5	11500
d35ab61c-58db-4bff-8547-980a134ca0ce	d0d18b66-bd2e-476c-89e6-ed5aebce902c	27948f28-b430-4134-b979-ab0c3a629fd5	22500
fecadf4b-8f3a-412c-a07f-a29dc1b9abd1	acd88065-8dd3-4502-b3cd-7f529b4a1e12	2ad74adc-fa5e-4ecc-9531-3cd9cb5bcf1b	10250
b8a76744-7f02-480e-bca2-d623d436216e	eb6a4aa5-9dde-4cf6-9db4-539144df7429	2ad74adc-fa5e-4ecc-9531-3cd9cb5bcf1b	10250
0b2f4707-4ed0-489c-a526-b4fc0ba1bfe2	82f2468f-a6e7-44f8-838e-d23cd0ed8fc5	b895573a-c293-4871-adb0-6a6db8cbaf5c	18620
cc164f17-13c1-42e7-9c81-4365d3eba2b1	5ec5cd09-faa7-419e-8c0b-1b4dca9a8957	fb394e37-ebfb-42da-89c6-205cda56383f	20000
d0d6a6da-0cc0-4ff3-9c92-38fe5c2b335c	be795ced-34e3-4a13-aad2-886c5af68bbd	318b473c-a3f6-4b0c-941b-173e1c752a26	23000
12273a84-659d-4d82-bf8f-8adf39f3b773	7132a933-db92-43a7-881d-acd166b90771	f3bdc02c-590c-426f-a563-1b011b5bd836	17000
b0703dee-d1f6-4738-8c58-ef78bd95bd42	0d43953f-8ded-41fc-b68c-ff2d6dc5cb9c	05c51828-ffc0-4b18-8031-f64adae22e3e	19000
5f2f5faf-c1f0-4253-a2c4-b789c2a202f1	84472aba-723e-410a-a0b0-e6e313ba3f53	bf104ac2-56d7-46c8-a9c6-c198a6da8299	5880
f1c4ff0b-9dfc-4979-9bfb-1aa7d918f59a	e99001cf-ee7b-4da3-a8aa-4559c3cfeec0	de0ee76e-cc45-4069-8ad8-573793ff1e79	21000
504f1e7d-251c-4dd3-92b0-b8f1fc33b2c5	252eb118-d202-4316-81f2-f71070de5e7b	8a64a35d-9f66-40db-aa0e-77015901868d	10000
4f10b11b-eda3-4082-b551-1c13214cd0b5	46312bb8-4122-4e14-ab28-b6b207983e53	9e213fb5-e421-4eef-bb50-759c9cb3188b	17640
b61f5793-b721-45a9-93ee-e15343fc1bba	d6597216-c4ed-4170-8ebd-0d453da93ed8	754c8df7-e599-4d70-918a-c1b0c087da88	5300
66f78efe-4531-4c87-9a21-3ef096c9d3af	b218f485-c31c-46b0-b82a-2890072f8049	4ad5c9dc-26c4-48f2-b8dd-b858829ff66d	9000
61ea4fe2-fcde-4039-b5bf-54ef41377e45	dcd98a9d-7993-4294-9290-19298cbdd58c	cca27a8b-774f-40f8-9057-4266130d11b5	18000
6cfedff6-e3f7-4203-97d2-9d456a495cce	d0602598-928e-48f8-8746-85fad0335cc6	8c9aaaaa-a79f-4511-a33a-234abc8dea32	18620
855c0fc0-da2b-45d1-a079-df9fd3018831	8e02345d-9462-43d4-aee5-1038ad08df58	7212b999-c29a-40ff-b1db-c0ac61249191	5880
1ae2af19-db02-47a9-9c31-2b2aeee557a2	35624d0e-5dbd-425f-ac7b-1320548c08e0	950da875-e76f-4c75-ada7-7c11105bec13	22500
a06c5c0b-47e5-4db4-b483-826c90e236dd	a4549574-cf4a-469b-bbcc-71d1526060e3	1ad0be50-1c4f-4a03-afe9-22547891a56a	22500
276cb986-74fc-4e4f-91cc-58605c5a63d0	3ca2a285-cd5c-4013-bdd6-d6c172381068	5f12e1fb-ad14-45f6-aef7-29b6f0190da9	19000
efcd57cb-3c10-4468-80ff-83f70611a3d2	a0e182cd-16c8-4577-91ee-8d7b652238fd	566266ba-509b-4b5f-8e6e-a202fceecadd	5500
101f6859-1f73-4b08-afa8-f79338741d17	7184dd68-4004-4a3c-a8f0-f7af49486832	c7e83d28-42d7-4b22-9229-60c9541c27dc	14700
2a898c0b-4eec-4cdf-8b28-e58f41f6fad5	2e02c34a-f105-4023-8cfc-1bf047361b49	de1b8e6a-64a3-4c61-96d6-648a048eaadd	19000
88d140a4-6a3a-4a7b-be0a-6ffb2ba912f6	9005b46e-a43e-4fa5-b99b-87042b7f401f	5f12e1fb-ad14-45f6-aef7-29b6f0190da9	19000
20deb8a9-bd40-47b9-80e0-c27da7b79910	264127ce-6251-430c-8fc0-caee8e3a06f6	689f0477-0cab-4c68-af1d-f7205079c2a4	18620
60971827-32bc-4fcf-b7e4-f3b883b599d1	43d20efd-4594-4761-8601-0ea898eb968e	39fb752b-8c99-491e-ba77-87b1f557f2c8	20500
66e13d5c-4f19-4ae4-b874-e716be233fa2	3891d271-c36b-4d02-a378-1cf0eef2d4d6	689f0477-0cab-4c68-af1d-f7205079c2a4	18620
cbe6d759-5c37-408b-9a2f-32025f78236e	7a2f5f97-2e4e-4eae-a01b-c3a401d90f42	ce2159b5-c945-428e-806b-10f13ed2dd25	18620
f87ca4fa-84a5-4d60-b76f-97f48cdcbdbd	d57ab426-8c8c-46ed-846f-ab5980a3478b	689f0477-0cab-4c68-af1d-f7205079c2a4	18620
6892319f-6689-43d3-ba7a-a4f96acd480d	0bc9b899-450d-43cf-ae74-ac14826c3ae9	ce2159b5-c945-428e-806b-10f13ed2dd25	18620
d7bdd14a-0e2e-4d92-8c86-eed9190500c1	602d4683-79ea-4bbd-a228-06bd034c22eb	cf11464c-a7ce-4be7-aba5-f12b10980b5f	2200
204d75e7-586a-44e6-ae21-e6f37b77c9b4	82b0b4ba-c838-435a-afaa-e8396143f0b5	60178a8f-7faf-426d-a236-136989e39fa0	21000
c484b284-d7f7-4bf2-bde0-520445fcb121	fcfd5372-9aa3-4445-962a-c1fdde5b05ca	1b285032-288e-4d90-ad75-d032a6c4b145	5880
282c4c13-7102-4352-b1d1-cacc81a41f68	8313afd3-8c3f-4eef-bf09-73e5b1677c34	66dd1e8f-7ae1-40a0-b2ce-978ebd0b1d6d	18620
74812441-946c-4553-8dd2-9438c0372242	ebb8c96c-721f-4833-b67c-653c907467fb	8c9f9130-d861-41f1-9959-a712e355227c	16100
c43991fa-663d-40a5-a282-f84f6b00540b	0d93597c-f7d2-40f8-8d1b-49a781c59aed	465735b3-1505-4f1f-b1aa-a5e071a47d90	6888
df1c9755-2949-4ffc-9870-d5cd49419bdf	88d0530a-cb4e-49c4-9577-5f11f5b6eed7	8ba0edd8-cdd2-45fc-a586-41f44146fa83	6888
e5cf4a99-e685-43d8-a53f-6b2e813a564b	ba82b0b1-0134-4bdd-a350-05971ca03643	feb5ab51-828f-4c0d-b963-61058b333fbd	5880
bcbb3989-3601-4a2e-8474-f2121498c440	d65a5998-59a2-4c5e-9f39-a45ffb07e862	e10d2e22-b3df-45a9-8d01-579651c8a513	20500
f3a86751-a7a1-4dff-bf1b-ccdc2810fb1d	fc9e097d-78e8-4e4b-b7c3-42bcffaee8e7	c5d6d46d-57c6-4a29-8de2-2b48c77d9995	15000
cf1a771f-478d-42c5-9dd7-123f38eb352b	1e5d4252-88b9-43e6-bc0a-23b362591d43	e10d2e22-b3df-45a9-8d01-579651c8a513	20500
44188a30-3b6b-4600-badb-6b80fad60002	dc879ea1-90bb-45d9-8cc5-03930f15dd2c	689357d1-71cd-4edc-9a78-98e267c6229e	15000
caca33c3-da32-4a32-b065-3f2a359d5f94	79345a10-5051-4a9a-b655-fb553a50fb79	6f3ce474-2ceb-4e89-8b04-09dff39775d8	7000
f2dc1589-1976-4df2-a658-b4d9cb35128e	7143915f-f811-4d0b-a181-e1034e0f24bd	39c9974c-c765-4a10-8afd-8cc059435648	21000
d5437dfc-d4aa-48a4-bb39-d84045d620cd	bac3f07c-1d2f-443a-91da-cea8b27ec748	df6b75df-18c6-4bfe-8df7-6e98e725cc76	18620
8ca7d870-1cf8-49a5-a13b-3d8ed3aeb787	c86ef80b-2687-4899-b723-8842a0df3300	df6b75df-18c6-4bfe-8df7-6e98e725cc76	18620
d76c00f1-9f84-473e-a449-18a22735a164	7ab724f3-e56d-4dd3-9ab7-d7daf97dff4b	faa81ceb-bc2a-4c1a-a807-0fcb45a956cc	20500
69c50414-5071-4393-99a8-dfcf3f397761	6a63ee42-b350-4cca-98ec-4cd6780def76	8ad631fe-d9d0-446f-ac22-573554f7224e	21000
0b4bd21c-d195-401c-b33c-c6a3dc657310	ec2d2618-f128-4058-8712-d386551460c8	8ad631fe-d9d0-446f-ac22-573554f7224e	21000
7f23ddb8-f154-4182-b467-a4a4796ef65a	5bfb9cf4-efb9-4925-a62d-624540be3717	4dd32ba4-9340-4db5-9b0c-3e77bb5d9a8b	3800
51e66d59-d889-4c29-b8fb-931f91c8cdf8	d61f5dc2-6b12-4f87-9cb9-28063ac6dfd1	bbcfec85-562e-451d-87b6-475012cc33ac	10100
1f8b63fc-7988-4fd7-b152-1718506304ec	39278619-c354-4141-a3fd-fc19523b059d	8757f16a-5ea8-42ea-a444-a4352a0cf244	20500
bd0409a9-b85f-4a7e-894e-1f710fd0b12e	56991737-e1ba-4c40-909d-8bd32debf25f	bf527f1f-074b-4b0d-9c02-b63e409097c9	20500
5cf2be11-68aa-41bf-ba92-b7c2c7f91228	1769c9c8-8c65-4f95-a534-d797321ed937	b12e89fa-9a42-45a9-b31e-51806afacbeb	6500
d3f7f10e-ab5a-4ff0-9dd2-f309d3229025	72daab9f-4610-4ce3-a3ce-7a867f56689a	7caf87a9-f69a-4e81-8ef7-77346a3b8bb6	23000
b44a3e86-f6b7-413a-aa3e-002e6469c59a	12c99942-621b-4e70-a63f-d8c1b4d716ee	18a0001c-07ca-4423-8891-cc9daf270f3e	23000
b49b2d61-f164-4947-831c-8212f8093c15	4652b166-1d18-4a03-b3ac-d12bb0fbc89f	a858496d-ef98-4dc6-9142-9cf5a79cccc8	11000
4e936cb8-cb9b-46a4-afdd-3a47b6aee402	2a716a16-696d-4970-8625-d4de22e8a5ec	d390d62c-2d60-4d36-bf88-f7f0bbfafeeb	19000
a8067672-76ad-4c2b-8e5f-0c38f061312c	0b83f306-d556-4101-a969-932131e0a3d5	058b4c06-fff4-4b78-bd42-60e74f144cc9	19000
b1a6d683-9457-486a-9d51-5c835c3921cf	34ee7aff-1bf7-44bb-bf0f-a68d392ef19e	0c140091-4d2f-48f5-b41a-ba02c4b8bab1	10500
db28cd02-27ae-4a79-ab95-0fefdc120716	88fff028-a23d-4b39-afed-c4c36f5de5fa	d20c6bac-29c6-4f64-88e0-411e4d85b8c5	20000
ce578e18-d29a-4a3e-81ba-d2180bb38d6c	ccb78585-d766-44e8-a1fd-51b65bbba0d5	d41fe332-1140-4184-9939-1737d5a34adf	5880
e72dad6c-cf06-4b08-8cd1-2beec92f42a4	469d9883-b3a8-4e4e-926e-8122eae1ffec	15637a0e-13f1-4567-8126-b689c268cfe5	20500
d5c3d198-e862-4074-9252-59406dabd9bb	f454b0a1-3215-4ad1-98b3-6c40fd42bbf2	15637a0e-13f1-4567-8126-b689c268cfe5	20500
191807b2-7547-4d96-ad85-c1064ee901c4	59f592a5-742e-47cc-ac23-135d7769d23d	e1a11d2e-9af3-4b6d-a438-886607337728	19000
4f3bb52f-1bd0-4257-a7b2-0b3a02024820	3374ec7d-7221-4dc8-9efd-96a2a100556d	5774f812-4446-4efb-a22a-3533fc7d321d	14350
d65c6118-8a55-4537-864c-5e4840885090	d6b00b0a-8c9e-4780-a352-ce7b4f76bf45	9287b3b8-5602-4113-ac13-2f87e0a04878	5880
cebbbfb4-67e6-4b42-84b9-84c764412a75	936a5868-cde7-4866-a9c5-5ef359a8fdbd	6bc6b220-1a75-41d7-bdef-962cde04c4fd	10250
05c309af-f27d-4082-8b64-e978d4eea1e4	fc822aa9-2c29-4610-9b3d-f87973c97810	6bc6b220-1a75-41d7-bdef-962cde04c4fd	10250
bcbe954a-a515-4366-af2d-30c03645cd4c	5be82a0b-34f6-4e6c-a94b-fd3240596ee7	fc0cb33a-740b-4a1d-8431-9a76f279bedc	16000
59bc6882-d816-42ae-867f-4c17ce71e635	f5325b19-ea41-4afe-9bfa-2df486dbf035	eb8938b4-5f05-4353-93eb-158a81e5a54f	1800
9eb4123c-b03e-476c-8dec-44e6a5ac89c0	e1b65050-6003-4301-9130-7d58d4b6fc67	ca60d7d0-f774-441e-922f-a5440d6d3aa1	21000
f88705fd-79dc-4df0-ae59-240195056b01	88d78f46-5c39-400b-850c-a9207c51e5e7	7e2d9187-d5ca-4e07-baeb-21d51a6130e9	18000
8a42161f-c6b9-4c58-903a-5189023c7fd8	34513e3e-13d2-4c41-991b-d977ede145e8	6bc6b220-1a75-41d7-bdef-962cde04c4fd	10250
37160dda-326d-4bd1-b925-471a373c481b	90ac4a1f-4523-48d1-ae58-4fcc7a6c69c3	6bc6b220-1a75-41d7-bdef-962cde04c4fd	10250
94ccdbcf-e2bd-4639-af44-ca7437766246	d6a96aec-4f55-4e47-a842-9e8cfe32fdff	97805f94-b301-4eb0-ad2f-f9a8b295d773	16000
47eded4a-e8e2-4f30-a01f-54da6bddc0c0	96b86a2d-ab9b-4b97-8e7c-baf518e68e20	4dd32ba4-9340-4db5-9b0c-3e77bb5d9a8b	2200
200cc89e-fbf2-48cd-bb5e-478819473271	2d975302-534f-4b4a-a5a8-d3501aa8ce89	5c4bc6c5-1ebe-43c9-aaef-b909663d71f2	15000
ff07428e-f077-41f7-94b9-f6d378671702	1e76290b-cc19-4423-9b0e-ffcb387fa72a	c77d150e-e9c8-4d76-839f-2bb8731dfed1	17225
21731c3b-0efb-4d23-8ccb-dea9b6c0d90b	e1ad03b2-c2ed-46fa-adc7-2573ce5568af	5577dec7-527c-4fb0-a242-326644b1153d	17225
187249de-1763-4912-a003-0ac7a935c69d	a79cd64c-d38c-412b-b165-d00fe9e6d065	63ab7323-f55a-499b-8602-46bbdab5274e	17225
c80ca66b-6184-41ec-887c-1a652a55939e	3e4a592f-2589-4271-82c3-a10f0640585b	03f82d0e-7f49-48a7-a278-43c324954a02	17225
14cd71b8-d5c3-4f4b-bb2b-d7dfd9ba5b7b	d5923741-d5c1-4747-9a15-98451cbd0525	5005ede5-d29b-4eb5-a877-ba6b70689e9d	1395
1e6ee984-900a-408f-bc15-96a49b64c5d1	7abcf87e-a3a0-4ea0-bf6c-71a96a1b153f	5005ede5-d29b-4eb5-a877-ba6b70689e9d	1395
0525f508-9199-4a2b-a536-cc164388a10e	128b0c9e-a99a-4ca2-a5e4-f75456192471	6b316f18-0802-4220-86fe-eebd735e7356	20500
ab553ee9-74b2-4c23-a3aa-06dd7d6347a4	475d6547-3dd0-484c-8ae0-e40d9a365eee	7e2d9187-d5ca-4e07-baeb-21d51a6130e9	18000
d2167ad4-d00d-47df-9577-db295fa94e99	54179982-f6bd-469a-b5f1-4a65689efe1c	4035bd4d-3684-4b66-a6d6-114ba57c545e	10000
a2cf7231-65f8-48c0-bef4-0ad42a1f97ec	22574f9a-339a-4e10-ae39-40c549508ef0	6779b81e-980b-48af-9ed7-1d3fc90d4bed	22500
3bb6c4b6-2754-495f-9510-3707cbbc5ab9	efc11087-98e3-4e57-8299-a4125257781f	6779b81e-980b-48af-9ed7-1d3fc90d4bed	22500
70188c11-6ec4-4e9c-9efa-09d13e6aad41	4068a512-3f04-4916-9aaa-96cd2ca7a4b6	23cf0eb3-bccb-4172-9272-d0f9f7271db0	22500
ca6218e5-56b3-482a-bc73-bfaffd2ba03a	b89cd41b-5c88-4517-b005-fc50a0a2abd3	03f82d0e-7f49-48a7-a278-43c324954a02	18620
e2253b02-30ed-4ef9-a838-0635bd8e598c	d7e04ed8-1f66-4abd-9728-1f8bc37e5abb	5577dec7-527c-4fb0-a242-326644b1153d	18620
9691318e-5df5-4df4-88e7-c5aa837fecf2	a24f8363-07ac-4415-aa06-ac1f32f100cd	63ab7323-f55a-499b-8602-46bbdab5274e	17225
bb72316b-2d64-4f60-acdd-f304cb5d27aa	f3eb5f4b-d17b-4776-8f22-f52f7da1ec21	03f82d0e-7f49-48a7-a278-43c324954a02	17225
24ce54f0-3509-4df6-9365-b293814fd196	da59183b-4dc3-4261-8e6a-2d8bfbec4092	5577dec7-527c-4fb0-a242-326644b1153d	18620
338cabcf-ae1a-4c83-96e0-077967a255c4	b85b77bc-64d9-49c3-b691-0b2c49a39f5d	7a158a6c-608e-41dc-b7d2-2113f95914cc	20500
b98091be-6efb-4d81-826c-5ac86e137308	4093dafe-0be1-443f-8bad-a1e9ff8cf884	ed11628c-75c8-4168-b7d0-4ac8be437a6d	9000
0ace3bbd-3d10-4741-9a05-a1810b57020f	2db2cb51-112a-43ec-bdc3-3c366302b0eb	fd3b8af6-3794-42c5-ae60-6f1655f0a385	20500
f9806313-8706-4fae-954b-2f37bb21d546	6b3b9d46-8392-41cc-9bc4-d3aadb934287	9cf198ad-1808-4d22-a7c5-338330856b4e	19000
94521009-8207-4e43-a24b-3c1e79c414f0	1040e8c8-b793-4290-b8b0-60fa08903f97	00b6404d-0232-438c-8c91-bacbc2dbf489	6000
52f30642-1666-4ecf-9bee-d9cedfe63b58	08cea66d-3801-410e-a2dd-ce59dbf55884	0e599a59-9e13-4d19-8137-1ba375cbd607	22000
12fcca1d-073e-4d3d-a67d-86fcf72b0730	9d7afab4-ab7b-48dc-bb5c-a642ed4ed544	d200a0c1-2a8b-48fb-bf2c-ee7530072184	16000
720e407a-3e31-4d0c-aced-e1d74aa73cfb	dee4ea35-6808-4144-ae44-eea9a61f8747	374cd7f4-cc4f-47f7-9834-fa6252b0bf6c	11500
7b6a1a58-2c7a-45c2-8378-8112433cd002	2be05a77-2d36-4322-beca-3a0f033fc717	0dfd8023-e971-4c9b-87ad-2bd5f1e18bdf	8000
3d69d314-bad2-47de-8f94-a62431c6b73c	f69cd63a-b5c7-4793-b168-87cefeab654e	3c5a3579-1fb6-481d-b128-d553f49a9f2e	21000
6dfee667-a7e1-4743-8c81-f48351c0d462	879e5701-14b5-4358-9ab7-9c96b7db4487	c44940b1-e26b-484f-ad45-4c24327999fe	3000
593c3143-5346-404b-acd3-cfefede0933c	7d7706f1-ae3a-4c73-a9b7-84330314018c	cfe805ad-c6f6-4321-9263-cdb61ab356cf	23000
ca5a612e-fd65-44e3-8092-884e6f4a6406	5fca9a37-8fde-4996-8525-f5a346cd42e5	00b6404d-0232-438c-8c91-bacbc2dbf489	9490
a6f3e07b-35cd-479e-8718-db5ef898bd2b	c6f803f2-0d4a-4572-ab90-3d6551b442e4	063f73ca-7499-4252-97ee-0b75d84440bd	9490
cc8413a0-4448-437b-ad76-439370090b73	249620a8-50bc-4e13-b739-b9113f28b75a	c5c407be-0126-4620-bbaf-eb6feaaf7f7a	6000
98cdd9a3-ce38-4dda-9ad7-8630d2f46017	03af8ca2-3d30-4c6e-a051-f429f6f5f549	00b6404d-0232-438c-8c91-bacbc2dbf489	9490
d3807fac-6cdb-4772-a03e-078072cf446c	ab191708-4d2a-41cb-af74-b72840c6c958	063f73ca-7499-4252-97ee-0b75d84440bd	9490
96023da8-b1ea-4380-a400-ad5a38a36af5	322b4bff-0b53-4fc9-ab38-ad82d68c177f	aae99efc-71cf-4336-acc9-d9b39c4b996c	8880
d6416787-2fc3-4a3f-86a3-0719f7ed2806	38dbcc71-653c-4350-952b-89e1a4ff1591	ef7a7353-ae34-4f5e-b6e5-5d20030ed5bb	16100
5c0c57e5-6c11-4190-9a83-efd0de7415d0	8bfa74c8-7e00-4e60-86b1-329fb207a6b9	ca25fd7b-1433-4263-a279-b188fc01a923	7000
0443df8c-087a-482d-afe2-0629a6e67c17	4f4981bb-9fd5-49cd-8d7f-d4b17409e9a9	d8e264ce-2c70-4190-884f-487dacad596a	5880
4ee39a20-8f65-4511-8052-d6cf2e368da3	2192a386-2409-4feb-a376-a54e8bf7f090	d8e264ce-2c70-4190-884f-487dacad596a	5880
44121271-55de-453a-9bbb-350a647538ac	6c5f0bb0-2f16-4f15-9ecd-09ada22d5bc6	5563ac04-40e9-4ddb-83db-fa8ae9b66493	5880
dac9a88e-8208-48c4-ac43-b005dd659072	404ab586-3a14-481a-8bff-4b27aeff3d8a	8769f12a-4c7a-4c11-9ca7-528d4faaf675	18620
9e93ad54-2490-477e-8277-be4c5f62a3b4	93e4c03e-128d-4b83-880e-790a4c0e3835	5041cb53-994a-4725-bf51-735478a2b15d	18620
878d52ad-12cf-4979-82e3-b7d91a3224f6	474c02f7-d903-4e0b-bdb3-c38a23bdf322	eb8938b4-5f05-4353-93eb-158a81e5a54f	4200
9847fd1e-c913-4bbe-b7d5-25849cf5b843	3fba5770-99b4-41e4-b3b9-477eb60ff667	5419d607-a583-452d-b2d2-2839ad15a41d	21000
32ad123c-180c-4af3-80a7-3e2fb36f523c	94ccaac1-077a-4af4-875d-e162f354efee	8777ccee-5124-48e5-b023-fb6ffa0a878b	21000
41ed96cb-71bb-4dbc-8277-20846b05fe9e	3b5cbacd-ff02-445e-8fa2-1a40c7bce2e4	c5d6d46d-57c6-4a29-8de2-2b48c77d9995	15000
d70f89a6-8449-455d-934f-1a0514814a04	06af93db-197a-43d7-b20d-ab60bf8d09a3	2552afbf-f34c-4704-be6a-64a631af58de	10000
7b4abecb-46a9-4b23-bf07-a49cb347c919	466429e1-1d7a-4208-8c27-e4928c447a21	be18bbc4-d36d-45df-ab80-deda9f7af064	20500
e37b9741-ffdb-49c7-8c16-ce77d894dc6a	98069cc5-a1a7-4486-8a5e-d8d7069ef95e	cd6b8233-f018-4e47-b621-3f7d92abca6d	21000
d144d270-c7b5-409a-8fd6-3929603b423e	1d591525-bfc3-4194-a1f5-77c37094d185	93fe1aed-e383-4fb6-ac63-8225de13b8bb	10000
a059f9bd-bc00-45c3-b8ff-079381375eb4	0290684e-eac4-48aa-9566-c523100e9a8e	d98a07bc-d3c1-4299-9ce6-c56152f356e6	22500
f1375d15-90ad-44db-9f4d-0bac0cdef8a3	3a205ef6-c490-4547-b956-6ec7147cd7f9	a58ccf2a-134e-4690-adab-0e037ce0f881	20500
ba0c97e4-b83d-467f-a8df-4b6bd2e579b6	cf5c6305-fcde-47e1-bfd0-5d3dc4ac4494	2552afbf-f34c-4704-be6a-64a631af58de	2700
85aa1402-6d9a-4ff1-bd62-8957ce1934bb	7878707a-3553-4bd6-97f2-067258c3e905	93fe1aed-e383-4fb6-ac63-8225de13b8bb	2700
4cff7b68-e809-4c91-a1c4-79e85e141e27	e1ae6fa8-fb8f-4704-bd63-f133a02791ae	1362c168-4ff8-4e2e-b38a-8d8664e0dd7d	6880
620c1b15-af5a-4745-bee4-42d18a319445	e26aa1fa-c9e2-40e4-af37-77dc6aeaa19b	b8dbbdf4-99ee-4711-8d87-1332a8185976	6900
8d1d58d5-e272-4637-8f1e-a30911cc5b4e	0accfcd7-bd53-4fe1-a19d-a1421cb80a6a	85dea7b4-ef95-4479-ad38-9cb1fcea9a27	16000
0f226ccb-2792-4b9e-8ecd-7661edbcff82	6108eb54-f170-49eb-9d7f-8f824619d38f	30df18af-8f21-40f0-9590-a91a822ec876	4000
804a4c16-3a78-4b4b-9d8d-803ba4595c9d	ca5b1270-d32e-43bd-9749-56872d04e112	30df18af-8f21-40f0-9590-a91a822ec876	4000
cac769fc-cd0c-469b-adab-859c30a80a73	1c206a0f-fd4b-48f4-86a7-24870f3e139b	5005ede5-d29b-4eb5-a877-ba6b70689e9d	17225
fe06b075-97aa-47db-bd1f-077acb92512e	559ec847-c9fc-4cfb-8577-970c0d151847	317fe684-e324-47d7-8f78-4bc1d06647b0	6880
04ba1b69-4858-4f39-ae24-f8b4932b5f09	8f8dd9e9-2a0f-4619-9e47-16b7fa8f0c78	4eb89db6-a215-487f-beae-46cf802f630e	6900
6a1eb1aa-5960-4d11-857d-58a5d0e906e3	7a7cf7c5-c7ad-49b9-b967-a76d0cbe0bd8	0dfd8023-e971-4c9b-87ad-2bd5f1e18bdf	8100
c6ef6f29-a576-4b3f-9c2d-f79e89eb0bac	50485444-e4fb-4355-8f56-fac8a1da2775	c00d209b-1d38-4c07-a7b3-184c6c1f1e98	23000
8b71a0af-e6dc-4022-8ff5-7364ee929f07	5d4e591a-020f-4069-91ad-d29ed01c5689	eda0e521-86b6-4fb2-ba0c-089376de47d9	21000
1b74cc70-acb4-4b04-a9a7-1efd68d83bbb	c469dac2-89e3-42c4-8a72-ed202d28d880	685b7454-6a6a-4611-b791-d9411c551bda	12000
e3350918-b22c-484b-9d4d-5522c6d5e990	b70a2518-c3c8-41ad-b99d-1930b013868a	bbc5a121-763b-495e-a314-436ba34b08ba	12000
62aff1d8-3a4e-44fd-a896-fd96a2e5ebd1	0149f26c-d55d-4ff2-a7c9-8300f91cfa27	9163127c-28c6-429d-b103-1b372b7402a2	17225
128688bf-a12f-43ae-b7a9-4612f2cb1292	956eb6e0-c1f2-4b05-8c00-0824f4bcb752	8118dc98-e3f8-4db0-85d1-fd386d61162e	17225
ee5286b9-d7e6-4d9e-8f16-c85c4716a01b	6435e2d2-d5cd-4c68-8e43-1994ece81247	cefb4ad1-f3b1-47ee-ae1a-4c34610eab91	17225
a004134a-5ddb-42ae-bb94-9106bc13ff34	425904f2-3d7c-4e93-9e46-db2c4ba669eb	e971bb0a-e364-4311-9ad2-a99fc7b31892	17225
c49adbd9-56d3-4a8d-b169-bed191bacefa	d9d434dd-71aa-4086-bb6f-0441499c7e63	f8c2f539-14cd-4deb-871f-6b2d54618252	17225
20d73761-5d3a-442b-ac49-2b49ac1a0477	bd51451f-d591-41e6-8826-3ea321d73b2f	85f07c45-425c-4d2e-886e-c051cb1dbe32	17225
8200b90f-e574-4090-9b29-d5d6ffd4956b	97ebc181-821d-414e-83de-0742f0d0f7b3	18baf5ae-f536-4740-9dc8-eeb37bf095fa	20500
31a2fdd1-138c-4161-ab90-c8c26a305503	22a4e49c-713b-4d6a-a2ee-42320cd26843	75a7bdd3-58be-49da-bbc3-3376e3cc56b8	20500
fe8fabc3-457c-4fd8-b596-db6356c710f9	e8752893-be57-4ba8-a98b-9913e12659de	5e407453-c13b-48fc-81b4-d8ca7af1ab87	20500
d8a5a669-c458-47c9-9cf5-f35918854d04	5400b6fa-5178-406b-ac2c-3801ede7fee2	77ca58a3-7bb8-4c38-b250-fa12ff5b23c3	5880
03fe0c7d-3045-4053-bfca-a5e4df84dd29	9699a35f-16f1-4f94-bce0-2ece6240b0f5	d6cc303c-3c43-4007-9e63-468c75c1ab7b	23000
09eb06f7-ba96-472e-847b-1a729d9368b4	0c3547cf-331a-4d92-8ada-c371ad024a95	60178a8f-7faf-426d-a236-136989e39fa0	21000
fc14934e-b2f6-4b71-a372-ba3a6349ccb9	2e38973d-0899-4bac-b942-def47af86df4	8d64d280-8ec1-4f8a-8797-f51bd3435062	6888
f33641cc-e45f-4494-aa73-950d4be27305	e9235b26-0bf8-44fc-bd53-91949322c533	0c5f9f36-8189-4706-88e6-1da1706a6a10	20000
746643a1-6fd6-4bda-b764-cdc4c4635a40	0f8ed3a8-39c0-4bfc-8c0b-e65b7e434490	95356fcd-5e46-465b-8c63-77f018ec761b	14000
91eae314-ed86-45fa-97e5-308f0f3152b8	9d1787a3-2603-442b-a1ac-141ec6365612	211be7c9-53b5-43cd-a557-c0802f7df525	5880
e472d8ad-850a-4810-8b3d-20d32c22e281	dce7e08a-9434-4ae5-bf45-ff03b92038d2	211be7c9-53b5-43cd-a557-c0802f7df525	5880
1fd91d26-a7a8-437f-bd0f-282b3dacabda	28821386-1c91-4a57-8a2d-534fb9bd9533	211be7c9-53b5-43cd-a557-c0802f7df525	5880
780cc508-1ca7-4182-aa66-fe3e726ade4b	54b7742a-af09-4172-9f0f-f7117d3c311d	7caf87a9-f69a-4e81-8ef7-77346a3b8bb6	23000
1f466ce8-4edf-424b-b7fa-6e249d9ebb6d	6ac1423c-d7cd-4ae2-9f6e-e450cd612ef2	0c140091-4d2f-48f5-b41a-ba02c4b8bab1	10000
6d54c1d6-ab32-40a5-8041-50626609dea4	2b26bbf8-5e33-4207-b443-edfd914d13ac	ef3311cf-3f35-4271-ae37-ae59595853c1	20500
5aee177a-cd38-45f9-b3ec-f7976d8486d4	9e48790b-5511-4915-99c8-9ce028c3b535	3949b818-03af-4b2c-aba6-f4e0461305ee	20000
74d75db1-e397-4d13-b0e5-f329a15d069c	fe630b6d-6f46-4aeb-ad46-8467c1cdac08	a858496d-ef98-4dc6-9142-9cf5a79cccc8	12000
b48f7651-587a-488d-9ae8-1e634d3af474	693be7dd-5c5f-46b9-9425-57b8c97bfcc0	84abe795-3c90-49be-9691-71e0a851e0a6	23000
ddf54b9c-aa5c-40f3-9df6-1288f2394bba	8fc761a3-6745-4a86-b193-4e50856b0c6a	259f9464-c722-4c14-b2a8-124021d68ecf	20000
426981b2-08d5-4b10-970e-591eef4ca4cc	272e9b0e-3e93-409a-a90c-4a5aeef560cf	bff1425a-b9db-45cf-b027-a9d60c472515	20000
5b94001c-83d5-4425-82f5-d4abd85fd4cb	844ee523-1d2a-4947-9f89-4822d8a1eed8	34e25207-666b-40bd-93cf-4b3d0847255a	20000
5a48c64e-bfb7-4f3d-9e58-60bd32eb479f	3a653775-a21b-4d70-89e8-65c1d085faf4	65b343e7-7a1e-4895-8682-43102fe45fd7	17000
3a7f14b3-61f1-4d18-9623-3601cfea5036	c07205b3-1eea-48ad-a7c6-8055c5937545	374cd7f4-cc4f-47f7-9834-fa6252b0bf6c	11500
67e0f6ea-d331-46bd-bdee-8107f67a9fb8	10e05c98-25ed-416e-b4ba-f547a5771457	3b17a11e-45fd-4a5d-abc8-753fe482e052	1500
e81b48db-3ff9-468c-a723-067ea4d23683	b90fa635-e957-4c16-9fd5-d1248ac66861	374cd7f4-cc4f-47f7-9834-fa6252b0bf6c	23000
04aac231-20d2-45f4-b1f5-b187c35a08a1	60b0e35e-46c3-41e8-9828-6711fa0d1b5c	a1fbeecb-025e-4a14-9bbb-12b5ec06d2c8	16000
05bb669d-3914-4dc7-829d-d64ac97c010a	a77b2e93-ac2c-4729-befc-eb2c03b9a9c7	d200a0c1-2a8b-48fb-bf2c-ee7530072184	16000
34e0727b-d576-4053-8c3b-f673d673e20e	0833b8f5-c40a-4d4a-a7a1-43f2cde2f89d	efa916bc-d79e-4988-891a-68b143103cb1	2000
091214f5-29d5-4b1e-a61e-d2799a030eb2	f8538acb-1d85-48f1-810b-988f522ee544	5eafc97c-fada-45d4-bd9e-9e26cd1bad0e	21000
4aef661d-0fbf-46b8-a65c-882ec1a1a5ce	9211c070-c422-40ef-b6a5-50e0c98c7fe5	3c5a3579-1fb6-481d-b128-d553f49a9f2e	21000
e34fdec2-d4b8-403c-a368-da460ed665d1	a8ffa75d-b955-46ce-acf3-c1bc8a596221	c44940b1-e26b-484f-ad45-4c24327999fe	23000
4a0282d6-8ca9-4702-ae92-7d7464e3e50b	bc94ba97-16fa-4a87-bf43-2b48777b7e4c	71abefd6-8502-4298-ad64-e98aaf1934a6	3600
08f88def-c0f8-4d41-a63a-3c7b0d2936a2	aeeca655-6d1d-40c9-9222-79aa8c644c53	ef3311cf-3f35-4271-ae37-ae59595853c1	20500
8fbbffe0-9aee-408d-ae11-4c1e448ad66f	4117aaee-3a56-4b16-9778-f9967c87325b	12828e7d-6fa1-46eb-a208-114ae95c5c08	15000
4809c8b4-ef03-423d-a134-9cdd8ddbdf6a	a921721b-c249-4bd2-bcf8-ad7043337635	bbc5a121-763b-495e-a314-436ba34b08ba	11000
14e7a726-570f-49b8-a45e-d3a193529388	efddf352-63d4-4489-81c0-4a72bb330c4d	e8e7f0a9-164a-4cf4-bce1-569ca4c0d3b1	21000
16da37ce-757c-4c84-9551-cc68e4b234fa	180af525-90ae-44a4-ab32-c609ef05df04	12828e7d-6fa1-46eb-a208-114ae95c5c08	6000
18bad1dc-e089-4352-96b5-abac37e68e17	6f4cc6e6-1e97-49d0-b942-1ace6a630345	0b802a90-cad3-4b30-9ce5-1ba4398f0996	18000
2f1b0da8-664e-44b7-b738-820e75fcb25b	c3e3f169-5b1e-4610-8196-7da72a62471e	0394f766-a045-48ec-b27d-a5a9dca3aa01	21000
6ea9dd7f-501e-49ec-a15d-9fb7f35df740	fe4a8b7a-31dd-40ed-b6f8-84c1370bc1c6	8757f16a-5ea8-42ea-a444-a4352a0cf244	20500
9ef87961-0a7f-4aa3-a6da-5f08180a7480	8dd6e13a-03b5-40ce-8df4-ffbd142f25a5	b12e89fa-9a42-45a9-b31e-51806afacbeb	6500
d2206606-c381-462f-91b7-32ab40031037	09da346c-f224-4590-9835-a63e1640a333	b12e89fa-9a42-45a9-b31e-51806afacbeb	6500
457eac82-417c-48c9-8cae-bf8c08cf8937	29cd1d41-3e62-4b70-aaf1-422a289c6e18	8757f16a-5ea8-42ea-a444-a4352a0cf244	20500
cfe8ff83-22d1-4bf4-810e-f9ee146ee175	3b755dfe-e59d-4990-bd87-0a16542d2a98	4dd32ba4-9340-4db5-9b0c-3e77bb5d9a8b	888
ebc029d6-a861-4610-8eee-9e8d8faad7d8	668e190d-72f4-49c6-9b88-680dd70e2985	eb8938b4-5f05-4353-93eb-158a81e5a54f	1000
46d4e8a7-9918-492c-a387-aabef9921941	16b73855-4ab4-45df-8a24-55b14ecc5048	4dd32ba4-9340-4db5-9b0c-3e77bb5d9a8b	888
e76411b6-35e4-41ee-a041-ce56a0aaa8ed	30e4589f-07e6-4dc1-8daf-b500e81750ff	eac1440d-18dc-454d-89d0-2491fdd2cbdd	20000
288d1e87-1476-445b-8c68-cff2dd29aac3	cde3f2e1-f91a-48a6-b2f5-58f8e75b3d20	80bb6701-7aa4-4adf-a95f-7300f6ae6442	20000
9a250a59-d8d5-46e9-b099-ed1f8e898c30	2be2e405-f6c0-4f1e-9281-9a2279cf9104	2c6cf166-806c-4414-9223-643a0ba4f000	16500
9ea000eb-d176-406c-b4c0-0f770f21f39c	8d0e07ba-f69c-4d85-a9ec-fcff53310e4e	a381f766-f353-4ad3-b15f-8ef5b49bc8c0	18000
3fad2f6c-25ff-4d01-9b66-a97c6854b35a	3fb63122-7dfa-477c-92c3-7aeec2e1b215	32a0b134-d278-4e7b-9456-9cedb01a0356	20500
67d32085-6119-4482-8a52-23fba8bc4f61	450699fb-179f-4a2f-9ebf-e31588b891d4	61f3990a-91c8-4273-bd34-0c5f4a73a9e4	18620
b1b27fde-2e34-4e37-8db1-7fc485767b6b	0cca3254-7478-48e4-8b89-a3abbf25d9d0	2a5c91ff-888c-4147-bec8-49415725e16c	18620
26d2d716-bb8d-4cd9-bee6-0815c27fec38	4431b44e-bba1-4d33-ac3a-8690a5de9da4	70f7d26d-0e79-49c6-b8eb-499cdee0af7b	20000
3a47926b-a98b-444e-9efd-12141043d668	0b458f24-963b-4e60-8c23-1e665380270c	dee5887f-2ee4-410a-b63b-fb45f0eff280	20000
34cf88ae-bb0d-4a6e-9ac7-ee2d94ef205c	1428fc76-7c56-49bf-80dd-e4f04ea8fbc7	897f3f71-6d72-49f9-82b2-1ec12ccafe65	6888
264aa0d5-c860-42b8-b4ad-87cbd9e52f86	bc78df82-e59f-4784-881b-bdbab0dbce38	a0febd75-8e86-41bf-a87f-7d0094a294e0	6888
2d0f80c6-27e7-4172-9a6b-0955792154dd	0f6b963b-b08c-46d7-9b10-fd3bfa359151	f265b02a-d9df-4f45-9d40-ce4973481c6a	21000
3b7d6832-32fe-45ce-a12f-7402185d3f79	3d62664d-6c27-4d82-b495-926e3c3997f2	003065a1-3673-4d50-9f22-a2e00ffb755b	7312
7f75a299-1a8a-460c-a07b-736c1f404daa	4ee78f36-152b-4e75-8b98-17d586471d1a	3ae30728-ad58-4cb8-8062-e03eb74962a5	18000
2028a2bf-dd49-48fa-89fa-fc13cc433c3c	0c13bbd5-d919-4f82-9f3f-def2e7d0d1d9	f96bba3f-be11-4aaf-996d-30c750b1d56a	21000
19bdeed8-8bcf-4b6e-be8c-97f9f469a1e4	cb5c49e0-aad1-4adb-9338-df72140b8b63	3f2eb391-cdc5-424c-8e29-30f5565432ae	6888
3ce1f831-a8db-4dad-9221-e237a2f788e2	2971ee3c-d333-48e1-bf20-81b1d758b537	aa946cb3-d055-44d0-8c5a-3aafdb5b2224	18620
2879ea6b-d60e-4f29-8c6c-bda0d624e76b	15b023d4-d095-4121-81cf-081bfe339f7e	dee5887f-2ee4-410a-b63b-fb45f0eff280	500
3e77716e-e0ae-4473-b100-7271a54dc47b	67eca1af-2ede-4c3e-b258-1dce2b04bd91	eac1440d-18dc-454d-89d0-2491fdd2cbdd	2000
a4585e17-fa95-4098-9270-e204ec201f30	d0cf93db-d3eb-4035-a741-e3c69e0e9ada	97d7dbbe-9bfa-46bd-9e42-8a482fee7b55	5880
01e52a7d-9215-406e-b9a0-b2a986fbb5a7	5c0abb2d-b333-41f8-9044-f35784f44563	61a9f149-a6fc-4d1b-aebe-c478ddc32959	5880
63327106-879b-4229-aeab-0a6e7ba737d6	32c186b4-96b4-48a1-acc4-3e645ed63db9	2ad74adc-fa5e-4ecc-9531-3cd9cb5bcf1b	10500
8225708b-06d2-4cc0-a14d-30160561289f	2a1fb150-f4f5-4276-adf7-a6b4b403cac5	2ad74adc-fa5e-4ecc-9531-3cd9cb5bcf1b	10000
eca0ebaf-4304-4760-91d8-507b919d31d7	bcd7d087-c1a4-4dc2-beb1-d1d681e54c5d	fdf23c97-ea76-4ff7-a86f-9f8035e1cade	18620
4fdc9175-1022-436a-a766-6616e086cf0d	cb45ff25-67c2-4008-95c7-1f0c95058f4c	79e81ecb-d152-4c9a-b4d5-21b6ba279eba	18620
2e8e8221-f01a-44c7-b35b-d233766882ba	5cb6109a-db79-4238-8b38-b5fbba1e57c1	ffd732e1-b56f-43ad-ab3f-fc27ed942c24	14700
d9c14003-6f46-4ccb-9fc5-a526d8e5ccc9	61b68124-be44-4d70-9de7-e0826aebb97e	d1963ea1-4420-4e78-9b83-dc7527606e25	18000
11624f43-cdd4-414d-bcb6-0331d455c147	7eab9639-2085-4c49-b0e3-f8e9b0085bc0	d1963ea1-4420-4e78-9b83-dc7527606e25	18000
7cedb76f-e91d-4262-be39-34c30765527f	7e7e39c1-5b6d-401e-bf98-e2b6ed05a02c	1ad0be50-1c4f-4a03-afe9-22547891a56a	22500
788e9a78-131a-4565-9359-d081a19783a1	109d6d49-43bf-40be-b05c-ed01d7dae7ea	27199db7-ddc2-42a4-8843-35c862b5c290	9442
22e9e444-810d-407b-a3b2-aeeb4ed1b875	9f505f75-095b-4138-a6e9-5ebd6d92dbf4	decfc123-bb0c-476f-aa51-cfa76511874f	21000
f55f1bd0-081e-493f-a83f-8c7e80bbeeef	6d570110-3da3-4543-8723-9704acedd66e	a8491e61-6c87-46d6-bc5c-61157a508e37	18620
e8809e54-b6bb-4a4b-8830-1e2ae164d33d	78b9a561-df21-475b-b170-74c51b1f6dc4	5ed229fd-52ba-4ec0-97eb-c644cdabae13	24950
e1811d78-fae8-4c30-8a36-3942cb1cb70d	a670d1ae-003e-4bfe-9601-4c24d666bbc2	f96bba3f-be11-4aaf-996d-30c750b1d56a	21000
f1ac4df9-52e4-4674-a7c5-c06a384234bc	1f54dd50-f5a1-49d4-b46b-36e5a328e51d	8ac0698d-58f7-4992-8250-be9f282d2489	21000
2cd83601-9d91-4232-9612-01a0e18cad9d	a1958d96-db18-4a74-ab3e-e10f24558180	7478e85d-592e-4109-bab0-0e68d8652595	21000
14ab66c7-8836-4695-b9e2-f31ddceaea03	3dfbd184-d031-4cac-a04e-9fa98a7f3e84	7478e85d-592e-4109-bab0-0e68d8652595	21000
17db2e8c-442e-44c5-bd2f-1898a47f87a5	f33eee5d-990f-4310-9557-6f39a08241a0	96db4e56-efef-42aa-b636-d244e86ff93d	6880
9db36b7c-9d36-4fda-83e5-3c27c6697ac0	9cd879c2-0996-4677-8f4c-6984bfb50a32	6e0a500d-ebbd-431b-a9cb-b1f979bb7842	6888
07e31b4e-891b-486c-9f21-a9ca90567cb0	500769dd-47d9-4eed-86c4-14db8de80728	6e0a500d-ebbd-431b-a9cb-b1f979bb7842	6880
2bcb3c72-e6c1-4ad1-a66e-e2bfce7dec01	294ed922-35aa-4ea0-9a9c-010737ed1790	93fe1aed-e383-4fb6-ac63-8225de13b8bb	10000
d3571bce-0e30-45a3-bcd3-8d81872074b5	1576f230-c78a-4d7c-9bd4-20dfa491b0ef	9780598e-f53b-4d0c-9e53-8080b8939332	96000
d9cc434d-d84c-4eeb-a9fc-5f209d08979b	9029e8a2-24bf-410a-8715-ccfc13c1e3ad	0cafec87-a718-4d99-936a-fd508163c6ef	23000
f83290df-e89b-4278-934c-57488cbb4157	b2463cb9-edfc-46bf-adf6-925e51b27081	feb5ab51-828f-4c0d-b963-61058b333fbd	5880
d5f39580-f0d3-4d7f-909d-0f3510ae2555	5b57d078-9a98-4e5a-8cb8-fcde378ce319	5a0bf35b-f60c-4eeb-b78f-787f0920fb3f	18000
f2abe9cc-7edf-412e-992a-8355a9de50d2	12420657-3cbf-4d33-a8d9-af7c2a6bd92b	5f12e1fb-ad14-45f6-aef7-29b6f0190da9	19000
6cad060a-0e12-4bc1-8a40-52c161f4fcaa	224c835a-6ada-40a0-9315-7c3c8c490b6a	cd61bde3-3393-41e6-bce3-b1f7bb694ef9	19000
08b823b9-ae78-4d4d-b410-fad858cfc550	6ffcc805-90df-40dd-aef3-35b4b96d01aa	d60c0928-019d-44bd-bec3-7c609fcb4216	15000
f8821002-86d2-4348-8b37-919329e0a9a6	887d1d89-17b4-4a22-a9fa-dcb068a63ff0	1b285032-288e-4d90-ad75-d032a6c4b145	5880
08476ae2-9c4d-4489-8de8-ca95c32cbb17	992e75b2-e4d1-4f3c-996c-c8a85d80aa59	62eb15ff-83d9-4753-adfd-c6e2cc747508	11000
5a6441fd-dc9b-4982-a160-5d83cc4a9653	7836a85f-e612-47f1-b31a-efb04534f4df	aadac3dc-bea3-4994-a5f3-8b7f09fae73a	18620
2940c8ba-d049-4237-a61a-db8106dbc0ae	a2cf08e0-3097-41b9-a5c8-447e40b6790c	360e89d9-aa15-407f-929d-8a16a71d42c8	5880
26df5611-7568-4c0a-b21b-49578ad058c7	e0c2d4e7-7a4d-42d6-bb0b-69c178abeab6	ca562797-0589-43f5-b182-242c24918346	17640
f8f2164a-66a4-49f2-87af-d77edb1f9773	20b1d35b-bd04-46a1-b22b-ae94074a9db2	08f65fbe-c5b6-4aa6-abf3-49341a115432	3850
55c7c058-c035-4c62-8d97-86a1ebd7a0b7	89cd7167-e3f7-4d29-9f14-52a40e1e7cb5	ac73ccd4-3eb7-4611-b327-c10088e5eac2	6800
b7ce1623-c1a1-42c8-80a5-7e26df653e88	e655b22c-1a9e-490a-b037-743620d7b090	aa3b24a3-cd14-43f1-9bda-cfa906b07a08	200
2f4c975a-b277-4844-a831-cd9fd9104c78	bed02e5f-f9b2-4914-933d-b18071775548	ee651d3d-b88d-4764-adec-3c799ed913ca	5880
10ea3f3b-310f-42b5-bdfb-a37cb085db6b	397a9dc5-3e4b-4619-9945-ecd004ac1e4c	a3eb01b1-1c05-474b-94d7-3e44926fec60	3850
b833179a-699c-41ad-86ab-eece07424453	65ac3ab9-88f3-412c-98ce-c08bab25a0c4	db20790f-0374-46f2-bafe-467e0d683ab3	17640
7569db52-fa0a-4636-94e3-125441130d07	6bdb6691-117e-40b8-8d7a-ffd9501a3417	a3eb01b1-1c05-474b-94d7-3e44926fec60	3850
6ba22e7f-02d2-41f8-a923-6e3a727a4edd	27b5f830-8673-44f7-aff9-66f4adf67273	ee651d3d-b88d-4764-adec-3c799ed913ca	5880
f9ea73c6-8256-4d61-8d22-2f99a3f3efb2	999a868f-857e-4c83-b91d-f86482d8ac28	ce2159b5-c945-428e-806b-10f13ed2dd25	18620
f03ffdb9-e10a-40b1-a245-b70908fe0df3	fccd1c19-ee48-4532-8715-645a82edb119	ce2159b5-c945-428e-806b-10f13ed2dd25	18620
bf954b1a-d276-4e8b-bff3-02dbfd45a91a	667ec176-ee43-4ba2-aaca-b749a6faef69	08f32eed-7c4e-4eea-88df-56617df67af2	23000
1a33cab8-fc3e-4010-b76b-df812f46c005	b38184e4-5aba-4b14-825d-609efa10f8bf	02e2e599-1b63-4597-b2e1-a4d64694bccb	23000
03cb29b0-4c7f-463e-9e0d-832fb562d9bf	dc2e2149-b7cf-4c38-83ec-ba34d5ee0c37	b82ff6aa-2311-4ce8-a4aa-b68db218ddda	23000
6cf3c298-cbf2-4ebf-ab1f-d254f4ec409d	604c255c-ee34-4d35-b3f6-230039361b7d	2005d45f-f792-4017-a6a6-52266fc53d75	20000
04e0f1b5-e6cc-4d26-8434-a88ec03eae6c	6324161f-2ab9-4c63-983d-2be42bca72ec	67e7a950-571f-4b20-897f-39d157d851ad	21000
b3144404-6c63-468c-afd1-49601ac956af	bd4ebc50-2444-41f3-990f-80311c3c83e5	98fd1aad-c49f-42e1-a634-fc2a901f2290	22000
c8bd64d8-5f0f-4afe-ae09-6289d163a417	85013590-15b1-4ee0-80fd-bff80979937b	a3eb01b1-1c05-474b-94d7-3e44926fec60	3850
813a331d-c48f-4bc9-b4e7-46a8640255a6	b719cf28-3952-4807-9309-46635c873f61	3c65cbfb-9f3c-40d0-9e84-a88803d762cd	18000
770166ac-0df7-4905-8805-94f31266b776	6baacbb0-cda8-4833-80a4-0cc72bc99a8e	77ca58a3-7bb8-4c38-b250-fa12ff5b23c3	5880
271f36e0-6361-44a2-bf77-25a749bf887f	e07d2faa-37cd-46c8-8c0d-180d0422414d	fd5f1214-25d5-4502-ba99-159cf52e0acc	18620
80f62529-ddf2-4b95-b917-43203e33d05e	6f353a46-e853-4854-8181-65f83e987826	398f7a33-7604-48bb-81f4-1e8dd14a6a79	6000
61a76d97-3edd-483e-9505-c81f5f70fc8b	d944bd3a-32fb-40db-a55d-2a5bdae6b8ec	a6b86d15-2414-41e2-bf71-a6d00c01fc48	10000
dd5b973f-b1b1-4092-ad46-c6a9d8114fb8	128430cc-7625-4864-8755-1ce5d39846ea	02aaa596-c67c-4610-bb89-36197dcf375a	22500
3d39de70-3ead-49fd-be2d-4e314f4aa7b9	876ec0fd-187c-4094-a375-341d3699815a	25e66d14-5a48-44e8-b0ba-8f3e840f163c	14350
554a7f17-4321-462b-8006-3e51609d4cfc	9ca059a4-25e4-4982-aaa8-39874891d779	a3eb01b1-1c05-474b-94d7-3e44926fec60	650
84245ddb-fee2-4ac9-9381-92acf55d4316	06068663-4991-40d8-b1e5-9fd81acd1371	ca562797-0589-43f5-b182-242c24918346	17640
4096ea8b-d191-4624-97e5-84ac47e0f2d6	cb8e8da7-e4a7-4229-a516-27559a2b136b	ca562797-0589-43f5-b182-242c24918346	17640
aaab4426-6102-4e57-aa8e-b07608cd702a	c9dc9a5e-07f4-4b59-ba58-276c152d94dd	928c9126-8e65-44b5-adb1-a330fb9775b5	17225
4d677f04-6262-4786-8c3c-38a6a7585f54	a5c64ad7-194a-4846-9566-873abdb087b4	a38c5a51-34d6-4adc-bc3b-2ef9183890f8	18620
7ec2b871-b4ec-4c05-9f44-be5c43c4c16c	de69fb71-e74f-49e6-b9c9-f9cc58ae662c	97805f94-b301-4eb0-ad2f-f9a8b295d773	16000
13ce4fff-5919-4afb-a55e-c5930cd2885e	d4892e96-5625-4bd3-b540-6d63482fa20e	6bc6b220-1a75-41d7-bdef-962cde04c4fd	10250
00ec17a2-0b99-444e-bedf-15b6c465051c	cbeed479-93bf-4b07-87bc-b94179dd27c1	6bc6b220-1a75-41d7-bdef-962cde04c4fd	10250
03411519-41b8-408d-a037-264e6562a702	167436a6-358c-42ba-8760-bf54275babb1	6bc6b220-1a75-41d7-bdef-962cde04c4fd	10250
04d53f5e-fc0e-43c7-aa19-9162fcd5806e	a7dfde68-6fc2-494e-a1a0-616917409b00	7c51bfbf-4502-4279-8a2c-345df21962f4	16000
de34549f-b431-46d8-bc9a-03684dded1db	e21a09e7-56aa-4a43-89ea-99ee364ca3ec	fc0cb33a-740b-4a1d-8431-9a76f279bedc	16000
7701a737-3921-4ee7-a429-61ab366282f0	94824ab7-ab7c-43ca-b69b-ad17d99b4f6d	fc0cb33a-740b-4a1d-8431-9a76f279bedc	16000
bc7576ea-2412-4c2d-8158-f140d4f9c637	deccada9-4e41-4d2f-8840-9aaf9aefabf4	be3df8bc-3bd6-444b-8881-0c28fbce6cad	21000
0bb8a23e-3c17-4296-9bc9-d4fbe171b356	a8776ab9-e587-42ba-ad18-dbf06b45db75	7e2d9187-d5ca-4e07-baeb-21d51a6130e9	18000
d22a001f-87a3-4662-8f56-d73e34bf5a68	82546c19-ab1e-47d9-b7bc-b234c8b9c60b	bc13757d-c34a-4061-9822-a9430e73b644	15800
d868efbd-6312-4e52-b83e-a2857a7e5419	8723d495-c70f-4924-b9fc-c2d1d418eff8	bc13757d-c34a-4061-9822-a9430e73b644	15800
2d82a89b-04a7-407b-801b-12e7ca6769bf	51b1b539-1804-42fd-9597-0f46bb835703	18feb789-f803-47bf-a6eb-b6a43ef791c8	15800
62b3b24f-26db-49aa-88b3-1f1b40731b1a	b71369d7-8e81-4dd5-92d2-04a00d844363	92281627-5687-465a-bac5-fe33d48aff6c	15800
a59e80c5-c152-4388-94ac-0ff633d730c9	417fdb17-003c-4265-949d-8c7676290e80	f9ec6534-cd81-4a93-af5b-8f0c601ef6ed	15800
d4cd532c-50ce-44c0-a0ab-dac636f109fa	c43cad3d-26ba-441b-9d97-6b039daed781	2229e4de-4cfb-4112-af8a-aaaa34b859fa	15800
00268f53-3c9a-4295-a52d-f91327817a70	a9f22c3d-9b52-441f-bd85-198477c7f651	3782eea6-84b9-4280-a805-b45189da68e2	15800
289da996-e5a8-45f2-8358-3fa100e3cef1	a72e3544-283f-4156-8c37-49b9973f86e2	3aa53d17-3650-4953-a6dd-f7178394d86f	15800
e6f70aa0-760b-4e3e-8f2c-0b0a377dd36b	0fc403ac-ed09-4be5-9b8e-aac27ff2bcdb	10faa4b7-8fb4-41f0-ba00-ea700fbb0d62	15800
fa439c85-eef8-41e9-8660-3453c525303c	3b984560-e577-44be-92ea-1c7bd75a237f	333f6a3b-c7ab-4f36-905d-03b3e6c15a04	15800
d36d232d-5701-4e18-90b4-fe31afc2c85b	eaa55e0c-bc09-4b70-8621-3720d720271b	37948ad5-a129-43e2-87ee-c5feb738a1c1	14000
ab48f622-61d0-445d-8df9-a2f8ba9c04fa	3763d359-f18e-4955-887d-ee082e9b6548	c00d209b-1d38-4c07-a7b3-184c6c1f1e98	23000
c18fec47-3631-4caa-bd98-fe172970173c	36766d01-eed2-4e36-b7ff-4a24a17b7c7c	9fc7bc2e-82a7-42de-a144-ddb3161d9356	20000
b7681f45-58fb-496b-855c-5db196231f30	443a9de5-1ced-4241-8848-12859f87293a	da50b390-228d-459a-a268-76abd0f31e0e	19000
d1fb53a1-5492-48a3-b3d1-d65064e259bf	98614ccf-2b85-4d89-a3d7-85735976028d	3dc56837-87d2-4a64-a013-9748aa1ff99c	19000
e7c8e245-a7d5-4fc1-8a34-a14b7d970d28	c76f9b7d-a698-421d-8089-3d03e03ef6bb	8406a82f-dced-49eb-8b47-c86c948a32fb	19000
a3930949-1e65-4370-956a-0a856dde49d4	e508b00a-31df-4e0a-9261-ecfc307a62d6	6779b81e-980b-48af-9ed7-1d3fc90d4bed	22500
542232c6-f85c-4f97-b7b0-6cd2bc7563ba	2506fcd1-aaac-4e51-a779-16cc616c42f9	ad3b7765-0546-4aa7-a05a-4e55ac933d16	16100
395a9896-74ff-481b-8947-e40c77881ba8	60d37337-b418-4c2f-a793-c0540e461b83	bd936c1d-937d-4141-aa97-a7ce9a6dc834	18620
c69e62a0-7442-4c50-9f4a-38abb4f25d59	9205ce32-3c59-454a-8943-809439b6dc58	2552afbf-f34c-4704-be6a-64a631af58de	10000
d6ee479d-7395-4046-a136-d4ec36bd8d2a	bbe05135-ec20-46f0-b9ae-ae95552729a7	8c076735-0e5e-4bdb-97a7-114078219d02	21000
cb90bbd7-77e9-47ca-aa6c-460040ba218b	08278747-7341-4602-8530-43326c847829	360e89d9-aa15-407f-929d-8a16a71d42c8	5880
803099c1-21af-4b24-9e66-f9a388174e49	751faa87-cdca-4373-8ad0-c3cbdd85e94d	e44494b7-c442-4367-a6f2-e958d6668944	18620
66261ade-1971-492b-b7a6-b60ada42aa15	f3cc3307-f998-498d-8b5e-ad82db8a4748	016a4b1b-51a0-49ef-905e-578429d0daab	20500
4d0a0726-c956-4c0c-b30f-8584afcef048	22adcb18-3fbf-4cbe-92ad-6292f8ebbfae	9cf1bdcb-f687-4710-b543-eecf532c08c3	6888
5bd68a2b-39a6-47c0-90cc-c1e460d8a9fd	ce2849a7-c43b-463f-b00d-c2c241f97b9f	0008c0da-45f6-48c9-b924-76a8d23c785a	21000
a9a4b2af-35c1-48b0-9ed9-24587304d3e8	47818927-0492-4cd8-9a37-14d587941230	9fc7bc2e-82a7-42de-a144-ddb3161d9356	20000
174e98b2-9e08-4709-94d5-234b1b126001	8d9a42f2-bb6d-41fd-b5eb-e2fc33ab78b7	d2bf5ea6-53a1-46db-b215-ac660eba5991	21000
083cfa18-4700-4981-ad8a-ca2180058814	59ff2805-5fb3-407d-80f8-bcf6d6d68185	6db0a0c8-9451-4aba-8e83-87c9443a6b77	9443
2ee908f4-6e48-4a24-83e3-07b95f0c4203	45424af0-b9c4-4ff1-8be6-3dee447be4ce	9c57684f-fde2-4391-859e-ac6607020c9b	21000
e480934a-3b03-47ef-959b-cf0c8481aea5	45010639-5560-46a8-bbdd-1afe712b1d68	e2f9e660-ac42-4e37-a4a5-c33fe2962998	5880
c7d44b89-27c3-494a-90f2-bbe521429b91	07d3a644-27be-4e90-af47-9efb8c82d7a7	9b86a761-b585-438a-a3d3-e45b0ad14715	5880
6ecc039e-041c-44f0-b630-c773b90803f8	c6dff0ca-f05e-49e8-a22f-fc5bc44a52ea	1da279ce-7f84-4254-b3b1-5286eca3db29	5880
0418857e-6fce-46c7-969c-e04721d5bac7	4b9c99ee-14eb-4292-ae48-c6e84e4b5e0c	b2791487-ffe1-4241-846a-3b71bc128f9b	14350
93c98f6b-aac4-407f-9bd8-704cc03e4442	ceb0060a-7b38-42d9-add1-2b39584baab3	4eb89db6-a215-487f-beae-46cf802f630e	6900
47b5cde4-7b4f-4986-9e9a-cb229611f8de	ea2429cb-e498-4c16-9c8c-5131a8f348d0	621baa24-e8a4-4466-a724-b1126336c6bc	16500
022a020d-4411-4c4f-b41e-c087e3eb955d	1311ffe8-14d8-41f6-a6cb-f86ce81a588f	2283a580-d7b3-4a0f-aa55-2c0d1b6de254	21500
d508b7a9-0bc1-48b4-b735-e72ec38577ab	bdbb1a43-93fc-4d4e-9b5d-00775412fb6d	7d2abbca-0174-4840-9648-39279891a523	17225
9f919010-86b2-4e74-a482-081e6994fd94	5199fce2-29b6-450c-93c0-3d23193a747d	48d3fa3f-5dbf-4907-a30d-d864fabb81e2	17225
0ac838dc-af18-41e3-9a64-d9da1d0cbf50	031d1fea-6849-4c59-80d4-98e15e0af94f	48d3fa3f-5dbf-4907-a30d-d864fabb81e2	17225
d11169c2-e771-49cd-a0e5-c358931ca6a4	78e4b510-c324-41be-962c-169543f70486	e88c70c1-2987-4105-9dfa-504aa7f74088	17225
7b22ec05-74ff-4443-8c55-9afc37a9ffc4	c6f63cb4-abcb-45af-bf9d-5538f57572b8	9a54ddf5-0818-4cbf-9a07-03b566b6fdbe	18620
0a985d5d-cb6e-4acf-a752-6b4ccb40ff5d	a46cccf1-0221-4fc7-9f36-5b733eccba44	7d2abbca-0174-4840-9648-39279891a523	17225
f70e1471-9cc3-4507-a5ab-a97b09fdd91b	3361c66d-9d54-444c-8029-5a2bb21c0b62	8fa59d5d-1215-4fc0-a249-70e25c11dbf2	18620
49af41b7-5f17-471d-9b32-30f252423eff	a93acbe0-bb41-4251-bb0f-156d4746b46a	8fa59d5d-1215-4fc0-a249-70e25c11dbf2	18620
c889bce2-044e-4afe-9871-aa64e7c6496d	3a52579b-9e11-484d-b9bd-6e8e44773206	7d2abbca-0174-4840-9648-39279891a523	17225
a46de1f0-c719-4c8d-9067-8940012fa6ca	4adf2a30-3e94-47bc-a7f5-4cb36ea0d619	9a54ddf5-0818-4cbf-9a07-03b566b6fdbe	18620
fb8aa344-19c9-40b3-be99-c448bf09b569	9afb363b-9d4e-47a9-a129-db493adc13e1	e88c70c1-2987-4105-9dfa-504aa7f74088	17225
52a6ec34-6318-4de8-89bf-42a44906ade5	ae1f3fff-2b53-47d0-a024-446c7bdc0019	2283a580-d7b3-4a0f-aa55-2c0d1b6de254	21500
101ca280-336a-4d95-9f1a-c174a9786f96	05c2d8a7-f3ff-4877-ab3c-af8a84d8f832	fcda0618-2511-43f1-9340-d4f19c11fc60	21000
a5ffb76e-204a-4438-a305-7717583a336e	2b721bc9-14fb-4e0d-9ec4-6944ba760a65	621baa24-e8a4-4466-a724-b1126336c6bc	16500
346604db-9fd4-4595-9a08-ad7d1455f75f	fa4fdc7c-2176-49ab-b538-c82797b9814c	3b17a11e-45fd-4a5d-abc8-753fe482e052	18215
5a6ab4f3-5969-4d2b-b4dd-5f5205a6ee79	a5d09d0b-aeda-486e-877b-afa9ff70caaf	3b17a11e-45fd-4a5d-abc8-753fe482e052	18000
4d5cbed3-5090-4c58-9cdb-fa275df5349a	a1ed44dd-51c5-4e28-87fd-9235929eb027	77103486-7fc8-4873-b349-35c6b538d9a3	21000
5d5467bb-f460-47b6-a5a4-583511b67af9	be8fe679-a40e-42a0-a8b2-2cdc418a6d90	b9515a20-626f-4f8b-8e11-acea9a37c2aa	3500
adc60cbd-1f00-48dc-82d0-df64f234c851	0a5eee85-4670-4ee3-bf83-32baeab5ac3d	b9515a20-626f-4f8b-8e11-acea9a37c2aa	2000
4568c9de-3131-437d-a220-f3c1ec223e84	796e9080-5c60-43e0-bcd9-81c5f1d45f5f	2283a580-d7b3-4a0f-aa55-2c0d1b6de254	1500
b8e4f0c0-e2f6-408d-bc7d-fa71fefd6b0a	88e863ff-3553-4b58-bace-adc59a331787	8e6a7b1a-9335-471c-985e-1e1470bbbac3	23000
8030f5ef-8ca6-475d-b94a-9546e678e338	d65d01ba-ef7e-4ed8-8325-be7ac252d121	cb0e8599-efb9-40bb-a723-471bf001b96c	21000
976205af-2144-414a-bb29-efb88054aa00	34c31409-2878-4464-8b9a-c1ffe50c4d81	faff97ff-1328-4746-b23f-00c6fd132fd7	16500
1746ddb7-074c-401e-a09b-710e7b9c4b6d	2f5e628d-6358-4f8c-aec7-0b85fdb74931	2ca22936-e4f7-42d0-a797-207ebb10bac8	20625
470728ea-975f-4f03-85ca-53a776570cd1	c47f0a03-700a-4a24-b125-f23657f21537	668d9abf-5dcd-499a-858b-01639ba13df7	20625
57914bdb-2707-4898-b1ad-e144c9fbb88f	242e93a5-b52c-43c4-ae3a-9a86d0a743d8	2ca22936-e4f7-42d0-a797-207ebb10bac8	18000
32c1d5eb-50cd-4f92-80b9-54571325cf82	d39fc500-e649-4961-8dbe-1957574b9adc	668d9abf-5dcd-499a-858b-01639ba13df7	21000
4d943f25-17ec-4346-852e-0d7e46eb3fbd	6405ee66-b80c-4875-bc9b-9515df995212	fe60671b-dab8-42f3-83e8-97dc4f9475c9	21000
98d6b4eb-85fc-4536-ba2c-24b672293dbb	dab3c40a-c69e-485c-93ff-652beb7c476f	fe60671b-dab8-42f3-83e8-97dc4f9475c9	2000
44c6e3f2-93ff-408f-9f8f-b4297c2d4fb8	496e426e-c339-4077-814d-6d8ae42f4c58	8fa59d5d-1215-4fc0-a249-70e25c11dbf2	18620
cfde6b27-c862-4299-9f80-e82a9ead3c1f	612f2b9d-df37-410f-980b-48bfc381b2c9	66dd1e8f-7ae1-40a0-b2ce-978ebd0b1d6d	18620
61fcd422-2b2b-408d-a1cf-5e41833e2e25	9a40f589-ec24-4a69-a73a-a0232594703c	5e592a4e-164e-4a19-99bb-a2917cd756e3	5880
522a6d38-bd20-4b9d-9720-2f2a81e707a1	83aef3a3-a2b9-4c6e-96a1-c0847fa542e1	de05d136-edd7-492b-ace5-53dd5ed50e90	20000
8fe92661-8671-40a1-8709-174a9027a4b6	75cd0b43-22a8-4846-bc92-c1c37741d9a4	d2340468-504a-4933-a4b9-085b33953716	10000
be3b3cc5-1043-4944-af90-e2e4930df8dc	3b6e7802-e9dd-436c-9c24-a3d72d602ec3	d9dc3665-933a-4bd4-8867-c4903e2ae38a	3000
9d49d7af-63e0-4a33-9eef-083a3e049036	e9d5a63d-e6ee-48b0-983c-2ad4c78f959f	70f7d26d-0e79-49c6-b8eb-499cdee0af7b	14250
f39d9f91-c992-4ae1-a7c1-aee75119ef46	a9936397-72b7-4d63-afff-066c2fc9e3e5	eac1440d-18dc-454d-89d0-2491fdd2cbdd	750
e5ca44ab-a9ad-4028-8fc5-54de0961c266	32e11bc1-6308-462a-8c0f-b5d407d8c82d	cf11464c-a7ce-4be7-aba5-f12b10980b5f	6888
2de75e77-49d9-4fa1-9083-337f95f3cba1	d46103cb-be7b-4449-a03d-90221752f91c	56651e7e-83a6-4f76-bac9-de5d69df2be0	122
f6091520-3137-47f4-9433-e64db0de9054	79abfbcb-5fe2-4bec-ab49-19f483dc5528	56651e7e-83a6-4f76-bac9-de5d69df2be0	112
7d4f1723-e2a7-41ea-b60d-046d9b39c431	aad1f075-a5e3-48fa-a45d-9d859136d288	efa916bc-d79e-4988-891a-68b143103cb1	21000
272bb8d6-d288-46f4-bc71-9c5a30799c8a	90247be0-f65c-4612-8101-4898f6404aeb	9f3230b7-0c40-4d4d-8a67-561df1ed36ad	21000
9afa03d3-8c36-4b7a-8092-5c00869cdb0f	648c139e-5b8a-4864-8d28-70bed085f525	f5efbc5c-98f3-4877-b8cb-e090ac605566	20500
687329eb-5baa-4633-af22-9cf998c91e28	39fb9e27-fb5d-491f-9abf-8f0601096749	f533b257-2397-49d1-b470-aaa56ff9943f	20000
98d02619-8f5d-470e-bfb5-d74fcb811dea	eda658e1-f66d-4c23-8c52-59aa8a9716d9	a49a7c30-0305-43ef-adb5-ea66aba9ac4a	16500
9c00aedb-c3c0-4f53-b073-573c68007fd5	fe7ab9e5-1037-41b7-9de1-dc2952f8c97a	f533b257-2397-49d1-b470-aaa56ff9943f	20000
aeb58b17-b1a9-4185-a9e3-d3070ec803b0	e556d82d-a0ba-4141-a062-b6d67d167635	7eecfbbe-947b-4098-9e71-b09db58d1026	18620
7b08bc68-4212-41b1-9786-83c6c05ea135	7930fbf5-c1aa-406b-8346-30b0bd067b10	52a916f5-e6cb-4a94-99a9-7f6f10e15a92	21000
89dd7837-1cf3-401f-b7b0-c41b0578afa9	099eedb0-c756-4045-b80c-4dba304433b6	52a916f5-e6cb-4a94-99a9-7f6f10e15a92	21000
b7df891b-eda9-48db-bdc5-699a583e3ee8	808c9a27-92dd-4362-84cf-b453fa0cfe7f	66dc5207-d841-41a0-9bbb-91536f56e5a1	6888
bee5af3d-2dc4-49f5-b53d-f28a383ae882	49f904d6-57a0-4755-8a94-39a536092278	c82e3c51-8c14-4aaa-a4d2-ea5c3ec8125b	21000
e937badf-898c-4ed8-a053-c99eacb60ab2	f50235a1-d317-4820-bb6b-0ecb5218bc95	c82e3c51-8c14-4aaa-a4d2-ea5c3ec8125b	21000
f91fcfdc-4fae-4063-a6ed-c702749c1cc5	24258e15-b2a1-4c34-94b0-7761ba69a986	377b7c30-1933-4bee-be64-aca37e72055c	18000
a0892722-b12f-433d-bf7f-8fa0d4c37806	3f453fef-5dec-42f3-9224-9ae5af2eecde	920b123a-ce21-48ba-9301-73b3ff196865	6100
6b4b92f4-aff4-44f1-9d53-ff71dfdaf23b	43670640-114f-4eaf-b473-9e4007493922	91eaacd0-94b9-41de-b5c4-776fcfa5e979	6888
0da022e4-0095-4ed9-bf99-ac4cd738dc68	fd0266a5-044b-476c-b3c4-d04ee5cf539d	2312efdf-c7df-44ee-8b95-5ba09f20346c	6888
fcf698f0-5eb3-45ea-831d-6e78a8be2dc9	b6363fed-3577-4200-a935-afd07aaa868f	cb286e0c-8ae5-4dbb-a208-3fd6f5c8178b	2012
03f758a1-9a4a-4ee3-9068-4fa0e692938a	a4fae051-a322-49b2-a461-8dbbe34ec8e2	c1037da0-08f9-4b19-8e25-8ad4dcdb2726	6888
10fdaf3a-42c9-4221-b80c-9d495d0a60d8	753bca65-93d4-4e17-8f0a-fc7ef6ddc5df	003065a1-3673-4d50-9f22-a2e00ffb755b	8788
bc34ba8a-1788-4a53-9525-70b356ead98d	dbf9ea51-015f-4dae-b6db-08ed5c4ee9e9	79b22da7-1330-4c8b-8715-c3c1070665bc	1340
f856660e-e678-4bd7-ac97-a9eb8d24a292	281b8204-e982-4d22-b75c-0486e3d4a335	b22640b9-2cf2-499a-9070-f0687600933f	5880
58e69002-00b0-433c-be7e-c4c461e638c0	15cfbf77-38ab-4e5c-b2a4-729fe738bd8b	142b8fac-12d1-489d-ab82-f356c5dbd18e	15000
a60f93e1-6034-4ce7-a4f2-b591264fb060	3bde0e2c-51eb-440b-9f58-f94c06d6d211	003065a1-3673-4d50-9f22-a2e00ffb755b	6888
06f0546a-4060-432f-9394-778be2b3cbb8	2abe6247-b2d1-44f0-8bb8-f607ada80dca	003065a1-3673-4d50-9f22-a2e00ffb755b	7312
63c7e30b-93d5-42ea-9105-765d57597834	f7daf951-5a7a-499b-8e06-4dcdee71ce67	c1037da0-08f9-4b19-8e25-8ad4dcdb2726	6200
1179ddd3-bcd2-4244-b320-45ea7bdb21af	442b1aaf-2a84-4261-a913-7e8869fc1814	c1037da0-08f9-4b19-8e25-8ad4dcdb2726	6888
463bf768-adb3-4bc7-a17b-4d4379144ab7	91f15b27-85b7-4c67-922b-62866ace949a	62eb15ff-83d9-4753-adfd-c6e2cc747508	3350
096bf4f3-dc0c-464a-976a-05fd6cbdb274	c9e65100-4e60-417e-bfb3-c01f0c2eeb4d	258f302d-88fc-4e9c-9c84-d63723ba77a5	3650
8344d6e4-9248-4e5f-9671-c9bcff2f78cc	a037d384-20f2-4115-b26b-fcbbf0226b5e	a1401771-dcc3-4252-8b9e-1666de9e2001	18620
02a498ee-8e42-4c76-910d-4c0a3990a0ad	c5d9321f-656a-4180-874d-81c6e64adce3	99bfb887-037e-4ffc-9a9c-fe8c238fda04	18000
56ba5ae8-8b92-4191-8b79-47b14f784ddb	a9218959-5558-40c3-acd4-61ce4a9c1911	fa654b2e-7307-4479-a133-8e6b5dafff43	5880
85037f32-c9b6-4f31-b95c-d005007ebfa4	215b9d5b-e0a5-4000-af35-a74388421317	56651e7e-83a6-4f76-bac9-de5d69df2be0	1340
a519fafa-cbb2-44d1-8e35-becaf010ed60	8673536d-5e85-4d51-b94c-ddb6671e610a	897f3f71-6d72-49f9-82b2-1ec12ccafe65	6888
5f1ff40b-6dd6-4507-805b-3d70d21b340f	d9d16d40-e67f-4443-8718-835f0d3ff151	2642e650-66f7-4b3f-bbd7-2a6fcbbaff1a	10875
90b824df-5434-485d-acb1-e5f8a3bc2534	b29d4161-c69f-4445-a2c2-539adf7e972e	754c8df7-e599-4d70-918a-c1b0c087da88	5880
0f18dd9d-b733-40eb-a903-250387b49779	2379c758-f64a-4aa1-85a8-af39592f117b	8a64a35d-9f66-40db-aa0e-77015901868d	10500
6abbc498-7890-4d2e-98db-7f9bbdc0fb47	765eb1c8-abd9-45e9-9951-58f1f2ff3919	de9da291-9186-4d48-9df9-04d162ad63fe	5880
085f5393-b938-4639-8bb9-e467df14d157	afe3d76b-d4e0-4705-a682-508f89c38c6c	5c00d4ce-0dd9-4302-ae14-a04df2615c0e	22500
18513b66-45a4-4b7c-9f28-1fd00ced2e85	5bba80c8-7a35-428f-8973-fd65502a248b	792b53f0-4c24-469e-bf3a-7270872eb6cd	5880
b4ff5171-1ba3-4ea9-b93d-bfdb1c83450a	2406f1e0-4eb4-48dc-8c3f-74e7307cee99	39bd6c47-4d93-4bd5-92cd-c390b7a8c876	7500
1b67405b-0f77-487d-813c-b08ec65f581a	4e2748c6-044b-45b9-a4e0-a2a792331d4c	be150e4d-e7ec-4b64-b22e-293006a99681	14700
9fca6f7f-7616-4b0b-8e30-ddbdf3af7e44	0dc251c4-a0b5-450a-9b4c-05fa4688f1d4	2b3381a7-7a84-4be7-b599-47a1107896ec	15000
9d623906-2d46-409d-819f-b75e4997713e	af2b01f2-d86e-478b-93c3-e53d0efe7bd7	d2d430ae-ba05-43b2-b88b-3929bb043e4f	19000
0ff14a9c-a4d2-413a-8c7f-a806545c8af5	429604dc-ec36-4299-9f4b-86650c3b630b	213ccefb-e731-41cd-af80-7b60401de404	19000
9927ff77-482d-4714-8305-e210f00a08a6	e435fbe0-863e-4e23-9c36-1c14b8fc8e48	8a64a35d-9f66-40db-aa0e-77015901868d	10500
bc4ea1fe-5c1a-4f3b-b9bb-78e243dbf96c	51333d57-6d67-4b0c-aaf8-945be2155ef0	39bd6c47-4d93-4bd5-92cd-c390b7a8c876	5500
fa15caa9-d934-445e-bcc1-88aad56cf774	beaedcba-92b4-4f5d-985c-42765a01c169	3b070c77-bf8a-48f8-82d8-8bc8eac81e34	5500
52e281c7-65ea-4030-92c9-c71f72350bcb	35f610a4-ef24-4b3e-9bfe-79b58d6fd931	eac1440d-18dc-454d-89d0-2491fdd2cbdd	5500
2b1b79f9-cca5-43cb-95ad-0d80dbdf1507	05b817cf-a175-48bd-abe7-45c5a510cf90	deefb9da-92d1-4605-8003-1b9036329720	14700
054283da-1f7c-42bb-88e5-7a7e590b39ad	86708b58-6fa0-4da8-a2e6-7b3db39b8a1a	6885fe64-f00d-4873-a1bb-0ccb2481012f	5880
0d36f6d6-b45f-4b53-a6b2-df03b526ff65	5686df5c-e72a-4bfb-8423-49ab66d488fb	6630e437-5c3f-4568-9189-96e301363db4	19000
7f26e4a2-2f46-49fc-b11e-3d8e5da90a95	8a0b6f62-3e27-4708-9c4a-7c12f5ac77ef	48f04397-9042-4305-9866-2a48acf2d9f8	16000
620f422e-2276-4985-a27d-0d6993effa16	69b87559-2d93-45a1-871f-04a53d7727b9	30df18af-8f21-40f0-9590-a91a822ec876	4000
3b4218f9-46cd-46d8-87f7-18f0cc1ebe95	4b5dc949-7f56-4786-8527-635a54920fe4	d2fcac25-6767-4697-b9bf-76f0aea45f0a	18000
aa2050c5-f89e-4d10-93f3-0b6d09e21750	1e9a5f9b-180e-48e0-9a46-c2628e6d66be	93fe1aed-e383-4fb6-ac63-8225de13b8bb	2300
2820a8da-cce4-40e6-a4bb-fa2a3591d60b	ba6be912-5b26-4cdb-a17d-be6097924685	2552afbf-f34c-4704-be6a-64a631af58de	5000
88856177-05e9-4735-8341-77596e1afa24	b9cb0135-c000-48e8-8366-5276fbb8979f	3540d933-482e-4ef8-8b4b-b378a75474c7	7700
e05a07f8-f418-4e26-bafe-fac1f14498c4	bd18832d-0b58-4afb-8ca6-2ca38904d8eb	de1b8e6a-64a3-4c61-96d6-648a048eaadd	19000
74953c8d-f25d-4019-9b56-cdde707a262f	1dbedddf-0ade-4850-83e4-3bc50d066b09	18310901-ae5e-4a7f-90e6-1840dbdb8e43	18620
5c30cfc9-a3d2-4d23-90bc-b06002f9461e	e75ecffb-577f-42a9-9b42-5d10a462024d	4544d1e1-9bb4-4201-8633-64340eaa1c99	18620
c213c0e9-d4f5-412d-a206-e9cee01e4ff3	b3d5133c-2ed7-4789-9a49-e163733f9ca4	cc93a01a-5577-4e72-9093-a0908cff740c	24950
b9255def-5fc4-4562-aff2-f9ff030ffef3	b6460db8-012f-4695-ae1f-3d42386e0b17	7dc8d6e8-4f46-425b-b6f0-aa595eee6858	15000
86ef8ca8-7518-44f3-aacc-e87777d3b356	9cef05e8-ab33-4cc3-9f05-3485b671e6ca	c76503bc-4568-41ba-a38e-45c1b998d49a	21000
e1e19cfd-37c8-42f9-a537-29d5aacfb561	c2c8483c-84e5-48fd-bff7-71bab1087d64	c76503bc-4568-41ba-a38e-45c1b998d49a	21000
dce19a9e-f6bc-44d2-afef-32dfe8c1256d	f6592804-7b89-4eae-b9ec-998f9417beaa	ad56a8d3-d155-45ba-9f85-ad219d52f52e	6000
03d48b47-8938-4323-93d4-2e806fe6e08b	fe381dd9-2e98-4f6e-b145-9cf44042b16a	fe27fa3e-fb2f-404e-a411-b04476af9604	20000
f3cf8441-dabc-4542-a945-5082e495ca64	cdcb5d9c-4b0a-4c90-bac4-7a922b998496	587bcbc4-1b46-4bb9-b1ed-8902099b87e4	20000
8941d0ba-ed19-4f7e-9853-c1d6831527c9	510b932e-40aa-4f34-ac8c-fe0f95fc5bd4	28303e09-5e44-4cc6-84d1-9e8481105f04	22000
10a96a9e-1f9a-41f3-a215-b7c8979e6e21	bf06985d-7fa3-44db-a116-8583775945c7	e44494b7-c442-4367-a6f2-e958d6668944	18620
62413ed8-42bc-4295-b668-eeb9a3e71ce0	f66b2d7a-483c-4dc5-9377-b7570df26bdd	ed36c8ee-0076-44df-89c5-8f713d854334	22000
d3f1c193-bf2c-4423-811b-497c2e87c882	19052430-0aa9-4c74-a9ca-7e7dc35ca7c7	b12e89fa-9a42-45a9-b31e-51806afacbeb	10000
54d581e5-d333-4ea6-a002-0a400ad8af61	dfed8f94-d1b4-4bc0-8c60-3a3ace7190c2	56fc79ea-b098-4a21-b1eb-60ea0dbde4bb	6900
6e032bfb-909c-4e86-9e5f-3369ecb8b09d	90303703-65d4-4ce7-9d7b-2b523638f912	668d9abf-5dcd-499a-858b-01639ba13df7	21000
cd58ae8b-dc17-4327-b3fd-20717431b43f	df812ad3-4426-4179-b1cd-5323eb23275b	668d9abf-5dcd-499a-858b-01639ba13df7	21000
6773d709-cc1c-49da-ba94-4ad5d4b6b07c	f22d10ee-d21b-4408-9eb8-893ed1d3d052	668d9abf-5dcd-499a-858b-01639ba13df7	21000
e45560d6-e031-4d50-bc65-884e1faa0ea5	f5b38a5e-bfd3-4af6-bdea-f4e59506fb55	eb05c19d-8026-4b95-a8a3-918da041ed0c	18620
ef00f54a-9360-4b24-884d-584d60da5d5b	85d8a85f-f122-4098-a74b-622b07756605	aadac3dc-bea3-4994-a5f3-8b7f09fae73a	18620
7417fcf4-ec02-4353-b589-36954a9efd7c	e2110c7f-0794-4479-9ab0-3b6b4a17349a	fe60671b-dab8-42f3-83e8-97dc4f9475c9	19000
259c59ea-fef4-4ac5-9838-15911674dd34	9cfcdd96-567f-4b2f-a10b-5b2a136aaa1a	a50205c9-2263-4048-bfc1-42c5bb3e6219	2000
065e4281-f436-4cdb-8eb1-5e1d82e3302d	ae1e88fa-2a23-4571-889d-c3d8e8d8145f	aa3b24a3-cd14-43f1-9bda-cfa906b07a08	7000
3e5b9554-6994-4055-a04e-f7484dee20f2	45d7e8b2-1d8e-411d-9c98-7026c816873e	ae834367-c01f-4c91-98ff-47fc560cb245	7000
5368ba4f-ccd7-42fb-b9fc-e41bee3b2e62	ccd33074-481c-405a-a55d-54d338f399f4	8f4bece8-dfce-4c25-a168-14491eb91ac9	21000
4db477b5-654c-494a-ac76-f989bdf0ac2e	8304811d-388a-4949-9ae3-6084534d0c38	96db4e56-efef-42aa-b636-d244e86ff93d	6888
59f17cd2-f48f-472c-a19b-f98188a88d97	be9682f3-0a19-4254-a386-57f00bb5843c	44362609-ebac-4519-a018-4825185f9bb5	5880
3809342b-d4bd-42f3-8072-bb09232102e9	6b3bf021-4f0a-4819-af20-986745a679bf	46a052c2-60cb-4721-bc68-e9124c749aa6	21000
551a2818-d7b1-4e55-b9e9-469ef084b7f3	73ae9170-9452-4545-bc16-469e99f0afe1	d6d92270-5ef6-441c-baef-380e46a23eb7	22500
0a62ba03-9315-423f-8326-c3e6c73bd09b	f830777c-aed5-4214-8b81-1e0761941e53	59234b59-0967-4369-924f-b886fda46e39	10000
d0502aa2-0ad9-40be-bbb2-710e5a2bd794	522d7636-2183-4ba2-8e46-19f6f0dbd431	89ee402f-2140-4c23-be21-d509851d1d98	22500
f7738154-321a-4365-b9e6-2c0da1edc236	53cbd6ea-ab27-40f4-a016-841f44a0fa6c	5c32a5b2-b86f-43c5-a91a-f96fc378af71	11500
1bd69183-9035-4172-8484-555c8806b946	ed6698c2-415c-413a-bda8-062f9a4d610b	5e592a4e-164e-4a19-99bb-a2917cd756e3	5880
556da317-78f6-4c3d-98ae-6a777cfc09f9	8b55f4db-4143-4560-aeab-65ddf61eae29	cb286e0c-8ae5-4dbb-a208-3fd6f5c8178b	4876
b20c671c-9d59-44d1-bceb-21b4d12dc30b	0b91cba3-5675-4269-9f17-eb213b51678e	91eaacd0-94b9-41de-b5c4-776fcfa5e979	5124
500a311f-14ee-429d-bf3a-5d383a3a7788	9ad9fbc4-67c1-4321-8ad2-955491b16c5f	91eaacd0-94b9-41de-b5c4-776fcfa5e979	5124
8cb97e55-2d97-412b-ac58-f762cab0933f	d284f1f3-82da-4c43-8242-a09626e66be5	fb6c0874-d009-4de2-8902-05cb9d97c427	23000
9fa2f7ee-dabd-4635-a098-5a8b08d06e04	fd843086-23d5-4f16-8cb6-56941dae9f66	ec4b28b4-c8c9-45eb-8f91-74a106256f18	23000
08d20e55-45cb-4bd8-8dcb-a80ca4c1a21d	b5371d98-f903-4247-adb3-d62525c40e6b	761566ea-a158-439c-89d9-28bf88175560	20000
c02d0a72-803b-4d63-9b7c-df65bb0d60bb	7e5b8d4b-31a4-47eb-92a6-622dfba7cb7a	9a644000-6a64-46b1-b377-cc8a8c7cf13b	23000
b61f985c-07da-4029-8092-3ad8985dbb85	0cdfb2f1-6a02-41ea-8848-0d74f6585651	047bb0c9-bd1a-42d3-b4cd-adae3367da26	20000
70eedd67-a2f0-4be0-8936-35b7181f23d2	89015c86-d837-4880-bf22-6abb267214fb	bab9d0ab-758e-4761-9c67-ca01e19f724d	20000
93dc2a04-0bf1-4793-9ccb-e1c85a1d6334	aec2e121-d134-445c-b4fb-154345fa0c13	ab4dbb70-1a5f-4594-bf62-ac3564ca13c4	17000
edb46cbf-b8ba-4ed6-8345-ee5fdd0c331f	84a85481-7199-479d-8ca7-03dcf98aaf1d	8fa59d5d-1215-4fc0-a249-70e25c11dbf2	19487
80256ca8-f8c3-4c23-afec-a0366ea19ffa	faba2e18-107d-4733-bc0a-c47df9b62be2	08f65fbe-c5b6-4aa6-abf3-49341a115432	4500
7bdb1474-a385-4bf8-bd9a-7f22983df459	dd4a5d31-ea0f-456d-aebe-47730b6f3434	18b34731-beb5-49bf-8250-b50c7b95b69c	20500
793c82e8-5936-43bb-a666-50f7a2632b13	a151cc1a-b4bb-4e9f-83e2-ee3e2648fea9	6b3dfc9b-a005-4623-98ad-979243b87b5d	17225
af466419-572d-4d51-a789-40d1ce917bc0	ce6a26e2-395d-4cc6-abf7-aba68f49b7c9	18b34731-beb5-49bf-8250-b50c7b95b69c	20500
30a86a14-561a-4abc-b526-201d11045307	a952a7f0-eb59-487c-bf51-67993c4e10db	6dc7e814-f7a7-4ba2-8f23-9f8816a27fab	21000
abdcf725-4994-474e-978f-9ef375615440	731824fa-c274-4df6-86ae-345a0b451bfe	e2f9e660-ac42-4e37-a4a5-c33fe2962998	5880
af81f3f9-45a7-4178-8c22-5573b460e0d2	6be1bb31-fd85-4f30-8ce2-f1d740d502b0	fc6c323c-8b87-47d2-bd2c-ac99bf9b640f	21000
251828d5-0840-454c-9f1f-c40e2fc8724e	403fc07d-b860-4a6f-ac83-84a2b666e1ef	5d6779ea-3e9c-466a-bebb-dc32d4a3bfc2	5880
b84dcd9a-98c9-4e2f-a4dd-15fd19268da0	cda559ef-396a-4b50-bbcd-ff63e07b7d8a	dc4d968a-6991-4b72-9dfe-aebed7b5078e	15000
911cb801-51d6-4d5d-8be9-5b61a82b006b	975c8c17-e9d4-4000-89b2-9b7b2a162e06	4b7e9174-78c7-4e81-967f-2656f15cb3e3	21000
aa6922fb-7b1d-4fed-84ae-e0eeb56f9a89	bfff7839-7692-47cd-b2f3-97a9ddce3f1c	2ce217cf-8bc1-42e0-8f15-f8dca812e123	6888
29e72e65-b021-4021-bc8b-9c47a3418931	86cf6047-fbb3-4157-87f9-6b49274d7589	b4558e8f-87e8-44f7-aa88-eed043af3909	21000
8b22e610-c44f-45e3-87bd-e46e6b14c12a	53535c59-0de9-44a2-8737-64989a15e6d2	b163ce10-e22f-48c0-80e0-2bf87c403cc5	13784
5c185de0-e85d-44c9-a6a2-552ab19c27eb	d6a05561-cdf0-4192-adb0-33b94802b3f8	f0b16bf7-518e-48eb-aebb-101cc14382fd	22500
0f0b47b9-3400-4e88-b639-52f7f15c1135	9453d9b2-683a-453d-ab29-96cf416a7447	28d85fe7-9adf-4408-aa51-f4a0798e215d	8
9a3bb01c-c0ad-42b9-aa7e-5943c7cb4ec3	520f9837-5cfd-458a-921b-13574d17bd9e	16eced84-d9ad-4c58-9896-bf7d3242a0eb	6888
0c02a424-5586-4ed7-8cb5-a04d2e5c15a5	dbe3820c-f04f-4b38-8047-4405b10a1cee	a2e77c5a-ed4e-487a-bae0-a2f6cb183f6d	6888
f5f260c9-d938-4f21-b465-571c8b3cc201	fd3cff92-87f1-45a0-a289-3bd2f46efe3c	1c214eb7-34fe-40e3-a9ac-9ebdb7f6f9c1	10480
63d51380-72d0-4c65-8418-6c147d7081b6	9f34fdf4-abd5-4c74-8c32-c1524e7c416e	09dff2b7-6641-40c6-9f4a-167e5f0e8cdf	23000
3f68c909-d002-486d-afaf-a06e4fe8a678	8a2bc7db-6f16-4d8b-ae80-9555d5e7bf43	21369e09-2faa-4b28-b567-f5a5324a340b	10480
cf397526-763b-4033-a8f6-6360429ac372	aabc9753-c5ea-472b-826b-fb5d8b714809	6e8b59d1-f42e-4535-9355-b10f6851a7af	10480
f51f0338-4906-4e72-9c13-f29de3a8b9cc	6c3a2248-3465-4bcf-8357-84a4f1709d5a	05e465a7-ac61-4e61-9d19-42b057e3e651	10480
a9d954d0-ad22-4808-8a25-6ee95808fba8	6c5e90af-836f-449d-9c90-e63944bd7005	05e465a7-ac61-4e61-9d19-42b057e3e651	10480
3c9baeac-21c8-4e96-a6f6-53133aab8c7d	1f7d812c-df1e-4815-8ee0-858b283b06b2	07d1d85e-4a34-449f-a916-84a059c5e392	10480
ea073880-11d9-413c-8d61-32eeed977ca8	832c1075-fda0-4644-b0b7-a999738b4466	5a29a2c0-f3e8-46cd-9c8e-6f695708c8c5	10480
cac30666-919e-47e3-8890-057510d01544	7c697d6c-f6b8-4351-a8dd-54ef4d7bafb3	7a6c7226-453d-4876-8189-1062c3205504	10480
e9e47103-9a35-4e88-b851-095bb03bb68f	d07083c6-5613-4480-b440-adb33306ffb9	7b8100a9-00ea-436a-a4c9-8e9e54690020	9640
613630ad-97da-4fe5-b4ea-d8c8eff50bd9	883fee49-bba6-4bd6-b83e-c5e096f1771f	bc8c7af9-40b6-4404-ba84-8adddf99df78	14000
b3b087cb-df0a-49aa-84d5-e01954a4c6ed	60e8e0b0-6c4c-4078-985e-45f85a9911fa	3540d933-482e-4ef8-8b4b-b378a75474c7	7300
23261afc-b26f-46a4-a4b0-65f06fb1b85b	a6536ab3-fbe2-43a0-84a9-651358d54a30	2b3381a7-7a84-4be7-b599-47a1107896ec	15000
08b15b68-5526-49a2-95f0-8c6919f887af	18e8be53-ab82-41e2-961b-795518a34722	2b3381a7-7a84-4be7-b599-47a1107896ec	2700
aed05e5e-c296-4100-a2b8-67b86231321a	75606357-30a2-475d-a39a-b8a94259795a	d8e264ce-2c70-4190-884f-487dacad596a	5880
7f755978-7e50-41ee-aa3e-cb99883f4445	50d45203-ca20-4d33-958f-b1b25d80c4b2	26495732-4c95-4831-b19b-f0092f55567c	1000
9763f5b4-89cf-40c5-a912-b926bfb2ae89	e5e4ea4c-9308-4fd9-83fa-2de97a117832	26495732-4c95-4831-b19b-f0092f55567c	1000
9f22bc7f-af74-4529-91cb-7616d4958ea5	9af036eb-31d9-42c8-8227-852917b50e78	26495732-4c95-4831-b19b-f0092f55567c	1000
a410820d-8667-405a-8529-2d3d9c3b4ad0	55015533-5290-4d57-acc0-5b074319fe96	26495732-4c95-4831-b19b-f0092f55567c	1000
76f7bf4c-1d27-4333-a7c0-07e3dc98188c	49cab5ba-09d4-4606-8048-b3ec83d9883a	26495732-4c95-4831-b19b-f0092f55567c	1000
5e93f18a-4a5a-4192-b29a-1ef1c612e4df	13fae9c0-662f-4c94-877f-0e042ece324a	d3b2926a-9e11-4e62-8143-9b645ba2a447	20000
bbadcc5a-35c6-419a-947d-e68f00a5daa0	51651d7c-5d7f-4e82-9a41-27125810d0a8	26495732-4c95-4831-b19b-f0092f55567c	1000
81cca55c-fffa-445e-a3aa-a379d2974ef7	455012e2-aad4-4e3a-ab45-4cae9c16ed08	26495732-4c95-4831-b19b-f0092f55567c	14000
52d53148-7ea5-4382-aff8-8ee8aefbecd0	455012e2-aad4-4e3a-ab45-4cae9c16ed08	d3b2926a-9e11-4e62-8143-9b645ba2a447	1000
\.


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payments (id, student_id, receipt_no, amount, method, note, paid_on, voided_at, voided_by, void_reason, created_at, created_by) FROM stdin;
286ffecc-caa1-4fdd-8a10-b96a8f9aeea6	e46c5b83-eb14-4515-91c0-5d18e054a0b3	MKB-2026-0001	20000	Kredi kartı		2026-09-04	\N	\N	\N	2026-09-04 17:03:23.884236+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8c719c79-6e5c-4cef-9b7a-645308678eb0	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	MKB-2026-0002	6888	Nakit		2026-09-04	\N	\N	\N	2026-09-04 17:41:55.318557+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
9a0df7e6-7001-437d-8fc7-ccf930c7454b	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	MKB-2026-O2-0003	16100	Nakit	ağustos öncesi	2026-09-05	\N	\N	\N	2026-09-05 15:17:02.576898+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a1627892-d172-4ae4-9f9d-fd8d7a79c1ad	9e6c7b72-866a-4112-aa81-d46c33c924af	MKB-2026-O2-0005	11500	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:19:35.977118+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
7152d589-d33c-4969-a06e-1c3522e6afc1	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0006	23000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:20:04.463282+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0df118c9-ee1b-41aa-8bb3-fb7e19152c91	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	MKB-2026-O2-0007	6000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:22:02.621431+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8ff5ee66-638e-4f37-8db0-e7a50f4c2f90	51d06f92-b878-41b8-91fb-6e645c42aae9	MKB-2026-O2-0008	23000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:22:20.885555+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
30898ed2-682b-401c-b126-9e60ca489423	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	MKB-2026-O2-0009	23000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:22:48.835051+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
989f9618-32e9-4461-b8c4-8ee30a53f1ae	ab10bbdd-890e-44c0-abfe-86f9534c46bf	MKB-2026-O2-0010	13000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:23:13.100712+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
f060a57c-4386-4b95-9f29-651a0903c70b	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	MKB-2026-O2-0011	16100	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:23:27.570856+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
c588c76b-51f2-43fa-bb27-4a6697533216	53436d14-e337-463e-af78-280914b287f5	MKB-2026-O2-0012	23000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:23:41.664323+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
eb54bfd2-ce89-4471-a27e-c47201855741	fda0d310-9183-4c6c-904d-ff5bba6793fc	MKB-2026-O2-0013	6000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:23:58.594142+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
b49e47d1-580d-46be-b18c-37a982b9857c	8be32c92-92cd-487e-9075-e7190b0c15ef	MKB-2026-O2-0015	11500	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:24:58.692631+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d2dd4f7b-65ba-49ab-a90f-40143a434eed	60614cac-4e0e-4901-9b0c-fc9669fc1367	MKB-2026-O2-0017	23000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:25:53.297841+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2881ed28-12ff-4495-90a9-964f65b2eb87	87c4c0c7-c177-4185-853d-c50eb808b8a2	MKB-2026-O2-0018	23000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:26:02.524489+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
cfd00b22-b250-4483-859f-954332da8aea	888bafa8-04ef-4fe1-bd35-1641e3617464	MKB-2026-O2-0019	23000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:26:09.035023+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
aa56423b-5b95-45d7-ba86-583fa6f72199	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0020	15800	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:31:59.983026+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
959e9232-4dd4-4fa8-a96d-0c89e17a2bfd	7a5e4817-975f-486c-8ef7-682154e664c9	MKB-2026-O2-0022	190000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:32:53.675781+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
71eed40a-7702-402a-9ebf-393a0e7fdf84	51d06f92-b878-41b8-91fb-6e645c42aae9	MKB-2026-O2-0023	200000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:33:09.829245+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
ed17df6b-573f-40dd-b044-8b314c7a7b3a	59765618-dba6-41d7-837e-03d8f5786570	MKB-2026-O1-0001	14350	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:37:31.125494+00	dca43f71-f24f-42e0-999b-6edd03615e32
33f529c6-a8d3-4106-a9db-8397255fc855	d7737ce0-f55d-4136-b8bf-2a3b5179829c	MKB-2026-O1-0003	14350	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:38:02.01239+00	dca43f71-f24f-42e0-999b-6edd03615e32
1cc3ab2c-10ae-4fb4-ae4d-1675a63594d3	55f118bb-377c-4f03-b63a-ec93d93165fd	MKB-2026-O1-0004	14350	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:38:18.609445+00	dca43f71-f24f-42e0-999b-6edd03615e32
99c3be67-5051-4b41-8af6-7599deeb79ea	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	MKB-2026-O1-0006	14350	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:38:56.98931+00	dca43f71-f24f-42e0-999b-6edd03615e32
2482ebf7-03ef-4622-9e38-38947860ce5b	e081d721-9a20-4ca4-835a-f4cce87d0c02	MKB-2026-O1-0010	120000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:41:20.46017+00	dca43f71-f24f-42e0-999b-6edd03615e32
d4647337-1e01-415d-add0-d7c31cb7c01b	147b4b68-2e01-4ad0-a3f3-b8ef00db7247	MKB-2026-O1-0012	58800	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	\N	\N	\N	2026-09-05 15:41:56.248624+00	dca43f71-f24f-42e0-999b-6edd03615e32
1e10d5dd-103c-4c63-a1e7-5931cdba9777	e081d721-9a20-4ca4-835a-f4cce87d0c02	MKB-2026-O1-0017	13000	Havale/EFT	7 AĞUSTOS	2026-09-05	\N	\N	\N	2026-09-05 15:59:53.651061+00	dca43f71-f24f-42e0-999b-6edd03615e32
eff9a3c4-0d38-42e5-927d-2b875b80e3a9	e954bdbb-68cf-4137-8cbf-48db1499b633	MKB-2026-O1-0018	20500	Nakit	5 AĞUSTOS	2026-09-05	\N	\N	\N	2026-09-05 16:03:18.55883+00	dca43f71-f24f-42e0-999b-6edd03615e32
237477e5-0430-4006-ba01-1b013f2b865b	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	MKB-2026-O1-0023	5300	Nakit	5 AĞUSTOS NAKİT	2026-09-05	\N	\N	\N	2026-09-05 16:09:18.476274+00	dca43f71-f24f-42e0-999b-6edd03615e32
33eb0d2a-641b-4ebb-a1a1-7dcfc0b581ef	6f55d900-4c0a-4c87-b24e-2025b25ac257	MKB-2026-O1-0025	10250	Havale/EFT	6 AĞUSTOS	2026-09-05	\N	\N	\N	2026-09-05 16:12:01.313426+00	dca43f71-f24f-42e0-999b-6edd03615e32
50d5e7f7-590a-4ffe-b2c1-5f7be0a4ac68	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	MKB-2026-O1-0027	14350	Kredi kartı	Pos	2026-09-05	\N	\N	\N	2026-09-05 16:50:48.845936+00	dca43f71-f24f-42e0-999b-6edd03615e32
1c48121a-245a-4932-8b9d-57f075a2d003	9e6c7b72-866a-4112-aa81-d46c33c924af	MKB-2026-O2-0026	11500	Nakit		2026-09-05	\N	\N	\N	2026-09-05 17:12:51.47157+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
71ac2659-d28c-4cdf-bbed-a938266cfee5	cbffbb02-9eaa-4147-a228-e48b67c87c3d	MKB-2026-O2-0027	23000	Nakit		2026-09-05	\N	\N	\N	2026-09-05 17:13:19.270051+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
b7ea67e6-67be-4718-9c7e-3e38e3797634	8be32c92-92cd-487e-9075-e7190b0c15ef	MKB-2026-O2-0028	11500	Havale/EFT		2026-09-05	\N	\N	\N	2026-09-05 17:17:23.921166+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
271df5b8-674f-4021-b90a-e11d40bb58b4	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	MKB-2026-O2-0029	13000	Havale/EFT		2026-09-05	\N	\N	\N	2026-09-05 17:19:27.274186+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
55cd48fe-507a-4080-a833-b9881dffb3e1	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	MKB-2026-O1-0024	2200	Nakit	5 AĞUSTOS	2026-09-05	2026-09-24 12:53:54.408303+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 16:11:29.77628+00	dca43f71-f24f-42e0-999b-6edd03615e32
78a81f3f-658c-4a82-ae83-4dc2673ddaed	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0013	18000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-09-30 15:02:45.549609+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 15:42:15.695475+00	dca43f71-f24f-42e0-999b-6edd03615e32
406c973a-6bde-4c0a-84ff-6fa9d7548828	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0007	20500	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-09-30 15:04:05.838694+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 15:39:18.04779+00	dca43f71-f24f-42e0-999b-6edd03615e32
cf725035-12b8-4deb-b942-8efc667d574a	c4356507-a24c-4476-8058-028f3be92f62	MKB-2026-O1-0015	13500	Nakit		2026-09-05	2026-10-03 15:17:59.795474+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 15:48:46.830065+00	dca43f71-f24f-42e0-999b-6edd03615e32
4be97fc2-838c-4f2a-a5cf-c706e5f86310	3e631836-51c5-4de7-97bd-364a3a12224a	MKB-2026-O1-0021	17225	Havale/EFT	24 AĞUSTOS	2026-09-05	2026-10-06 14:09:52.249069+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 16:06:27.618735+00	dca43f71-f24f-42e0-999b-6edd03615e32
90bb8102-a6ab-4f49-b25c-f5a8ff82045d	718b8915-9a42-49ac-a144-31f204d587e6	MKB-2026-O1-0011	4270	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-10-06 15:12:00.453244+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 15:41:36.086265+00	dca43f71-f24f-42e0-999b-6edd03615e32
b8017983-ceb1-4e97-a1ac-6e1c91035200	e5430362-1cd4-47e0-b72a-9da1ee357fb0	MKB-2026-O1-0020	20500	Havale/EFT	10 AĞUSTOS	2026-09-05	2026-10-07 09:40:05.973028+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 16:05:24.512691+00	dca43f71-f24f-42e0-999b-6edd03615e32
3761d521-f414-4af9-94b6-e589ea9dbe45	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	MKB-2026-O2-0024	14000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-10-07 10:10:25.646656+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-05 15:33:32.804797+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
c9a2622a-77ae-450e-bd06-c815cb527553	922db9a0-e7c9-45c9-99c9-d8d260b35463	MKB-2026-O2-0025	9490	Havale/EFT		2026-09-05	2026-10-07 11:54:32.089229+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-05 17:12:18.601033+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8ce4020c-c757-45a1-b1e8-5ed4a14808bb	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	MKB-2026-O2-0016	12000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-10-12 08:00:21.160917+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-05 15:25:24.387648+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8e2427fe-bc2a-40e8-b5ba-be040d9d0e41	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	MKB-2026-O2-0014	12000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-10-12 08:19:02.447346+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-05 15:24:37.984034+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a680bcd5-f701-4147-bb41-958022d73de3	92160e35-cd9c-4dee-baef-5ab728f035bf	MKB-2026-O1-0008	20500	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-10-12 09:04:44.693876+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 15:39:37.135575+00	dca43f71-f24f-42e0-999b-6edd03615e32
6dd90234-4368-41e5-8be7-5a6322965667	727ef462-56bf-4891-8706-4b1820e46600	MKB-2026-O1-0026	20500	Kredi kartı	10 AĞUSTOS	2026-09-05	2026-10-12 09:08:42.905073+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 16:12:48.212581+00	dca43f71-f24f-42e0-999b-6edd03615e32
f6cc0c8d-0091-43e3-807e-61a8ab255136	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	MKB-2026-O2-0021	100000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-10-15 07:58:49.9542+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-05 15:32:29.049206+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
51f73b66-7274-42c0-b66c-769a11ca7f68	e85e7f7f-1def-4285-8988-fbf8bf7f5146	MKB-2026-O2-0004	23000	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-10-30 08:30:48.883047+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-05 15:17:39.005544+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d60116b7-242d-4034-8b27-5cdb7fcf84f0	c30dad44-5385-47a0-a91f-c2bbea984257	MKB-2026-O2-0030	11500	Havale/EFT		2026-09-05	\N	\N	\N	2026-09-05 17:20:00.536256+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
aeece0b8-e43a-480d-84f5-6a2e8f314c03	66d0aa41-9500-417d-a687-112f28724706	MKB-2026-O2-0032	23000	Havale/EFT		2026-09-05	\N	\N	\N	2026-09-05 17:20:42.771499+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
62d447c8-3534-4d37-a371-87207c0c2c17	64f005d1-2733-493e-ac45-096a92e4ce99	MKB-2026-O2-0033	23000	Havale/EFT		2026-09-05	\N	\N	\N	2026-09-05 17:21:20.833925+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
525f075b-1ed1-4234-b362-2a97d2bf1d39	3b7b7040-8851-4651-9b39-bb41f8af71de	MKB-2026-O2-0036	23000	Havale/EFT		2026-09-05	\N	\N	\N	2026-09-05 17:22:59.548242+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
900117fe-998d-459b-a7ba-ba2614ef4a48	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	MKB-2026-O2-0037	23000	Havale/EFT		2026-09-05	\N	\N	\N	2026-09-05 17:23:33.643368+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
4d4fc1ee-d0c9-4fbc-aae5-bd2a16bea02a	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	MKB-2026-O2-0038	23000	Kredi kartı	pos	2026-09-05	\N	\N	\N	2026-09-05 17:25:32.671195+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
178a3fbd-ce3e-423a-9ac6-67a5bfe2b0ff	cce1587f-e4f2-46c7-830b-d96adcd23564	MKB-2026-O1-0028	20500	Kredi kartı	pos	2026-09-05	\N	\N	\N	2026-09-05 17:27:55.978881+00	dca43f71-f24f-42e0-999b-6edd03615e32
ccdb20f4-ffc1-48cc-b154-2748f9ad4a21	6f55d900-4c0a-4c87-b24e-2025b25ac257	MKB-2026-O1-0029	10250	Kredi kartı	pos	2026-09-05	\N	\N	\N	2026-09-05 17:28:50.976476+00	dca43f71-f24f-42e0-999b-6edd03615e32
2adc5be2-1f90-4793-bec0-a2d5dafcc486	f7124766-a3c0-4cb4-9832-52cd0dd4f661	MKB-2026-O1-0030	20500	Kredi kartı	pos	2026-09-05	\N	\N	\N	2026-09-05 17:34:02.482116+00	dca43f71-f24f-42e0-999b-6edd03615e32
b01bb89e-dcd0-43f8-82ea-d960f52d9f34	55f118bb-377c-4f03-b63a-ec93d93165fd	MKB-2026-O1-0031	5880	Nakit	5880	2026-09-07	\N	\N	\N	2026-09-07 08:21:39.321391+00	dca43f71-f24f-42e0-999b-6edd03615e32
fbb1fccf-8da5-4b09-972b-bd214ca4a7c6	55f118bb-377c-4f03-b63a-ec93d93165fd	MKB-2026-O1-0032	5880	Kredi kartı		2026-09-07	\N	\N	\N	2026-09-07 08:21:57.531503+00	dca43f71-f24f-42e0-999b-6edd03615e32
224ca8a0-eff2-4705-a184-8b172996c034	55f118bb-377c-4f03-b63a-ec93d93165fd	MKB-2026-O1-0033	5880	Kredi kartı		2026-09-07	\N	\N	\N	2026-09-07 08:22:08.493301+00	dca43f71-f24f-42e0-999b-6edd03615e32
e3628ace-d633-413f-b4ac-b179a1c8f982	55f118bb-377c-4f03-b63a-ec93d93165fd	MKB-2026-O1-0034	5880	Kredi kartı		2026-09-07	\N	\N	\N	2026-09-07 08:22:21.798085+00	dca43f71-f24f-42e0-999b-6edd03615e32
23867556-49eb-49df-babb-44642a8cb3cc	55f118bb-377c-4f03-b63a-ec93d93165fd	MKB-2026-O1-0035	5880	Kredi kartı		2026-09-07	\N	\N	\N	2026-09-07 08:22:35.109605+00	dca43f71-f24f-42e0-999b-6edd03615e32
90c92f2c-8d55-44f6-826f-014e7b67044d	55f118bb-377c-4f03-b63a-ec93d93165fd	MKB-2026-O1-0036	4500	Nakit		2026-09-07	\N	\N	\N	2026-09-07 08:22:45.866921+00	dca43f71-f24f-42e0-999b-6edd03615e32
c0c6ee3b-1fbb-4c0d-bb0b-580c39b560cf	773edc34-7fce-4eb2-bb67-9ebba94798ea	MKB-2026-O1-0038	20500	Havale/EFT		2026-09-07	\N	\N	\N	2026-09-07 10:55:29.224243+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
ed37a1de-ed6f-4f1e-8d3c-5dfd40563fda	773edc34-7fce-4eb2-bb67-9ebba94798ea	MKB-2026-O1-0039	14000	Havale/EFT		2026-09-07	\N	\N	\N	2026-09-07 10:55:55.749439+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
28b9efa2-c1ac-4227-983e-4334a126c167	e081d721-9a20-4ca4-835a-f4cce87d0c02	MKB-2026-O1-0040	11500	Nakit		2026-09-07	\N	\N	\N	2026-09-07 14:33:19.807548+00	dca43f71-f24f-42e0-999b-6edd03615e32
53d4086c-0f9b-4c03-8a11-c581862ec6b6	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	MKB-2026-O2-0043	10000	Nakit		2026-09-08	\N	\N	\N	2026-09-08 07:05:11.198328+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
943e769d-6ca1-42dc-9549-14774e123f23	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	MKB-2026-O2-0044	8000	Havale/EFT	HASAN YILDIZ	2026-09-08	\N	\N	\N	2026-09-08 16:38:54.430626+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a1cca443-645e-474c-8bbf-51f4517de302	acffe226-c8c6-4479-8995-805625673b97	MKB-2026-O2-0045	23000	Havale/EFT		2026-09-08	\N	\N	\N	2026-09-08 16:39:17.680079+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
f2093e26-21bc-4e60-bba9-e54acc50cee2	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	MKB-2026-O2-0046	6880	Havale/EFT	Arife Akça	2026-09-08	\N	\N	\N	2026-09-08 17:09:23.229857+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
75501b12-b883-4ec5-8a39-43ef9cccfd92	cbffbb02-9eaa-4147-a228-e48b67c87c3d	MKB-2026-O2-0047	10000	Havale/EFT	yasin bugur	2026-09-09	\N	\N	\N	2026-09-09 15:47:21.442194+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
089bbe5e-bb87-41c9-baa1-85e91b7a68e3	ab10bbdd-890e-44c0-abfe-86f9534c46bf	MKB-2026-O2-0040	10000	Kredi kartı	pos	2026-09-07	2026-09-09 15:54:30.061609+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-07 10:57:04.430723+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
ef056314-73d6-46fd-b99f-25f4adf94190	ab10bbdd-890e-44c0-abfe-86f9534c46bf	MKB-2026-O2-0048	10000	Kredi kartı	mustafa efe	2026-09-07	\N	\N	\N	2026-09-09 15:54:30.061609+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
f96d21e1-a0aa-46e9-b6c0-4c0da86d2b03	f9757803-cf60-4b40-9251-eae885b4c80f	MKB-2026-O2-0049	23000	Havale/EFT	melih ülker barut	2026-09-09	2026-09-09 16:21:24.176744+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-09 16:20:31.519229+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
3b3b0077-5573-4af6-b9f1-616d2066d519	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	MKB-2026-O1-0042	20500	Nakit		2026-09-10	2026-09-10 12:23:52.85159+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-10 11:51:58.241994+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
e9150e5c-3e22-46b9-9feb-680be42ed6d4	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	MKB-2026-O1-0043	20500	Nakit		2026-09-10	\N	\N	\N	2026-09-10 12:24:12.097109+00	dca43f71-f24f-42e0-999b-6edd03615e32
07e5328b-665d-4b80-bf7e-cd2b3bccd1c5	e954bdbb-68cf-4137-8cbf-48db1499b633	MKB-2026-O1-0019	7750	Nakit	5 AĞUSTOS	2026-09-05	2026-09-10 14:04:07.268061+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 16:04:56.673079+00	dca43f71-f24f-42e0-999b-6edd03615e32
63e7d7c8-2808-47b7-ac15-4ab9d117a9c4	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	MKB-2026-O1-0041	15000	Nakit		2026-09-10	2026-09-11 14:57:46.317751+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-10 11:50:55.443875+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
43bd7875-97c0-47d4-9e67-12b47ff1ff76	51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	MKB-2026-O1-0044	15000	Kredi kartı		2026-09-10	\N	\N	\N	2026-09-11 14:57:46.317751+00	dca43f71-f24f-42e0-999b-6edd03615e32
0526fff6-e08c-4b48-b960-a093b0528004	902205cf-820f-46db-ac33-e3949d352771	MKB-2026-O1-0045	15000	Nakit		2026-09-15	\N	\N	\N	2026-09-15 05:47:10.913435+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
32360433-edfd-4639-863a-eda133dda6d5	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	MKB-2026-O1-0046	7350	Havale/EFT		2026-09-15	\N	\N	\N	2026-09-15 05:50:20.469149+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
87f351c6-4e3e-4d0b-ae36-02143200503c	16f83d50-1deb-4f6a-b995-31d14cafcf20	MKB-2026-O1-0047	21000	Havale/EFT		2026-09-15	\N	\N	\N	2026-09-15 05:57:49.699812+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
b3c5138e-cb89-4cf9-8307-6c2a3c0518e1	41344c23-5f72-4ed1-8f56-53770eff4f45	MKB-2026-O1-0049	20500	Kredi kartı		2026-09-15	\N	\N	\N	2026-09-15 06:02:40.683229+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
e75166ac-3d12-48f2-be4f-0c9d311ee626	41344c23-5f72-4ed1-8f56-53770eff4f45	MKB-2026-O1-0050	18620	Kredi kartı		2026-09-15	\N	\N	\N	2026-09-15 06:03:36.29594+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
595b6076-408e-4292-992e-127821ff1c57	66d0aa41-9500-417d-a687-112f28724706	MKB-2026-O2-0051	21000	Nakit		2026-09-15	\N	\N	\N	2026-09-15 09:14:47.745464+00	8646f30d-0d49-4780-908c-dc019f49e9e3
d770a635-0189-4501-8fe6-47cbdd16ff2c	7a5e4817-975f-486c-8ef7-682154e664c9	MKB-2026-O2-0054	23000	Kredi kartı	HAMZA ŞİMŞEK	2026-09-15	\N	\N	\N	2026-09-15 11:05:22.002101+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a3ef0ea9-ae7c-4cd3-9369-bee4fe07a3ad	e954bdbb-68cf-4137-8cbf-48db1499b633	MKB-2026-O1-0051	23750	Havale/EFT	Selim Çakmak	2026-09-15	2026-09-15 14:55:15.35933+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-15 09:39:11.638386+00	dca43f71-f24f-42e0-999b-6edd03615e32
1f0de800-9dc0-4d4f-81b9-76af023d2b0f	c4356507-a24c-4476-8058-028f3be92f62	MKB-2026-O1-0048	7000	Havale/EFT		2026-09-15	2026-10-03 15:18:04.481109+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-15 06:02:09.993989+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
13c49523-dbb2-4cfe-9c93-041b8a877f4a	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	MKB-2026-O1-0037	20500	Kredi kartı		2026-09-07	2026-10-06 14:27:22.412495+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-07 10:55:05.572267+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
370c9c42-bb75-4c3e-a497-f5ea72390365	357f9e5e-181f-4b06-95db-252eb581ae04	MKB-2026-O2-0052	23000	Havale/EFT	SEYİT TAHA GENÇ	2026-09-15	2026-10-07 10:03:22.785684+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-15 10:45:10.325013+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8eee38e3-881b-4c6c-80ec-2bcab064e1cd	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	MKB-2026-O2-0031	8100	Havale/EFT		2026-09-05	2026-10-07 10:05:04.018194+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-05 17:20:24.51531+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
eebeb2a3-e0c4-40a3-8d92-b13d2b6dfbb1	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	MKB-2026-O2-0041	23000	Havale/EFT	abdurrahman ozyurek	2026-09-07	2026-10-07 10:07:47.808411+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-07 15:27:11.751882+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
4d99237a-faa9-48d3-8ed7-977724af8542	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	MKB-2026-O2-0056	6880	Havale/EFT		2026-09-15	2026-10-07 10:55:12.861692+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-15 11:39:51.88373+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8331f2ab-e8f9-48cb-95e0-1766caad3fc8	922db9a0-e7c9-45c9-99c9-d8d260b35463	MKB-2026-O2-0035	2602	Havale/EFT		2026-09-05	2026-10-07 11:37:31.254934+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-05 17:22:39.262078+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
41656f13-a36c-4334-825a-b21628c38a68	f9757803-cf60-4b40-9251-eae885b4c80f	MKB-2026-O2-0050	23000	Kredi kartı	melih ülker barut	2026-09-09	2026-10-10 14:34:20.789159+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-09 16:21:24.176744+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
1587156e-d1c4-4bba-9a42-f21cf3b9a74f	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	MKB-2026-O2-0039	11000	Kredi kartı	pos	2026-09-05	2026-10-12 08:19:07.291093+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-05 17:26:02.930903+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
fab969c6-db6d-428f-8ca4-c30172f6ce93	92160e35-cd9c-4dee-baef-5ab728f035bf	MKB-2026-O1-0053	17225	Havale/EFT	BUSE YAVUZ VINOV	2026-09-15	2026-10-12 09:04:34.277406+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-15 13:02:29.043012+00	dca43f71-f24f-42e0-999b-6edd03615e32
d4cb199b-4172-43db-8b50-87f90491725a	727ef462-56bf-4891-8706-4b1820e46600	MKB-2026-O1-0052	20500	Havale/EFT	EMRULLAH UÇARKUŞ VINOV	2026-09-15	2026-10-12 09:08:37.421142+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-15 13:01:10.832634+00	dca43f71-f24f-42e0-999b-6edd03615e32
97d97eef-4941-4dcb-9162-cd1a4c979e7f	9d7d79be-1083-4370-b139-df51584d53b9	MKB-2026-O1-0054	14350	Nakit		2026-09-15	2026-09-15 15:07:42.508553+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-15 15:07:33.648757+00	dca43f71-f24f-42e0-999b-6edd03615e32
6a8907e2-f8d5-4fae-959e-ee9a9ad8d4e7	9d7d79be-1083-4370-b139-df51584d53b9	MKB-2026-O1-0055	14350	Kredi kartı		2026-09-15	\N	\N	\N	2026-09-15 15:07:42.508553+00	dca43f71-f24f-42e0-999b-6edd03615e32
d0b2d21f-13e8-4c25-bd5a-339bbaf19158	9d7d79be-1083-4370-b139-df51584d53b9	MKB-2026-O1-0059	5880	Kredi kartı		2026-09-15	\N	\N	\N	2026-09-15 15:14:44.469539+00	dca43f71-f24f-42e0-999b-6edd03615e32
30263c94-f224-45d3-a436-b986512271bc	9d7d79be-1083-4370-b139-df51584d53b9	MKB-2026-O1-0060	5880	Kredi kartı		2026-09-15	\N	\N	\N	2026-09-15 15:14:51.413519+00	dca43f71-f24f-42e0-999b-6edd03615e32
56e85f52-fcc4-47d9-a357-80aabfe283d1	9d7d79be-1083-4370-b139-df51584d53b9	MKB-2026-O1-0056	33000	Kredi kartı		2026-09-15	2026-09-15 15:13:24.348075+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-15 15:08:49.950437+00	dca43f71-f24f-42e0-999b-6edd03615e32
8f2db033-5359-4260-aca8-71dad157c3b6	9d7d79be-1083-4370-b139-df51584d53b9	MKB-2026-O1-0057	5880	Kredi kartı		2026-09-15	\N	\N	\N	2026-09-15 15:13:56.930466+00	dca43f71-f24f-42e0-999b-6edd03615e32
105c114e-b403-44e2-9695-3d910e6672d3	9d7d79be-1083-4370-b139-df51584d53b9	MKB-2026-O1-0058	5880	Kredi kartı	5880	2026-09-15	\N	\N	\N	2026-09-15 15:14:37.703388+00	dca43f71-f24f-42e0-999b-6edd03615e32
9f429290-63f7-434e-9fe9-a01dfe030d64	9d7d79be-1083-4370-b139-df51584d53b9	MKB-2026-O1-0061	5880	Kredi kartı		2026-09-15	\N	\N	\N	2026-09-15 15:14:58.182457+00	dca43f71-f24f-42e0-999b-6edd03615e32
597f9a03-9927-4c58-9530-3a8434d2b259	9d7d79be-1083-4370-b139-df51584d53b9	MKB-2026-O1-0062	3600	Kredi kartı		2026-09-15	\N	\N	\N	2026-09-15 15:15:46.020649+00	dca43f71-f24f-42e0-999b-6edd03615e32
fce12070-dd84-447d-a0c8-1ee30a75b3d7	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0063	20500	Kredi kartı	25 Ağustosta öedeme yaptılar	2026-09-16	\N	\N	\N	2026-09-16 10:50:16.633422+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
7073e0d5-297b-4cb5-b89a-9423e906b736	95c88255-2948-452e-8b8f-1133c8d7d156	MKB-2026-O1-0064	20500	Kredi kartı		2026-09-16	\N	\N	\N	2026-09-16 11:08:02.379363+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
22237cea-c606-4b2f-973b-9fddf52cb66f	3e07bf2e-3802-4f8a-83ce-bc022c18da32	MKB-2026-O2-0057	23000	Havale/EFT	zeynep yıldız	2026-09-16	\N	\N	\N	2026-09-16 13:30:37.270532+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
be34aae1-1236-4039-8182-4df0e32fb37e	546dcb16-c912-4af7-8a16-1538e66f5ec4	MKB-2026-O2-0058	16100	Havale/EFT	CEBİMPOS	2026-09-17	\N	\N	\N	2026-09-17 11:00:48.995915+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
5e88574f-c61c-495a-be6b-9c4cf142ed95	60614cac-4e0e-4901-9b0c-fc9669fc1367	MKB-2026-O2-0059	21000	Havale/EFT	EMRE ALÇİÇEK	2026-09-17	\N	\N	\N	2026-09-17 12:17:16.819838+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
c8a920b7-328f-4cfd-8052-56720505d482	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	MKB-2026-O2-0060	20000	Kredi kartı	FAHRETTİN KOCA VİNOV	2026-09-19	\N	\N	\N	2026-09-19 10:58:50.323232+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
00631b86-0060-4d43-841a-756dc5bcba77	ab10bbdd-890e-44c0-abfe-86f9534c46bf	MKB-2026-O2-0061	16500	Nakit	VİNOV	2026-09-19	\N	\N	\N	2026-09-19 11:00:01.887381+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
cb62890d-56ee-4182-8b2e-1fcd2375e506	95c88255-2948-452e-8b8f-1133c8d7d156	MKB-2026-O1-0065	15000	Nakit	Salih İnce CebimPos	2026-09-19	\N	\N	\N	2026-09-19 11:54:13.740959+00	dca43f71-f24f-42e0-999b-6edd03615e32
bc1a6892-62d8-43a1-976c-334960bc07de	95c88255-2948-452e-8b8f-1133c8d7d156	MKB-2026-O1-0066	15000	Nakit	Salih İnce CebimPos	2026-09-19	\N	\N	\N	2026-09-19 11:54:24.59603+00	dca43f71-f24f-42e0-999b-6edd03615e32
eb3ca0ea-4d31-4393-9c66-536d2c2947c7	95c88255-2948-452e-8b8f-1133c8d7d156	MKB-2026-O1-0067	15000	Nakit	Salih İnce CebimPos	2026-09-19	\N	\N	\N	2026-09-19 11:54:30.829909+00	dca43f71-f24f-42e0-999b-6edd03615e32
7479efc2-ed42-41c2-a66a-4df2cecc87de	95c88255-2948-452e-8b8f-1133c8d7d156	MKB-2026-O1-0068	15000	Nakit	Salih İnce CebimPos	2026-09-19	\N	\N	\N	2026-09-19 11:54:36.983967+00	dca43f71-f24f-42e0-999b-6edd03615e32
fdb7abd8-4f75-488a-88f9-88b6db956364	95c88255-2948-452e-8b8f-1133c8d7d156	MKB-2026-O1-0069	15000	Nakit	Salih İnce CebimPos	2026-09-19	\N	\N	\N	2026-09-19 11:54:43.949878+00	dca43f71-f24f-42e0-999b-6edd03615e32
217c8bb9-bff3-48d9-b5fa-cdbcee29d3a3	949be70b-9eb9-433f-a57f-5183e064b10b	MKB-2026-O2-0062	16100	Kredi kartı	SALİH İNCE CEBİMPOS	2026-09-19	2026-09-19 11:56:08.201411+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-19 11:55:58.292539+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
3305323d-7627-40bc-97de-0c2acb051771	949be70b-9eb9-433f-a57f-5183e064b10b	MKB-2026-O2-0063	15000	Kredi kartı	SALİH İNCE CEBİMPOS	2026-09-19	\N	\N	\N	2026-09-19 11:56:08.201411+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
13d83a1d-4e19-47df-8f0c-bb5d2ad8542f	fda0d310-9183-4c6c-904d-ff5bba6793fc	MKB-2026-O2-0064	6888	Nakit	68880	2026-09-21	\N	\N	\N	2026-09-21 11:51:04.667697+00	8646f30d-0d49-4780-908c-dc019f49e9e3
1f1f1106-29a6-4d80-b979-9adbcb6d5d2b	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	MKB-2026-O2-0065	21000	Kredi kartı	Sümeyye Çetinhan Vinov	2026-09-22	\N	\N	\N	2026-09-22 07:19:49.757116+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8b787785-284d-463f-91bb-cbb73a57b891	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	MKB-2026-O2-0066	6888	Nakit	HASAN YILDIZ VİNOV	2026-09-22	\N	\N	\N	2026-09-22 07:20:41.456594+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
23789493-659b-459c-92d2-a025be0193f1	acffe226-c8c6-4479-8995-805625673b97	MKB-2026-O2-0068	18000	Kredi kartı	oğuz cihan vinov	2026-09-22	\N	\N	\N	2026-09-22 08:16:29.79596+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
afa1a911-1147-46e7-ae04-7e4dbb5cb6a9	8be32c92-92cd-487e-9075-e7190b0c15ef	MKB-2026-O2-0069	21000	Kredi kartı	mustafa emre kaya vinov	2026-09-22	\N	\N	\N	2026-09-22 08:17:01.848018+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d8f42b0e-e126-4ebd-aab9-5b41ce33784f	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0070	16100	Nakit	9100	2026-09-23	2026-09-23 14:57:55.715086+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-23 14:57:40.689406+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0bf07615-7ba9-43f9-aba7-cda97f05ddc0	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0071	9100	Nakit		2026-09-23	\N	\N	\N	2026-09-23 14:57:55.715086+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
7b66f7d6-419b-489c-b83c-407d858ebe70	888bafa8-04ef-4fe1-bd35-1641e3617464	MKB-2026-O2-0072	21000	Havale/EFT	Hamdi Yılmaz vakıf	2026-09-23	\N	\N	\N	2026-09-23 15:14:41.985844+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
9fbac8ba-3dbd-4130-91aa-1cfaa058a3d4	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	MKB-2026-O2-0073	16100	Nakit	ESRA TUNCER VAKIF	2026-09-23	\N	\N	\N	2026-09-23 15:16:00.644606+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
bdc973d8-be21-4de6-9e76-2ae6fd851af1	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	MKB-2026-O2-0074	3900	Nakit	ESRA TUNCER VAKIF	2026-09-23	\N	\N	\N	2026-09-23 15:16:15.599568+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
cd1d66b5-bbb2-4af1-846a-6860fdad20f1	c30dad44-5385-47a0-a91f-c2bbea984257	MKB-2026-O2-0075	11500	Havale/EFT	VAKIF	2026-09-23	2026-09-23 15:18:28.529452+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-23 15:17:29.480408+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
65016fb7-6aea-4363-aac4-3d14ac401cdd	c30dad44-5385-47a0-a91f-c2bbea984257	MKB-2026-O2-0076	11500	Nakit	VAKIF	2026-09-23	2026-09-23 15:18:38.769791+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-23 15:17:42.473679+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d0d18b66-bd2e-476c-89e6-ed5aebce902c	c30dad44-5385-47a0-a91f-c2bbea984257	MKB-2026-O2-0077	22500	Havale/EFT	VAKIF	2026-09-23	\N	\N	\N	2026-09-23 15:18:38.769791+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
acd88065-8dd3-4502-b3cd-7f529b4a1e12	bde922ac-a850-452b-b665-13806341773b	MKB-2026-O1-0070	10250	Nakit	VAKIZ	2026-09-23	2026-09-23 16:24:29.526418+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-23 16:24:18.671052+00	dca43f71-f24f-42e0-999b-6edd03615e32
82f2468f-a6e7-44f8-838e-d23cd0ed8fc5	bde922ac-a850-452b-b665-13806341773b	MKB-2026-O1-0072	18620	Nakit	VAKIF	2026-09-23	\N	\N	\N	2026-09-23 16:24:45.020723+00	dca43f71-f24f-42e0-999b-6edd03615e32
5ec5cd09-faa7-419e-8c0b-1b4dca9a8957	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	MKB-2026-O2-0078	20000	Havale/EFT	VAKIF	2026-09-23	\N	\N	\N	2026-09-23 19:06:26.427364+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
be795ced-34e3-4a13-aad2-886c5af68bbd	87c4c0c7-c177-4185-853d-c50eb808b8a2	MKB-2026-O2-0079	23000	Nakit		2026-09-23	\N	\N	\N	2026-09-23 19:10:01.905878+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
7132a933-db92-43a7-881d-acd166b90771	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	MKB-2026-O2-0080	17000	Havale/EFT	SEMİH GÜNDÜZ VAKIF	2026-09-23	\N	\N	\N	2026-09-23 19:14:18.370086+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0d43953f-8ded-41fc-b68c-ff2d6dc5cb9c	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	MKB-2026-O2-0081	19000	Havale/EFT	SEMİH GÜNDÜZ VAKIF	2026-09-23	\N	\N	\N	2026-09-23 19:14:37.94949+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
84472aba-723e-410a-a0b0-e6e313ba3f53	59765618-dba6-41d7-837e-03d8f5786570	MKB-2026-O1-0073	5880	Kredi kartı	CebimPos	2026-09-24	\N	\N	\N	2026-09-24 07:24:46.578035+00	dca43f71-f24f-42e0-999b-6edd03615e32
e99001cf-ee7b-4da3-a8aa-4559c3cfeec0	3e07bf2e-3802-4f8a-83ce-bc022c18da32	MKB-2026-O2-0082	21000	Nakit	ZEYNEP YILDIZ VİNOV	2026-09-24	\N	\N	\N	2026-09-24 09:50:11.057395+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
252eb118-d202-4316-81f2-f71070de5e7b	78a7918a-99b8-4960-bff0-90077d5d9bd7	MKB-2026-O1-0074	10000	Kredi kartı		2026-09-24	\N	\N	\N	2026-09-24 11:32:11.8208+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
46312bb8-4122-4e14-ab28-b6b207983e53	78a7918a-99b8-4960-bff0-90077d5d9bd7	MKB-2026-O1-0075	17640	Kredi kartı		2026-09-24	\N	\N	\N	2026-09-24 11:32:55.477561+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
b218f485-c31c-46b0-b82a-2890072f8049	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	MKB-2026-O1-0077	9000	Nakit	9050	2026-09-24	\N	\N	\N	2026-09-24 12:55:03.234867+00	dca43f71-f24f-42e0-999b-6edd03615e32
d6597216-c4ed-4170-8ebd-0d453da93ed8	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	MKB-2026-O1-0076	5300	Nakit		2026-09-24	2026-09-24 12:55:12.6014+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-24 12:54:42.211611+00	dca43f71-f24f-42e0-999b-6edd03615e32
81987038-ecb3-48ce-ac47-8c8e15a3bd0a	0e29a922-e989-4b76-922d-fe68fe139d52	MKB-2026-O1-0022	14350	Nakit	5300	2026-09-05	2026-09-24 12:55:31.463457+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 16:07:13.873693+00	dca43f71-f24f-42e0-999b-6edd03615e32
dcd98a9d-7993-4294-9290-19298cbdd58c	6f55d900-4c0a-4c87-b24e-2025b25ac257	MKB-2026-O1-0078	18000	Kredi kartı	CEBİMPOS	2026-09-24	\N	\N	\N	2026-09-24 13:02:55.325101+00	dca43f71-f24f-42e0-999b-6edd03615e32
d0602598-928e-48f8-8746-85fad0335cc6	f7124766-a3c0-4cb4-9832-52cd0dd4f661	MKB-2026-O1-0079	18620	Havale/EFT	VAKIFBANK	2026-09-25	\N	\N	\N	2026-09-25 12:40:17.023928+00	dca43f71-f24f-42e0-999b-6edd03615e32
8e02345d-9462-43d4-aee5-1038ad08df58	7f975213-9adf-433d-bf98-abbebf3ce387	MKB-2026-O1-0080	5880	Havale/EFT	VAKIF	2026-09-25	\N	\N	\N	2026-09-25 12:40:51.505842+00	dca43f71-f24f-42e0-999b-6edd03615e32
35624d0e-5dbd-425f-ac7b-1320548c08e0	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	MKB-2026-O2-0083	22500	Kredi kartı	CEBİMPOS	2026-09-25	\N	\N	\N	2026-09-25 12:45:15.162363+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
ab191708-4d2a-41cb-af74-b72840c6c958	922db9a0-e7c9-45c9-99c9-d8d260b35463	MKB-2026-O2-0123	9490	Havale/EFT		2026-10-07	2026-10-07 12:17:06.659867+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-07 11:57:26.374683+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
974a615c-8c01-42d0-9d70-00841653b05d	64f005d1-2733-493e-ac45-096a92e4ce99	MKB-2026-O2-0067	21000	Nakit	zeynep yıldız vinov	2026-09-22	2026-10-28 20:55:11.047938+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-22 08:14:48.825353+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a4549574-cf4a-469b-bbcc-71d1526060e3	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	MKB-2026-O2-0084	22500	Nakit	CEBİMPOS	2026-09-25	2026-09-25 12:47:02.2456+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-25 12:46:32.890707+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a0e182cd-16c8-4577-91ee-8d7b652238fd	902205cf-820f-46db-ac33-e3949d352771	MKB-2026-O1-0082	5500	Nakit		2026-09-29	\N	\N	\N	2026-09-29 10:40:46.042065+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
7184dd68-4004-4a3c-a8f0-f7af49486832	902205cf-820f-46db-ac33-e3949d352771	MKB-2026-O1-0083	14700	Nakit		2026-09-29	\N	\N	\N	2026-09-29 10:41:54.194859+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
2e02c34a-f105-4023-8cfc-1bf047361b49	c4356507-a24c-4476-8058-028f3be92f62	MKB-2026-O1-0084	19000	Nakit	Elif Arslan Vakıfbank	2026-09-29	2026-09-30 06:54:39.805308+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-29 12:02:08.614429+00	dca43f71-f24f-42e0-999b-6edd03615e32
3ca2a285-cd5c-4013-bdd6-d6c172381068	c4356507-a24c-4476-8058-028f3be92f62	MKB-2026-O1-0081	19000	Havale/EFT		2026-09-29	2026-09-30 15:00:36.707025+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-29 10:28:20.180039+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
264127ce-6251-430c-8fc0-caee8e3a06f6	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0086	18620	Nakit	18240	2026-09-30	2026-09-30 15:03:58.056293+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-30 15:03:42.395722+00	dca43f71-f24f-42e0-999b-6edd03615e32
43d20efd-4594-4761-8601-0ea898eb968e	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0087	20500	Havale/EFT	20500	2026-09-30	\N	\N	\N	2026-09-30 15:04:26.306242+00	dca43f71-f24f-42e0-999b-6edd03615e32
3891d271-c36b-4d02-a378-1cf0eef2d4d6	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0088	18620	Nakit	18620	2026-09-30	2026-09-30 15:07:55.102376+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-30 15:04:40.836116+00	dca43f71-f24f-42e0-999b-6edd03615e32
d57ab426-8c8c-46ed-846f-ab5980a3478b	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0090	18620	Kredi kartı	18620	2026-09-30	\N	\N	\N	2026-09-30 15:07:55.102376+00	dca43f71-f24f-42e0-999b-6edd03615e32
7a2f5f97-2e4e-4eae-a01b-c3a401d90f42	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0089	18620	Nakit	18620	2026-09-30	2026-09-30 15:08:03.74038+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-30 15:05:30.415992+00	dca43f71-f24f-42e0-999b-6edd03615e32
ebb8c96c-721f-4833-b67c-653c907467fb	20ab2728-e05c-4561-b9ce-3787fc436b5d	MKB-2026-O2-0087	16100	Kredi kartı		2026-10-01	\N	\N	\N	2026-10-01 13:38:27.463481+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0d93597c-f7d2-40f8-8d1b-49a781c59aed	20ab2728-e05c-4561-b9ce-3787fc436b5d	MKB-2026-O2-0088	6888	Kredi kartı		2026-10-01	\N	\N	\N	2026-10-01 13:38:35.363095+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
88d0530a-cb4e-49c4-9577-5f11f5b6eed7	20ab2728-e05c-4561-b9ce-3787fc436b5d	MKB-2026-O2-0089	6888	Kredi kartı		2026-10-01	\N	\N	\N	2026-10-01 13:38:55.374359+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d65a5998-59a2-4c5e-9f39-a45ffb07e862	7c90052b-1a44-4e33-a39f-8d19eba7ab76	MKB-2026-O1-0095	20500	Havale/EFT		2026-10-01	2026-10-01 14:59:47.41465+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-01 14:59:29.487979+00	dca43f71-f24f-42e0-999b-6edd03615e32
1e5d4252-88b9-43e6-bc0a-23b362591d43	7c90052b-1a44-4e33-a39f-8d19eba7ab76	MKB-2026-O1-0097	20500	Nakit		2026-10-01	\N	\N	\N	2026-10-01 14:59:47.41465+00	dca43f71-f24f-42e0-999b-6edd03615e32
fc9e097d-78e8-4e4b-b7c3-42bcffaee8e7	7c90052b-1a44-4e33-a39f-8d19eba7ab76	MKB-2026-O1-0096	15000	Havale/EFT		2026-10-01	2026-10-01 15:00:10.072758+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-01 14:59:39.717575+00	dca43f71-f24f-42e0-999b-6edd03615e32
dc879ea1-90bb-45d9-8cc5-03930f15dd2c	7c90052b-1a44-4e33-a39f-8d19eba7ab76	MKB-2026-O1-0098	15000	Havale/EFT		2026-10-01	\N	\N	\N	2026-10-01 15:00:33.123527+00	dca43f71-f24f-42e0-999b-6edd03615e32
79345a10-5051-4a9a-b655-fb553a50fb79	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	MKB-2026-O2-0090	7000	Havale/EFT	EMRULLAH KUL CEBİM POS	2026-10-02	\N	\N	\N	2026-10-02 06:45:53.732932+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
7143915f-f811-4d0b-a181-e1034e0f24bd	66d0aa41-9500-417d-a687-112f28724706	MKB-2026-O2-0091	21000	Nakit		2026-10-02	\N	\N	\N	2026-10-02 06:50:00.024699+00	8646f30d-0d49-4780-908c-dc019f49e9e3
bac3f07c-1d2f-443a-91da-cea8b27ec748	cce1587f-e4f2-46c7-830b-d96adcd23564	MKB-2026-O1-0099	18620	Havale/EFT	MUHAMMET BESTAMİ KÖSE	2026-10-02	2026-10-02 10:03:43.080063+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-02 09:51:49.902918+00	dca43f71-f24f-42e0-999b-6edd03615e32
8313afd3-8c3f-4eef-bf09-73e5b1677c34	cce1587f-e4f2-46c7-830b-d96adcd23564	MKB-2026-O1-0093	18620	Havale/EFT		2026-10-01	2026-10-02 10:07:43.281229+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-01 12:42:18.576545+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
c86ef80b-2687-4899-b723-8842a0df3300	cce1587f-e4f2-46c7-830b-d96adcd23564	MKB-2026-O1-0100	18620	Havale/EFT		2026-10-02	\N	\N	\N	2026-10-02 10:07:55.038393+00	dca43f71-f24f-42e0-999b-6edd03615e32
7ab724f3-e56d-4dd3-9ab7-d7daf97dff4b	16f83d50-1deb-4f6a-b995-31d14cafcf20	MKB-2026-O1-0101	20500	Kredi kartı		2026-10-02	\N	\N	\N	2026-10-02 12:19:18.672766+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
6a63ee42-b350-4cca-98ec-4cd6780def76	53436d14-e337-463e-af78-280914b287f5	MKB-2026-O2-0092	21000	Nakit		2026-10-02	2026-10-02 14:09:01.824825+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-02 14:08:47.500079+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
ec2d2618-f128-4058-8712-d386551460c8	53436d14-e337-463e-af78-280914b287f5	MKB-2026-O2-0093	21000	Havale/EFT		2026-10-02	\N	\N	\N	2026-10-02 14:09:01.824825+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
5bfb9cf4-efb9-4925-a62d-624540be3717	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0094	3800	Nakit		2026-10-02	\N	\N	\N	2026-10-02 15:32:54.222876+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d61f5dc2-6b12-4f87-9cb9-28063ac6dfd1	fda0d310-9183-4c6c-904d-ff5bba6793fc	MKB-2026-O2-0095	10100	Nakit		2026-10-02	\N	\N	\N	2026-10-02 17:02:15.45433+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
56991737-e1ba-4c40-909d-8bd32debf25f	197ae36d-fefc-48eb-a2e3-0d9599186354	MKB-2026-O2-0097	20500	Havale/EFT		2026-10-03	\N	\N	\N	2026-10-03 13:33:56.166098+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
39278619-c354-4141-a3fd-fc19523b059d	197ae36d-fefc-48eb-a2e3-0d9599186354	MKB-2026-O2-0096	20500	Havale/EFT	ŞEYMA BOZ	2026-10-03	2026-10-03 13:34:12.911893+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-03 13:33:33.401026+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
1769c9c8-8c65-4f95-a534-d797321ed937	197ae36d-fefc-48eb-a2e3-0d9599186354	MKB-2026-O2-0098	6500	Havale/EFT		2026-10-03	\N	\N	\N	2026-10-03 13:34:27.109683+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
72daab9f-4610-4ce3-a3ce-7a867f56689a	3145e5b1-e8aa-4a90-8c50-0497d77c5240	MKB-2026-O2-0099	23000	Havale/EFT	ÖMER ÇUBUKÇU VAKIFBANK	2026-10-03	2026-10-03 13:36:43.837202+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-03 13:36:25.13843+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
12c99942-621b-4e70-a63f-d8c1b4d716ee	3145e5b1-e8aa-4a90-8c50-0497d77c5240	MKB-2026-O2-0100	23000	Havale/EFT	ÖMER ÇUBUKÇU VAKIFBANK	2026-10-03	\N	\N	\N	2026-10-03 13:37:11.726343+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
4652b166-1d18-4a03-b3ac-d12bb0fbc89f	3145e5b1-e8aa-4a90-8c50-0497d77c5240	MKB-2026-O2-0101	11000	Havale/EFT	ÖMER ÇUBUKÇU VAKIFBANK	2026-10-03	\N	\N	\N	2026-10-03 13:37:34.694236+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2a716a16-696d-4970-8625-d4de22e8a5ec	b03bceea-2579-43a0-9c08-3a92a6a464b4	MKB-2026-O2-0102	19000	Nakit		2026-10-03	2026-10-03 13:38:04.600002+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-03 13:37:50.214642+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0b83f306-d556-4101-a969-932131e0a3d5	b03bceea-2579-43a0-9c08-3a92a6a464b4	MKB-2026-O2-0103	19000	Nakit		2026-10-03	2026-10-03 13:43:51.463548+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-03 13:43:16.47871+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
34ee7aff-1bf7-44bb-bf0f-a68d392ef19e	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	MKB-2026-O1-0102	10500	Havale/EFT		2026-10-03	\N	\N	\N	2026-10-03 15:04:33.318459+00	dca43f71-f24f-42e0-999b-6edd03615e32
88fff028-a23d-4b39-afed-c4c36f5de5fa	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	MKB-2026-O1-0103	20000	Nakit		2026-10-03	\N	\N	\N	2026-10-03 15:05:10.670948+00	dca43f71-f24f-42e0-999b-6edd03615e32
ccb78585-d766-44e8-a1fd-51b65bbba0d5	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	MKB-2026-O1-0104	5880	Nakit		2026-10-03	\N	\N	\N	2026-10-03 15:05:43.029042+00	dca43f71-f24f-42e0-999b-6edd03615e32
fcfd5372-9aa3-4445-962a-c1fdde5b05ca	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	MKB-2026-O1-0092	5880	Kredi kartı	HÜSEYİN TUNA DEMİRAĞ	2026-10-01	2026-10-03 15:05:53.249723+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-01 11:55:32.338691+00	dca43f71-f24f-42e0-999b-6edd03615e32
0bc9b899-450d-43cf-ae74-ac14826c3ae9	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0091	18620	Kredi kartı	18620	2026-09-30	2026-10-03 15:06:20.692915+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-30 15:08:03.74038+00	dca43f71-f24f-42e0-999b-6edd03615e32
9005b46e-a43e-4fa5-b99b-87042b7f401f	c4356507-a24c-4476-8058-028f3be92f62	MKB-2026-O1-0085	19000	Nakit		2026-09-29	2026-10-03 15:17:04.298286+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-30 15:00:36.707025+00	dca43f71-f24f-42e0-999b-6edd03615e32
2484ed44-5a84-4dd0-a5e5-4617e9db1d51	babf0588-52fd-477d-8aab-9b82d08f29f4	MKB-2026-O1-0009	20500	Nakit	13495,4	2026-09-05	2026-10-03 15:18:44.414741+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 15:40:36.36621+00	dca43f71-f24f-42e0-999b-6edd03615e32
469d9883-b3a8-4e4e-926e-8122eae1ffec	c4356507-a24c-4476-8058-028f3be92f62	MKB-2026-O1-0105	20500	Havale/EFT		2026-10-03	2026-10-03 15:20:55.912922+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-03 15:19:33.441947+00	dca43f71-f24f-42e0-999b-6edd03615e32
f454b0a1-3215-4ad1-98b3-6c40fd42bbf2	c4356507-a24c-4476-8058-028f3be92f62	MKB-2026-O1-0106	20500	Havale/EFT		2026-10-03	\N	\N	\N	2026-10-03 15:21:10.079323+00	dca43f71-f24f-42e0-999b-6edd03615e32
59f592a5-742e-47cc-ac23-135d7769d23d	c4356507-a24c-4476-8058-028f3be92f62	MKB-2026-O1-0107	19000	Havale/EFT		2026-10-03	\N	\N	\N	2026-10-03 15:21:34.868859+00	dca43f71-f24f-42e0-999b-6edd03615e32
3374ec7d-7221-4dc8-9efd-96a2a100556d	7f975213-9adf-433d-bf98-abbebf3ce387	MKB-2026-O1-0108	14350	Havale/EFT	VAKIFBANK	2026-10-03	\N	\N	\N	2026-10-03 15:24:57.002923+00	dca43f71-f24f-42e0-999b-6edd03615e32
82b0b4ba-c838-435a-afaa-e8396143f0b5	53436d14-e337-463e-af78-280914b287f5	MKB-2026-O2-0086	21000	Kredi kartı	VAKIF	2026-10-01	2026-10-03 15:31:33.566386+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-01 09:54:11.794825+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d6b00b0a-8c9e-4780-a352-ce7b4f76bf45	cf696750-c053-406f-8dcd-bd7e32597a5c	MKB-2026-O1-0109	5880	Nakit		2026-10-03	\N	\N	\N	2026-10-03 16:34:49.074429+00	dca43f71-f24f-42e0-999b-6edd03615e32
602d4683-79ea-4bbd-a228-06bd034c22eb	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0085	2200	Nakit		2026-10-01	2026-10-06 10:35:37.91379+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-01 09:52:57.679945+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
ba82b0b1-0134-4bdd-a350-05971ca03643	cf696750-c053-406f-8dcd-bd7e32597a5c	MKB-2026-O1-0094	5880	Nakit		2026-10-01	2026-10-03 16:35:00.917604+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-01 13:46:10.021888+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
936a5868-cde7-4866-a9c5-5ef359a8fdbd	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0110	10250	Nakit		2026-10-05	2026-10-05 14:44:28.466266+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-05 14:42:23.911089+00	dca43f71-f24f-42e0-999b-6edd03615e32
f5325b19-ea41-4afe-9bfa-2df486dbf035	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0104	1800	Nakit		2026-10-05	\N	\N	\N	2026-10-05 16:14:19.548287+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
e1b65050-6003-4301-9130-7d58d4b6fc67	16f83d50-1deb-4f6a-b995-31d14cafcf20	MKB-2026-O1-0113	21000	Havale/EFT		2026-10-06	\N	\N	\N	2026-10-06 09:22:30.775897+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
34513e3e-13d2-4c41-991b-d977ede145e8	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0115	10250	Kredi kartı	CEBİMPOS	2026-10-06	2026-10-06 10:31:09.35544+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-06 10:30:33.660898+00	dca43f71-f24f-42e0-999b-6edd03615e32
fc822aa9-2c29-4610-9b3d-f87973c97810	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0111	10250	Kredi kartı		2026-10-05	2026-10-06 10:31:41.482573+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-05 14:44:28.466266+00	dca43f71-f24f-42e0-999b-6edd03615e32
5be82a0b-34f6-4e6c-a94b-fd3240596ee7	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0112	16000	Kredi kartı		2026-10-05	2026-10-06 10:32:18.55766+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-05 14:44:47.176116+00	dca43f71-f24f-42e0-999b-6edd03615e32
96b86a2d-ab9b-4b97-8e7c-baf518e68e20	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0105	2200	Nakit		2026-10-06	\N	\N	\N	2026-10-06 10:35:55.480616+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2d975302-534f-4b4a-a5a8-d3501aa8ce89	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0118	15000	Havale/EFT	VİNOV	2026-10-06	\N	\N	\N	2026-10-06 13:59:58.734726+00	dca43f71-f24f-42e0-999b-6edd03615e32
1e76290b-cc19-4423-9b0e-ffcb387fa72a	3e631836-51c5-4de7-97bd-364a3a12224a	MKB-2026-O1-0119	17225	Havale/EFT		2026-10-06	2026-10-06 14:09:46.613318+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-06 14:08:02.919796+00	dca43f71-f24f-42e0-999b-6edd03615e32
d5923741-d5c1-4747-9a15-98451cbd0525	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0123	1395	Nakit		2026-10-06	2026-10-06 14:21:34.27509+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-06 14:21:24.845637+00	dca43f71-f24f-42e0-999b-6edd03615e32
128b0c9e-a99a-4ca2-a5e4-f75456192471	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	MKB-2026-O1-0125	20500	Havale/EFT		2026-10-06	\N	\N	\N	2026-10-06 14:27:39.106787+00	dca43f71-f24f-42e0-999b-6edd03615e32
88d78f46-5c39-400b-850c-a9207c51e5e7	718b8915-9a42-49ac-a144-31f204d587e6	MKB-2026-O1-0114	18000	Havale/EFT		2026-10-06	2026-10-06 15:07:26.717558+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-06 09:38:18.281587+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
54179982-f6bd-469a-b5f1-4a65689efe1c	cbffbb02-9eaa-4147-a228-e48b67c87c3d	MKB-2026-O2-0106	10000	Havale/EFT		2026-10-06	\N	\N	\N	2026-10-06 16:02:00.716985+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
22574f9a-339a-4e10-ae39-40c549508ef0	43d820cf-eece-4c4b-9ce7-82e308231cb9	MKB-2026-O2-0107	22500	Nakit		2026-10-06	2026-10-06 16:04:18.337326+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-06 16:04:06.774691+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
4068a512-3f04-4916-9aaa-96cd2ca7a4b6	43d820cf-eece-4c4b-9ce7-82e308231cb9	MKB-2026-O2-0109	22500	Havale/EFT	HALİM GÖREN	2026-10-06	\N	\N	\N	2026-10-06 16:05:13.48146+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
efc11087-98e3-4e57-8299-a4125257781f	43d820cf-eece-4c4b-9ce7-82e308231cb9	MKB-2026-O2-0108	22500	Havale/EFT	HALİM GÖREN	2026-10-06	2026-10-06 16:05:26.459299+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-06 16:04:37.400731+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
3e4a592f-2589-4271-82c3-a10f0640585b	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0122	17225	Havale/EFT		2026-10-06	2026-10-06 16:10:54.976156+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-06 14:16:54.184856+00	dca43f71-f24f-42e0-999b-6edd03615e32
7abcf87e-a3a0-4ea0-bf6c-71a96a1b153f	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0124	1395	Havale/EFT		2026-10-06	2026-10-06 16:11:01.185724+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-06 14:21:34.27509+00	dca43f71-f24f-42e0-999b-6edd03615e32
e1ad03b2-c2ed-46fa-adc7-2573ce5568af	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0120	17225	Havale/EFT		2026-10-06	2026-10-06 16:11:49.728229+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-06 14:13:10.088101+00	dca43f71-f24f-42e0-999b-6edd03615e32
a79cd64c-d38c-412b-b165-d00fe9e6d065	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0121	17225	Havale/EFT		2026-10-06	2026-10-06 16:11:53.252288+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-06 14:16:42.443433+00	dca43f71-f24f-42e0-999b-6edd03615e32
b89cd41b-5c88-4517-b005-fc50a0a2abd3	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0127	18620	Havale/EFT		2026-10-06	2026-10-06 16:11:58.075186+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-06 16:10:54.976156+00	dca43f71-f24f-42e0-999b-6edd03615e32
a24f8363-07ac-4415-aa06-ac1f32f100cd	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0129	17225	Havale/EFT		2026-10-06	\N	\N	\N	2026-10-06 16:12:28.146356+00	dca43f71-f24f-42e0-999b-6edd03615e32
f3eb5f4b-d17b-4776-8f22-f52f7da1ec21	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0130	17225	Havale/EFT		2026-10-06	\N	\N	\N	2026-10-06 16:12:38.57832+00	dca43f71-f24f-42e0-999b-6edd03615e32
d7e04ed8-1f66-4abd-9728-1f8bc37e5abb	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0128	18620	Nakit		2026-10-06	2026-10-06 16:12:48.469453+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-06 16:12:18.720499+00	dca43f71-f24f-42e0-999b-6edd03615e32
da59183b-4dc3-4261-8e6a-2d8bfbec4092	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0131	18620	Havale/EFT		2026-10-06	\N	\N	\N	2026-10-06 16:12:48.469453+00	dca43f71-f24f-42e0-999b-6edd03615e32
b85b77bc-64d9-49c3-b691-0b2c49a39f5d	59826de4-31c1-4871-b184-15614016d6f8	MKB-2026-O1-0132	20500	Havale/EFT	abdülaziz salim	2026-10-07	\N	\N	\N	2026-10-07 07:10:42.858598+00	dca43f71-f24f-42e0-999b-6edd03615e32
773240f3-2b33-416b-9a7e-a680bcc19d89	718b8915-9a42-49ac-a144-31f204d587e6	MKB-2026-O1-0002	7500	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-10-07 07:11:57.058119+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 15:37:47.80736+00	dca43f71-f24f-42e0-999b-6edd03615e32
4093dafe-0be1-443f-8bad-a1e9ff8cf884	e081d721-9a20-4ca4-835a-f4cce87d0c02	MKB-2026-O1-0133	9000	Nakit	ALİHAN YÜCEER	2026-10-07	\N	\N	\N	2026-10-07 09:15:15.350105+00	dca43f71-f24f-42e0-999b-6edd03615e32
2db2cb51-112a-43ec-bdc3-3c366302b0eb	bec92b21-7088-4fc5-8317-0c761e50b122	MKB-2026-O1-0134	20500	Havale/EFT		2026-10-07	\N	\N	\N	2026-10-07 09:40:27.457131+00	dca43f71-f24f-42e0-999b-6edd03615e32
6b3b9d46-8392-41cc-9bc4-d3aadb934287	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	MKB-2026-O2-0110	19000	Havale/EFT	SEMİH GÜNDÜZ	2026-10-07	\N	\N	\N	2026-10-07 09:55:29.715043+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
08cea66d-3801-410e-a2dd-ce59dbf55884	9e6c7b72-866a-4112-aa81-d46c33c924af	MKB-2026-O2-0112	22000	Havale/EFT	İBRAHİM UYUMAZ	2026-10-07	\N	\N	\N	2026-10-07 09:57:47.338082+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d06e73f8-bc71-4849-b378-00c7ac951209	357f9e5e-181f-4b06-95db-252eb581ae04	MKB-2026-O2-0053	4500	Havale/EFT	SEYİT TAHA GENÇ	2026-09-15	2026-10-07 10:03:05.718581+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-15 10:45:33.732228+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
7ed6b928-bf76-4593-9708-d7ab576ca679	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	MKB-2026-O2-0042	1000	Havale/EFT	abdurrahman ozyurek	2026-09-07	2026-10-07 10:07:40.335733+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-07 15:27:51.600048+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
b1bb1e9d-4218-43c3-b307-6be9d33a4776	922db9a0-e7c9-45c9-99c9-d8d260b35463	MKB-2026-O2-0034	6888	Havale/EFT		2026-09-05	2026-10-07 11:37:37.487001+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-05 17:22:11.118972+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
1040e8c8-b793-4290-b8b0-60fa08903f97	922db9a0-e7c9-45c9-99c9-d8d260b35463	MKB-2026-O2-0111	6000	Havale/EFT	KEMAL KARAKAŞ	2026-10-07	2026-10-07 11:37:58.728572+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-07 09:56:43.847558+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
7d7706f1-ae3a-4c73-a9b7-84330314018c	87c4c0c7-c177-4185-853d-c50eb808b8a2	MKB-2026-O2-0118	23000	Havale/EFT	ALİ TOMAKİN	2026-10-07	\N	\N	\N	2026-10-07 11:47:14.855704+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
c6f803f2-0d4a-4572-ab90-3d6551b442e4	922db9a0-e7c9-45c9-99c9-d8d260b35463	MKB-2026-O2-0120	9490	Havale/EFT	KARAKAŞ	2026-10-07	2026-10-07 11:54:17.291577+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-07 11:51:36.068921+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
5fca9a37-8fde-4996-8525-f5a346cd42e5	922db9a0-e7c9-45c9-99c9-d8d260b35463	MKB-2026-O2-0119	9490	Havale/EFT	KARAKAŞ	2026-10-07	2026-10-07 11:54:21.97392+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-07 11:50:08.566385+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
249620a8-50bc-4e13-b739-b9113f28b75a	922db9a0-e7c9-45c9-99c9-d8d260b35463	MKB-2026-O2-0121	6000	Havale/EFT		2026-10-07	2026-10-07 12:17:14.758998+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-07 11:57:09.089891+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
dee4ea35-6808-4144-ae44-eea9a61f8747	357f9e5e-181f-4b06-95db-252eb581ae04	MKB-2026-O2-0114	11500	Havale/EFT	SEYİT TAHA GENÇ	2026-09-15	2026-10-15 08:38:37.129529+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-07 10:03:22.785684+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
9d7afab4-ab7b-48dc-bb5c-a642ed4ed544	357f9e5e-181f-4b06-95db-252eb581ae04	MKB-2026-O2-0113	16000	Havale/EFT	SEYİT TAHA GENÇ	2026-09-15	2026-10-15 08:38:42.180948+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-07 10:03:05.718581+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
f69cd63a-b5c7-4793-b168-87cefeab654e	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	MKB-2026-O2-0116	21000	Havale/EFT	abdurrahman ozyurek	2026-09-07	2026-10-15 08:44:55.267914+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-07 10:07:40.335733+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
475d6547-3dd0-484c-8ae0-e40d9a365eee	718b8915-9a42-49ac-a144-31f204d587e6	MKB-2026-O1-0126	18000	Havale/EFT		2026-10-06	2026-10-20 09:13:16.791969+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-06 15:13:24.769398+00	dca43f71-f24f-42e0-999b-6edd03615e32
90ac4a1f-4523-48d1-ae58-4fcc7a6c69c3	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0116	10250	Kredi kartı	CEBİMPOS	2026-10-06	2026-11-06 13:58:39.463349+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-06 10:31:27.176251+00	dca43f71-f24f-42e0-999b-6edd03615e32
03af8ca2-3d30-4c6e-a051-f429f6f5f549	922db9a0-e7c9-45c9-99c9-d8d260b35463	MKB-2026-O2-0122	9490	Nakit		2026-10-07	2026-10-07 12:17:10.929532+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-07 11:57:18.506294+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
322b4bff-0b53-4fc9-ab38-ad82d68c177f	8824cfa4-08a1-4663-9c27-1eb06f954ff3	MKB-2026-O2-0124	8880	Havale/EFT	KEMAL KARAKAŞ	2026-10-07	\N	\N	\N	2026-10-07 12:23:06.092121+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
38dbcc71-653c-4350-952b-89e1a4ff1591	8824cfa4-08a1-4663-9c27-1eb06f954ff3	MKB-2026-O2-0125	16100	Havale/EFT	KEMAL KARAKAŞ	2026-10-07	\N	\N	\N	2026-10-07 12:23:22.888132+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8bfa74c8-7e00-4e60-86b1-329fb207a6b9	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	MKB-2026-O1-0135	7000	Havale/EFT	AYŞEGÜL ÜNSAL	2026-10-07	\N	\N	\N	2026-10-07 12:33:57.780274+00	dca43f71-f24f-42e0-999b-6edd03615e32
4f4981bb-9fd5-49cd-8d7f-d4b17409e9a9	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	MKB-2026-O1-0136	5880	Havale/EFT	AYŞWGÜL ÜNSAL	2026-10-07	2026-10-07 12:34:15.813703+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-07 12:34:07.601446+00	dca43f71-f24f-42e0-999b-6edd03615e32
2192a386-2409-4feb-a376-a54e8bf7f090	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	MKB-2026-O1-0137	5880	Havale/EFT	AYŞEGÜL ÜNSAL	2026-10-07	2026-10-07 12:35:53.58772+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-07 12:34:15.813703+00	dca43f71-f24f-42e0-999b-6edd03615e32
6c5f0bb0-2f16-4f15-9ecd-09ada22d5bc6	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	MKB-2026-O1-0138	5880	Havale/EFT	AYŞEGÜL ÜNSAL	2026-10-07	\N	\N	\N	2026-10-07 12:36:19.609011+00	dca43f71-f24f-42e0-999b-6edd03615e32
404ab586-3a14-481a-8bff-4b27aeff3d8a	e954bdbb-68cf-4137-8cbf-48db1499b633	MKB-2026-O1-0139	18620	Havale/EFT	SELİM ÇAKMAK	2026-10-07	\N	\N	\N	2026-10-07 12:38:43.501438+00	dca43f71-f24f-42e0-999b-6edd03615e32
93e4c03e-128d-4b83-880e-790a4c0e3835	e954bdbb-68cf-4137-8cbf-48db1499b633	MKB-2026-O1-0140	18620	Havale/EFT		2026-10-07	\N	\N	\N	2026-10-07 12:51:27.908621+00	dca43f71-f24f-42e0-999b-6edd03615e32
474c02f7-d903-4e0b-bdb3-c38a23bdf322	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0126	4200	Nakit		2026-10-07	\N	\N	\N	2026-10-07 14:52:15.775755+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
3fba5770-99b4-41e4-b3b9-477eb60ff667	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	MKB-2026-O2-0127	21000	Havale/EFT	VİNOV	2026-10-08	2026-10-08 07:57:16.725953+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-08 07:56:36.739582+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
3b5cbacd-ff02-445e-8fa2-1a40c7bce2e4	7c90052b-1a44-4e33-a39f-8d19eba7ab76	MKB-2026-O1-0141	15000	Nakit		2026-10-08	\N	\N	\N	2026-10-08 14:24:20.753976+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
98069cc5-a1a7-4486-8a5e-d8d7069ef95e	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	MKB-2026-O2-0129	21000	Nakit		2026-10-08	\N	\N	\N	2026-10-08 15:31:29.500962+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
06af93db-197a-43d7-b20d-ab60bf8d09a3	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0142	10000	Havale/EFT	Kızılay	2026-10-08	2026-10-08 15:37:05.749267+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-08 15:28:18.541885+00	dca43f71-f24f-42e0-999b-6edd03615e32
0290684e-eac4-48aa-9566-c523100e9a8e	c30dad44-5385-47a0-a91f-c2bbea984257	MKB-2026-O2-0130	22500	Havale/EFT	VAKIF	2026-10-08	\N	\N	\N	2026-10-08 15:50:19.010077+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
51403f52-5ac5-4808-8636-4236c96ef25f	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0016	10250	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-10-09 08:27:43.289246+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 15:51:08.345745+00	dca43f71-f24f-42e0-999b-6edd03615e32
1d591525-bfc3-4194-a1f5-77c37094d185	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0144	10000	Havale/EFT	kızılay	2026-10-08	2026-10-09 08:27:46.621525+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-08 15:37:22.519867+00	dca43f71-f24f-42e0-999b-6edd03615e32
3a205ef6-c490-4547-b956-6ec7147cd7f9	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0145	20500	Havale/EFT	kerem yedekçi	2026-10-09	\N	\N	\N	2026-10-09 08:28:03.458043+00	dca43f71-f24f-42e0-999b-6edd03615e32
7878707a-3553-4bd6-97f2-067258c3e905	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0147	2700	Havale/EFT		2026-10-09	\N	\N	\N	2026-10-09 08:28:34.723755+00	dca43f71-f24f-42e0-999b-6edd03615e32
cf5c6305-fcde-47e1-bfd0-5d3dc4ac4494	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0146	2700	Havale/EFT		2026-10-09	2026-10-09 08:28:40.897964+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-09 08:28:18.068256+00	dca43f71-f24f-42e0-999b-6edd03615e32
e26aa1fa-c9e2-40e4-af37-77dc6aeaa19b	fda0d310-9183-4c6c-904d-ff5bba6793fc	MKB-2026-O2-0132	6900	Nakit		2026-10-09	\N	\N	\N	2026-10-09 09:39:15.844738+00	8646f30d-0d49-4780-908c-dc019f49e9e3
0accfcd7-bd53-4fe1-a19d-a1421cb80a6a	61049825-aeb0-4732-ba42-33068d173c73	MKB-2026-O1-0148	16000	Havale/EFT	ERDAL ÖZEN	2026-10-09	\N	\N	\N	2026-10-09 19:17:25.188504+00	dca43f71-f24f-42e0-999b-6edd03615e32
6108eb54-f170-49eb-9d7f-8f824619d38f	61049825-aeb0-4732-ba42-33068d173c73	MKB-2026-O1-0149	4000	Nakit		2026-10-09	2026-10-09 19:18:50.950808+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-09 19:17:38.769378+00	dca43f71-f24f-42e0-999b-6edd03615e32
ca5b1270-d32e-43bd-9749-56872d04e112	61049825-aeb0-4732-ba42-33068d173c73	MKB-2026-O1-0150	4000	Havale/EFT	ERDAL ÖZEN	2026-10-09	\N	\N	\N	2026-10-09 19:18:50.950808+00	dca43f71-f24f-42e0-999b-6edd03615e32
1c206a0f-fd4b-48f4-86a7-24870f3e139b	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0151	17225	Havale/EFT	ALİ OSMAN YOLERİ	2026-10-09	\N	\N	\N	2026-10-09 19:57:58.053376+00	dca43f71-f24f-42e0-999b-6edd03615e32
559ec847-c9fc-4cfb-8577-970c0d151847	546dcb16-c912-4af7-8a16-1538e66f5ec4	MKB-2026-O2-0133	6880	Nakit		2026-10-10	\N	\N	\N	2026-10-10 09:31:41.869403+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
e1ae6fa8-fb8f-4704-bd63-f133a02791ae	546dcb16-c912-4af7-8a16-1538e66f5ec4	MKB-2026-O2-0131	6880	Nakit		2026-10-09	2026-10-10 09:31:52.81552+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-09 09:36:42.362584+00	8646f30d-0d49-4780-908c-dc019f49e9e3
8f8dd9e9-2a0f-4619-9e47-16b7fa8f0c78	fda0d310-9183-4c6c-904d-ff5bba6793fc	MKB-2026-O2-0134	6900	Nakit		2026-10-10	2026-10-10 09:32:15.77155+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-10 09:32:04.531016+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2be05a77-2d36-4322-beca-3a0f033fc717	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	MKB-2026-O2-0115	8000	Havale/EFT		2026-09-05	2026-10-10 14:31:54.704244+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-07 10:05:04.018194+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
7a7cf7c5-c7ad-49b9-b967-a76d0cbe0bd8	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	MKB-2026-O2-0135	8100	Havale/EFT		2026-09-05	\N	\N	\N	2026-10-10 14:31:54.704244+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
50485444-e4fb-4355-8f56-fac8a1da2775	f9757803-cf60-4b40-9251-eae885b4c80f	MKB-2026-O2-0136	23000	Havale/EFT		2026-10-10	2026-10-12 07:55:17.598017+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-10 14:34:37.399463+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
94ccaac1-077a-4af4-875d-e162f354efee	bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	MKB-2026-O2-0128	21000	Havale/EFT	VİNOV	2026-10-08	2026-10-12 08:00:05.279728+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-08 07:58:36.787716+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
5d4e591a-020f-4069-91ad-d29ed01c5689	dcd36606-a3b5-4594-a400-29c42e93355a	MKB-2026-O2-0137	21000	Kredi kartı	VİNOV	2026-10-12	\N	\N	\N	2026-10-12 08:01:54.305011+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
c469dac2-89e3-42c4-8a72-ed202d28d880	dcd36606-a3b5-4594-a400-29c42e93355a	MKB-2026-O2-0138	12000	Nakit	AĞUSTOS ÖNCESİ	2026-10-12	\N	\N	\N	2026-10-12 08:12:42.628336+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
e5c3d451-c2a2-4cb5-8302-fd31d7aa3b3d	c68b7ea1-24d2-430a-8f12-f5fce33a36fc	MKB-2026-O2-0055	21000	Kredi kartı	TUNAHAN ÖZDEMIR	2026-09-15	2026-10-12 08:19:17.490584+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-09-15 11:06:56.955602+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
b70a2518-c3c8-41ad-b99d-1930b013868a	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	MKB-2026-O2-0139	12000	Nakit		2026-10-12	\N	\N	\N	2026-10-12 08:23:57.552501+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
7cc751fd-7f02-4c3b-a99d-88f7f057fdf0	92160e35-cd9c-4dee-baef-5ab728f035bf	MKB-2026-O1-0014	31175	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-10-12 09:04:39.761116+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 15:42:36.094622+00	dca43f71-f24f-42e0-999b-6edd03615e32
0149f26c-d55d-4ff2-a7c9-8300f91cfa27	4a92a110-d074-4159-81f7-52223d721bcf	MKB-2026-O1-0152	17225	Kredi kartı		2026-10-12	\N	\N	\N	2026-10-12 09:05:45.912525+00	dca43f71-f24f-42e0-999b-6edd03615e32
956eb6e0-c1f2-4b05-8c00-0824f4bcb752	4a92a110-d074-4159-81f7-52223d721bcf	MKB-2026-O1-0153	17225	Kredi kartı		2026-10-12	\N	\N	\N	2026-10-12 09:06:29.326369+00	dca43f71-f24f-42e0-999b-6edd03615e32
6435e2d2-d5cd-4c68-8e43-1994ece81247	4a92a110-d074-4159-81f7-52223d721bcf	MKB-2026-O1-0154	17225	Kredi kartı		2026-10-12	\N	\N	\N	2026-10-12 09:06:36.470855+00	dca43f71-f24f-42e0-999b-6edd03615e32
425904f2-3d7c-4e93-9e46-db2c4ba669eb	4a92a110-d074-4159-81f7-52223d721bcf	MKB-2026-O1-0155	17225	Kredi kartı		2026-10-12	\N	\N	\N	2026-10-12 09:06:44.203976+00	dca43f71-f24f-42e0-999b-6edd03615e32
d9d434dd-71aa-4086-bb6f-0441499c7e63	4a92a110-d074-4159-81f7-52223d721bcf	MKB-2026-O1-0156	17225	Kredi kartı		2026-10-12	\N	\N	\N	2026-10-12 09:06:51.42439+00	dca43f71-f24f-42e0-999b-6edd03615e32
bd51451f-d591-41e6-8826-3ea321d73b2f	4a92a110-d074-4159-81f7-52223d721bcf	MKB-2026-O1-0157	17225	Kredi kartı		2026-10-12	\N	\N	\N	2026-10-12 09:06:57.580774+00	dca43f71-f24f-42e0-999b-6edd03615e32
466429e1-1d7a-4208-8c27-e4928c447a21	727ef462-56bf-4891-8706-4b1820e46600	MKB-2026-O1-0143	20500	Havale/EFT		2026-10-08	2026-10-12 09:08:31.298449+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-08 15:29:29.643543+00	dca43f71-f24f-42e0-999b-6edd03615e32
97ebc181-821d-414e-83de-0742f0d0f7b3	c327611a-8bd5-432d-9257-51ec9d20df20	MKB-2026-O1-0158	20500	Kredi kartı		2026-10-12	\N	\N	\N	2026-10-12 09:09:55.154601+00	dca43f71-f24f-42e0-999b-6edd03615e32
22a4e49c-713b-4d6a-a2ee-42320cd26843	c327611a-8bd5-432d-9257-51ec9d20df20	MKB-2026-O1-0159	20500	Kredi kartı		2026-10-12	\N	\N	\N	2026-10-12 09:10:02.47284+00	dca43f71-f24f-42e0-999b-6edd03615e32
e8752893-be57-4ba8-a98b-9913e12659de	c327611a-8bd5-432d-9257-51ec9d20df20	MKB-2026-O1-0160	20500	Kredi kartı		2026-10-12	\N	\N	\N	2026-10-12 09:10:08.975415+00	dca43f71-f24f-42e0-999b-6edd03615e32
9699a35f-16f1-4f94-bce0-2ece6240b0f5	43d820cf-eece-4c4b-9ce7-82e308231cb9	MKB-2026-O2-0140	23000	Kredi kartı	Pos	2026-10-12	\N	\N	\N	2026-10-12 12:03:37.087441+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0c3547cf-331a-4d92-8ada-c371ad024a95	53436d14-e337-463e-af78-280914b287f5	MKB-2026-O2-0141	21000	Kredi kartı	Vinov	2026-10-12	\N	\N	\N	2026-10-12 12:17:09.753825+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2e38973d-0899-4bac-b942-def47af86df4	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	MKB-2026-O2-0142	6888	Kredi kartı	Vinov	2026-10-12	\N	\N	\N	2026-10-12 12:17:47.91309+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
e9235b26-0bf8-44fc-bd53-91949322c533	f9757803-cf60-4b40-9251-eae885b4c80f	MKB-2026-O2-0143	20000	Kredi kartı	Vinov	2026-10-12	\N	\N	\N	2026-10-12 12:18:33.234964+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0f8ed3a8-39c0-4bfc-8c0b-e65b7e434490	773edc34-7fce-4eb2-bb67-9ebba94798ea	MKB-2026-O1-0162	14000	Havale/EFT		2026-10-13	\N	\N	\N	2026-10-13 07:16:50.518854+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
9d1787a3-2603-442b-a1ac-141ec6365612	d7737ce0-f55d-4136-b8bf-2a3b5179829c	MKB-2026-O1-0163	5880	Kredi kartı	HASAN KARAN	2026-10-14	2026-10-14 12:17:22.941569+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-14 12:17:14.221728+00	dca43f71-f24f-42e0-999b-6edd03615e32
dce7e08a-9434-4ae5-bf45-ff03b92038d2	d7737ce0-f55d-4136-b8bf-2a3b5179829c	MKB-2026-O1-0164	5880	Havale/EFT	HASAN KARAN	2026-10-14	2026-10-14 12:18:42.80937+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-14 12:17:22.941569+00	dca43f71-f24f-42e0-999b-6edd03615e32
28821386-1c91-4a57-8a2d-534fb9bd9533	d7737ce0-f55d-4136-b8bf-2a3b5179829c	MKB-2026-O1-0165	5880	Havale/EFT		2026-10-14	\N	\N	\N	2026-10-14 12:20:03.943564+00	dca43f71-f24f-42e0-999b-6edd03615e32
5400b6fa-5178-406b-ac2c-3801ede7fee2	d7737ce0-f55d-4136-b8bf-2a3b5179829c	MKB-2026-O1-0161	5880	Havale/EFT		2026-10-12	2026-10-14 12:20:46.592377+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-12 11:08:29.588501+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
54b7742a-af09-4172-9f0f-f7117d3c311d	3145e5b1-e8aa-4a90-8c50-0497d77c5240	MKB-2026-O2-0144	23000	Havale/EFT		2026-10-14	\N	\N	\N	2026-10-14 16:08:50.169849+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
6ac1423c-d7cd-4ae2-9f6e-e450cd612ef2	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	MKB-2026-O1-0166	10000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 07:16:30.746622+00	dca43f71-f24f-42e0-999b-6edd03615e32
9e48790b-5511-4915-99c8-9ce028c3b535	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	MKB-2026-O2-0145	20000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 07:21:01.958158+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
fe630b6d-6f46-4aeb-ad46-8467c1cdac08	3145e5b1-e8aa-4a90-8c50-0497d77c5240	MKB-2026-O2-0146	12000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 07:50:36.189432+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
693be7dd-5c5f-46b9-9425-57b8c97bfcc0	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	MKB-2026-O2-0147	23000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 07:58:59.497397+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8fc761a3-6745-4a86-b193-4e50856b0c6a	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	MKB-2026-O2-0148	20000	Kredi kartı		2026-10-15	\N	\N	\N	2026-10-15 08:04:40.885528+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
272e9b0e-3e93-409a-a90c-4a5aeef560cf	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	MKB-2026-O2-0149	20000	Kredi kartı		2026-10-15	\N	\N	\N	2026-10-15 08:04:50.763109+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
844ee523-1d2a-4947-9f89-4822d8a1eed8	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	MKB-2026-O2-0150	20000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 08:04:56.432154+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
3a653775-a21b-4d70-89e8-65c1d085faf4	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	MKB-2026-O2-0151	17000	Kredi kartı		2026-10-15	\N	\N	\N	2026-10-15 08:05:07.909849+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
c07205b3-1eea-48ad-a7c6-8055c5937545	357f9e5e-181f-4b06-95db-252eb581ae04	MKB-2026-O2-0152	11500	Havale/EFT		2026-10-15	2026-10-15 08:38:30.531418+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-15 08:34:40.974358+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
b90fa635-e957-4c16-9fd5-d1248ac66861	357f9e5e-181f-4b06-95db-252eb581ae04	MKB-2026-O2-0154	23000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 08:38:57.324327+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
60b0e35e-46c3-41e8-9828-6711fa0d1b5c	357f9e5e-181f-4b06-95db-252eb581ae04	MKB-2026-O2-0155	16000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 08:39:05.848208+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a77b2e93-ac2c-4729-befc-eb2c03b9a9c7	357f9e5e-181f-4b06-95db-252eb581ae04	MKB-2026-O2-0156	16000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 08:39:28.665697+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0833b8f5-c40a-4d4a-a7a1-43f2cde2f89d	357f9e5e-181f-4b06-95db-252eb581ae04	MKB-2026-O2-0157	2000	Nakit		2026-10-15	\N	\N	\N	2026-10-15 08:39:43.024129+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
879e5701-14b5-4358-9ab7-9c96b7db4487	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	MKB-2026-O2-0117	3000	Havale/EFT	abdurrahman ozyurek	2026-09-07	2026-10-15 08:44:49.080606+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-07 10:07:47.808411+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
f8538acb-1d85-48f1-810b-988f522ee544	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	MKB-2026-O2-0158	21000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 08:46:17.297983+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
9211c070-c422-40ef-b6a5-50e0c98c7fe5	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	MKB-2026-O2-0159	21000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 08:46:37.264383+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a8ffa75d-b955-46ce-acf3-c1bc8a596221	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	MKB-2026-O2-0160	23000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 08:46:52.474844+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
bc94ba97-16fa-4a87-bf43-2b48777b7e4c	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	MKB-2026-O2-0161	3600	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 08:47:27.218951+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2b26bbf8-5e33-4207-b443-edfd914d13ac	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	MKB-2026-O1-0167	20500	Nakit		2026-10-15	2026-10-15 10:09:15.249553+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-15 07:16:42.515823+00	dca43f71-f24f-42e0-999b-6edd03615e32
aeeca655-6d1d-40c9-9222-79aa8c644c53	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	MKB-2026-O1-0168	20500	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 10:09:15.249553+00	dca43f71-f24f-42e0-999b-6edd03615e32
4117aaee-3a56-4b16-9778-f9967c87325b	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	MKB-2026-O2-0162	15000	Nakit		2026-10-15	\N	\N	\N	2026-10-15 13:02:23.695423+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a921721b-c249-4bd2-bcf8-ad7043337635	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	MKB-2026-O2-0163	11000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 13:10:44.234264+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
efddf352-63d4-4489-81c0-4a72bb330c4d	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	MKB-2026-O2-0164	21000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 13:10:56.068118+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
180af525-90ae-44a4-ab32-c609ef05df04	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	MKB-2026-O2-0165	6000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 13:17:42.055627+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
6f4cc6e6-1e97-49d0-b942-1ace6a630345	59826de4-31c1-4871-b184-15614016d6f8	MKB-2026-O1-0169	18000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 14:31:02.726104+00	dca43f71-f24f-42e0-999b-6edd03615e32
c3e3f169-5b1e-4610-8196-7da72a62471e	8be32c92-92cd-487e-9075-e7190b0c15ef	MKB-2026-O2-0166	21000	Havale/EFT		2026-10-15	\N	\N	\N	2026-10-15 17:13:47.48542+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8dd6e13a-03b5-40ce-8df4-ffbd142f25a5	197ae36d-fefc-48eb-a2e3-0d9599186354	MKB-2026-O2-0168	6500	Havale/EFT		2026-10-16	2026-10-16 12:09:32.003669+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-16 12:09:22.223412+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
09da346c-f224-4590-9835-a63e1640a333	197ae36d-fefc-48eb-a2e3-0d9599186354	MKB-2026-O2-0169	6500	Kredi kartı		2026-10-16	\N	\N	\N	2026-10-16 12:09:32.003669+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
fe4a8b7a-31dd-40ed-b6f8-84c1370bc1c6	197ae36d-fefc-48eb-a2e3-0d9599186354	MKB-2026-O2-0167	20500	Havale/EFT		2026-10-16	2026-10-16 12:09:37.684432+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-16 12:09:07.660936+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
29cd1d41-3e62-4b70-aaf1-422a289c6e18	197ae36d-fefc-48eb-a2e3-0d9599186354	MKB-2026-O2-0170	20500	Kredi kartı		2026-10-16	\N	\N	\N	2026-10-16 12:09:37.684432+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
668e190d-72f4-49c6-9b88-680dd70e2985	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0172	1000	Kredi kartı		2026-10-17	\N	\N	\N	2026-10-17 15:19:27.29643+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
3b755dfe-e59d-4990-bd87-0a16542d2a98	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0171	888	Nakit		2026-10-17	2026-10-17 15:21:02.995791+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-17 15:19:16.853425+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
16b73855-4ab4-45df-8a24-55b14ecc5048	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0173	888	Kredi kartı		2026-10-17	\N	\N	\N	2026-10-17 15:21:02.995791+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
cde3f2e1-f91a-48a6-b2f5-58f8e75b3d20	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	MKB-2026-O2-0174	20000	Kredi kartı	VİNOV	2026-10-19	\N	\N	\N	2026-10-19 15:26:11.665963+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2be2e405-f6c0-4f1e-9281-9a2279cf9104	ab10bbdd-890e-44c0-abfe-86f9534c46bf	MKB-2026-O2-0175	16500	Kredi kartı	VİNOV	2026-10-19	\N	\N	\N	2026-10-19 15:26:26.022288+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8d0e07ba-f69c-4d85-a9ec-fcff53310e4e	718b8915-9a42-49ac-a144-31f204d587e6	MKB-2026-O1-0171	18000	Havale/EFT		2026-10-20	\N	\N	\N	2026-10-20 09:13:03.825813+00	dca43f71-f24f-42e0-999b-6edd03615e32
3fb63122-7dfa-477c-92c3-7aeec2e1b215	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	MKB-2026-O1-0172	20500	Kredi kartı		2026-10-20	\N	\N	\N	2026-10-20 09:48:46.310701+00	dca43f71-f24f-42e0-999b-6edd03615e32
450699fb-179f-4a2f-9ebf-e31588b891d4	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	MKB-2026-O1-0173	18620	Kredi kartı		2026-10-20	2026-10-20 09:49:45.237544+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-20 09:49:18.344083+00	dca43f71-f24f-42e0-999b-6edd03615e32
0cca3254-7478-48e4-8b89-a3abbf25d9d0	9feeb810-5248-4e9d-9d2d-a5fc0a434b53	MKB-2026-O1-0174	18620	Kredi kartı		2026-10-20	\N	\N	\N	2026-10-20 09:49:54.209097+00	dca43f71-f24f-42e0-999b-6edd03615e32
30e4589f-07e6-4dc1-8daf-b500e81750ff	690aee73-19b3-4249-90b3-178fb230d179	MKB-2026-O1-0170	20000	Nakit		2026-10-19	2026-10-21 08:10:19.345887+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-19 13:52:24.929388+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
4431b44e-bba1-4d33-ac3a-8690a5de9da4	690aee73-19b3-4249-90b3-178fb230d179	MKB-2026-O1-0175	20000	Nakit		2026-10-21	2026-10-21 08:11:32.071966+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-21 08:09:42.988002+00	dca43f71-f24f-42e0-999b-6edd03615e32
0b458f24-963b-4e60-8c23-1e665380270c	690aee73-19b3-4249-90b3-178fb230d179	MKB-2026-O1-0176	20000	Nakit		2026-10-21	\N	\N	\N	2026-10-21 08:11:41.631205+00	dca43f71-f24f-42e0-999b-6edd03615e32
bc78df82-e59f-4784-881b-bdbab0dbce38	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	MKB-2026-O2-0177	6888	Nakit		2026-10-21	\N	\N	\N	2026-10-21 11:42:26.829804+00	8646f30d-0d49-4780-908c-dc019f49e9e3
0f6b963b-b08c-46d7-9b10-fd3bfa359151	60614cac-4e0e-4901-9b0c-fc9669fc1367	MKB-2026-O2-0178	21000	Kredi kartı		2026-10-21	\N	\N	\N	2026-10-21 11:53:15.867818+00	8646f30d-0d49-4780-908c-dc019f49e9e3
1428fc76-7c56-49bf-80dd-e4f04ea8fbc7	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	MKB-2026-O2-0176	6888	Nakit		2026-10-21	2026-10-21 14:25:55.613887+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-21 11:41:56.011118+00	8646f30d-0d49-4780-908c-dc019f49e9e3
3d62664d-6c27-4d82-b495-926e3c3997f2	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	MKB-2026-O2-0179	7312	Nakit		2026-10-21	\N	\N	\N	2026-10-21 14:26:35.697993+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
4ee78f36-152b-4e75-8b98-17d586471d1a	acffe226-c8c6-4479-8995-805625673b97	MKB-2026-O2-0180	18000	Kredi kartı	vinov	2026-10-22	\N	\N	\N	2026-10-22 06:59:32.319165+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
cb5c49e0-aad1-4adb-9338-df72140b8b63	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	MKB-2026-O2-0182	6888	Kredi kartı	HASAN YILDIZ	2026-10-22	\N	\N	\N	2026-10-22 08:01:05.383001+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2971ee3c-d333-48e1-bf20-81b1d758b537	41344c23-5f72-4ed1-8f56-53770eff4f45	MKB-2026-O1-0177	18620	Kredi kartı	CEBİMPOS	2026-10-22	\N	\N	\N	2026-10-22 08:03:17.058927+00	dca43f71-f24f-42e0-999b-6edd03615e32
15b023d4-d095-4121-81cf-081bfe339f7e	690aee73-19b3-4249-90b3-178fb230d179	MKB-2026-O1-0178	500	Nakit		2026-10-23	\N	\N	\N	2026-10-23 13:59:49.903099+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
67eca1af-2ede-4c3e-b258-1dce2b04bd91	690aee73-19b3-4249-90b3-178fb230d179	MKB-2026-O1-0179	2000	Nakit		2026-10-23	\N	\N	\N	2026-10-23 14:00:26.572939+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
d0cf93db-d3eb-4035-a741-e3c69e0e9ada	59765618-dba6-41d7-837e-03d8f5786570	MKB-2026-O1-0180	5880	Kredi kartı	Cebimpos	2026-10-24	\N	\N	\N	2026-10-24 11:33:20.475995+00	dca43f71-f24f-42e0-999b-6edd03615e32
5c0abb2d-b333-41f8-9044-f35784f44563	59765618-dba6-41d7-837e-03d8f5786570	MKB-2026-O1-0181	5880	Kredi kartı	Cebimpos	2026-10-24	\N	\N	\N	2026-10-24 11:33:39.609193+00	dca43f71-f24f-42e0-999b-6edd03615e32
59b8837f-18f6-490e-9695-556ced9979bd	bde922ac-a850-452b-b665-13806341773b	MKB-2026-O1-0005	10250	Nakit	AĞUSTOS ÖNCESİ	2026-09-05	2026-10-24 18:33:00.521174+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-09-05 15:38:33.735893+00	dca43f71-f24f-42e0-999b-6edd03615e32
eb6a4aa5-9dde-4cf6-9db4-539144df7429	bde922ac-a850-452b-b665-13806341773b	MKB-2026-O1-0071	10250	Nakit	VAKIF	2026-09-23	2026-10-24 18:33:13.373919+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-09-23 16:24:29.526418+00	dca43f71-f24f-42e0-999b-6edd03615e32
32c186b4-96b4-48a1-acc4-3e645ed63db9	bde922ac-a850-452b-b665-13806341773b	MKB-2026-O1-0182	10500	Nakit	VAKIF	2026-09-23	\N	\N	\N	2026-10-24 18:33:13.373919+00	dca43f71-f24f-42e0-999b-6edd03615e32
2a1fb150-f4f5-4276-adf7-a6b4b403cac5	bde922ac-a850-452b-b665-13806341773b	MKB-2026-O1-0183	10000	Havale/EFT		2026-10-24	\N	\N	\N	2026-10-24 18:33:26.243984+00	dca43f71-f24f-42e0-999b-6edd03615e32
bcd7d087-c1a4-4dc2-beb1-d1d681e54c5d	bde922ac-a850-452b-b665-13806341773b	MKB-2026-O1-0184	18620	Havale/EFT		2026-10-24	\N	\N	\N	2026-10-24 18:34:01.083492+00	dca43f71-f24f-42e0-999b-6edd03615e32
cb45ff25-67c2-4008-95c7-1f0c95058f4c	f7124766-a3c0-4cb4-9832-52cd0dd4f661	MKB-2026-O1-0185	18620	Kredi kartı	SİNAN İLHAN	2026-10-24	\N	\N	\N	2026-10-24 18:46:23.167736+00	dca43f71-f24f-42e0-999b-6edd03615e32
5cb6109a-db79-4238-8b38-b5fbba1e57c1	902205cf-820f-46db-ac33-e3949d352771	MKB-2026-O1-0186	14700	Nakit		2026-10-27	\N	\N	\N	2026-10-27 13:49:34.905666+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
61b68124-be44-4d70-9de7-e0826aebb97e	6f55d900-4c0a-4c87-b24e-2025b25ac257	MKB-2026-O1-0187	18000	Nakit		2026-10-28	2026-10-28 07:08:23.560421+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-10-28 07:08:02.73277+00	dca43f71-f24f-42e0-999b-6edd03615e32
7eab9639-2085-4c49-b0e3-f8e9b0085bc0	6f55d900-4c0a-4c87-b24e-2025b25ac257	MKB-2026-O1-0188	18000	Kredi kartı	Cebimpos	2026-10-28	\N	\N	\N	2026-10-28 07:11:35.341761+00	dca43f71-f24f-42e0-999b-6edd03615e32
7e7e39c1-5b6d-401e-bf98-e2b6ed05a02c	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	MKB-2026-O2-0183	22500	Kredi kartı		2026-10-28	\N	\N	\N	2026-10-28 14:23:23.195606+00	8646f30d-0d49-4780-908c-dc019f49e9e3
109d6d49-43bf-40be-b05c-ed01d7dae7ea	7568dfe1-b7fa-417a-8211-8c875cf61d95	MKB-2026-O2-0184	9442	Kredi kartı	VİNOV	2026-10-28	\N	\N	\N	2026-10-28 19:05:06.018979+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
9f505f75-095b-4138-a6e9-5ebd6d92dbf4	dcd36606-a3b5-4594-a400-29c42e93355a	MKB-2026-O2-0185	21000	Kredi kartı	VİNOV	2026-10-28	\N	\N	\N	2026-10-28 19:05:40.148956+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
6d570110-3da3-4543-8723-9704acedd66e	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	MKB-2026-O1-0189	18620	Kredi kartı	VİNOV	2026-10-28	\N	\N	\N	2026-10-28 19:07:43.892153+00	dca43f71-f24f-42e0-999b-6edd03615e32
78b9a561-df21-475b-b170-74c51b1f6dc4	2e89fa15-0cf5-4996-beac-a9440bd2835c	MKB-2026-O1-0190	24950	Kredi kartı	VİNOV	2026-10-28	\N	\N	\N	2026-10-28 19:08:11.290971+00	dca43f71-f24f-42e0-999b-6edd03615e32
0c13bbd5-d919-4f82-9f3f-def2e7d0d1d9	64f005d1-2733-493e-ac45-096a92e4ce99	MKB-2026-O2-0181	21000	Kredi kartı	ZEYNEP YILDIZ	2026-10-22	2026-10-28 20:54:59.113719+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-22 08:00:37.114962+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a670d1ae-003e-4bfe-9601-4c24d666bbc2	64f005d1-2733-493e-ac45-096a92e4ce99	MKB-2026-O2-0186	21000	Havale/EFT	şaziye yıldız	2026-10-28	\N	\N	\N	2026-10-28 20:56:50.368333+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
1f54dd50-f5a1-49d4-b46b-36e5a328e51d	64f005d1-2733-493e-ac45-096a92e4ce99	MKB-2026-O2-0187	21000	Kredi kartı	şaziye yıldız	2026-10-28	\N	\N	\N	2026-10-28 20:57:03.294593+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a1958d96-db18-4a74-ab3e-e10f24558180	3e07bf2e-3802-4f8a-83ce-bc022c18da32	MKB-2026-O2-0188	21000	Kredi kartı	zeynep yıldız	2026-10-28	2026-10-28 20:58:55.130182+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-28 20:58:45.355908+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
3dfbd184-d031-4cac-a04e-9fa98a7f3e84	3e07bf2e-3802-4f8a-83ce-bc022c18da32	MKB-2026-O2-0189	21000	Kredi kartı	zeynep yıldız vinov	2026-10-28	\N	\N	\N	2026-10-28 20:58:55.130182+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
f33eee5d-990f-4310-9557-6f39a08241a0	949be70b-9eb9-433f-a57f-5183e064b10b	MKB-2026-O2-0190	6880	Havale/EFT		2026-10-30	2026-10-30 07:15:59.876753+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-30 07:15:33.75511+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
9cd879c2-0996-4677-8f4c-6984bfb50a32	949be70b-9eb9-433f-a57f-5183e064b10b	MKB-2026-O2-0191	6888	Havale/EFT	MUSTAFA ERDOĞAN	2026-10-30	2026-10-30 07:16:26.660773+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-30 07:16:16.714081+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
500769dd-47d9-4eed-86c4-14db8de80728	949be70b-9eb9-433f-a57f-5183e064b10b	MKB-2026-O2-0192	6880	Havale/EFT	MUSTAFA ERDOĞAN	2026-10-30	\N	\N	\N	2026-10-30 07:16:26.660773+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
294ed922-35aa-4ea0-9a9c-010737ed1790	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0191	10000	Nakit		2026-10-30	\N	\N	\N	2026-10-30 07:50:22.857644+00	dca43f71-f24f-42e0-999b-6edd03615e32
1576f230-c78a-4d7c-9bd4-20dfa491b0ef	e85e7f7f-1def-4285-8988-fbf8bf7f5146	MKB-2026-O2-0193	96000	Kredi kartı	ziraat pos haziran	2026-10-30	\N	\N	\N	2026-10-30 08:31:29.174273+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
9029e8a2-24bf-410a-8715-ccfc13c1e3ad	e85e7f7f-1def-4285-8988-fbf8bf7f5146	MKB-2026-O2-0194	23000	Havale/EFT	05.09 DA KAYDEDİLDİ	2026-10-30	\N	\N	\N	2026-10-30 08:32:04.923818+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
b2463cb9-edfc-46bf-adf6-925e51b27081	cf696750-c053-406f-8dcd-bd7e32597a5c	MKB-2026-O1-0192	5880	Nakit		2026-10-30	\N	\N	\N	2026-10-30 09:14:19.621099+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
5b57d078-9a98-4e5a-8cb8-fcde378ce319	718b8915-9a42-49ac-a144-31f204d587e6	MKB-2026-O1-0193	18000	Havale/EFT	Nisan Mayıs Haziranda Fazla Ödemelerle Ödendi	2026-10-30	\N	\N	\N	2026-10-30 09:31:39.214978+00	dca43f71-f24f-42e0-999b-6edd03615e32
12420657-3cbf-4d33-a8d9-af7c2a6bd92b	c4356507-a24c-4476-8058-028f3be92f62	MKB-2026-O1-0194	19000	Havale/EFT		2026-10-30	\N	\N	\N	2026-10-30 14:01:52.446604+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
224c835a-6ada-40a0-9315-7c3c8c490b6a	bec92b21-7088-4fc5-8317-0c761e50b122	MKB-2026-O1-0195	19000	Havale/EFT	VAKIF	2026-10-31	\N	\N	\N	2026-10-31 07:49:54.762657+00	dca43f71-f24f-42e0-999b-6edd03615e32
6ffcc805-90df-40dd-aef3-35b4b96d01aa	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0196	15000	Kredi kartı	VİNOV	2026-10-31	\N	\N	\N	2026-10-31 08:17:44.95225+00	dca43f71-f24f-42e0-999b-6edd03615e32
887d1d89-17b4-4a22-a9fa-dcb068a63ff0	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	MKB-2026-O1-0197	5880	Kredi kartı		2026-10-31	\N	\N	\N	2026-10-31 12:05:39.53895+00	dca43f71-f24f-42e0-999b-6edd03615e32
992e75b2-e4d1-4f3c-996c-c8a85d80aa59	77054410-bff0-4d0c-af21-dab690de16b4	MKB-2026-O1-0198	11000	Nakit		2026-11-03	\N	\N	\N	2026-11-03 08:27:33.351641+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
89cd7167-e3f7-4d29-9f14-52a40e1e7cb5	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	MKB-2026-O2-0195	6800	Nakit		2026-11-03	\N	\N	\N	2026-11-03 17:30:09.661087+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
e655b22c-1a9e-490a-b037-743620d7b090	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	MKB-2026-O2-0196	200	Nakit		2026-11-03	\N	\N	\N	2026-11-03 17:31:44.482881+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a2cf08e0-3097-41b9-a5c8-447e40b6790c	7f975213-9adf-433d-bf98-abbebf3ce387	MKB-2026-O1-0200	5880	Havale/EFT	19 Ekim de ödeme yapıldı.	2026-11-03	2026-11-04 12:17:38.929825+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-03 12:29:37.416408+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
20b1d35b-bd04-46a1-b22b-ae94074a9db2	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	MKB-2026-O1-0202	3850	Nakit	kırtasiye ve ekim ayının geri kalan tutarını (15.000tl) kurstan bir hocamıza teslim etmişler.	2026-11-03	2026-11-04 13:29:17.095527+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-03 12:37:56.952698+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
65ac3ab9-88f3-412c-98ce-c08bab25a0c4	78a7918a-99b8-4960-bff0-90077d5d9bd7	MKB-2026-O1-0205	17640	Kredi kartı	KASIMA GİRİLEN DÜZELTME	2026-11-04	\N	\N	\N	2026-11-04 13:33:32.676263+00	dca43f71-f24f-42e0-999b-6edd03615e32
e0c2d4e7-7a4d-42d6-bb0b-69c178abeab6	78a7918a-99b8-4960-bff0-90077d5d9bd7	MKB-2026-O1-0201	17640	Kredi kartı		2026-11-03	2026-11-04 13:33:43.46071+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-03 12:33:24.968994+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
397a9dc5-3e4b-4619-9945-ecd004ac1e4c	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	MKB-2026-O1-0204	3850	Nakit		2026-11-04	2026-11-04 13:33:48.646762+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-04 13:29:09.024387+00	dca43f71-f24f-42e0-999b-6edd03615e32
bed02e5f-f9b2-4914-933d-b18071775548	7f975213-9adf-433d-bf98-abbebf3ce387	MKB-2026-O1-0203	5880	Havale/EFT		2026-11-04	2026-11-04 13:33:56.97305+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-04 12:18:09.535252+00	dca43f71-f24f-42e0-999b-6edd03615e32
27b5f830-8673-44f7-aff9-66f4adf67273	7f975213-9adf-433d-bf98-abbebf3ce387	MKB-2026-O1-0207	5880	Havale/EFT	KASIMA GİRİLEN DÜZELTME	2026-11-04	\N	\N	\N	2026-11-04 13:33:56.97305+00	dca43f71-f24f-42e0-999b-6edd03615e32
7836a85f-e612-47f1-b31a-efb04534f4df	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0199	18620	Kredi kartı		2026-11-03	2026-11-04 13:34:34.444229+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-03 08:29:01.091186+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
667ec176-ee43-4ba2-aaca-b749a6faef69	87c4c0c7-c177-4185-853d-c50eb808b8a2	MKB-2026-O2-0197	23000	Havale/EFT		2026-11-04	\N	\N	\N	2026-11-04 13:49:02.535442+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
999a868f-857e-4c83-b91d-f86482d8ac28	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0208	18620	Kredi kartı		2026-11-04	2026-11-04 13:34:28.298582+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-04 13:34:21.473352+00	dca43f71-f24f-42e0-999b-6edd03615e32
fccd1c19-ee48-4532-8715-645a82edb119	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0209	18620	Kredi kartı	KASIMA GİRİLEN DÜZELTME	2026-11-04	\N	\N	\N	2026-11-04 13:34:28.298582+00	dca43f71-f24f-42e0-999b-6edd03615e32
b38184e4-5aba-4b14-825d-609efa10f8bf	87c4c0c7-c177-4185-853d-c50eb808b8a2	MKB-2026-O2-0198	23000	Havale/EFT		2026-11-04	\N	\N	\N	2026-11-04 13:52:32.762075+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
dc2e2149-b7cf-4c38-83ec-ba34d5ee0c37	6698786a-e915-4423-a52a-973fc6ff840d	MKB-2026-O2-0199	23000	Havale/EFT		2026-11-04	\N	\N	\N	2026-11-04 13:53:39.241133+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
604c255c-ee34-4d35-b3f6-230039361b7d	6698786a-e915-4423-a52a-973fc6ff840d	MKB-2026-O2-0200	20000	Havale/EFT		2026-11-04	\N	\N	\N	2026-11-04 13:53:57.917689+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
6324161f-2ab9-4c63-983d-2be42bca72ec	888bafa8-04ef-4fe1-bd35-1641e3617464	MKB-2026-O2-0201	21000	Havale/EFT		2026-11-04	\N	\N	\N	2026-11-04 13:55:13.384259+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
bd4ebc50-2444-41f3-990f-80311c3c83e5	9e6c7b72-866a-4112-aa81-d46c33c924af	MKB-2026-O2-0202	22000	Havale/EFT		2026-11-04	\N	\N	\N	2026-11-04 13:55:50.479745+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
6bdb6691-117e-40b8-8d7a-ffd9501a3417	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	MKB-2026-O1-0206	3850	Nakit	KASIMA GİRİLEN DÜZELTME	2026-11-04	2026-11-04 14:46:31.551226+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-04 13:33:48.646762+00	dca43f71-f24f-42e0-999b-6edd03615e32
85013590-15b1-4ee0-80fd-bff80979937b	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	MKB-2026-O1-0210	3850	Havale/EFT	KASIMA GİRİLEN DÜZELTME	2026-11-04	\N	\N	\N	2026-11-04 14:46:31.551226+00	dca43f71-f24f-42e0-999b-6edd03615e32
b719cf28-3952-4807-9309-46635c873f61	59826de4-31c1-4871-b184-15614016d6f8	MKB-2026-O1-0211	18000	Havale/EFT		2026-11-05	\N	\N	\N	2026-11-05 10:53:01.302465+00	dca43f71-f24f-42e0-999b-6edd03615e32
6baacbb0-cda8-4833-80a4-0cc72bc99a8e	d7737ce0-f55d-4136-b8bf-2a3b5179829c	MKB-2026-O1-0212	5880	Havale/EFT		2026-11-05	\N	\N	\N	2026-11-05 10:53:22.993718+00	dca43f71-f24f-42e0-999b-6edd03615e32
e07d2faa-37cd-46c8-8c0d-180d0422414d	e954bdbb-68cf-4137-8cbf-48db1499b633	MKB-2026-O1-0213	18620	Havale/EFT		2026-11-05	\N	\N	\N	2026-11-05 10:53:53.560997+00	dca43f71-f24f-42e0-999b-6edd03615e32
6f353a46-e853-4854-8181-65f83e987826	8824cfa4-08a1-4663-9c27-1eb06f954ff3	MKB-2026-O2-0203	6000	Havale/EFT		2026-11-05	\N	\N	\N	2026-11-05 10:57:40.753663+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d944bd3a-32fb-40db-a55d-2a5bdae6b8ec	cbffbb02-9eaa-4147-a228-e48b67c87c3d	MKB-2026-O2-0204	10000	Havale/EFT		2026-11-05	\N	\N	\N	2026-11-05 10:58:23.032985+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
128430cc-7625-4864-8755-1ce5d39846ea	c30dad44-5385-47a0-a91f-c2bbea984257	MKB-2026-O2-0205	22500	Havale/EFT		2026-11-05	\N	\N	\N	2026-11-05 10:58:58.767098+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
876ec0fd-187c-4094-a375-341d3699815a	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	MKB-2026-O1-0214	14350	Nakit		2026-11-05	\N	\N	\N	2026-11-05 11:19:37.45599+00	dca43f71-f24f-42e0-999b-6edd03615e32
9ca059a4-25e4-4982-aaa8-39874891d779	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	MKB-2026-O1-0215	650	Nakit		2026-11-05	\N	\N	\N	2026-11-05 11:22:28.587724+00	dca43f71-f24f-42e0-999b-6edd03615e32
06068663-4991-40d8-b1e5-9fd81acd1371	78a7918a-99b8-4960-bff0-90077d5d9bd7	MKB-2026-O1-0216	17640	Kredi kartı	CEBİMPOD	2026-11-05	2026-11-05 17:17:26.565557+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-05 17:17:13.106355+00	dca43f71-f24f-42e0-999b-6edd03615e32
cb8e8da7-e4a7-4229-a516-27559a2b136b	78a7918a-99b8-4960-bff0-90077d5d9bd7	MKB-2026-O1-0217	17640	Kredi kartı	CEBİMPOS	2026-11-05	\N	\N	\N	2026-11-05 17:17:26.565557+00	dca43f71-f24f-42e0-999b-6edd03615e32
c9dc9a5e-07f4-4b59-ba58-276c152d94dd	4a92a110-d074-4159-81f7-52223d721bcf	MKB-2026-O1-0218	17225	Kredi kartı	VİNOV	2026-11-06	\N	\N	\N	2026-11-06 12:42:15.062467+00	dca43f71-f24f-42e0-999b-6edd03615e32
a5c64ad7-194a-4846-9566-873abdb087b4	b23aa57f-6e7c-40d7-a44c-fb6682790b13	MKB-2026-O1-0219	18620	Kredi kartı	VİNOV	2026-11-06	\N	\N	\N	2026-11-06 12:43:04.966403+00	dca43f71-f24f-42e0-999b-6edd03615e32
d6a96aec-4f55-4e47-a842-9e8cfe32fdff	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0117	16000	Kredi kartı	CEBİMPOS	2026-10-06	2026-11-06 13:58:33.991456+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-10-06 10:32:09.962233+00	dca43f71-f24f-42e0-999b-6edd03615e32
de69fb71-e74f-49e6-b9c9-f9cc58ae662c	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0220	16000	Kredi kartı	CEBİMPOS	2026-10-06	\N	\N	\N	2026-11-06 13:58:33.991456+00	dca43f71-f24f-42e0-999b-6edd03615e32
d4892e96-5625-4bd3-b540-6d63482fa20e	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0221	10250	Kredi kartı	CEBİMPOS	2026-10-06	2026-11-06 13:58:57.183911+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-06 13:58:39.463349+00	dca43f71-f24f-42e0-999b-6edd03615e32
cbeed479-93bf-4b07-87bc-b94179dd27c1	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0222	10250	Kredi kartı	CEBİMPOS	2026-11-06	\N	\N	\N	2026-11-06 13:59:10.89293+00	dca43f71-f24f-42e0-999b-6edd03615e32
167436a6-358c-42ba-8760-bf54275babb1	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0223	10250	Kredi kartı	CEBİMPOS	2026-11-06	\N	\N	\N	2026-11-06 14:02:16.912894+00	dca43f71-f24f-42e0-999b-6edd03615e32
a7dfde68-6fc2-494e-a1a0-616917409b00	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0224	16000	Kredi kartı	CEBİMPOS	2026-11-06	2026-11-06 14:03:08.437162+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-06 14:02:29.22461+00	dca43f71-f24f-42e0-999b-6edd03615e32
e21a09e7-56aa-4a43-89ea-99ee364ca3ec	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0225	16000	Kredi kartı	CEMİBPOS	2026-11-06	2026-11-06 14:03:20.857311+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-06 14:03:02.187216+00	dca43f71-f24f-42e0-999b-6edd03615e32
94824ab7-ab7c-43ca-b69b-ad17d99b4f6d	5e2d8a32-c689-45dd-96ac-9a69c388ef46	MKB-2026-O1-0226	16000	Kredi kartı	CEBİMPOS	2026-11-06	\N	\N	\N	2026-11-06 14:03:20.857311+00	dca43f71-f24f-42e0-999b-6edd03615e32
deccada9-4e41-4d2f-8840-9aaf9aefabf4	66d0aa41-9500-417d-a687-112f28724706	MKB-2026-O2-0206	21000	Nakit		2026-11-06	\N	\N	\N	2026-11-06 15:41:21.687054+00	8646f30d-0d49-4780-908c-dc019f49e9e3
a8776ab9-e587-42ba-ad18-dbf06b45db75	718b8915-9a42-49ac-a144-31f204d587e6	MKB-2026-O1-0227	18000	Havale/EFT		2026-11-07	\N	\N	\N	2026-11-07 11:32:51.403577+00	dca43f71-f24f-42e0-999b-6edd03615e32
82546c19-ab1e-47d9-b7bc-b234c8b9c60b	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0207	15800	Havale/EFT	sene başında toplu	2026-11-09	2026-11-08 21:26:53.15972+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-08 21:26:33.912581+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8723d495-c70f-4924-b9fc-c2d1d418eff8	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0208	15800	Havale/EFT	Toplu Ödeme	2026-11-09	\N	\N	\N	2026-11-08 21:26:53.15972+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
51b1b539-1804-42fd-9597-0f46bb835703	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0209	15800	Havale/EFT	Toplu Ödeme	2026-11-09	\N	\N	\N	2026-11-08 21:27:02.280684+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
b71369d7-8e81-4dd5-92d2-04a00d844363	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0210	15800	Havale/EFT	Toplu Ödeme	2026-11-09	\N	\N	\N	2026-11-08 21:27:10.959429+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
417fdb17-003c-4265-949d-8c7676290e80	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0211	15800	Havale/EFT	Toplu Ödeme	2026-11-09	\N	\N	\N	2026-11-08 21:27:17.386022+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
c43cad3d-26ba-441b-9d97-6b039daed781	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0212	15800	Havale/EFT	Toplu Ödeme	2026-11-09	\N	\N	\N	2026-11-08 21:27:23.76427+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a9f22c3d-9b52-441f-bd85-198477c7f651	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0213	15800	Havale/EFT	Toplu Ödeme	2026-11-09	\N	\N	\N	2026-11-08 21:27:32.870391+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a72e3544-283f-4156-8c37-49b9973f86e2	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0214	15800	Havale/EFT	Toplu Ödeme	2026-11-09	\N	\N	\N	2026-11-08 21:27:40.339395+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0fc403ac-ed09-4be5-9b8e-aac27ff2bcdb	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0215	15800	Havale/EFT	Toplu Ödeme	2026-11-09	\N	\N	\N	2026-11-08 21:27:47.36668+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
3b984560-e577-44be-92ea-1c7bd75a237f	6de624ee-13ce-4017-9974-d10eeddbe0c9	MKB-2026-O2-0216	15800	Havale/EFT	Toplu Ödeme	2026-11-09	\N	\N	\N	2026-11-08 21:27:55.258601+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
eaa55e0c-bc09-4b70-8621-3720d720271b	773edc34-7fce-4eb2-bb67-9ebba94798ea	MKB-2026-O1-0228	14000	Havale/EFT		2026-11-09	\N	\N	\N	2026-11-09 11:21:50.453203+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
3763d359-f18e-4955-887d-ee082e9b6548	f9757803-cf60-4b40-9251-eae885b4c80f	MKB-2026-O2-0217	23000	Kredi kartı		2026-11-09	\N	\N	\N	2026-11-09 13:34:18.488169+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
36766d01-eed2-4e36-b7ff-4a24a17b7c7c	f9757803-cf60-4b40-9251-eae885b4c80f	MKB-2026-O2-0218	20000	Nakit		2026-11-09	2026-11-09 13:34:53.904375+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-11-09 13:34:38.32093+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
443a9de5-1ced-4241-8848-12859f87293a	3b7b7040-8851-4651-9b39-bb41f8af71de	MKB-2026-O2-0219	19000	Havale/EFT		2026-11-09	\N	\N	\N	2026-11-09 13:43:20.747268+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
98614ccf-2b85-4d89-a3d7-85735976028d	3b7b7040-8851-4651-9b39-bb41f8af71de	MKB-2026-O2-0220	19000	Havale/EFT		2026-11-09	\N	\N	\N	2026-11-09 13:44:14.958885+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
c76f9b7d-a698-421d-8089-3d03e03ef6bb	3b7b7040-8851-4651-9b39-bb41f8af71de	MKB-2026-O2-0221	19000	Havale/EFT		2026-11-09	\N	\N	\N	2026-11-09 13:44:25.533227+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
e508b00a-31df-4e0a-9261-ecfc307a62d6	43d820cf-eece-4c4b-9ce7-82e308231cb9	MKB-2026-O2-0222	22500	Havale/EFT		2026-11-12	\N	\N	\N	2026-11-12 08:45:07.202569+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2506fcd1-aaac-4e51-a779-16cc616c42f9	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	MKB-2026-O2-0223	16100	Kredi kartı	CEBİMPOS	2026-11-12	\N	\N	\N	2026-11-12 10:06:45.906435+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
60d37337-b418-4c2f-a793-c0540e461b83	41344c23-5f72-4ed1-8f56-53770eff4f45	MKB-2026-O1-0229	18620	Kredi kartı	CEBİMPOS	2026-11-12	\N	\N	\N	2026-11-12 10:08:56.059441+00	dca43f71-f24f-42e0-999b-6edd03615e32
9205ce32-3c59-454a-8943-809439b6dc58	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0230	10000	Havale/EFT	SULTAN YEDEKÇİ	2026-11-12	\N	\N	\N	2026-11-12 11:14:49.412475+00	dca43f71-f24f-42e0-999b-6edd03615e32
bbe05135-ec20-46f0-b9ae-ae95552729a7	16f83d50-1deb-4f6a-b995-31d14cafcf20	MKB-2026-O1-0231	21000	Havale/EFT		2026-11-12	\N	\N	\N	2026-11-12 11:15:54.70182+00	dca43f71-f24f-42e0-999b-6edd03615e32
08278747-7341-4602-8530-43326c847829	7f975213-9adf-433d-bf98-abbebf3ce387	MKB-2026-O1-0232	5880	Havale/EFT		2026-11-12	\N	\N	\N	2026-11-12 11:17:03.125146+00	dca43f71-f24f-42e0-999b-6edd03615e32
f3cc3307-f998-498d-8b5e-ad82db8a4748	c327611a-8bd5-432d-9257-51ec9d20df20	MKB-2026-O1-0234	20500	Havale/EFT	VİNOV	2026-11-12	\N	\N	\N	2026-11-12 14:44:39.542471+00	dca43f71-f24f-42e0-999b-6edd03615e32
22adcb18-3fbf-4cbe-92ad-6292f8ebbfae	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	MKB-2026-O2-0224	6888	Kredi kartı	VİNOV	2026-11-12	\N	\N	\N	2026-11-12 14:46:21.281202+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
ce2849a7-c43b-463f-b00d-c2c241f97b9f	53436d14-e337-463e-af78-280914b287f5	MKB-2026-O2-0225	21000	Kredi kartı	VİNOV	2026-11-12	\N	\N	\N	2026-11-12 14:46:54.259195+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
47818927-0492-4cd8-9a37-14d587941230	f9757803-cf60-4b40-9251-eae885b4c80f	MKB-2026-O2-0226	20000	Kredi kartı	VİNOV	2026-11-12	\N	\N	\N	2026-11-12 14:47:22.522122+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8d9a42f2-bb6d-41fd-b5eb-e2fc33ab78b7	dcd36606-a3b5-4594-a400-29c42e93355a	MKB-2026-O2-0227	21000	Kredi kartı	VİNOV	2026-11-12	\N	\N	\N	2026-11-12 14:47:50.877837+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
59ff2805-5fb3-407d-80f8-bcf6d6d68185	7568dfe1-b7fa-417a-8211-8c875cf61d95	MKB-2026-O2-0228	9443	Kredi kartı	VİNOV	2026-11-12	\N	\N	\N	2026-11-12 14:48:22.408466+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
45424af0-b9c4-4ff1-8be6-3dee447be4ce	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	MKB-2026-O2-0229	21000	Kredi kartı	VİNOV	2026-11-12	\N	\N	\N	2026-11-12 14:48:47.002907+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
07d3a644-27be-4e90-af47-9efb8c82d7a7	8386b698-7fde-4f9b-91e5-f02329fb5b6f	MKB-2026-O1-0236	5880	Kredi kartı		2026-11-12	\N	\N	\N	2026-11-12 15:08:16.63481+00	dca43f71-f24f-42e0-999b-6edd03615e32
c6dff0ca-f05e-49e8-a22f-fc5bc44a52ea	8386b698-7fde-4f9b-91e5-f02329fb5b6f	MKB-2026-O1-0237	5880	Kredi kartı		2026-11-12	\N	\N	\N	2026-11-12 15:08:22.85005+00	dca43f71-f24f-42e0-999b-6edd03615e32
4b9c99ee-14eb-4292-ae48-c6e84e4b5e0c	8386b698-7fde-4f9b-91e5-f02329fb5b6f	MKB-2026-O1-0238	14350	Kredi kartı		2026-11-12	\N	\N	\N	2026-11-12 15:09:01.601281+00	dca43f71-f24f-42e0-999b-6edd03615e32
45010639-5560-46a8-bbdd-1afe712b1d68	8386b698-7fde-4f9b-91e5-f02329fb5b6f	MKB-2026-O1-0235	5880	Kredi kartı	CEBİM POS	2026-11-12	2026-11-12 15:09:12.008065+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-12 15:08:02.737346+00	dca43f71-f24f-42e0-999b-6edd03615e32
ceb0060a-7b38-42d9-add1-2b39584baab3	fda0d310-9183-4c6c-904d-ff5bba6793fc	MKB-2026-O2-0230	6900	Nakit	6900	2026-11-13	\N	\N	\N	2026-11-13 09:23:12.368336+00	8646f30d-0d49-4780-908c-dc019f49e9e3
10e05c98-25ed-416e-b4ba-f547a5771457	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0153	1500	Nakit		2026-10-15	2026-11-13 09:38:01.307486+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-10-15 08:38:03.829957+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
1311ffe8-14d8-41f6-a6cb-f86ce81a588f	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0232	21500	Havale/EFT		2026-11-13	2026-11-13 09:39:02.255724+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-11-13 09:37:23.311181+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
ea2429cb-e498-4c16-9c8c-5131a8f348d0	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0231	16500	Havale/EFT		2026-11-13	2026-11-13 09:39:07.113136+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-11-13 09:36:52.915783+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
5199fce2-29b6-450c-93c0-3d23193a747d	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0240	17225	Nakit		2026-11-13	2026-11-13 09:49:29.361903+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-13 09:49:09.157439+00	dca43f71-f24f-42e0-999b-6edd03615e32
bdbb1a43-93fc-4d4e-9b5d-00775412fb6d	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0239	17225	Havale/EFT		2026-11-13	2026-11-13 09:49:33.784176+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-13 09:49:02.030819+00	dca43f71-f24f-42e0-999b-6edd03615e32
031d1fea-6849-4c59-80d4-98e15e0af94f	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0241	17225	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 09:50:06.087262+00	dca43f71-f24f-42e0-999b-6edd03615e32
3361c66d-9d54-444c-8029-5a2bb21c0b62	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0245	18620	Nakit		2026-11-13	2026-11-13 09:51:46.978314+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-13 09:50:57.012317+00	dca43f71-f24f-42e0-999b-6edd03615e32
a46cccf1-0221-4fc7-9f36-5b733eccba44	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0244	17225	Nakit		2026-11-13	2026-11-13 09:51:52.104587+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-13 09:50:44.575107+00	dca43f71-f24f-42e0-999b-6edd03615e32
3a52579b-9e11-484d-b9bd-6e8e44773206	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0247	17225	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 09:51:52.104587+00	dca43f71-f24f-42e0-999b-6edd03615e32
c6f63cb4-abcb-45af-bf9d-5538f57572b8	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0243	18620	Nakit		2026-11-13	2026-11-13 09:51:57.413549+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-13 09:50:29.250113+00	dca43f71-f24f-42e0-999b-6edd03615e32
4adf2a30-3e94-47bc-a7f5-4cb36ea0d619	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0248	18620	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 09:51:57.413549+00	dca43f71-f24f-42e0-999b-6edd03615e32
78e4b510-c324-41be-962c-169543f70486	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0242	17225	Nakit		2026-11-13	2026-11-13 09:52:02.294846+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-13 09:50:17.509877+00	dca43f71-f24f-42e0-999b-6edd03615e32
9afb363b-9d4e-47a9-a129-db493adc13e1	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0249	17225	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 09:52:02.294846+00	dca43f71-f24f-42e0-999b-6edd03615e32
ae1f3fff-2b53-47d0-a024-446c7bdc0019	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0233	21500	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 10:41:45.498395+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
05c2d8a7-f3ff-4877-ab3c-af8a84d8f832	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0234	21000	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 10:41:53.932928+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2b721bc9-14fb-4e0d-9ec4-6944ba760a65	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0235	16500	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 10:42:01.599935+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
fa4fdc7c-2176-49ab-b538-c82797b9814c	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0236	18215	Havale/EFT		2026-11-13	2026-11-13 10:42:34.941884+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-13 10:42:09.464704+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a5d09d0b-aeda-486e-877b-afa9ff70caaf	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0237	18000	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 10:42:34.941884+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a1ed44dd-51c5-4e28-87fd-9235929eb027	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0238	21000	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 10:43:32.341597+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
be8fe679-a40e-42a0-a8b2-2cdc418a6d90	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0239	3500	Havale/EFT		2026-11-13	2026-11-13 10:51:49.803636+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-13 10:44:17.144922+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0a5eee85-4670-4ee3-bf83-32baeab5ac3d	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0240	2000	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 10:51:49.803636+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
796e9080-5c60-43e0-bcd9-81c5f1d45f5f	950fb397-6018-4373-9f43-6c028e8323a8	MKB-2026-O2-0241	1500	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 10:52:28.683965+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
88e863ff-3553-4b58-bace-adc59a331787	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0242	23000	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 11:08:46.962462+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d65d01ba-ef7e-4ed8-8325-be7ac252d121	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0243	21000	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 11:08:55.726824+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
34c31409-2878-4464-8b9a-c1ffe50c4d81	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0244	16500	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 11:09:01.784772+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
c47f0a03-700a-4a24-b125-f23657f21537	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0246	20625	Havale/EFT		2026-11-13	2026-11-13 11:09:22.059544+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-11-13 11:09:12.974471+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2f5e628d-6358-4f8c-aec7-0b85fdb74931	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0245	20625	Havale/EFT		2026-11-13	2026-11-13 11:09:28.827395+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-11-13 11:09:07.277168+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
242e93a5-b52c-43c4-ae3a-9a86d0a743d8	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0247	18000	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 11:10:21.168974+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
6405ee66-b80c-4875-bc9b-9515df995212	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0249	21000	Nakit		2026-11-13	2026-11-13 11:11:13.390782+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-11-13 11:10:49.808929+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
dab3c40a-c69e-485c-93ff-652beb7c476f	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0250	2000	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 11:16:15.327279+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a93acbe0-bb41-4251-bb0f-156d4746b46a	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0246	18620	Havale/EFT		2026-11-13	2026-11-13 11:18:40.051692+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-13 09:51:46.978314+00	dca43f71-f24f-42e0-999b-6edd03615e32
612f2b9d-df37-410f-980b-48bfc381b2c9	cce1587f-e4f2-46c7-830b-d96adcd23564	MKB-2026-O1-0251	18620	Havale/EFT		2026-11-13	\N	\N	\N	2026-11-13 11:43:53.127061+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
9a40f589-ec24-4a69-a73a-a0232594703c	7f975213-9adf-433d-bf98-abbebf3ce387	MKB-2026-O1-0252	5880	Havale/EFT		2026-11-13	2026-11-13 19:55:14.358588+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-13 11:46:36.785887+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
751faa87-cdca-4373-8ad0-c3cbdd85e94d	cce1587f-e4f2-46c7-830b-d96adcd23564	MKB-2026-O1-0233	18620	Havale/EFT		2026-11-12	2026-11-13 19:55:56.029911+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-12 11:17:53.216378+00	dca43f71-f24f-42e0-999b-6edd03615e32
83aef3a3-a2b9-4c6e-96a1-c0847fa542e1	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	MKB-2026-O2-0251	20000	Havale/EFT		2026-11-18	\N	\N	\N	2026-11-18 09:05:04.033481+00	8646f30d-0d49-4780-908c-dc019f49e9e3
75cd0b43-22a8-4846-bc92-c1c37741d9a4	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	MKB-2026-O2-0252	10000	Havale/EFT		2026-11-18	\N	\N	\N	2026-11-18 09:06:47.436814+00	8646f30d-0d49-4780-908c-dc019f49e9e3
3b6e7802-e9dd-436c-9c24-a3d72d602ec3	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	MKB-2026-O2-0253	3000	Havale/EFT		2026-11-18	\N	\N	\N	2026-11-18 09:07:40.6747+00	8646f30d-0d49-4780-908c-dc019f49e9e3
e9d5a63d-e6ee-48b0-983c-2ad4c78f959f	690aee73-19b3-4249-90b3-178fb230d179	MKB-2026-O1-0253	14250	Nakit		2026-11-18	\N	\N	\N	2026-11-18 15:17:14.775923+00	dca43f71-f24f-42e0-999b-6edd03615e32
a9936397-72b7-4d63-afff-066c2fc9e3e5	690aee73-19b3-4249-90b3-178fb230d179	MKB-2026-O1-0254	750	Nakit		2026-11-18	\N	\N	\N	2026-11-18 15:17:29.350754+00	dca43f71-f24f-42e0-999b-6edd03615e32
32e11bc1-6308-462a-8c0f-b5d407d8c82d	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0254	6888	Nakit		2026-11-18	\N	\N	\N	2026-11-18 15:23:11.891382+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d46103cb-be7b-4449-a03d-90221752f91c	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0255	122	Nakit		2026-11-18	2026-11-18 15:24:24.328204+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-18 15:24:03.98312+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d39fc500-e649-4961-8dbe-1957574b9adc	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0248	21000	Nakit		2026-11-13	2026-12-04 11:21:02.099651+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-13 11:10:39.816249+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
79abfbcb-5fe2-4bec-ab49-19f483dc5528	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0256	112	Nakit		2026-11-18	\N	\N	\N	2026-11-18 15:24:24.328204+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
aad1f075-a5e3-48fa-a45d-9d859136d288	357f9e5e-181f-4b06-95db-252eb581ae04	MKB-2026-O2-0257	21000	Havale/EFT		2026-11-18	\N	\N	\N	2026-11-18 19:59:57.551286+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
90247be0-f65c-4612-8101-4898f6404aeb	8be32c92-92cd-487e-9075-e7190b0c15ef	MKB-2026-O2-0258	21000	Kredi kartı	VİNOV	2026-11-19	\N	\N	\N	2026-11-19 08:44:36.185465+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
648c139e-5b8a-4864-8d28-70bed085f525	197ae36d-fefc-48eb-a2e3-0d9599186354	MKB-2026-O2-0259	20500	Kredi kartı	VİNOV	2026-11-19	\N	\N	\N	2026-11-19 08:44:50.51084+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
eda658e1-f66d-4c23-8c52-59aa8a9716d9	ab10bbdd-890e-44c0-abfe-86f9534c46bf	MKB-2026-O2-0261	16500	Kredi kartı	vinov	2026-11-19	\N	\N	\N	2026-11-19 09:05:18.234338+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
39fb9e27-fb5d-491f-9abf-8f0601096749	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	MKB-2026-O2-0260	20000	Kredi kartı	20000	2026-11-19	2026-11-19 09:05:29.251316+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-19 09:04:52.051443+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
fe7ab9e5-1037-41b7-9de1-dc2952f8c97a	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	MKB-2026-O2-0262	20000	Kredi kartı	vinov	2026-11-19	\N	\N	\N	2026-11-19 09:05:29.251316+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
e556d82d-a0ba-4141-a062-b6d67d167635	bde922ac-a850-452b-b665-13806341773b	MKB-2026-O1-0255	18620	Havale/EFT	MAHMUT KAYMAZ	2026-11-19	\N	\N	\N	2026-11-19 09:57:08.010881+00	dca43f71-f24f-42e0-999b-6edd03615e32
7930fbf5-c1aa-406b-8346-30b0bd067b10	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	MKB-2026-O2-0263	21000	Havale/EFT		2026-11-19	2026-11-19 14:26:03.967983+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-19 14:25:50.132974+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
099eedb0-c756-4045-b80c-4dba304433b6	bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	MKB-2026-O2-0264	21000	Kredi kartı	cebimpos	2026-11-19	\N	\N	\N	2026-11-19 14:26:03.967983+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
496e426e-c339-4077-814d-6d8ae42f4c58	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0250	18620	Nakit		2026-11-13	2026-11-20 13:01:19.681114+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-11-13 11:18:48.312523+00	dca43f71-f24f-42e0-999b-6edd03615e32
808c9a27-92dd-4362-84cf-b453fa0cfe7f	c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	MKB-2026-O2-0265	6888	Kredi kartı	vinov	2026-11-20	\N	\N	\N	2026-11-20 13:53:17.42609+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
49f904d6-57a0-4755-8a94-39a536092278	3e07bf2e-3802-4f8a-83ce-bc022c18da32	MKB-2026-O2-0266	21000	Kredi kartı	ZEYNEP YILDIZ v.	2026-11-20	2026-11-20 13:54:13.044814+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-20 13:54:00.611576+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
f50235a1-d317-4820-bb6b-0ecb5218bc95	3e07bf2e-3802-4f8a-83ce-bc022c18da32	MKB-2026-O2-0267	21000	Kredi kartı	zeynep yıldız vinov	2026-11-20	\N	\N	\N	2026-11-20 13:54:13.044814+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
24258e15-b2a1-4c34-94b0-7761ba69a986	acffe226-c8c6-4479-8995-805625673b97	MKB-2026-O2-0268	18000	Kredi kartı	VİNOV	2026-11-20	\N	\N	\N	2026-11-20 13:55:20.747651+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
3f453fef-5dec-42f3-9224-9ae5af2eecde	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	MKB-2026-O2-0269	6100	Havale/EFT		2026-11-20	\N	\N	\N	2026-11-20 15:23:28.595948+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
fd0266a5-044b-476c-b3c4-d04ee5cf539d	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	MKB-2026-O2-0271	6888	Havale/EFT		2026-11-20	\N	\N	\N	2026-11-20 15:23:59.232212+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
b6363fed-3577-4200-a935-afd07aaa868f	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	MKB-2026-O2-0272	2012	Havale/EFT		2026-11-20	\N	\N	\N	2026-11-20 15:24:11.079001+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
43670640-114f-4eaf-b473-9e4007493922	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	MKB-2026-O2-0270	6888	Havale/EFT		2026-11-20	2026-11-20 15:24:21.013435+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-11-20 15:23:45.140866+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
281b8204-e982-4d22-b75c-0486e3d4a335	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	MKB-2026-O1-0256	5880	Nakit		2026-11-24	\N	\N	\N	2026-11-24 13:08:49.130298+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
15cfbf77-38ab-4e5c-b2a4-729fe738bd8b	7c90052b-1a44-4e33-a39f-8d19eba7ab76	MKB-2026-O1-0257	15000	Nakit		2026-11-24	\N	\N	\N	2026-11-24 13:14:32.050302+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
753bca65-93d4-4e17-8f0a-fc7ef6ddc5df	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	MKB-2026-O2-0274	8788	Nakit	7312	2026-11-23	2026-11-24 14:07:21.434263+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-23 10:02:06.544971+00	8646f30d-0d49-4780-908c-dc019f49e9e3
3bde0e2c-51eb-440b-9f58-f94c06d6d211	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	MKB-2026-O2-0276	6888	Nakit	7312	2026-11-23	2026-11-24 14:07:51.940949+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-24 14:07:21.434263+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
2abe6247-b2d1-44f0-8bb8-f607ada80dca	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	MKB-2026-O2-0277	7312	Nakit	7312	2026-11-23	\N	\N	\N	2026-11-24 14:07:51.940949+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
a4fae051-a322-49b2-a461-8dbbe34ec8e2	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	MKB-2026-O2-0273	6888	Nakit	6200	2026-11-23	2026-11-24 14:08:02.57206+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-23 09:51:45.490883+00	8646f30d-0d49-4780-908c-dc019f49e9e3
f7daf951-5a7a-499b-8e06-4dcdee71ce67	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	MKB-2026-O2-0278	6200	Nakit	6200	2026-11-23	2026-11-24 14:10:55.969103+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-24 14:08:02.57206+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
91f15b27-85b7-4c67-922b-62866ace949a	77054410-bff0-4d0c-af21-dab690de16b4	MKB-2026-O1-0258	3350	Nakit		2026-11-25	\N	\N	\N	2026-11-25 12:22:16.110782+00	dca43f71-f24f-42e0-999b-6edd03615e32
c9e65100-4e60-417e-bfb3-c01f0c2eeb4d	77054410-bff0-4d0c-af21-dab690de16b4	MKB-2026-O1-0259	3650	Nakit		2026-11-25	\N	\N	\N	2026-11-25 12:23:15.325272+00	dca43f71-f24f-42e0-999b-6edd03615e32
a037d384-20f2-4115-b26b-fcbbf0226b5e	f7124766-a3c0-4cb4-9832-52cd0dd4f661	MKB-2026-O1-0260	18620	Havale/EFT		2026-11-25	\N	\N	\N	2026-11-25 14:33:46.869203+00	dca43f71-f24f-42e0-999b-6edd03615e32
c5d9321f-656a-4180-874d-81c6e64adce3	6f55d900-4c0a-4c87-b24e-2025b25ac257	MKB-2026-O1-0261	18000	Kredi kartı	cebimpos	2026-11-25	\N	\N	\N	2026-11-25 14:57:21.652471+00	dca43f71-f24f-42e0-999b-6edd03615e32
a9218959-5558-40c3-acd4-61ce4a9c1911	59765618-dba6-41d7-837e-03d8f5786570	MKB-2026-O1-0262	5880	Kredi kartı	cebimpos	2026-11-25	\N	\N	\N	2026-11-25 14:57:40.851404+00	dca43f71-f24f-42e0-999b-6edd03615e32
215b9d5b-e0a5-4000-af35-a74388421317	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0280	1340	Nakit		2026-11-25	\N	\N	\N	2026-11-25 15:05:08.760934+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
dbf9ea51-015f-4dae-b6db-08ed5c4ee9e9	eedb292f-fafc-443d-9206-ba5ff1fb9600	MKB-2026-O2-0275	1340	Nakit		2026-11-24	2026-11-25 15:05:23.911113+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-11-24 13:07:45.424722+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8673536d-5e85-4d51-b94c-ddb6671e610a	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	MKB-2026-O2-0281	6888	Nakit		2026-11-25	\N	\N	\N	2026-11-25 15:29:21.190032+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
442b1aaf-2a84-4261-a913-7e8869fc1814	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	MKB-2026-O2-0279	6888	Nakit	6200	2026-11-23	2026-11-25 15:29:43.970837+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-11-24 14:10:55.969103+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d9d16d40-e67f-4443-8718-835f0d3ff151	dac4f41f-19a2-46da-aa62-4cb267bf420d	MKB-2026-O1-0263	10875	Nakit		2026-11-26	\N	\N	\N	2026-11-26 11:14:06.988759+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
b29d4161-c69f-4445-a2c2-539adf7e972e	68a6deac-ab1a-4ef4-931d-2a4f058ec3af	MKB-2026-O1-0264	5880	Kredi kartı	CEBİMPOS	2026-11-26	\N	\N	\N	2026-11-26 11:28:11.6844+00	dca43f71-f24f-42e0-999b-6edd03615e32
765eb1c8-abd9-45e9-9951-58f1f2ff3919	e3f8765c-bfc3-4662-bcee-ce20512d1cb8	MKB-2026-O1-0266	5880	Kredi kartı	cebim pos	2026-11-30	\N	\N	\N	2026-11-30 08:28:37.548927+00	dca43f71-f24f-42e0-999b-6edd03615e32
afe3d76b-d4e0-4705-a682-508f89c38c6c	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	MKB-2026-O2-0282	22500	Kredi kartı		2026-12-01	\N	\N	\N	2026-12-01 14:04:36.96859+00	8646f30d-0d49-4780-908c-dc019f49e9e3
2379c758-f64a-4aa1-85a8-af39592f117b	78a7918a-99b8-4960-bff0-90077d5d9bd7	MKB-2026-O1-0265	10500	Nakit		2026-11-30	2026-12-02 09:38:30.539478+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-11-30 07:48:56.970595+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
e435fbe0-863e-4e23-9c36-1c14b8fc8e48	78a7918a-99b8-4960-bff0-90077d5d9bd7	MKB-2026-O1-0273	10500	Kredi kartı		2026-11-30	\N	\N	\N	2026-12-02 09:38:30.539478+00	dca43f71-f24f-42e0-999b-6edd03615e32
429604dc-ec36-4299-9f4b-86650c3b630b	bec92b21-7088-4fc5-8317-0c761e50b122	MKB-2026-O1-0272	19000	Havale/EFT		2026-12-02	2026-12-02 09:43:08.006266+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-02 04:08:59.802852+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
af2b01f2-d86e-478b-93c3-e53d0efe7bd7	c4356507-a24c-4476-8058-028f3be92f62	MKB-2026-O1-0271	19000	Havale/EFT		2026-12-02	2026-12-02 09:43:13.817606+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-02 04:07:58.882422+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
0dc251c4-a0b5-450a-9b4c-05fa4688f1d4	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0270	15000	Nakit		2026-12-02	2026-12-02 09:43:21.964735+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-02 04:03:37.551493+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
2406f1e0-4eb4-48dc-8c3f-74e7307cee99	690aee73-19b3-4249-90b3-178fb230d179	MKB-2026-O1-0268	7500	Nakit		2026-12-02	2026-12-02 09:43:41.777959+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-12-02 03:49:46.373459+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
51333d57-6d67-4b0c-aaf8-945be2155ef0	690aee73-19b3-4249-90b3-178fb230d179	MKB-2026-O1-0274	5500	Nakit		2026-12-02	2026-12-02 09:44:32.099152+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-02 09:43:41.777959+00	dca43f71-f24f-42e0-999b-6edd03615e32
35f610a4-ef24-4b3e-9bfe-79b58d6fd931	690aee73-19b3-4249-90b3-178fb230d179	MKB-2026-O1-0276	5500	Nakit		2026-12-02	\N	\N	\N	2026-12-02 09:45:06.21217+00	dca43f71-f24f-42e0-999b-6edd03615e32
beaedcba-92b4-4f5d-985c-42765a01c169	690aee73-19b3-4249-90b3-178fb230d179	MKB-2026-O1-0275	5500	Nakit		2026-12-02	2026-12-02 09:45:14.937913+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-02 09:44:41.50047+00	dca43f71-f24f-42e0-999b-6edd03615e32
05b817cf-a175-48bd-abe7-45c5a510cf90	902205cf-820f-46db-ac33-e3949d352771	MKB-2026-O1-0277	14700	Nakit		2026-12-02	\N	\N	\N	2026-12-02 09:45:54.798213+00	dca43f71-f24f-42e0-999b-6edd03615e32
86708b58-6fa0-4da8-a2e6-7b3db39b8a1a	cf696750-c053-406f-8dcd-bd7e32597a5c	MKB-2026-O1-0278	5880	Nakit		2026-12-02	\N	\N	\N	2026-12-02 09:46:37.275674+00	dca43f71-f24f-42e0-999b-6edd03615e32
8a0b6f62-3e27-4708-9c4a-7c12f5ac77ef	61049825-aeb0-4732-ba42-33068d173c73	MKB-2026-O1-0280	16000	Havale/EFT		2026-12-02	\N	\N	\N	2026-12-02 09:47:28.460622+00	dca43f71-f24f-42e0-999b-6edd03615e32
4b5dc949-7f56-4786-8527-635a54920fe4	59826de4-31c1-4871-b184-15614016d6f8	MKB-2026-O1-0282	18000	Havale/EFT		2026-12-02	\N	\N	\N	2026-12-02 09:48:03.94079+00	dca43f71-f24f-42e0-999b-6edd03615e32
4e2748c6-044b-45b9-a4e0-a2a792331d4c	902205cf-820f-46db-ac33-e3949d352771	MKB-2026-O1-0269	14700	Nakit		2026-12-02	2026-12-02 09:46:03.277189+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-02 04:00:57.496229+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
5bba80c8-7a35-428f-8973-fd65502a248b	cf696750-c053-406f-8dcd-bd7e32597a5c	MKB-2026-O1-0267	5880	Nakit		2026-12-02	2026-12-02 09:46:46.402413+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-02 03:48:36.755787+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
5686df5c-e72a-4bfb-8423-49ab66d488fb	bec92b21-7088-4fc5-8317-0c761e50b122	MKB-2026-O1-0279	19000	Havale/EFT		2026-12-02	\N	\N	\N	2026-12-02 09:47:04.381724+00	dca43f71-f24f-42e0-999b-6edd03615e32
69b87559-2d93-45a1-871f-04a53d7727b9	61049825-aeb0-4732-ba42-33068d173c73	MKB-2026-O1-0281	4000	Havale/EFT		2026-12-02	\N	\N	\N	2026-12-02 09:47:40.357111+00	dca43f71-f24f-42e0-999b-6edd03615e32
1e9a5f9b-180e-48e0-9a46-c2628e6d66be	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0283	2300	Havale/EFT		2026-12-02	\N	\N	\N	2026-12-02 09:48:38.841914+00	dca43f71-f24f-42e0-999b-6edd03615e32
ba6be912-5b26-4cdb-a17d-be6097924685	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0284	5000	Havale/EFT		2026-12-02	\N	\N	\N	2026-12-02 09:49:25.005936+00	dca43f71-f24f-42e0-999b-6edd03615e32
bd18832d-0b58-4afb-8ca6-2ca38904d8eb	c4356507-a24c-4476-8058-028f3be92f62	MKB-2026-O1-0286	19000	Havale/EFT		2026-12-02	\N	\N	\N	2026-12-02 09:50:43.034882+00	dca43f71-f24f-42e0-999b-6edd03615e32
1dbedddf-0ade-4850-83e4-3bc50d066b09	e954bdbb-68cf-4137-8cbf-48db1499b633	MKB-2026-O1-0287	18620	Havale/EFT		2026-12-02	\N	\N	\N	2026-12-02 09:52:58.508984+00	dca43f71-f24f-42e0-999b-6edd03615e32
b9cb0135-c000-48e8-8366-5276fbb8979f	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0285	7700	Havale/EFT		2026-12-02	\N	\N	\N	2026-12-02 09:50:00.377055+00	dca43f71-f24f-42e0-999b-6edd03615e32
e75ecffb-577f-42a9-9b42-5d10a462024d	dd3068d1-bfed-477c-90eb-e9ae96bb2b97	MKB-2026-O1-0288	18620	Kredi kartı	VİNOV	2026-12-02	\N	\N	\N	2026-12-02 10:05:14.093637+00	dca43f71-f24f-42e0-999b-6edd03615e32
b3d5133c-2ed7-4789-9a49-e163733f9ca4	2e89fa15-0cf5-4996-beac-a9440bd2835c	MKB-2026-O1-0289	24950	Kredi kartı	VİNOV	2026-12-02	\N	\N	\N	2026-12-02 10:05:32.53046+00	dca43f71-f24f-42e0-999b-6edd03615e32
b6460db8-012f-4695-ae1f-3d42386e0b17	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0290	15000	Kredi kartı	VİNOV	2026-12-02	\N	\N	\N	2026-12-02 10:05:57.255832+00	dca43f71-f24f-42e0-999b-6edd03615e32
9cef05e8-ab33-4cc3-9f05-3485b671e6ca	64f005d1-2733-493e-ac45-096a92e4ce99	MKB-2026-O2-0283	21000	Havale/EFT		2026-12-02	2026-12-02 10:39:34.668021+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-12-02 10:39:25.547017+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
c2c8483c-84e5-48fd-bff7-71bab1087d64	64f005d1-2733-493e-ac45-096a92e4ce99	MKB-2026-O2-0284	21000	Havale/EFT	şaziye yıldız	2026-12-02	\N	\N	\N	2026-12-02 10:39:34.668021+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
f6592804-7b89-4eae-b9ec-998f9417beaa	8824cfa4-08a1-4663-9c27-1eb06f954ff3	MKB-2026-O2-0285	6000	Havale/EFT		2026-12-02	\N	\N	\N	2026-12-02 10:40:25.544346+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
fe381dd9-2e98-4f6e-b145-9cf44042b16a	6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	MKB-2026-O1-0291	20000	Havale/EFT		2026-12-03	\N	\N	\N	2026-12-03 14:02:57.487552+00	dca43f71-f24f-42e0-999b-6edd03615e32
cdcb5d9c-4b0a-4c90-bac4-7a922b998496	6698786a-e915-4423-a52a-973fc6ff840d	MKB-2026-O2-0286	20000	Havale/EFT		2026-12-03	\N	\N	\N	2026-12-03 14:57:06.464279+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
bf06985d-7fa3-44db-a116-8583775945c7	cce1587f-e4f2-46c7-830b-d96adcd23564	MKB-2026-O1-0292	18620	Havale/EFT		2026-12-03	\N	\N	\N	2026-12-03 15:07:06.820454+00	dca43f71-f24f-42e0-999b-6edd03615e32
f66b2d7a-483c-4dc5-9377-b7570df26bdd	9e6c7b72-866a-4112-aa81-d46c33c924af	MKB-2026-O2-0288	22000	Havale/EFT		2026-12-03	\N	\N	\N	2026-12-03 16:10:51.516303+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
510b932e-40aa-4f34-ac8c-fe0f95fc5bd4	9e6c7b72-866a-4112-aa81-d46c33c924af	MKB-2026-O2-0287	22000	Havale/EFT		2026-12-03	2026-12-03 16:10:58.654362+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-12-03 14:57:23.440907+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
19052430-0aa9-4c74-a9ca-7e7dc35ca7c7	197ae36d-fefc-48eb-a2e3-0d9599186354	MKB-2026-O2-0289	10000	Nakit		2026-12-03	\N	\N	\N	2026-12-03 16:23:02.945862+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
dfed8f94-d1b4-4bc0-8c60-3a3ace7190c2	fda0d310-9183-4c6c-904d-ff5bba6793fc	MKB-2026-O2-0290	6900	Nakit		2026-12-04	\N	\N	\N	2026-12-04 09:25:41.838351+00	8646f30d-0d49-4780-908c-dc019f49e9e3
90303703-65d4-4ce7-9d7b-2b523638f912	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0291	21000	Havale/EFT		2026-11-13	2026-12-04 11:21:12.064494+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-12-04 11:21:02.099651+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
df812ad3-4426-4179-b1cd-5323eb23275b	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0292	21000	Nakit		2026-11-13	2026-12-04 11:21:30.003489+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-12-04 11:21:12.064494+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
f22d10ee-d21b-4408-9eb8-893ed1d3d052	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0293	21000	Havale/EFT		2026-11-13	\N	\N	\N	2026-12-04 11:21:30.003489+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
f5b38a5e-bfd3-4af6-bdea-f4e59506fb55	41344c23-5f72-4ed1-8f56-53770eff4f45	MKB-2026-O1-0293	18620	Kredi kartı	CEBİMPOS	2026-12-04	\N	\N	\N	2026-12-04 11:50:06.381859+00	dca43f71-f24f-42e0-999b-6edd03615e32
85d8a85f-f122-4098-a74b-622b07756605	47578f5f-4362-4af4-b445-92c18c416a5c	MKB-2026-O1-0294	18620	Havale/EFT		2026-12-04	\N	\N	\N	2026-12-04 11:51:02.190787+00	dca43f71-f24f-42e0-999b-6edd03615e32
e2110c7f-0794-4479-9ab0-3b6b4a17349a	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0294	19000	Havale/EFT		2026-12-04	\N	\N	\N	2026-12-04 12:19:21.890829+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
9cfcdd96-567f-4b2f-a10b-5b2a136aaa1a	cf4f02ea-55a2-432a-abd4-7a2f57858300	MKB-2026-O2-0295	2000	Havale/EFT		2026-12-04	\N	\N	\N	2026-12-04 12:19:38.621072+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
ae1e88fa-2a23-4571-889d-c3d8e8d8145f	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	MKB-2026-O2-0296	7000	Nakit		2026-12-04	\N	\N	\N	2026-12-04 15:33:44.118136+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
45d7e8b2-1d8e-411d-9c98-7026c816873e	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	MKB-2026-O2-0297	7000	Nakit		2026-12-04	\N	\N	\N	2026-12-04 15:33:55.262079+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
ccd33074-481c-405a-a55d-54d338f399f4	888bafa8-04ef-4fe1-bd35-1641e3617464	MKB-2026-O2-0298	21000	Havale/EFT	HAMDİ YILMAZ	2026-12-04	\N	\N	\N	2026-12-04 16:12:19.359408+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8304811d-388a-4949-9ae3-6084534d0c38	949be70b-9eb9-433f-a57f-5183e064b10b	MKB-2026-O2-0299	6888	Havale/EFT	MUSTAFA ERDOĞAN	2026-12-04	\N	\N	\N	2026-12-04 17:29:05.10132+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
be9682f3-0a19-4254-a386-57f00bb5843c	d7737ce0-f55d-4136-b8bf-2a3b5179829c	MKB-2026-O1-0295	5880	Havale/EFT	HASAN KARAN	2026-12-04	\N	\N	\N	2026-12-04 18:29:49.608272+00	dca43f71-f24f-42e0-999b-6edd03615e32
6b3bf021-4f0a-4819-af20-986745a679bf	66d0aa41-9500-417d-a687-112f28724706	MKB-2026-O2-0300	21000	Nakit		2026-12-07	\N	\N	\N	2026-12-07 08:52:10.997599+00	8646f30d-0d49-4780-908c-dc019f49e9e3
73ae9170-9452-4545-bc16-469e99f0afe1	c30dad44-5385-47a0-a91f-c2bbea984257	MKB-2026-O2-0301	22500	Havale/EFT		2026-12-07	\N	\N	\N	2026-12-07 10:43:44.99117+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
f830777c-aed5-4214-8b81-1e0761941e53	cbffbb02-9eaa-4147-a228-e48b67c87c3d	MKB-2026-O2-0302	10000	Havale/EFT		2026-12-07	\N	\N	\N	2026-12-07 10:44:08.966942+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
522d7636-2183-4ba2-8e46-19f6f0dbd431	43d820cf-eece-4c4b-9ce7-82e308231cb9	MKB-2026-O2-0303	22500	Havale/EFT		2026-12-07	\N	\N	\N	2026-12-07 10:44:51.120624+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
53cbd6ea-ab27-40f4-a016-841f44a0fa6c	c30dad44-5385-47a0-a91f-c2bbea984257	MKB-2026-O2-0304	11500	Havale/EFT		2026-12-07	\N	\N	\N	2026-12-07 10:46:16.064059+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
ed6698c2-415c-413a-bda8-062f9a4d610b	7f975213-9adf-433d-bf98-abbebf3ce387	MKB-2026-O1-0296	5880	Havale/EFT		2026-12-07	\N	\N	\N	2026-12-07 11:00:17.868065+00	dca43f71-f24f-42e0-999b-6edd03615e32
8b55f4db-4143-4560-aeab-65ddf61eae29	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	MKB-2026-O2-0305	4876	Nakit	isa karadayı	2026-12-09	\N	\N	\N	2026-12-09 07:26:42.661704+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0b91cba3-5675-4269-9f17-eb213b51678e	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	MKB-2026-O2-0306	5124	Nakit	isa karadayı	2026-12-09	2026-12-09 07:28:55.258265+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-12-09 07:27:08.899891+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
9ad9fbc4-67c1-4321-8ad2-955491b16c5f	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	MKB-2026-O2-0307	5124	Nakit		2026-12-09	\N	\N	\N	2026-12-09 11:46:52.362763+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d284f1f3-82da-4c43-8242-a09626e66be5	3145e5b1-e8aa-4a90-8c50-0497d77c5240	MKB-2026-O2-0308	23000	Havale/EFT		2026-12-09	\N	\N	\N	2026-12-09 12:13:22.249953+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
fd843086-23d5-4f16-8cb6-56941dae9f66	3145e5b1-e8aa-4a90-8c50-0497d77c5240	MKB-2026-O2-0309	23000	Havale/EFT		2026-12-09	\N	\N	\N	2026-12-09 12:13:30.726427+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
b5371d98-f903-4247-adb3-d62525c40e6b	7e511a67-c816-48cd-a50e-c14e4fa8251d	MKB-2026-O2-0310	20000	Havale/EFT		2026-12-09	\N	\N	\N	2026-12-09 12:13:54.623045+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
7e5b8d4b-31a4-47eb-92a6-622dfba7cb7a	7e511a67-c816-48cd-a50e-c14e4fa8251d	MKB-2026-O2-0311	23000	Havale/EFT		2026-12-09	\N	\N	\N	2026-12-09 12:14:06.256814+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
0cdfb2f1-6a02-41ea-8848-0d74f6585651	7e511a67-c816-48cd-a50e-c14e4fa8251d	MKB-2026-O2-0312	20000	Havale/EFT		2026-12-09	\N	\N	\N	2026-12-09 12:14:17.188789+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
89015c86-d837-4880-bf22-6abb267214fb	7e511a67-c816-48cd-a50e-c14e4fa8251d	MKB-2026-O2-0313	20000	Havale/EFT		2026-12-09	\N	\N	\N	2026-12-09 12:14:26.897731+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
aec2e121-d134-445c-b4fb-154345fa0c13	7e511a67-c816-48cd-a50e-c14e4fa8251d	MKB-2026-O2-0314	17000	Havale/EFT		2026-12-09	\N	\N	\N	2026-12-09 12:14:38.910817+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
84a85481-7199-479d-8ca7-03dcf98aaf1d	96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	MKB-2026-O1-0297	19487	Havale/EFT		2026-12-09	\N	\N	\N	2026-12-09 12:26:08.46843+00	dca43f71-f24f-42e0-999b-6edd03615e32
faba2e18-107d-4733-bc0a-c47df9b62be2	0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	MKB-2026-O1-0298	4500	Havale/EFT	yusuf başpınar	2026-12-09	\N	\N	\N	2026-12-09 12:27:02.865987+00	dca43f71-f24f-42e0-999b-6edd03615e32
a151cc1a-b4bb-4e9f-83e2-ee3e2648fea9	4a92a110-d074-4159-81f7-52223d721bcf	MKB-2026-O1-0300	17225	Kredi kartı	vinov	2026-12-09	\N	\N	\N	2026-12-09 12:41:10.117696+00	dca43f71-f24f-42e0-999b-6edd03615e32
dd4a5d31-ea0f-456d-aebe-47730b6f3434	c327611a-8bd5-432d-9257-51ec9d20df20	MKB-2026-O1-0299	20500	Havale/EFT	vinov	2026-12-09	2026-12-09 12:41:24.519413+00	dca43f71-f24f-42e0-999b-6edd03615e32	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-12-09 12:40:48.715418+00	dca43f71-f24f-42e0-999b-6edd03615e32
ce6a26e2-395d-4cc6-abf7-aba68f49b7c9	c327611a-8bd5-432d-9257-51ec9d20df20	MKB-2026-O1-0301	20500	Kredi kartı	vinov	2026-12-09	\N	\N	\N	2026-12-09 12:41:24.519413+00	dca43f71-f24f-42e0-999b-6edd03615e32
a952a7f0-eb59-487c-bf51-67993c4e10db	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	MKB-2026-O2-0315	21000	Kredi kartı	vinov	2026-12-09	\N	\N	\N	2026-12-09 12:44:15.24728+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
731824fa-c274-4df6-86ae-345a0b451bfe	8386b698-7fde-4f9b-91e5-f02329fb5b6f	MKB-2026-O1-0302	5880	Kredi kartı		2026-12-09	\N	\N	\N	2026-12-09 16:33:58.700415+00	dca43f71-f24f-42e0-999b-6edd03615e32
6be1bb31-fd85-4f30-8ce2-f1d740d502b0	60614cac-4e0e-4901-9b0c-fc9669fc1367	MKB-2026-O2-0316	21000	Kredi kartı	ZİRAAT POS	2026-12-10	\N	\N	\N	2026-12-10 07:02:07.737366+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
cda559ef-396a-4b50-bbcd-ff63e07b7d8a	7c90052b-1a44-4e33-a39f-8d19eba7ab76	MKB-2026-O1-0304	15000	Nakit		2026-12-10	\N	\N	\N	2026-12-10 11:04:20.206752+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
975c8c17-e9d4-4000-89b2-9b7b2a162e06	60614cac-4e0e-4901-9b0c-fc9669fc1367	MKB-2026-O2-0317	21000	Kredi kartı	ziraat	2026-12-11	\N	\N	\N	2026-12-11 15:18:58.447174+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
bfff7839-7692-47cd-b2f3-97a9ddce3f1c	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	MKB-2026-O2-0318	6888	Kredi kartı	vinov	2026-12-11	\N	\N	\N	2026-12-11 15:43:53.895614+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
86cf6047-fbb3-4157-87f9-6b49274d7589	53436d14-e337-463e-af78-280914b287f5	MKB-2026-O2-0319	21000	Kredi kartı	vinov	2026-12-11	\N	\N	\N	2026-12-11 15:44:20.734284+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d6a05561-cdf0-4192-adb0-33b94802b3f8	6f17f66d-e63e-48d8-97ef-5ff88fa376f5	MKB-2026-O2-0321	22500	Kredi kartı	ziraat	2026-12-11	\N	\N	\N	2026-12-11 15:48:22.73412+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
9453d9b2-683a-453d-ab29-96cf416a7447	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	MKB-2026-O2-0322	8	Kredi kartı		2026-12-11	\N	\N	\N	2026-12-11 15:52:53.021421+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
53535c59-0de9-44a2-8737-64989a15e6d2	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	MKB-2026-O2-0320	13784	Kredi kartı		2026-12-11	2026-12-11 15:48:53.921769+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Kullanıcı tahsilatı sildi	2026-12-11 15:47:22.710013+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
520f9837-5cfd-458a-921b-13574d17bd9e	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	MKB-2026-O2-0323	6888	Kredi kartı		2026-12-11	\N	\N	\N	2026-12-11 15:53:44.289934+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
dbe3820c-f04f-4b38-8047-4405b10a1cee	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	MKB-2026-O2-0324	6888	Kredi kartı		2026-12-11	\N	\N	\N	2026-12-11 15:53:51.83342+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
fd3cff92-87f1-45a0-a289-3bd2f46efe3c	003a81d5-bd31-4912-9da9-ab566a1e9719	MKB-2026-O2-0325	10480	Kredi kartı		2026-12-11	\N	\N	\N	2026-12-11 16:21:47.727392+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
9f34fdf4-abd5-4c74-8c32-c1524e7c416e	003a81d5-bd31-4912-9da9-ab566a1e9719	MKB-2026-O2-0326	23000	Kredi kartı		2026-12-11	\N	\N	\N	2026-12-11 16:21:54.972185+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8a2bc7db-6f16-4d8b-ae80-9555d5e7bf43	003a81d5-bd31-4912-9da9-ab566a1e9719	MKB-2026-O2-0327	10480	Kredi kartı		2026-12-11	\N	\N	\N	2026-12-11 16:22:05.27089+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
aabc9753-c5ea-472b-826b-fb5d8b714809	003a81d5-bd31-4912-9da9-ab566a1e9719	MKB-2026-O2-0328	10480	Kredi kartı		2026-12-11	\N	\N	\N	2026-12-11 16:22:12.518304+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
6c3a2248-3465-4bcf-8357-84a4f1709d5a	003a81d5-bd31-4912-9da9-ab566a1e9719	MKB-2026-O2-0329	10480	Nakit		2026-12-11	2026-12-11 16:22:33.163643+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	Tahsilat duzeltildi; yeni makbuz olusturuldu	2026-12-11 16:22:23.883555+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
6c5e90af-836f-449d-9c90-e63944bd7005	003a81d5-bd31-4912-9da9-ab566a1e9719	MKB-2026-O2-0330	10480	Kredi kartı		2026-12-11	\N	\N	\N	2026-12-11 16:22:33.163643+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
1f7d812c-df1e-4815-8ee0-858b283b06b2	003a81d5-bd31-4912-9da9-ab566a1e9719	MKB-2026-O2-0331	10480	Kredi kartı		2026-12-11	\N	\N	\N	2026-12-11 16:22:41.120273+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
832c1075-fda0-4644-b0b7-a999738b4466	003a81d5-bd31-4912-9da9-ab566a1e9719	MKB-2026-O2-0332	10480	Kredi kartı		2026-12-11	\N	\N	\N	2026-12-11 16:24:23.472671+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
7c697d6c-f6b8-4351-a8dd-54ef4d7bafb3	003a81d5-bd31-4912-9da9-ab566a1e9719	MKB-2026-O2-0333	10480	Kredi kartı		2026-12-11	\N	\N	\N	2026-12-11 16:24:35.216984+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
d07083c6-5613-4480-b440-adb33306ffb9	003a81d5-bd31-4912-9da9-ab566a1e9719	MKB-2026-O2-0334	9640	Nakit		2026-12-11	\N	\N	\N	2026-12-11 16:25:09.544195+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
883fee49-bba6-4bd6-b83e-c5e096f1771f	773edc34-7fce-4eb2-bb67-9ebba94798ea	MKB-2026-O1-0305	14000	Havale/EFT		2026-12-11	\N	\N	\N	2026-12-11 16:57:14.680668+00	dca43f71-f24f-42e0-999b-6edd03615e32
60e8e0b0-6c4c-4078-985e-45f85a9911fa	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0306	7300	Havale/EFT		2026-12-11	\N	\N	\N	2026-12-11 16:57:43.600767+00	dca43f71-f24f-42e0-999b-6edd03615e32
a6536ab3-fbe2-43a0-84a9-651358d54a30	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0307	15000	Nakit	2700	2026-12-11	2026-12-11 16:58:15.752754+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-11 16:57:51.686269+00	dca43f71-f24f-42e0-999b-6edd03615e32
18e8be53-ab82-41e2-961b-795518a34722	289e3911-43be-49ad-b121-42f85b8d52ca	MKB-2026-O1-0308	2700	Nakit		2026-12-11	\N	\N	\N	2026-12-11 16:58:51.032338+00	dca43f71-f24f-42e0-999b-6edd03615e32
75606357-30a2-475d-a39a-b8a94259795a	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	MKB-2026-O1-0309	5880	Kredi kartı	DÜZELTME	2026-12-11	\N	\N	\N	2026-12-11 17:05:17.47916+00	dca43f71-f24f-42e0-999b-6edd03615e32
403fc07d-b860-4a6f-ac83-84a2b666e1ef	8c7745ba-9550-4e88-8cc9-b6416c7aaf51	MKB-2026-O1-0303	5880	Nakit		2026-12-10	2026-12-11 17:05:29.257926+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-10 11:01:13.649853+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75
50d45203-ca20-4d33-958f-b1b25d80c4b2	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0310	1000	Nakit		2026-12-12	2026-12-12 17:05:26.050032+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-12 17:05:12.997177+00	dca43f71-f24f-42e0-999b-6edd03615e32
e5e4ea4c-9308-4fd9-83fa-2de97a117832	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0311	1000	Nakit		2026-12-12	2026-12-12 17:10:16.284031+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-12 17:10:05.887975+00	dca43f71-f24f-42e0-999b-6edd03615e32
9af036eb-31d9-42c8-8227-852917b50e78	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0312	1000	Nakit		2026-12-12	2026-12-12 17:10:52.554776+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-12 17:10:40.141391+00	dca43f71-f24f-42e0-999b-6edd03615e32
55015533-5290-4d57-acc0-5b074319fe96	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0313	1000	Nakit		2026-12-12	2026-12-12 17:11:41.217416+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-12 17:11:07.65675+00	dca43f71-f24f-42e0-999b-6edd03615e32
13fae9c0-662f-4c94-877f-0e042ece324a	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0315	20000	Nakit		2026-12-12	2026-12-12 17:17:36.473726+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-12 17:17:25.033908+00	dca43f71-f24f-42e0-999b-6edd03615e32
49cab5ba-09d4-4606-8048-b3ec83d9883a	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0314	1000	Nakit		2026-12-12	2026-12-12 17:17:40.531309+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-12 17:17:12.837325+00	dca43f71-f24f-42e0-999b-6edd03615e32
455012e2-aad4-4e3a-ab45-4cae9c16ed08	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0317	15000	Nakit		2026-12-12	2026-12-12 17:23:58.967294+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-12 17:23:44.482308+00	dca43f71-f24f-42e0-999b-6edd03615e32
51651d7c-5d7f-4e82-9a41-27125810d0a8	2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	MKB-2026-O1-0316	1000	Nakit		2026-12-12	2026-12-12 17:24:03.198554+00	dca43f71-f24f-42e0-999b-6edd03615e32	Kullanıcı tahsilatı sildi	2026-12-12 17:23:33.16635+00	dca43f71-f24f-42e0-999b-6edd03615e32
\.


--
-- Data for Name: profiles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.profiles (id, full_name, role, active, created_at, updated_at, school_id) FROM stdin;
dca43f71-f24f-42e0-999b-6edd03615e32	admin@zambak.com	admin	t	2026-09-04 15:15:46.377246+00	2026-09-04 15:17:56.077621+00	1
b7bb53c0-339a-4177-a18b-22cc69c9cf75	personel@zambak.com	personel	t	2026-09-04 15:16:30.341849+00	2026-09-04 15:17:56.077621+00	1
cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	admin@isabet.com	admin	t	2026-09-04 15:16:05.970301+00	2026-09-04 15:17:56.077621+00	2
8646f30d-0d49-4780-908c-dc019f49e9e3	personel@isabet.com	personel	t	2026-09-04 15:16:49.250521+00	2026-09-04 15:17:56.077621+00	2
\.


--
-- Data for Name: receipt_counters; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.receipt_counters (year, school_id, last_no) FROM stdin;
2026	2	334
2026	1	317
\.


--
-- Data for Name: receipt_counters_backup; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.receipt_counters_backup (year, last_no) FROM stdin;
\.


--
-- Data for Name: schools; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.schools (id, name) FROM stdin;
1	Beyaz Zambak
2	Ümraniye İsabet
\.


--
-- Data for Name: settings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.settings (key, value, updated_at, updated_by) FROM stdin;
\.


--
-- Data for Name: students; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.students (id, name, mother_name, mother_phone, father_name, father_phone, total_fee, stationery_fee, start_month, archived_at, created_at, updated_at, created_by, updated_by, school_id, version) FROM stdin;
833fd3bc-5969-487b-bab2-1083d85a635e	MEHMET SELİM ÖZDEMİR					210000	23000	8	2026-09-05 14:48:37.906+00	2026-09-04 17:37:26.949546+00	2026-09-05 14:48:37.704865+00	\N	\N	2	1
6634b65e-1e0e-4dfb-a5a2-bf872e04619b	Enes Tekeli	Ferhan	05326203982	İbrahim	05324173982	20000	250000	9	2026-09-04 15:54:30.784+00	2026-09-04 15:53:13.608159+00	2026-09-04 15:54:31.858329+00	\N	\N	2	0
11464874-f02c-49e7-83a1-d32b9d1d6c48	KEREM ÇETİNHAN					210000	23000	8	2026-09-05 14:48:55.415+00	2026-09-04 17:37:55.989897+00	2026-09-05 14:48:55.218813+00	\N	\N	2	1
e46c5b83-eb14-4515-91c0-5d18e054a0b3	Enes	ferhan	05324173982	İbrahim	05324179666	20000	25000	9	2026-09-04 17:30:45.078+00	2026-09-04 16:57:37.908934+00	2026-09-04 17:30:46.171416+00	\N	\N	2	0
5b80a4aa-0051-4eb7-810f-90454a0d3f93	İPEK ÖZYÜREK					210000	23000	8	2026-09-05 14:49:06.508+00	2026-09-04 17:37:33.301468+00	2026-09-05 14:49:06.309016+00	\N	\N	2	1
c5386f4e-6c75-482e-9a05-9499092c0731	İLKE LİYA ADIGÜZEL					210000	23000	8	2026-09-05 14:49:14.947+00	2026-09-04 17:38:09.892425+00	2026-09-05 14:49:14.748471+00	\N	\N	2	1
0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	FEYZA BERA EFE					165000	23000	8	2026-09-05 14:49:24.705+00	2026-09-04 17:37:48.56268+00	2026-09-05 14:49:24.50472+00	\N	\N	2	1
892d355c-8e96-48a6-a07b-41ae8d8d8991	AMİNE ZEHRA ATMACA					68880	16100	8	2026-09-05 14:51:51.343+00	2026-09-04 17:37:49.790796+00	2026-09-05 14:51:51.146057+00	\N	\N	2	1
9baa20c6-4f65-49d3-9e46-8f19d6334329	ADEN KORK					188640	23000	8	2026-09-30 10:40:52.600919+00	2026-09-04 17:37:43.104755+00	2026-09-30 10:40:52.600919+00	\N	8646f30d-0d49-4780-908c-dc019f49e9e3	2	1
4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	ALİ ASLAN ÇELİK					210000	23000	8	2026-09-30 10:49:24.797952+00	2026-09-04 17:37:34.427894+00	2026-09-30 10:49:24.797952+00	\N	8646f30d-0d49-4780-908c-dc019f49e9e3	2	1
0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	TALHA ENES YILMAZ					68880	16100	8	\N	2026-09-04 17:37:29.736721+00	2026-11-25 15:29:43.970837+00	\N	\N	2	32
888bafa8-04ef-4fe1-bd35-1641e3617464	ZEYNEP YILMAZ					210000	23000	8	\N	2026-09-04 17:38:02.076872+00	2026-12-04 16:12:19.359408+00	\N	\N	2	4
bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	SELİM TALHA ÖZMEN					210000	23000	8	2026-10-12 08:01:06.156114+00	2026-09-04 17:37:59.73002+00	2026-10-12 08:01:06.156114+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	7
7e35cbb5-286d-474d-b178-c5dcb0aaa690	FATMA EFNAN KİZİROĞLU					225000	23000	8	2026-09-05 14:49:31.217+00	2026-09-04 17:38:04.532039+00	2026-09-05 14:49:31.002559+00	\N	\N	2	1
7fdf808b-82aa-4449-97de-bb0a35ea4bfe	ELİF BÜŞRA DURAK					200000	23000	8	2026-09-05 14:49:40.7+00	2026-09-04 17:37:58.589711+00	2026-09-05 14:49:40.501863+00	\N	\N	2	1
60614cac-4e0e-4901-9b0c-fc9669fc1367	YAHYA BURAK ALÇİÇEK					210000	23000	8	\N	2026-09-04 17:38:03.310762+00	2026-12-11 15:18:58.447174+00	\N	\N	2	5
66d0aa41-9500-417d-a687-112f28724706	ALİ HAMZA GÜNEY					210000	23000	8	\N	2026-09-04 17:37:22.144267+00	2026-12-07 08:52:10.997599+00	\N	\N	2	5
6f17f66d-e63e-48d8-97ef-5ff88fa376f5	FATMA EFNAN KİZİROĞLU					225000	23000	8	\N	2026-09-04 17:37:41.383562+00	2026-12-11 15:48:22.73412+00	\N	\N	2	7
5adf38c8-7552-4578-b228-7a2e07b03c3e	FARUK TUNA KAVAK					104800	23000	8	2026-09-05 14:49:49.844+00	2026-09-04 17:37:23.260741+00	2026-09-05 14:49:49.641656+00	\N	\N	2	1
b5968ce5-f397-4d8b-b17b-74cdee83d837	DİLA DEĞİŞİCİ					200000	23000	8	2026-09-05 14:50:26.922+00	2026-09-04 17:37:54.398068+00	2026-09-05 14:50:26.728915+00	\N	\N	2	1
22b5edc3-541d-4dbe-abe9-c1610045307a	DEFNE MELEK KOCA					200000	23000	8	2026-09-05 14:50:33.112+00	2026-09-04 17:37:53.376078+00	2026-09-05 14:50:32.915177+00	\N	\N	2	1
ab10bbdd-890e-44c0-abfe-86f9534c46bf	FEYZA BERA EFE					165000	23000	8	\N	2026-09-04 17:37:24.486769+00	2026-11-19 09:05:18.234338+00	\N	\N	2	7
c68b7ea1-24d2-430a-8f12-f5fce33a36fc	MEHMET SELİM ÖZDEMİR					210000	23000	8	2026-10-12 08:00:47.732153+00	2026-09-04 17:37:50.806446+00	2026-10-12 08:19:17.490584+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	7
c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	ÖMER YILDIZ					68880	16100	8	\N	2026-09-04 17:37:28.179396+00	2026-11-20 13:53:17.42609+00	\N	\N	2	9
d11e2247-fdc4-493c-910f-b526aeaf09b5	AYŞE REYHAN GENÇ					200000	23000	8	2026-09-05 14:51:07.213+00	2026-09-04 17:37:44.162209+00	2026-09-05 14:51:07.022392+00	\N	\N	2	1
139186b1-c3cf-447e-bd3f-da13bb385d24	AYŞE MİHRA GENÇ					160000	23000	8	2026-09-05 14:51:14.431+00	2026-09-04 17:37:42.520562+00	2026-09-05 14:51:14.225436+00	\N	\N	2	1
39abbb00-9c1f-47f2-acfd-b503ad5485e0	AYŞE FERİHA İNCE					68880	16100	8	2026-09-05 14:51:20.444+00	2026-09-04 17:37:50.094567+00	2026-09-05 14:51:20.243594+00	\N	\N	2	1
64f005d1-2733-493e-ac45-096a92e4ce99	ARYA YILDIZ					210000	23000	8	\N	2026-09-04 17:37:44.170742+00	2026-12-02 10:39:34.668021+00	\N	\N	2	10
abb1a416-0c28-4a8e-a9af-b17c031d3629	İLKE LİYA ADIGÜZEL					210000	23000	8	2026-09-30 10:51:47.131306+00	2026-09-04 17:37:46.874948+00	2026-09-30 10:51:47.131306+00	\N	8646f30d-0d49-4780-908c-dc019f49e9e3	2	1
fda0d310-9183-4c6c-904d-ff5bba6793fc	MEHMET ALİ USLUER					68880	16100	8	\N	2026-09-04 17:37:36.678767+00	2026-12-04 09:25:41.838351+00	\N	\N	2	32
3e07bf2e-3802-4f8a-83ce-bc022c18da32	URAS HAMZA YILDIZ					210000	23000	8	\N	2026-09-04 17:38:00.950463+00	2026-11-20 13:54:13.044814+00	\N	\N	2	8
9e6c7b72-866a-4112-aa81-d46c33c924af	AYLA UYUMAZ					220000	23000	8	\N	2026-09-04 17:38:07.909117+00	2026-12-03 16:10:58.654362+00	\N	\N	2	7
546dcb16-c912-4af7-8a16-1538e66f5ec4	SÜLEYMAN FEHMİ BALCI					65440	16100	8	\N	2026-09-04 17:38:00.957182+00	2026-12-13 12:12:47.317237+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	46
7e511a67-c816-48cd-a50e-c14e4fa8251d	BEREN SADEK					200000	23000	8	\N	2026-09-04 17:38:08.947964+00	2026-12-09 12:14:54.276043+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	24
003a81d5-bd31-4912-9da9-ab566a1e9719	FARUK TUNA KAVAK					104800	23000	8	\N	2026-09-04 17:37:47.436212+00	2026-12-11 16:25:20.647405+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	26
88d33a87-485c-4478-8baf-36d36cd2eba5	AHMET TUNA ALKAN					97900	23000	8	2026-09-04 17:43:39.738+00	2026-09-04 17:37:48.970755+00	2026-09-04 17:43:40.772065+00	\N	\N	2	0
94e211f8-a3de-4212-9a5b-28c49efa70ee	ALİ ASLAN ÇELİK					210000	23000	8	2026-09-04 17:43:47.788+00	2026-09-04 17:37:57.466199+00	2026-09-04 17:43:48.826753+00	\N	\N	2	0
4d796185-e24d-49df-8542-ae0dd4b5be3d	ALİ BARAN ÇUBUKÇU					230000	23000	8	2026-09-04 17:43:54.695+00	2026-09-04 17:38:08.846641+00	2026-09-04 17:43:55.677995+00	\N	\N	2	0
077249db-e348-4116-98b2-95f106ca5714	ALİ HAMZA GÜNEY					210000	23000	8	2026-09-05 14:41:30.092+00	2026-09-04 17:37:46.303561+00	2026-09-05 14:41:31.216613+00	\N	\N	2	1
b3f1dc6f-f85a-45d8-bd2b-8750276118e0	ÖMER YILDIZ					68880	16100	8	2026-09-05 14:48:12.81+00	2026-09-04 17:37:51.844207+00	2026-09-05 14:48:12.600808+00	\N	\N	2	1
f353d66c-ff94-4c4a-a24b-d2dd50eeb165	TUNAHAN ÜNAL					68880	16100	8	2026-09-04 17:41:09.62+00	2026-09-04 17:38:02.084787+00	2026-09-04 17:41:10.608244+00	\N	\N	2	0
904e4741-f119-43d7-af69-fb660cbef2da	ÖMER SEFA ŞENGÜL					190000	23000	8	2026-09-05 14:48:21.822+00	2026-09-04 17:37:57.502136+00	2026-09-05 14:48:21.604135+00	\N	\N	2	1
49ff4553-e25d-415d-8dd9-4543f8fba045	AHMET EYMEN ARSLAN					200000	23000	8	2026-09-04 17:43:24.781+00	2026-09-04 17:37:47.946129+00	2026-09-04 17:43:25.748485+00	\N	\N	2	0
0497efd0-0b65-43dd-b1f4-68adc74f0e0b	SÜLEYMAN FEHMİ BALCI					68880	16100	8	2026-09-04 17:41:23.037+00	2026-09-04 17:37:37.805542+00	2026-09-04 17:41:24.015756+00	\N	\N	2	0
8603d6ee-0683-47bf-8d9f-227c38914369	ZEYNEP AKÇA ŞİMŞEK					210000	23000	8	2026-09-04 17:40:22.873+00	2026-09-04 17:37:54.085887+00	2026-09-04 17:40:32.731162+00	\N	\N	2	0
d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	YAHYA BURAK ALÇİÇEK					210000	23000	8	2026-09-04 17:40:31.023+00	2026-09-04 17:37:40.17716+00	2026-09-04 17:40:31.988897+00	\N	\N	2	0
ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	ARYA YILDIZ					210000	23000	8	2026-09-04 17:40:56.664+00	2026-09-04 17:37:19.794907+00	2026-09-04 17:40:57.63948+00	\N	\N	2	0
dd3068d1-bfed-477c-90eb-e9ae96bb2b97	ALİ TUNA YILDIRIM					186200	20500	9	\N	2026-09-05 15:28:42.658365+00	2026-12-02 10:05:14.093637+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	29
9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	MEHMET ALİ USLUER					68880	16100	8	2026-09-05 14:48:46.324+00	2026-09-04 17:37:59.732719+00	2026-09-05 14:48:46.12676+00	\N	\N	2	1
f3d10499-2d4e-46f7-9861-8ef76f9c2c04	aaaaa					200000	0	9	2026-09-05 14:48:59.686+00	2026-09-05 14:48:54.007763+00	2026-09-05 14:49:00.871542+00	\N	\N	1	10
ddab46bf-4161-466a-9798-bf18ba05eabb	DURMUŞ ASAF GÖKTÜRK					225000	23000	8	2026-09-05 14:50:17.103+00	2026-09-04 17:37:55.195149+00	2026-09-05 14:50:16.895719+00	\N	\N	2	1
4a92a110-d074-4159-81f7-52223d721bcf	MURAT CAN YAVUZ					206700	0	6	\N	2026-10-12 09:05:26.112412+00	2026-12-09 12:41:10.117696+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	20
c327611a-8bd5-432d-9257-51ec9d20df20	AHSEN UÇARKUŞ					225500	0	8	\N	2026-10-12 09:09:26.193339+00	2026-12-09 12:41:24.519413+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	18
7c90052b-1a44-4e33-a39f-8d19eba7ab76	FATİH SELİM BİLİCAN					150000	20500	8	\N	2026-10-01 14:59:16.102212+00	2026-12-10 11:04:20.206752+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	33
babf0588-52fd-477d-8aab-9b82d08f29f4	ZÜMRA ARSLAN					190000	20500	8	2026-09-05 15:47:02.47+00	2026-09-05 15:28:42.658365+00	2026-10-03 15:18:44.414741+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	14
9d7d79be-1083-4370-b139-df51584d53b9	FARUK HİLMİ GÖKBUNAR					52920	14350	9	\N	2026-09-15 15:07:24.355182+00	2026-09-15 15:16:23.84933+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	56
cf4f02ea-55a2-432a-abd4-7a2f57858300	MAHİR EFE GENÇ					202500	23000	8	\N	2026-11-13 11:08:37.667763+00	2026-12-04 12:20:07.937777+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	104
f9757803-cf60-4b40-9251-eae885b4c80f	KARAN ALİ BARUT					200000	23000	9	\N	2026-09-04 17:38:03.313026+00	2026-11-12 14:47:22.522122+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	24
d7737ce0-f55d-4136-b8bf-2a3b5179829c	ECRİN LİNA KARAN					58800	14350	8	\N	2026-09-05 15:28:42.658365+00	2026-12-04 18:29:49.608272+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	21
922db9a0-e7c9-45c9-99c9-d8d260b35463	SARE KARAKAŞ					68880	16100	8	2026-10-07 12:17:00.618944+00	2026-09-04 17:37:58.598616+00	2026-10-07 12:17:14.758998+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	92
b23aa57f-6e7c-40d7-a44c-fb6682790b13	ELİF ECE YOLERİ					206700	0	7	2026-11-13 09:44:33.467565+00	2026-10-06 14:11:16.00792+00	2026-11-13 09:44:33.467565+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	110
eedb292f-fafc-443d-9206-ba5ff1fb9600	TUNAHAN ÜNAL					68880	16100	8	\N	2026-09-04 17:37:39.034825+00	2026-11-25 15:05:35.778861+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	128
dac4f41f-19a2-46da-aa62-4cb267bf420d	MUSTAFA KARIMI	SHIRN GUL KARIMI	05530877723	SAADETTİN ALAN	05315948604	112375	18000	10	\N	2026-11-26 11:13:32.790572+00	2026-12-02 10:33:13.598757+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75	dca43f71-f24f-42e0-999b-6edd03615e32	1	20
acffe226-c8c6-4479-8995-805625673b97	DEFNE CİHAN					180000	23000	8	\N	2026-09-04 17:38:10.995771+00	2026-11-20 13:55:20.747651+00	\N	\N	2	4
68a6deac-ab1a-4ef4-931d-2a4f058ec3af	EMİNE SENA GENÇTÜRK					58800	14300	9	\N	2026-09-05 16:08:55.18036+00	2026-11-26 11:28:11.6844+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	50
41344c23-5f72-4ed1-8f56-53770eff4f45	ZEYNEP KOÇKAN					186200	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-12-04 11:50:06.381859+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	16
357f9e5e-181f-4b06-95db-252eb581ae04	AYŞE MİHRA GENÇ					160000	23000	8	\N	2026-09-04 17:38:05.68241+00	2026-11-18 19:59:57.551286+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	75
8be32c92-92cd-487e-9075-e7190b0c15ef	OSMAN FEZA KAYA					210000	23000	8	\N	2026-09-04 17:38:13.267578+00	2026-11-19 08:44:36.185465+00	\N	\N	2	5
902205cf-820f-46db-ac33-e3949d352771	DEFNE ÇORAK					147000	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-12-02 09:46:03.277189+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	18
bec92b21-7088-4fc5-8317-0c761e50b122	YUSUF ERDEM ÖZTÜRK					171000	20500	9	\N	2026-10-07 09:39:47.203674+00	2026-12-02 09:47:04.381724+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	15
c4356507-a24c-4476-8058-028f3be92f62	ZÜMRA ARSLAN					190000	20500	8	\N	2026-09-05 15:48:10.575134+00	2026-12-02 09:50:43.034882+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	54
6de624ee-13ce-4017-9974-d10eeddbe0c9	AYŞE FERİDE ÇİMENDAĞ					158000	23000	8	\N	2026-09-04 17:37:45.186539+00	2026-11-08 21:27:55.258601+00	\N	\N	2	13
eca14bfd-cfda-455d-9b2d-d663a18bc4ff	ALİHAN KARADAYI					68880	16100	8	\N	2026-09-04 17:38:06.794449+00	2026-12-09 11:47:04.087079+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	70
6ae70b79-e4a0-42c0-a92d-e27fec4ecc5e	GÖKTUĞ ALP IŞIK					200000	20500	8	\N	2026-09-16 11:09:33.867246+00	2026-12-03 14:04:39.555558+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75	dca43f71-f24f-42e0-999b-6edd03615e32	1	47
197ae36d-fefc-48eb-a2e3-0d9599186354	ALPARSLAN MAHİR BOZ	ŞEYMA BOZ	05418590057	HARUN BOZ	05382422717	205000	23000	8	\N	2026-09-30 10:38:45.486785+00	2026-12-03 16:23:02.945862+00	8646f30d-0d49-4780-908c-dc019f49e9e3	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	83
96a43f71-3c0b-45d8-a9ae-4b1e897b40cd	ELİF ECE YOLERİ					206700	0	7	\N	2026-11-13 09:48:36.400369+00	2026-12-09 12:26:08.46843+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	140
7f975213-9adf-433d-bf98-abbebf3ce387	ÖMER HATTAB BAL					58800	14350	8	\N	2026-09-16 11:04:35.806486+00	2026-12-07 11:00:17.868065+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75	dca43f71-f24f-42e0-999b-6edd03615e32	1	45
f7124766-a3c0-4cb4-9832-52cd0dd4f661	YUSUF KENAN İLHAN					186200	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-11-25 14:33:46.869203+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	15
61049825-aeb0-4732-ba42-33068d173c73	ENSAR ÖZEN					160000	20500	8	\N	2026-09-16 11:01:29.041352+00	2026-12-02 09:47:40.357111+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75	b7bb53c0-339a-4177-a18b-22cc69c9cf75	1	28
8824cfa4-08a1-4663-9c27-1eb06f954ff3	SARE KARAKAŞ					62880	16100	9	\N	2026-10-07 12:22:31.392765+00	2026-12-02 10:40:25.544346+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	\N	2	15
c737ac9f-9b0e-4d94-9120-cd782dbe6840	SARE KARAKAŞ					68880	16100	8	2026-09-05 14:48:02.372+00	2026-09-04 17:38:21.330451+00	2026-09-05 14:48:02.156026+00	\N	\N	2	1
3145e5b1-e8aa-4a90-8c50-0497d77c5240	ALİ BARAN ÇUBUKÇU					230000	23000	8	\N	2026-09-04 17:37:45.184214+00	2026-12-09 12:13:30.726427+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	20
f3250343-500b-413d-946e-db5b57846127	aaaaa					200000	0	9	2026-09-05 14:49:05.008+00	2026-09-05 14:48:52.913468+00	2026-09-05 14:49:06.163429+00	\N	\N	1	19
ac4eee62-80f4-44eb-be84-5ab0866bb9d9	MERYEM BEDİA TUNCER					68880	16100	8	\N	2026-09-04 17:38:15.589046+00	2026-12-10 14:12:34.503951+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	34
b0f5b645-a7aa-491f-a5d2-8747f62d16a6	AMİNE ZEHRA ATMACA					68880	16100	9	\N	2026-09-04 17:37:25.718852+00	2026-12-11 15:43:53.895614+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	17
949be70b-9eb9-433f-a57f-5183e064b10b	AYŞE FERİHA İNCE					68880	16100	8	\N	2026-09-04 17:38:13.263751+00	2026-12-04 17:29:31.81632+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	60
43d820cf-eece-4c4b-9ce7-82e308231cb9	EMİR KEREM GÖREN	EMİNE		HALİM		225000	23000	8	\N	2026-09-30 10:50:19.407277+00	2026-12-07 10:44:51.120624+00	8646f30d-0d49-4780-908c-dc019f49e9e3	\N	2	19
c30dad44-5385-47a0-a91f-c2bbea984257	DURMUŞ ASAF GÖKTÜRK					225000	23000	8	\N	2026-09-04 17:37:32.180405+00	2026-12-07 10:46:16.064059+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	42
a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	DEFNE MELEK KOCA					200000	23000	8	\N	2026-09-04 17:38:16.737422+00	2026-11-19 09:05:29.251316+00	\N	\N	2	6
950fb397-6018-4373-9f43-6c028e8323a8	MAHİR EFE GENÇ					165000	23000	8	2026-11-13 11:07:56.451136+00	2026-09-30 10:46:32.312536+00	2026-11-13 11:07:56.451136+00	8646f30d-0d49-4780-908c-dc019f49e9e3	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	174
b03bceea-2579-43a0-9c08-3a92a6a464b4	AHMET EYMEN ARSLAN					200000	23000	8	2026-10-08 06:36:33.405872+00	2026-09-04 17:38:10.996364+00	2026-10-08 06:36:33.405872+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	48
9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	İPEK ÖZYÜREK					210000	23000	8	\N	2026-09-04 17:37:56.239932+00	2026-10-15 08:47:43.289088+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	64
690aee73-19b3-4249-90b3-178fb230d179	HATİCE RAVZA ARTAR					142500	20500	8	\N	2026-09-16 10:53:59.813198+00	2026-12-02 09:45:23.917926+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75	dca43f71-f24f-42e0-999b-6edd03615e32	1	162
6698786a-e915-4423-a52a-973fc6ff840d	AHMET EYMEN ARSLAN					160000	23000	10	\N	2026-10-08 06:38:09.036248+00	2026-12-03 14:57:06.464279+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	\N	2	12
55f118bb-377c-4f03-b63a-ec93d93165fd	FARUK HİLMİ GÖKBUNAR					58800	14350	8	2026-09-15 15:06:43.982131+00	2026-09-05 15:28:42.658365+00	2026-09-15 15:06:43.982131+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	24
3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	GÜLDEHAN KUL					68880	16100	8	\N	2026-09-04 17:38:12.11763+00	2026-12-04 15:34:33.829728+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	67
3b7b7040-8851-4651-9b39-bb41f8af71de	ÖMER SEFA ŞENGÜL					190000	23000	8	\N	2026-09-04 17:38:20.196726+00	2026-11-09 13:44:25.533227+00	\N	\N	2	4
9feeb810-5248-4e9d-9d2d-a5fc0a434b53	ALİHAN GÖK					186200	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-10-20 09:49:54.209097+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	15
92160e35-cd9c-4dee-baef-5ab728f035bf	MURAT CAN YAVUZ					186200	20500	8	2026-10-12 09:04:17.917737+00	2026-09-05 15:28:42.658365+00	2026-10-12 09:04:44.693876+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	28
53436d14-e337-463e-af78-280914b287f5	MAYSA SÖNMEZ					210000	23000	8	\N	2026-09-04 17:38:14.463741+00	2026-12-11 15:44:20.734284+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	21
95c88255-2948-452e-8b8f-1133c8d7d156	YİĞİT EFE MIHÇİN					150000	20500	8	\N	2026-09-16 11:05:38.272742+00	2026-09-19 11:54:43.949878+00	b7bb53c0-339a-4177-a18b-22cc69c9cf75	b7bb53c0-339a-4177-a18b-22cc69c9cf75	1	28
dcd36606-a3b5-4594-a400-29c42e93355a	SELİM TALHA ÖZMEN					210000	23000	9	\N	2026-10-12 08:01:38.017028+00	2026-11-12 14:47:50.877837+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	\N	2	15
7568dfe1-b7fa-417a-8211-8c875cf61d95	AMİNE ZEYNEP CESUR					84980	0	9	\N	2026-09-30 10:55:26.964948+00	2026-11-12 14:48:22.408466+00	8646f30d-0d49-4780-908c-dc019f49e9e3	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	28
8c7745ba-9550-4e88-8cc9-b6416c7aaf51	ALİ KEMAL ÜNSAL					58800	14350	8	\N	2026-09-05 15:28:42.658365+00	2026-12-11 17:05:29.257926+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	34
147b4b68-2e01-4ad0-a3f3-b8ef00db7247	HASAN TUNA SAÇIKARA					58800	14350	8	\N	2026-09-05 15:28:42.658365+00	2026-09-05 15:41:56.248624+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	23
e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	EDİZ GÜNDÜZ					195000	23000	8	\N	2026-09-04 17:38:04.534199+00	2026-10-30 07:40:47.987503+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	47
c5f962a2-a19e-4c3e-9cdb-34ade7a83fe4	enes	ferhan		ibrahim		210000	23000	9	2026-09-08 07:34:12.154+00	2026-09-08 07:34:00.930477+00	2026-09-08 07:34:12.142471+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	\N	2	12
d94575ea-bb76-4d22-aedd-947b0bdc2ee0	DİLA DEĞİŞİCİ					200000	23000	8	\N	2026-09-04 17:38:17.845859+00	2026-11-18 17:15:58.763165+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	25
20ab2728-e05c-4561-b9ce-3787fc436b5d	FERİHA UYSAL			SELMAN		68880	16100	8	\N	2026-09-30 10:51:26.971464+00	2026-10-01 13:38:55.374359+00	8646f30d-0d49-4780-908c-dc019f49e9e3	\N	2	14
87c4c0c7-c177-4185-853d-c50eb808b8a2	ZEYNEP AKÇA ŞİMŞEK					210000	23000	8	\N	2026-09-04 17:37:30.946345+00	2026-11-04 13:52:32.762075+00	\N	\N	2	39
de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	AYŞE FERİDE ÇİMENDAĞ					158000	23000	8	2026-09-05 14:51:38.851+00	2026-09-04 17:37:21.01022+00	2026-09-05 14:51:38.648633+00	\N	\N	2	1
96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	KEREM ÇETİNHAN					210000	23000	8	\N	2026-09-04 17:38:19.076214+00	2026-12-09 12:44:15.24728+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	39
16f83d50-1deb-4f6a-b995-31d14cafcf20	EREN ASAF AKYOL					210000	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-11-12 11:15:54.70182+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	15
8386b698-7fde-4f9b-91e5-f02329fb5b6f	SÜLEYMAN TUNA ÇOBANOĞLU					58800	14350	8	\N	2026-09-05 14:41:00.656432+00	2026-12-09 16:33:58.700415+00	\N	\N	1	29
77054410-bff0-4d0c-af21-dab690de16b4	AYŞE GÜLDEREN KARAER					58800	14350	8	\N	2026-09-05 15:28:42.658365+00	2026-11-25 12:23:34.012998+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	36
1a349b89-d1d3-49e5-9abe-4df1bb4e84a6	aaaaa					120000	0	9	2026-09-04 17:39:37.812+00	2026-09-04 17:39:09.468453+00	2026-09-04 17:39:38.771565+00	\N	\N	2	0
4e6e62aa-2a80-404e-b569-03a44e186fea	aaaaa					120000	0	9	2026-09-04 17:39:44.371+00	2026-09-04 17:39:11.396729+00	2026-09-04 17:39:45.329504+00	\N	\N	2	0
b47d41a7-0b9c-438b-a0be-b998b121cb72	AMİNE ALYA ERDOĞAN					186200	20500	8	2026-09-16 10:51:37.446113+00	2026-09-05 14:40:55.532813+00	2026-09-16 10:51:37.446113+00	\N	b7bb53c0-339a-4177-a18b-22cc69c9cf75	1	24
9c434588-21de-41af-9407-9f4633482805	TALHA ENES YILMAZ					68880	16100	8	2026-09-04 17:41:16.604+00	2026-09-04 17:37:52.960786+00	2026-09-04 17:41:17.576185+00	\N	\N	2	0
8cf4a0a4-035c-4431-815d-0d361ac3cd92	ADEN KORK					188640	23000	8	2026-09-04 17:43:08.194+00	2026-09-04 17:37:18.537945+00	2026-09-04 17:43:09.429635+00	\N	\N	2	0
f40f64fe-7e03-4b60-b97e-7ed2493d5051	MAHMUT KEREM ÇOPUR					186200	20500	8	2026-09-16 11:19:18.905754+00	2026-09-05 14:40:59.53054+00	2026-09-16 11:19:18.905754+00	\N	b7bb53c0-339a-4177-a18b-22cc69c9cf75	1	24
e081d721-9a20-4ca4-835a-f4cce87d0c02	ALİHAN YÜCEER					133000	20500	8	\N	2026-09-05 14:40:54.345488+00	2026-10-07 09:15:15.350105+00	\N	\N	1	70
bde922ac-a850-452b-b665-13806341773b	FATİH YAHYA KAYMAZ					186200	20500	8	\N	2026-09-05 14:40:58.39538+00	2026-11-19 09:57:08.010881+00	\N	\N	1	34
4ff328f0-d7c0-4e05-86a4-e693291f4441	AYŞE SARE BUĞUR					97900	23000	8	2026-09-05 14:50:52.344+00	2026-09-04 17:38:14.468095+00	2026-09-05 14:50:52.241851+00	\N	\N	2	1
78a7918a-99b8-4960-bff0-90077d5d9bd7	AMİNE SERRA BOZTEPE					176400	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-12-02 09:38:30.539478+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	22
bd2df2d1-7478-4eb0-b194-93fbb69f7c9a	MEHMET SELİM ÖZDEMİR					210000	23000	8	\N	2026-10-12 08:23:06.938629+00	2026-11-19 14:26:03.967983+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	40
cf696750-c053-406f-8dcd-bd7e32597a5c	GÜLDEREN AÇIKGÖZ					58800	14350	8	\N	2026-09-05 14:41:03.107003+00	2026-12-02 09:46:46.402413+00	\N	\N	1	30
59826de4-31c1-4871-b184-15614016d6f8	AYŞE SALİM					180000	20500	8	\N	2026-09-05 14:40:57.379116+00	2026-12-02 09:48:03.94079+00	\N	\N	1	27
cce1587f-e4f2-46c7-830b-d96adcd23564	ASUDE ZEYNEP KÖSE					186200	20500	8	\N	2026-09-05 14:40:56.460387+00	2026-12-03 15:07:06.820454+00	\N	dca43f71-f24f-42e0-999b-6edd03615e32	1	45
47578f5f-4362-4af4-b445-92c18c416a5c	LEYLA ERTEN					186200	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-12-04 11:51:02.190787+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	53
5e2d8a32-c689-45dd-96ac-9a69c388ef46	SELİM YAVUZ BÜYÜKBAYRAM					160000	20500	8	\N	2026-09-05 14:41:04.239287+00	2026-11-06 14:03:20.857311+00	\N	\N	1	36
e85e7f7f-1def-4285-8988-fbf8bf7f5146	AHMET TUNA ALKAN					96000	23000	5	\N	2026-09-04 17:38:12.129348+00	2026-10-30 08:32:04.923818+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	17
718b8915-9a42-49ac-a144-31f204d587e6	AYAZ TAŞKIRAN					186200	20500	8	\N	2026-09-05 14:41:01.894907+00	2026-11-07 11:32:51.403577+00	\N	dca43f71-f24f-42e0-999b-6edd03615e32	1	93
b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	AHMET HİLMİ AKÇA					68880	16100	8	\N	2026-09-04 17:38:05.660287+00	2026-12-11 15:53:51.83342+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	67
6ce6682d-c330-47fc-a025-20a8a224e578	aaaa					120000	0	9	2026-09-05 14:43:56.605+00	2026-09-05 14:43:50.954581+00	2026-09-05 14:43:57.735609+00	\N	\N	1	10
44bc66ea-43a9-4d4b-8384-109afdd6bc77	MERYEM BEDİA TUNCER					68880	16100	8	2026-09-05 14:48:28.258+00	2026-09-04 17:37:52.240349+00	2026-09-05 14:48:28.043363+00	\N	\N	2	1
6f55d900-4c0a-4c87-b24e-2025b25ac257	RAMAZAN EYMEN AKSU					180000	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-11-25 14:57:21.652471+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	18
773edc34-7fce-4eb2-bb67-9ebba94798ea	HÜMANUR FAZLIOĞLU					140000	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-12-11 16:57:14.680668+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	16
cbffbb02-9eaa-4147-a228-e48b67c87c3d	AYŞE SARE BUĞUR					97900	23000	8	\N	2026-09-04 17:37:51.121603+00	2026-12-07 10:44:08.966942+00	\N	\N	2	39
3e631836-51c5-4de7-97bd-364a3a12224a	ELİF ECE YOLERİ					186200	20500	8	2026-10-06 14:10:59.423521+00	2026-09-05 15:28:42.658365+00	2026-10-06 14:10:59.423521+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	48
51cdc8ac-4d2d-4f70-80cf-58ed49e56eec	FATİH SELİM BİLİCAN					160000	20500	8	2026-10-01 14:58:55.877817+00	2026-09-05 15:28:42.658365+00	2026-10-01 14:58:55.877817+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	60
11b85357-3ae9-434f-99f0-b1dbb10655f3	SELİMHAN ÖZPINAR					58800	14350	8	\N	2026-09-05 15:28:42.658365+00	2026-09-05 15:28:42.658365+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	11
ea0b2527-174f-43ec-a15a-de07d37a88ff	NEHİR İPEK YONCA					150000	20500	8	2026-09-16 11:20:50.471984+00	2026-09-05 15:28:42.658365+00	2026-09-16 11:20:50.471984+00	dca43f71-f24f-42e0-999b-6edd03615e32	b7bb53c0-339a-4177-a18b-22cc69c9cf75	1	12
59765618-dba6-41d7-837e-03d8f5786570	AHMET SELİM ÜNAL					58800	14350	8	\N	2026-09-05 15:28:42.658365+00	2026-11-25 14:57:40.851404+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	16
e3f8765c-bfc3-4662-bcee-ce20512d1cb8	FERİHA ZEYNEP DEMİRAĞ					58800	14350	8	\N	2026-09-05 15:28:42.658365+00	2026-11-30 08:28:37.548927+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	17
e954bdbb-68cf-4137-8cbf-48db1499b633	DEFNE ÇAKMAK					186200	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-12-02 09:52:58.508984+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	52
727ef462-56bf-4891-8706-4b1820e46600	AHSEN UÇARKUŞ					205000	20500	8	2026-10-12 09:08:19.326669+00	2026-09-05 15:28:42.658365+00	2026-10-12 09:08:42.905073+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	18
656c3637-a7ca-4377-aac5-791f7f3187f6	EVA SAYIN					1	0	5	2026-11-12 14:39:44.26456+00	2026-09-05 15:28:42.658365+00	2026-11-12 14:39:44.26456+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	39
2d9ba7dc-f54c-4769-b698-578ba1b485df	MASAL DUA TAŞKIRAN					186200	20500	8	2026-09-16 11:19:30.128178+00	2026-09-05 15:28:42.658365+00	2026-09-16 11:19:30.128178+00	dca43f71-f24f-42e0-999b-6edd03615e32	b7bb53c0-339a-4177-a18b-22cc69c9cf75	1	12
0e29a922-e989-4b76-922d-fe68fe139d52	EMİNE SENA GENÇTÜRK					58800	14350	8	2026-09-05 16:07:30.47+00	2026-09-05 15:28:42.658365+00	2026-09-24 12:55:31.463457+00	dca43f71-f24f-42e0-999b-6edd03615e32	\N	1	14
2e89fa15-0cf5-4996-beac-a9440bd2835c	MEHMET SELMAN CANEL					167500	0	9	\N	2026-09-05 15:28:42.658365+00	2026-12-02 10:05:32.53046+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	57
2f6f0e4f-46a6-4de2-b964-ebf18d6f7fb5	AHMET EMİN OKAN					150000	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-12-12 17:24:03.198554+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	94
289e3911-43be-49ad-b121-42f85b8d52ca	KEREM YEDEKÇİ					150000	20500	8	\N	2026-09-05 15:28:42.658365+00	2026-12-11 16:58:51.032338+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	184
0406a4a0-b0b6-4b5f-aad6-98ab5069cd1c	SELİMHAN BAŞPINAR					40500	14350	9	\N	2026-09-05 15:28:42.658365+00	2026-12-09 12:27:02.865987+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	113
7a5e4817-975f-486c-8ef7-682154e664c9	BERİL SARE ŞİMŞEK					190000	23000	8	\N	2026-09-04 17:38:09.906553+00	2026-09-15 11:05:22.002101+00	\N	\N	2	12
e5430362-1cd4-47e0-b72a-9da1ee357fb0	YUSUF ERDEM ÖZTÜRK					190000	20500	8	2026-10-07 09:39:22.750573+00	2026-09-05 15:28:42.658365+00	2026-10-07 09:40:05.973028+00	dca43f71-f24f-42e0-999b-6edd03615e32	dca43f71-f24f-42e0-999b-6edd03615e32	1	14
c98275ac-5c79-424b-a79b-d5e1d6eca1e2	AYŞE REYHAN GENÇ					200000	23000	8	\N	2026-09-04 17:38:07.233933+00	2026-10-15 08:05:07.909849+00	\N	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1	2	36
51d06f92-b878-41b8-91fb-6e645c42aae9	ELİF BÜŞRA DURAK					200000	23000	8	\N	2026-09-04 17:37:35.465931+00	2026-09-05 15:33:09.829245+00	\N	\N	2	12
\.


--
-- Name: schools_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.schools_id_seq', 1, false);


--
-- Name: requests requests_pkey; Type: CONSTRAINT; Schema: app_private; Owner: -
--

ALTER TABLE ONLY app_private.requests
    ADD CONSTRAINT requests_pkey PRIMARY KEY (id);


--
-- Name: sync_revision sync_revision_pkey; Type: CONSTRAINT; Schema: app_private; Owner: -
--

ALTER TABLE ONLY app_private.sync_revision
    ADD CONSTRAINT sync_revision_pkey PRIMARY KEY (id);


--
-- Name: app_control app_control_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_control
    ADD CONSTRAINT app_control_pkey PRIMARY KEY (id);


--
-- Name: day_closures day_closures_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.day_closures
    ADD CONSTRAINT day_closures_pkey PRIMARY KEY (school_id, day);


--
-- Name: installments installments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.installments
    ADD CONSTRAINT installments_pkey PRIMARY KEY (id);


--
-- Name: payment_lines payment_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_lines
    ADD CONSTRAINT payment_lines_pkey PRIMARY KEY (id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- Name: payments payments_receipt_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_receipt_no_key UNIQUE (receipt_no);


--
-- Name: profiles profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_pkey PRIMARY KEY (id);


--
-- Name: receipt_counters receipt_counters_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receipt_counters
    ADD CONSTRAINT receipt_counters_pkey PRIMARY KEY (year, school_id);


--
-- Name: schools schools_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schools
    ADD CONSTRAINT schools_pkey PRIMARY KEY (id);


--
-- Name: settings settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settings
    ADD CONSTRAINT settings_pkey PRIMARY KEY (key);


--
-- Name: students students_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_pkey PRIMARY KEY (id);


--
-- Name: idx_installments_due; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_installments_due ON public.installments USING btree (due_year, month_index);


--
-- Name: idx_installments_student; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_installments_student ON public.installments USING btree (student_id);


--
-- Name: idx_lines_installment; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lines_installment ON public.payment_lines USING btree (installment_id);


--
-- Name: idx_lines_payment; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lines_payment ON public.payment_lines USING btree (payment_id);


--
-- Name: idx_payments_paid_on; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payments_paid_on ON public.payments USING btree (paid_on);


--
-- Name: idx_payments_student; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_payments_student ON public.payments USING btree (student_id);


--
-- Name: idx_students_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_students_active ON public.students USING btree (archived_at) WHERE (archived_at IS NULL);


--
-- Name: idx_students_school; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_students_school ON public.students USING btree (school_id);


--
-- Name: payments trg_guard_payment_day; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_guard_payment_day BEFORE INSERT OR DELETE OR UPDATE ON public.payments FOR EACH ROW EXECUTE FUNCTION app_private.guard_payment_day();


--
-- Name: payment_lines trg_guard_payment_line_day; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_guard_payment_line_day BEFORE INSERT OR DELETE OR UPDATE ON public.payment_lines FOR EACH ROW EXECUTE FUNCTION app_private.guard_payment_line_day();


--
-- Name: installments trg_installments_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_installments_touch BEFORE UPDATE ON public.installments FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: profiles trg_profiles_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_profiles_touch BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: students trg_student_school; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_student_school BEFORE INSERT ON public.students FOR EACH ROW EXECUTE FUNCTION public.set_student_school();


--
-- Name: installments trg_student_version; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_student_version AFTER INSERT OR DELETE OR UPDATE ON public.installments FOR EACH ROW EXECUTE FUNCTION app_private.bump_student();


--
-- Name: payments trg_student_version; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_student_version AFTER INSERT OR DELETE OR UPDATE ON public.payments FOR EACH ROW EXECUTE FUNCTION app_private.bump_student();


--
-- Name: students trg_students_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_students_touch BEFORE UPDATE ON public.students FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: app_control trg_sync_revision; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sync_revision AFTER INSERT OR DELETE OR UPDATE ON public.app_control FOR EACH STATEMENT EXECUTE FUNCTION app_private.bump_revision();


--
-- Name: day_closures trg_sync_revision; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sync_revision AFTER INSERT OR DELETE OR UPDATE ON public.day_closures FOR EACH STATEMENT EXECUTE FUNCTION app_private.bump_revision();


--
-- Name: installments trg_sync_revision; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sync_revision AFTER INSERT OR DELETE OR UPDATE ON public.installments FOR EACH STATEMENT EXECUTE FUNCTION app_private.bump_revision();


--
-- Name: payment_lines trg_sync_revision; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sync_revision AFTER INSERT OR DELETE OR UPDATE ON public.payment_lines FOR EACH STATEMENT EXECUTE FUNCTION app_private.bump_revision();


--
-- Name: payments trg_sync_revision; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sync_revision AFTER INSERT OR DELETE OR UPDATE ON public.payments FOR EACH STATEMENT EXECUTE FUNCTION app_private.bump_revision();


--
-- Name: profiles trg_sync_revision; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sync_revision AFTER INSERT OR DELETE OR UPDATE ON public.profiles FOR EACH STATEMENT EXECUTE FUNCTION app_private.bump_revision();


--
-- Name: settings trg_sync_revision; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sync_revision AFTER INSERT OR DELETE OR UPDATE ON public.settings FOR EACH STATEMENT EXECUTE FUNCTION app_private.bump_revision();


--
-- Name: students trg_sync_revision; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sync_revision AFTER INSERT OR DELETE OR UPDATE ON public.students FOR EACH STATEMENT EXECUTE FUNCTION app_private.bump_revision();


--
-- Name: students trg_version_student; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_version_student BEFORE UPDATE ON public.students FOR EACH ROW EXECUTE FUNCTION app_private.version_student();


--
-- Name: app_control app_control_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_control
    ADD CONSTRAINT app_control_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id);


--
-- Name: day_closures day_closures_closed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.day_closures
    ADD CONSTRAINT day_closures_closed_by_fkey FOREIGN KEY (closed_by) REFERENCES auth.users(id);


--
-- Name: day_closures day_closures_reopened_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.day_closures
    ADD CONSTRAINT day_closures_reopened_by_fkey FOREIGN KEY (reopened_by) REFERENCES auth.users(id);


--
-- Name: day_closures day_closures_school_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.day_closures
    ADD CONSTRAINT day_closures_school_id_fkey FOREIGN KEY (school_id) REFERENCES public.schools(id);


--
-- Name: installments installments_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.installments
    ADD CONSTRAINT installments_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON DELETE CASCADE;


--
-- Name: payment_lines payment_lines_installment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_lines
    ADD CONSTRAINT payment_lines_installment_id_fkey FOREIGN KEY (installment_id) REFERENCES public.installments(id) ON DELETE RESTRICT;


--
-- Name: payment_lines payment_lines_payment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_lines
    ADD CONSTRAINT payment_lines_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES public.payments(id) ON DELETE CASCADE;


--
-- Name: payments payments_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);


--
-- Name: payments payments_student_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id) ON DELETE RESTRICT;


--
-- Name: payments payments_voided_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_voided_by_fkey FOREIGN KEY (voided_by) REFERENCES auth.users(id);


--
-- Name: profiles profiles_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: profiles profiles_school_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_school_id_fkey FOREIGN KEY (school_id) REFERENCES public.schools(id);


--
-- Name: receipt_counters receipt_counters_school_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receipt_counters
    ADD CONSTRAINT receipt_counters_school_id_fkey FOREIGN KEY (school_id) REFERENCES public.schools(id);


--
-- Name: settings settings_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settings
    ADD CONSTRAINT settings_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id);


--
-- Name: students students_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);


--
-- Name: students students_school_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_school_id_fkey FOREIGN KEY (school_id) REFERENCES public.schools(id);


--
-- Name: students students_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id);


--
-- Name: requests; Type: ROW SECURITY; Schema: app_private; Owner: -
--

ALTER TABLE app_private.requests ENABLE ROW LEVEL SECURITY;

--
-- Name: sync_revision; Type: ROW SECURITY; Schema: app_private; Owner: -
--

ALTER TABLE app_private.sync_revision ENABLE ROW LEVEL SECURITY;

--
-- Name: app_control; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.app_control ENABLE ROW LEVEL SECURITY;

--
-- Name: app_control app_control_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY app_control_admin_write ON public.app_control FOR UPDATE TO authenticated USING (( SELECT public.is_admin() AS is_admin)) WITH CHECK (((db_enabled = false) AND (( SELECT public.current_role_name() AS current_role_name) = 'admin'::text)));


--
-- Name: app_control app_control_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY app_control_read ON public.app_control FOR SELECT TO authenticated USING (true);


--
-- Name: day_closures; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.day_closures ENABLE ROW LEVEL SECURITY;

--
-- Name: day_closures day_closures_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY day_closures_read ON public.day_closures FOR SELECT TO authenticated USING ((( SELECT public.can_use() AS can_use) AND (school_id = ( SELECT public.current_school_id() AS current_school_id))));


--
-- Name: installments; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.installments ENABLE ROW LEVEL SECURITY;

--
-- Name: installments installments_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY installments_admin_write ON public.installments TO authenticated USING ((public.is_admin() AND (EXISTS ( SELECT 1
   FROM public.students s
  WHERE ((s.id = installments.student_id) AND (s.school_id = public.current_school_id())))))) WITH CHECK ((public.is_admin() AND (EXISTS ( SELECT 1
   FROM public.students s
  WHERE ((s.id = installments.student_id) AND (s.school_id = public.current_school_id()))))));


--
-- Name: installments installments_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY installments_read ON public.installments FOR SELECT TO authenticated USING ((public.can_use() AND (EXISTS ( SELECT 1
   FROM public.students s
  WHERE ((s.id = installments.student_id) AND (s.school_id = public.current_school_id()))))));


--
-- Name: payment_lines; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.payment_lines ENABLE ROW LEVEL SECURITY;

--
-- Name: payment_lines payment_lines_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY payment_lines_read ON public.payment_lines FOR SELECT TO authenticated USING ((public.can_use() AND (EXISTS ( SELECT 1
   FROM (public.payments p
     JOIN public.students s ON ((s.id = p.student_id)))
  WHERE ((p.id = payment_lines.payment_id) AND (s.school_id = public.current_school_id()))))));


--
-- Name: payments; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;

--
-- Name: payments payments_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY payments_read ON public.payments FOR SELECT TO authenticated USING ((public.can_use() AND (EXISTS ( SELECT 1
   FROM public.students s
  WHERE ((s.id = payments.student_id) AND (s.school_id = public.current_school_id()))))));


--
-- Name: profiles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

--
-- Name: profiles profiles_admin_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY profiles_admin_read ON public.profiles FOR SELECT TO authenticated USING ((( SELECT public.is_admin() AS is_admin) AND (school_id = ( SELECT public.current_school_id() AS current_school_id))));


--
-- Name: profiles profiles_self_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY profiles_self_read ON public.profiles FOR SELECT TO authenticated USING ((id = auth.uid()));


--
-- Name: receipt_counters; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.receipt_counters ENABLE ROW LEVEL SECURITY;

--
-- Name: receipt_counters_backup; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.receipt_counters_backup ENABLE ROW LEVEL SECURITY;

--
-- Name: schools; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.schools ENABLE ROW LEVEL SECURITY;

--
-- Name: schools schools_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY schools_read ON public.schools FOR SELECT TO authenticated USING (true);


--
-- Name: settings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;

--
-- Name: settings settings_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY settings_admin_write ON public.settings TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());


--
-- Name: settings settings_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY settings_read ON public.settings FOR SELECT TO authenticated USING (public.can_use());


--
-- Name: students; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;

--
-- Name: students students_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY students_admin_write ON public.students TO authenticated USING ((( SELECT public.is_admin() AS is_admin) AND (school_id = ( SELECT public.current_school_id() AS current_school_id)))) WITH CHECK ((( SELECT public.is_admin() AS is_admin) AND (school_id = ( SELECT public.current_school_id() AS current_school_id))));


--
-- Name: students students_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY students_read ON public.students FOR SELECT TO authenticated USING ((( SELECT public.can_use() AS can_use) AND (school_id = ( SELECT public.current_school_id() AS current_school_id))));


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA public TO postgres;
GRANT USAGE ON SCHEMA public TO anon;
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT USAGE ON SCHEMA public TO service_role;


--
-- Name: FUNCTION assert_payment_day_open(p_school smallint, p_day date); Type: ACL; Schema: app_private; Owner: -
--

REVOKE ALL ON FUNCTION app_private.assert_payment_day_open(p_school smallint, p_day date) FROM PUBLIC;


--
-- Name: FUNCTION bump_revision(); Type: ACL; Schema: app_private; Owner: -
--

REVOKE ALL ON FUNCTION app_private.bump_revision() FROM PUBLIC;


--
-- Name: FUNCTION bump_student(); Type: ACL; Schema: app_private; Owner: -
--

REVOKE ALL ON FUNCTION app_private.bump_student() FROM PUBLIC;


--
-- Name: FUNCTION guard_payment_day(); Type: ACL; Schema: app_private; Owner: -
--

REVOKE ALL ON FUNCTION app_private.guard_payment_day() FROM PUBLIC;


--
-- Name: FUNCTION guard_payment_line_day(); Type: ACL; Schema: app_private; Owner: -
--

REVOKE ALL ON FUNCTION app_private.guard_payment_line_day() FROM PUBLIC;


--
-- Name: FUNCTION lock_payment_day(p_school smallint, p_day date); Type: ACL; Schema: app_private; Owner: -
--

REVOKE ALL ON FUNCTION app_private.lock_payment_day(p_school smallint, p_day date) FROM PUBLIC;


--
-- Name: FUNCTION version_student(); Type: ACL; Schema: app_private; Owner: -
--

REVOKE ALL ON FUNCTION app_private.version_student() FROM PUBLIC;


--
-- Name: FUNCTION app_enabled(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.app_enabled() FROM PUBLIC;
GRANT ALL ON FUNCTION public.app_enabled() TO authenticated;


--
-- Name: FUNCTION archive_student(p_student_id uuid); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.archive_student(p_student_id uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.archive_student(p_student_id uuid) TO authenticated;


--
-- Name: FUNCTION can_use(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.can_use() FROM PUBLIC;
GRANT ALL ON FUNCTION public.can_use() TO authenticated;


--
-- Name: FUNCTION correct_payment(p_payment_id uuid, p_expected_version bigint, p_payload jsonb); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.correct_payment(p_payment_id uuid, p_expected_version bigint, p_payload jsonb) FROM PUBLIC;
GRANT ALL ON FUNCTION public.correct_payment(p_payment_id uuid, p_expected_version bigint, p_payload jsonb) TO authenticated;


--
-- Name: FUNCTION current_role_name(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.current_role_name() FROM PUBLIC;
GRANT ALL ON FUNCTION public.current_role_name() TO authenticated;


--
-- Name: FUNCTION current_school_id(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.current_school_id() FROM PUBLIC;
GRANT ALL ON FUNCTION public.current_school_id() TO authenticated;


--
-- Name: FUNCTION handle_new_user(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.handle_new_user() FROM PUBLIC;


--
-- Name: FUNCTION import_students(p_request_id uuid, p_students jsonb); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.import_students(p_request_id uuid, p_students jsonb) FROM PUBLIC;
GRANT ALL ON FUNCTION public.import_students(p_request_id uuid, p_students jsonb) TO authenticated;


--
-- Name: FUNCTION is_admin(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.is_admin() FROM PUBLIC;
GRANT ALL ON FUNCTION public.is_admin() TO authenticated;


--
-- Name: FUNCTION next_receipt_number(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.next_receipt_number() FROM PUBLIC;


--
-- Name: FUNCTION record_payment(p_student_id uuid, p_method text, p_note text, p_lines jsonb, p_rebalance jsonb, p_paid_on date); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.record_payment(p_student_id uuid, p_method text, p_note text, p_lines jsonb, p_rebalance jsonb, p_paid_on date) FROM PUBLIC;


--
-- Name: FUNCTION record_payment_once(p_request_id uuid, p_payload jsonb); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.record_payment_once(p_request_id uuid, p_payload jsonb) FROM PUBLIC;
GRANT ALL ON FUNCTION public.record_payment_once(p_request_id uuid, p_payload jsonb) TO authenticated;


--
-- Name: FUNCTION rls_auto_enable(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.rls_auto_enable() FROM PUBLIC;


--
-- Name: FUNCTION save_student_graph(p_student jsonb, p_installments jsonb, p_expected_version bigint); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.save_student_graph(p_student jsonb, p_installments jsonb, p_expected_version bigint) FROM PUBLIC;
GRANT ALL ON FUNCTION public.save_student_graph(p_student jsonb, p_installments jsonb, p_expected_version bigint) TO authenticated;


--
-- Name: FUNCTION set_day_closed(p_day date, p_closed boolean, p_expected_version bigint); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.set_day_closed(p_day date, p_closed boolean, p_expected_version bigint) FROM PUBLIC;
GRANT ALL ON FUNCTION public.set_day_closed(p_day date, p_closed boolean, p_expected_version bigint) TO authenticated;


--
-- Name: FUNCTION set_student_school(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.set_student_school() FROM PUBLIC;


--
-- Name: FUNCTION sync_state(p_revision text, p_data boolean); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.sync_state(p_revision text, p_data boolean) FROM PUBLIC;
GRANT ALL ON FUNCTION public.sync_state(p_revision text, p_data boolean) TO authenticated;


--
-- Name: FUNCTION sync_version(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.sync_version() FROM PUBLIC;
GRANT ALL ON FUNCTION public.sync_version() TO authenticated;


--
-- Name: FUNCTION touch_updated_at(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.touch_updated_at() FROM PUBLIC;


--
-- Name: FUNCTION validate_student_plan(p_id uuid); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.validate_student_plan(p_id uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.validate_student_plan(p_id uuid) TO authenticated;


--
-- Name: FUNCTION void_payment(p_payment_id uuid, p_reason text); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.void_payment(p_payment_id uuid, p_reason text) FROM PUBLIC;
GRANT ALL ON FUNCTION public.void_payment(p_payment_id uuid, p_reason text) TO authenticated;


--
-- Name: TABLE app_control; Type: ACL; Schema: public; Owner: -
--

GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.app_control TO service_role;
GRANT SELECT ON TABLE public.app_control TO authenticated;


--
-- Name: COLUMN app_control.db_enabled; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(db_enabled) ON TABLE public.app_control TO authenticated;


--
-- Name: TABLE day_closures; Type: ACL; Schema: public; Owner: -
--

GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.day_closures TO service_role;
GRANT SELECT ON TABLE public.day_closures TO authenticated;


--
-- Name: TABLE installments; Type: ACL; Schema: public; Owner: -
--

GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.installments TO service_role;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.installments TO authenticated;


--
-- Name: TABLE payment_lines; Type: ACL; Schema: public; Owner: -
--

GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.payment_lines TO service_role;
GRANT SELECT ON TABLE public.payment_lines TO authenticated;


--
-- Name: TABLE payments; Type: ACL; Schema: public; Owner: -
--

GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.payments TO service_role;
GRANT SELECT ON TABLE public.payments TO authenticated;


--
-- Name: TABLE installment_state; Type: ACL; Schema: public; Owner: -
--

GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.installment_state TO service_role;
GRANT SELECT ON TABLE public.installment_state TO authenticated;


--
-- Name: TABLE profiles; Type: ACL; Schema: public; Owner: -
--

GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.profiles TO service_role;
GRANT SELECT ON TABLE public.profiles TO authenticated;


--
-- Name: TABLE receipt_counters; Type: ACL; Schema: public; Owner: -
--

GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.receipt_counters TO authenticated;
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.receipt_counters TO service_role;


--
-- Name: TABLE receipt_counters_backup; Type: ACL; Schema: public; Owner: -
--

GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.receipt_counters_backup TO authenticated;
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.receipt_counters_backup TO service_role;


--
-- Name: TABLE schools; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.schools TO authenticated;
GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.schools TO service_role;


--
-- Name: TABLE settings; Type: ACL; Schema: public; Owner: -
--

GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.settings TO service_role;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.settings TO authenticated;


--
-- Name: TABLE students; Type: ACL; Schema: public; Owner: -
--

GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE public.students TO service_role;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.students TO authenticated;


--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: public; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON SEQUENCES TO postgres;


--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: public; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON SEQUENCES TO postgres;
ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON SEQUENCES TO anon;
ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON SEQUENCES TO authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON SEQUENCES TO service_role;


--
-- Name: DEFAULT PRIVILEGES FOR FUNCTIONS; Type: DEFAULT ACL; Schema: public; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON FUNCTIONS TO postgres;


--
-- Name: DEFAULT PRIVILEGES FOR FUNCTIONS; Type: DEFAULT ACL; Schema: public; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON FUNCTIONS TO postgres;
ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON FUNCTIONS TO anon;
ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON FUNCTIONS TO authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON FUNCTIONS TO service_role;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON TABLES TO postgres;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLES TO anon;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLES TO authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLES TO service_role;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON TABLES TO postgres;
ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON TABLES TO anon;
ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON TABLES TO authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE supabase_admin IN SCHEMA public GRANT ALL ON TABLES TO service_role;


--
-- PostgreSQL database dump complete
--

\unrestrict imRUd6bm8sO3d8eTkSHp5uHdZmxnSP1ZgO0eYv6q602EvNnSYL4IJlqfgacXZgf

