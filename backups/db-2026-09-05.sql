--
-- PostgreSQL database dump
--

\restrict pMe2wYdNer3X6190g0tPmZdBw1dDGeUrz7D3P9yejy9Nmz6RzFhggRCTv8MA9wF

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.11 (Ubuntu 17.11-1.pgdg24.04+2)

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
DROP FUNCTION IF EXISTS public.can_use();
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
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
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
\.


--
-- Data for Name: sync_revision; Type: TABLE DATA; Schema: app_private; Owner: -
--

COPY app_private.sync_revision (id, version) FROM stdin;
1	4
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
c1037da0-08f9-4b19-8e25-8ad4dcdb2726	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	10	2026	6888	tuition		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
c8932a80-779a-4f2d-91d4-4975be3c041e	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	11	2026	6888	tuition		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
e9a87425-6e9b-485e-91f4-ba67459b9c45	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	0	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
1d655849-529b-499e-ba02-ff172496bb23	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	1	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
6c1fa4c2-0360-471c-9b4e-68e4fb3273f7	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	2	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
b8b19c2f-2859-4aa9-b485-d5a26532f4a2	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	3	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
19020577-8325-4618-a15e-f6a9473dda35	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	4	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
2af9a2b0-fe74-484e-b0dc-198c9182a6ba	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	5	2027	6888	tuition		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
4dd32ba4-9340-4db5-9b0c-3e77bb5d9a8b	eedb292f-fafc-443d-9206-ba5ff1fb9600	8	2026	6888	tuition		2026-09-04 17:37:39.44046+00	2026-09-04 17:40:27.502473+00
cf11464c-a7ce-4be7-aba5-f12b10980b5f	eedb292f-fafc-443d-9206-ba5ff1fb9600	9	2026	6888	tuition		2026-09-04 17:37:39.44046+00	2026-09-04 17:40:27.502473+00
56651e7e-83a6-4f76-bac9-de5d69df2be0	eedb292f-fafc-443d-9206-ba5ff1fb9600	10	2026	6888	tuition		2026-09-04 17:37:39.44046+00	2026-09-04 17:40:27.502473+00
79b22da7-1330-4c8b-8715-c3c1070665bc	eedb292f-fafc-443d-9206-ba5ff1fb9600	11	2026	6888	tuition		2026-09-04 17:37:39.44046+00	2026-09-04 17:40:27.502473+00
3689ef21-09fa-4a51-a19d-29c81834233b	eedb292f-fafc-443d-9206-ba5ff1fb9600	0	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-09-04 17:40:27.502473+00
e8cc116e-1658-4d21-ba77-145f0d462354	eedb292f-fafc-443d-9206-ba5ff1fb9600	1	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-09-04 17:40:27.502473+00
1a33285e-0c27-4668-9e48-aeac3ed6c4d0	eedb292f-fafc-443d-9206-ba5ff1fb9600	2	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-09-04 17:40:27.502473+00
5656e4f4-08e5-447e-9ced-bcc143de8476	eedb292f-fafc-443d-9206-ba5ff1fb9600	3	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-09-04 17:40:27.502473+00
bc742a75-78fc-4582-bad7-cf8fde8dd723	eedb292f-fafc-443d-9206-ba5ff1fb9600	4	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-09-04 17:40:27.502473+00
35f0b6c0-a008-402c-8aa1-cd1f51d141ec	eedb292f-fafc-443d-9206-ba5ff1fb9600	5	2027	6888	tuition		2026-09-04 17:37:39.44046+00	2026-09-04 17:40:27.502473+00
e0bd0015-d967-42ef-bfc5-b8bd31aa2e35	88d33a87-485c-4478-8baf-36d36cd2eba5	8	2026	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
ff81b8e0-afeb-49f0-9145-82a5b91f0f6e	88d33a87-485c-4478-8baf-36d36cd2eba5	9	2026	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
7a60b584-d11a-4350-ab7b-b3b9b56143cc	88d33a87-485c-4478-8baf-36d36cd2eba5	10	2026	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
f3b55382-febe-4f00-94ea-9842bcf445a7	88d33a87-485c-4478-8baf-36d36cd2eba5	11	2026	9790	tuition		2026-09-04 17:37:49.379924+00	2026-09-04 17:39:04.591747+00
18a0001c-07ca-4423-8891-cc9daf270f3e	3145e5b1-e8aa-4a90-8c50-0497d77c5240	8	2026	23000	tuition		2026-09-04 17:37:45.592975+00	2026-09-04 17:39:09.806443+00
7caf87a9-f69a-4e81-8ef7-77346a3b8bb6	3145e5b1-e8aa-4a90-8c50-0497d77c5240	9	2026	23000	tuition		2026-09-04 17:37:45.592975+00	2026-09-04 17:39:09.806443+00
fb6c0874-d009-4de2-8902-05cb9d97c427	3145e5b1-e8aa-4a90-8c50-0497d77c5240	10	2026	23000	tuition		2026-09-04 17:37:45.592975+00	2026-09-04 17:39:09.806443+00
ec4b28b4-c8c9-45eb-8f91-74a106256f18	3145e5b1-e8aa-4a90-8c50-0497d77c5240	11	2026	23000	tuition		2026-09-04 17:37:45.592975+00	2026-09-04 17:39:09.806443+00
59f39784-6bc9-4a34-b25b-51b9b3e8c834	3145e5b1-e8aa-4a90-8c50-0497d77c5240	0	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-09-04 17:39:09.806443+00
21fe0f33-f05a-4ec0-9960-9b082505c958	3145e5b1-e8aa-4a90-8c50-0497d77c5240	1	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-09-04 17:39:09.806443+00
714e8930-8732-4680-98b9-937be1f884c3	3145e5b1-e8aa-4a90-8c50-0497d77c5240	2	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-09-04 17:39:09.806443+00
7c55d161-201e-45ae-99ab-6b2fe76c8c18	3145e5b1-e8aa-4a90-8c50-0497d77c5240	3	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-09-04 17:39:09.806443+00
f882dc86-4a20-4692-8b6e-4b3b78c4a356	3145e5b1-e8aa-4a90-8c50-0497d77c5240	4	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-09-04 17:39:09.806443+00
4442a879-7ee7-4fd0-92de-c25921278127	3145e5b1-e8aa-4a90-8c50-0497d77c5240	5	2027	23000	tuition		2026-09-04 17:37:45.592975+00	2026-09-04 17:39:09.806443+00
a858496d-ef98-4dc6-9142-9cf5a79cccc8	3145e5b1-e8aa-4a90-8c50-0497d77c5240	8	2026	23000	stationery		2026-09-04 17:37:45.592975+00	2026-09-04 17:39:09.806443+00
927e82d0-0100-4c72-afe6-c0f06059aed0	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	8	2026	6888	tuition		2026-09-04 17:37:26.130311+00	2026-09-04 17:39:17.166072+00
8d64d280-8ec1-4f8a-8797-f51bd3435062	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	9	2026	6888	tuition		2026-09-04 17:37:26.130311+00	2026-09-04 17:39:17.166072+00
9cf1bdcb-f687-4710-b543-eecf532c08c3	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	10	2026	6888	tuition		2026-09-04 17:37:26.130311+00	2026-09-04 17:39:17.166072+00
2ce217cf-8bc1-42e0-8f15-f8dca812e123	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	11	2026	6888	tuition		2026-09-04 17:37:26.130311+00	2026-09-04 17:39:17.166072+00
ff0f6343-c98b-48ff-82da-2171b27f6581	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	0	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-09-04 17:39:17.166072+00
75d394c9-39df-429f-99dd-cd25ff501c29	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	1	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-09-04 17:39:17.166072+00
d7ca8363-4ce9-4c1e-8959-343d9f3121de	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	2	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-09-04 17:39:17.166072+00
e0c7daac-ce53-4a66-8c1a-287309d9ef02	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	3	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-09-04 17:39:17.166072+00
b579870a-ef22-4cec-942b-9da9f3f9fed9	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	4	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-09-04 17:39:17.166072+00
18fa0d7a-de3d-4595-b27d-99251f5876d0	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	5	2027	6888	tuition		2026-09-04 17:37:26.130311+00	2026-09-04 17:39:17.166072+00
a910a9f0-1601-42fb-a919-5607413747a2	51d06f92-b878-41b8-91fb-6e645c42aae9	8	2026	20000	tuition		2026-09-04 17:37:35.858027+00	2026-09-04 17:39:47.676644+00
a513add1-4246-4d07-b38c-1b592999a72a	51d06f92-b878-41b8-91fb-6e645c42aae9	9	2026	20000	tuition		2026-09-04 17:37:35.858027+00	2026-09-04 17:39:47.676644+00
0b122401-be40-4a7f-9661-d9ca5eb490a4	51d06f92-b878-41b8-91fb-6e645c42aae9	10	2026	20000	tuition		2026-09-04 17:37:35.858027+00	2026-09-04 17:39:47.676644+00
d28ad45c-12c9-45e4-bffb-3a7e6e41f5f5	51d06f92-b878-41b8-91fb-6e645c42aae9	11	2026	20000	tuition		2026-09-04 17:37:35.858027+00	2026-09-04 17:39:47.676644+00
4fafa776-40bd-4669-a592-c1a718d23aa8	51d06f92-b878-41b8-91fb-6e645c42aae9	0	2027	20000	tuition		2026-09-04 17:37:35.858027+00	2026-09-04 17:39:47.676644+00
6add872c-4a20-4bc1-968f-f9aacdb1fa78	51d06f92-b878-41b8-91fb-6e645c42aae9	1	2027	20000	tuition		2026-09-04 17:37:35.858027+00	2026-09-04 17:39:47.676644+00
49028419-363b-4dbb-8012-1aaae4823c79	51d06f92-b878-41b8-91fb-6e645c42aae9	2	2027	20000	tuition		2026-09-04 17:37:35.858027+00	2026-09-04 17:39:47.676644+00
771d88a1-0fb1-4337-884d-f303a0ec94a9	51d06f92-b878-41b8-91fb-6e645c42aae9	3	2027	20000	tuition		2026-09-04 17:37:35.858027+00	2026-09-04 17:39:47.676644+00
98cb41ea-dada-4b5e-9d96-57b95521d097	51d06f92-b878-41b8-91fb-6e645c42aae9	4	2027	20000	tuition		2026-09-04 17:37:35.858027+00	2026-09-04 17:39:47.676644+00
a41e9a86-9e3d-4268-911c-dffe3943d24f	51d06f92-b878-41b8-91fb-6e645c42aae9	5	2027	20000	tuition		2026-09-04 17:37:35.858027+00	2026-09-04 17:39:47.676644+00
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
318b473c-a3f6-4b0c-941b-173e1c752a26	87c4c0c7-c177-4185-853d-c50eb808b8a2	8	2026	21000	tuition		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
cfe805ad-c6f6-4321-9263-cdb61ab356cf	87c4c0c7-c177-4185-853d-c50eb808b8a2	9	2026	21000	tuition		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
08f32eed-7c4e-4eea-88df-56617df67af2	87c4c0c7-c177-4185-853d-c50eb808b8a2	10	2026	21000	tuition		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
02e2e599-1b63-4597-b2e1-a4d64694bccb	87c4c0c7-c177-4185-853d-c50eb808b8a2	11	2026	21000	tuition		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
8e948c50-4f7d-4870-b17a-017d20e34501	87c4c0c7-c177-4185-853d-c50eb808b8a2	0	2027	21000	tuition		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
3483adcf-3bca-45f8-821e-9f06b1eb74c5	87c4c0c7-c177-4185-853d-c50eb808b8a2	1	2027	21000	tuition		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
87119a7d-0237-4983-b822-0a39d0f077a2	87c4c0c7-c177-4185-853d-c50eb808b8a2	2	2027	21000	tuition		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
b5508f22-46a7-4e49-8b77-fdc4986f72c8	87c4c0c7-c177-4185-853d-c50eb808b8a2	3	2027	21000	tuition		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
7bfa2560-3a83-474a-b295-6f43c2ad5d50	87c4c0c7-c177-4185-853d-c50eb808b8a2	4	2027	21000	tuition		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
58575a90-a6df-411a-b76d-996750b1d2e4	87c4c0c7-c177-4185-853d-c50eb808b8a2	5	2027	21000	tuition		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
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
27948f28-b430-4134-b979-ab0c3a629fd5	c30dad44-5385-47a0-a91f-c2bbea984257	8	2026	22500	tuition		2026-09-04 17:37:32.585935+00	2026-09-04 17:39:42.084349+00
d98a07bc-d3c1-4299-9ce6-c56152f356e6	c30dad44-5385-47a0-a91f-c2bbea984257	9	2026	22500	tuition		2026-09-04 17:37:32.585935+00	2026-09-04 17:39:42.084349+00
02aaa596-c67c-4610-bb89-36197dcf375a	c30dad44-5385-47a0-a91f-c2bbea984257	10	2026	22500	tuition		2026-09-04 17:37:32.585935+00	2026-09-04 17:39:42.084349+00
d6d92270-5ef6-441c-baef-380e46a23eb7	c30dad44-5385-47a0-a91f-c2bbea984257	11	2026	22500	tuition		2026-09-04 17:37:32.585935+00	2026-09-04 17:39:42.084349+00
0a73d3df-ed81-4366-aee2-132a11912efd	c30dad44-5385-47a0-a91f-c2bbea984257	0	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-09-04 17:39:42.084349+00
af2d8eb0-23e3-43d2-801a-f2b80d7e6610	c30dad44-5385-47a0-a91f-c2bbea984257	1	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-09-04 17:39:42.084349+00
b8fd2be1-9533-46bc-89f6-842ab60fc060	c30dad44-5385-47a0-a91f-c2bbea984257	2	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-09-04 17:39:42.084349+00
1a9b770d-898c-4b9a-a6d1-5843a7b23cdf	c30dad44-5385-47a0-a91f-c2bbea984257	3	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-09-04 17:39:42.084349+00
65bb7c0c-0eb2-440c-823f-913ee71fc391	c30dad44-5385-47a0-a91f-c2bbea984257	4	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-09-04 17:39:42.084349+00
acae7fe9-8886-4658-a7b7-3b560b3e4db8	c30dad44-5385-47a0-a91f-c2bbea984257	5	2027	22500	tuition		2026-09-04 17:37:32.585935+00	2026-09-04 17:39:42.084349+00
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
b8dbbdf4-99ee-4711-8d87-1332a8185976	fda0d310-9183-4c6c-904d-ff5bba6793fc	9	2026	6888	tuition		2026-09-04 17:37:36.988439+00	2026-09-04 17:40:07.72642+00
4eb89db6-a215-487f-beae-46cf802f630e	fda0d310-9183-4c6c-904d-ff5bba6793fc	10	2026	6888	tuition		2026-09-04 17:37:36.988439+00	2026-09-04 17:40:07.72642+00
56fc79ea-b098-4a21-b1eb-60ea0dbde4bb	fda0d310-9183-4c6c-904d-ff5bba6793fc	11	2026	6888	tuition		2026-09-04 17:37:36.988439+00	2026-09-04 17:40:07.72642+00
9325ac5d-0e9e-41dc-aae8-019b23772774	fda0d310-9183-4c6c-904d-ff5bba6793fc	0	2027	6888	tuition		2026-09-04 17:37:36.988439+00	2026-09-04 17:40:07.72642+00
00cfe51a-dde7-4f16-a742-24fe53a6ec06	fda0d310-9183-4c6c-904d-ff5bba6793fc	1	2027	6888	tuition		2026-09-04 17:37:36.988439+00	2026-09-04 17:40:07.72642+00
2b3c28a4-db59-46f6-87fe-2deed7034b81	fda0d310-9183-4c6c-904d-ff5bba6793fc	2	2027	6888	tuition		2026-09-04 17:37:36.988439+00	2026-09-04 17:40:07.72642+00
35bb0dcc-8e30-4b27-94bd-fc7eb72f3bb6	fda0d310-9183-4c6c-904d-ff5bba6793fc	3	2027	6888	tuition		2026-09-04 17:37:36.988439+00	2026-09-04 17:40:07.72642+00
64e2cecc-2c72-41c2-b2ee-9b35e8e2f567	fda0d310-9183-4c6c-904d-ff5bba6793fc	4	2027	6888	tuition		2026-09-04 17:37:36.988439+00	2026-09-04 17:40:07.72642+00
8049b582-c3e5-4ee6-82ea-3c07743554ed	fda0d310-9183-4c6c-904d-ff5bba6793fc	5	2027	6888	tuition		2026-09-04 17:37:36.988439+00	2026-09-04 17:40:07.72642+00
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
1c214eb7-34fe-40e3-a9ac-9ebdb7f6f9c1	003a81d5-bd31-4912-9da9-ab566a1e9719	8	2026	10480	tuition		2026-09-04 17:37:47.757172+00	2026-09-04 17:39:49.90379+00
21369e09-2faa-4b28-b567-f5a5324a340b	003a81d5-bd31-4912-9da9-ab566a1e9719	9	2026	10480	tuition		2026-09-04 17:37:47.757172+00	2026-09-04 17:39:49.90379+00
6e8b59d1-f42e-4535-9355-b10f6851a7af	003a81d5-bd31-4912-9da9-ab566a1e9719	10	2026	10480	tuition		2026-09-04 17:37:47.757172+00	2026-09-04 17:39:49.90379+00
05e465a7-ac61-4e61-9d19-42b057e3e651	003a81d5-bd31-4912-9da9-ab566a1e9719	11	2026	10480	tuition		2026-09-04 17:37:47.757172+00	2026-09-04 17:39:49.90379+00
07d1d85e-4a34-449f-a916-84a059c5e392	003a81d5-bd31-4912-9da9-ab566a1e9719	0	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-09-04 17:39:49.90379+00
5a29a2c0-f3e8-46cd-9c8e-6f695708c8c5	003a81d5-bd31-4912-9da9-ab566a1e9719	1	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-09-04 17:39:49.90379+00
7a6c7226-453d-4876-8189-1062c3205504	003a81d5-bd31-4912-9da9-ab566a1e9719	2	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-09-04 17:39:49.90379+00
7b8100a9-00ea-436a-a4c9-8e9e54690020	003a81d5-bd31-4912-9da9-ab566a1e9719	3	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-09-04 17:39:49.90379+00
77bf243e-aa84-4e13-9fcd-6b781e1e53a3	003a81d5-bd31-4912-9da9-ab566a1e9719	4	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-09-04 17:39:49.90379+00
a3059460-3a59-4989-9f1b-b7f4d5ece51f	003a81d5-bd31-4912-9da9-ab566a1e9719	5	2027	10480	tuition		2026-09-04 17:37:47.757172+00	2026-09-04 17:39:49.90379+00
09dff2b7-6641-40c6-9f4a-167e5f0e8cdf	003a81d5-bd31-4912-9da9-ab566a1e9719	8	2026	23000	stationery		2026-09-04 17:37:47.757172+00	2026-09-04 17:39:49.90379+00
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
7b098283-c6d6-41cf-8202-5d4f5158ae89	cbffbb02-9eaa-4147-a228-e48b67c87c3d	8	2026	9790	tuition		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
4035bd4d-3684-4b66-a6d6-114ba57c545e	cbffbb02-9eaa-4147-a228-e48b67c87c3d	9	2026	9790	tuition		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
a6b86d15-2414-41e2-bf71-a6d00c01fc48	cbffbb02-9eaa-4147-a228-e48b67c87c3d	10	2026	9790	tuition		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
59234b59-0967-4369-924f-b886fda46e39	cbffbb02-9eaa-4147-a228-e48b67c87c3d	11	2026	9790	tuition		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
cd639a50-8248-4db3-ad21-0ae8ff6fa9f7	cbffbb02-9eaa-4147-a228-e48b67c87c3d	0	2027	9790	tuition		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
f25a20da-714a-4413-b9e3-da4fa5099c2b	cbffbb02-9eaa-4147-a228-e48b67c87c3d	1	2027	9790	tuition		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
9ab3f46e-79b0-4ef3-9c0e-ec8271607c92	cbffbb02-9eaa-4147-a228-e48b67c87c3d	2	2027	9790	tuition		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
b9b2c12c-6d3f-4e51-ae22-b70eb559f7cd	cbffbb02-9eaa-4147-a228-e48b67c87c3d	3	2027	9790	tuition		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
22a5d292-5f09-4586-9daf-a5da5dc901ca	cbffbb02-9eaa-4147-a228-e48b67c87c3d	4	2027	9790	tuition		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
9da9454c-4de8-4194-8240-eb2d088bec5f	cbffbb02-9eaa-4147-a228-e48b67c87c3d	5	2027	9790	tuition		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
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
063f73ca-7499-4252-97ee-0b75d84440bd	922db9a0-e7c9-45c9-99c9-d8d260b35463	8	2026	6888	tuition		2026-09-04 17:37:59.018771+00	2026-09-04 17:40:19.915686+00
00b6404d-0232-438c-8c91-bacbc2dbf489	922db9a0-e7c9-45c9-99c9-d8d260b35463	9	2026	6888	tuition		2026-09-04 17:37:59.018771+00	2026-09-04 17:40:19.915686+00
ceb27db6-8ba7-4ef1-9bba-78be95217c5c	922db9a0-e7c9-45c9-99c9-d8d260b35463	10	2026	6888	tuition		2026-09-04 17:37:59.018771+00	2026-09-04 17:40:19.915686+00
74ac1249-d385-47cd-8f6b-dd8cf809acd4	922db9a0-e7c9-45c9-99c9-d8d260b35463	11	2026	6888	tuition		2026-09-04 17:37:59.018771+00	2026-09-04 17:40:19.915686+00
45f6fc8e-7d52-4334-92dc-0812ddb84480	922db9a0-e7c9-45c9-99c9-d8d260b35463	0	2027	6888	tuition		2026-09-04 17:37:59.018771+00	2026-09-04 17:40:19.915686+00
4c1f4d24-15f2-40a4-8e06-85e56d24ca6e	922db9a0-e7c9-45c9-99c9-d8d260b35463	1	2027	6888	tuition		2026-09-04 17:37:59.018771+00	2026-09-04 17:40:19.915686+00
79a4dcc1-6adc-4018-ab15-923ce74519d2	922db9a0-e7c9-45c9-99c9-d8d260b35463	2	2027	6888	tuition		2026-09-04 17:37:59.018771+00	2026-09-04 17:40:19.915686+00
55675a6a-545a-4f55-9f5d-0e7f4ebabcbc	922db9a0-e7c9-45c9-99c9-d8d260b35463	3	2027	6888	tuition		2026-09-04 17:37:59.018771+00	2026-09-04 17:40:19.915686+00
901c04cd-077b-4037-8495-f06586eaff34	922db9a0-e7c9-45c9-99c9-d8d260b35463	4	2027	6888	tuition		2026-09-04 17:37:59.018771+00	2026-09-04 17:40:19.915686+00
d01405cc-ffba-4f59-ab28-e251f0612ac1	922db9a0-e7c9-45c9-99c9-d8d260b35463	5	2027	6888	tuition		2026-09-04 17:37:59.018771+00	2026-09-04 17:40:19.915686+00
c5c407be-0126-4620-bbaf-eb6feaaf7f7a	922db9a0-e7c9-45c9-99c9-d8d260b35463	8	2026	16100	stationery		2026-09-04 17:37:59.018771+00	2026-09-04 17:40:19.915686+00
317fe684-e324-47d7-8f78-4bc1d06647b0	546dcb16-c912-4af7-8a16-1538e66f5ec4	8	2026	6888	tuition		2026-09-04 17:38:01.268611+00	2026-09-04 17:40:23.856472+00
1362c168-4ff8-4e2e-b38a-8d8664e0dd7d	546dcb16-c912-4af7-8a16-1538e66f5ec4	9	2026	6888	tuition		2026-09-04 17:38:01.268611+00	2026-09-04 17:40:23.856472+00
2df6099f-47d5-412e-9191-ae8692709d7d	546dcb16-c912-4af7-8a16-1538e66f5ec4	10	2026	6888	tuition		2026-09-04 17:38:01.268611+00	2026-09-04 17:40:23.856472+00
0c407d1b-a32f-44d5-8c1e-66c997bfbfa7	546dcb16-c912-4af7-8a16-1538e66f5ec4	11	2026	6888	tuition		2026-09-04 17:38:01.268611+00	2026-09-04 17:40:23.856472+00
3a088fd7-da78-4b30-a096-70dd4e0d2372	546dcb16-c912-4af7-8a16-1538e66f5ec4	0	2027	6888	tuition		2026-09-04 17:38:01.268611+00	2026-09-04 17:40:23.856472+00
322572e1-8630-425a-968c-b4bffa75ba04	546dcb16-c912-4af7-8a16-1538e66f5ec4	1	2027	6888	tuition		2026-09-04 17:38:01.268611+00	2026-09-04 17:40:23.856472+00
47434b36-6a53-4e97-ab65-5428ee10ee82	546dcb16-c912-4af7-8a16-1538e66f5ec4	2	2027	6888	tuition		2026-09-04 17:38:01.268611+00	2026-09-04 17:40:23.856472+00
26432125-ce0d-4660-91cb-a64b8f96e760	546dcb16-c912-4af7-8a16-1538e66f5ec4	3	2027	6888	tuition		2026-09-04 17:38:01.268611+00	2026-09-04 17:40:23.856472+00
8b160f7c-7611-473b-8166-54ce08583bbe	546dcb16-c912-4af7-8a16-1538e66f5ec4	4	2027	6888	tuition		2026-09-04 17:38:01.268611+00	2026-09-04 17:40:23.856472+00
220db7b9-e98d-4299-99b0-4a2e86f93c8e	546dcb16-c912-4af7-8a16-1538e66f5ec4	5	2027	6888	tuition		2026-09-04 17:38:01.268611+00	2026-09-04 17:40:23.856472+00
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
05c51828-ffc0-4b18-8031-f64adae22e3e	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	8	2026	19500	tuition		2026-09-04 17:38:04.948579+00	2026-09-04 17:39:44.684675+00
9cf198ad-1808-4d22-a7c5-338330856b4e	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	9	2026	19500	tuition		2026-09-04 17:38:04.948579+00	2026-09-04 17:39:44.684675+00
3c5a3579-1fb6-481d-b128-d553f49a9f2e	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	8	2026	21000	tuition		2026-09-04 17:37:56.647497+00	2026-09-04 17:39:59.030503+00
5eafc97c-fada-45d4-bd9e-9e26cd1bad0e	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	9	2026	21000	tuition		2026-09-04 17:37:56.647497+00	2026-09-04 17:39:59.030503+00
71abefd6-8502-4298-ad64-e98aaf1934a6	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	10	2026	21000	tuition		2026-09-04 17:37:56.647497+00	2026-09-04 17:39:59.030503+00
45b06770-ea1b-409b-9a45-67c6cbedfc11	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	11	2026	21000	tuition		2026-09-04 17:37:56.647497+00	2026-09-04 17:39:59.030503+00
0af271a3-866d-428c-81e6-a0d0ce6e9573	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	0	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-09-04 17:39:59.030503+00
612657ab-6148-4c13-ba6e-b2f856d5c94a	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	1	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-09-04 17:39:59.030503+00
df41f47f-d09b-44b4-abda-939313cbd52d	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	2	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-09-04 17:39:59.030503+00
288a98d0-2f34-4a38-bd4f-fce2ebb250ee	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	3	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-09-04 17:39:59.030503+00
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
1e2372c1-b186-4aa2-953f-be7864a54869	f9757803-cf60-4b40-9251-eae885b4c80f	8	2026	20000	tuition		2026-09-04 17:38:03.717537+00	2026-09-04 17:40:01.372062+00
0c5f9f36-8189-4706-88e6-1da1706a6a10	f9757803-cf60-4b40-9251-eae885b4c80f	9	2026	20000	tuition		2026-09-04 17:38:03.717537+00	2026-09-04 17:40:01.372062+00
9fc7bc2e-82a7-42de-a144-ddb3161d9356	f9757803-cf60-4b40-9251-eae885b4c80f	10	2026	20000	tuition		2026-09-04 17:38:03.717537+00	2026-09-04 17:40:01.372062+00
f1ba3788-aa52-41ae-9b7e-3fcbc6d1d91f	f9757803-cf60-4b40-9251-eae885b4c80f	11	2026	20000	tuition		2026-09-04 17:38:03.717537+00	2026-09-04 17:40:01.372062+00
897d7d81-1fb8-4830-9f55-e6da729f5d26	f9757803-cf60-4b40-9251-eae885b4c80f	0	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-09-04 17:40:01.372062+00
5f3cafd8-27eb-4182-9772-75b4b0754bb0	f9757803-cf60-4b40-9251-eae885b4c80f	1	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-09-04 17:40:01.372062+00
fb520109-4489-461d-a0fc-cd52c77dfa10	f9757803-cf60-4b40-9251-eae885b4c80f	2	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-09-04 17:40:01.372062+00
a75fedf1-54a5-4861-b3d1-f7bfe0af879b	f9757803-cf60-4b40-9251-eae885b4c80f	3	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-09-04 17:40:01.372062+00
451987a2-73d8-4883-a43d-31139d0cb7d0	f9757803-cf60-4b40-9251-eae885b4c80f	4	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-09-04 17:40:01.372062+00
d3d65d39-84a7-4587-9b30-54a3efc15f2b	f9757803-cf60-4b40-9251-eae885b4c80f	5	2027	20000	tuition		2026-09-04 17:38:03.717537+00	2026-09-04 17:40:01.372062+00
c00d209b-1d38-4c07-a7b3-184c6c1f1e98	f9757803-cf60-4b40-9251-eae885b4c80f	8	2026	23000	stationery		2026-09-04 17:38:03.717537+00	2026-09-04 17:40:01.372062+00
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
2312efdf-c7df-44ee-8b95-5ba09f20346c	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	8	2026	6888	tuition		2026-09-04 17:38:07.10008+00	2026-09-04 17:39:14.900136+00
cb286e0c-8ae5-4dbb-a208-3fd6f5c8178b	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	9	2026	6888	tuition		2026-09-04 17:38:07.10008+00	2026-09-04 17:39:14.900136+00
91eaacd0-94b9-41de-b5c4-776fcfa5e979	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	10	2026	6888	tuition		2026-09-04 17:38:07.10008+00	2026-09-04 17:39:14.900136+00
65b5e1e0-9606-4772-bfe0-ed850c400b96	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	11	2026	6888	tuition		2026-09-04 17:38:07.10008+00	2026-09-04 17:39:14.900136+00
0b876055-1433-4393-83bf-27fb4d9ebdc9	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	0	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-09-04 17:39:14.900136+00
df7e58ca-246c-4d4f-8188-c478c62c6030	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	1	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-09-04 17:39:14.900136+00
1f216a8a-005d-4ce3-9437-24ebab50a12d	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	2	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-09-04 17:39:14.900136+00
a30d528f-34da-4268-a47a-c5edb3a164b1	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	3	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-09-04 17:39:14.900136+00
54d84878-91eb-41e5-a9c9-012b3ffd369d	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	4	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-09-04 17:39:14.900136+00
b6bace02-2e0e-4dfc-b37b-67e914a78aa4	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	5	2027	6888	tuition		2026-09-04 17:38:07.10008+00	2026-09-04 17:39:14.900136+00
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
d200a0c1-2a8b-48fb-bf2c-ee7530072184	357f9e5e-181f-4b06-95db-252eb581ae04	8	2026	16000	tuition		2026-09-04 17:38:06.073279+00	2026-09-04 17:39:28.012558+00
a1fbeecb-025e-4a14-9bbb-12b5ec06d2c8	357f9e5e-181f-4b06-95db-252eb581ae04	9	2026	16000	tuition		2026-09-04 17:38:06.073279+00	2026-09-04 17:39:28.012558+00
efa916bc-d79e-4988-891a-68b143103cb1	357f9e5e-181f-4b06-95db-252eb581ae04	10	2026	16000	tuition		2026-09-04 17:38:06.073279+00	2026-09-04 17:39:28.012558+00
33920f92-6d13-411e-afdd-b1881a55d188	357f9e5e-181f-4b06-95db-252eb581ae04	11	2026	16000	tuition		2026-09-04 17:38:06.073279+00	2026-09-04 17:39:28.012558+00
ae99a61b-10bf-4616-8b21-c6ce4d7c97ce	357f9e5e-181f-4b06-95db-252eb581ae04	0	2027	16000	tuition		2026-09-04 17:38:06.073279+00	2026-09-04 17:39:28.012558+00
15c2ccce-f711-4d54-9876-3c1722a0a3d2	357f9e5e-181f-4b06-95db-252eb581ae04	1	2027	16000	tuition		2026-09-04 17:38:06.073279+00	2026-09-04 17:39:28.012558+00
99f941af-30d9-41e8-a3e3-23246e5ac066	357f9e5e-181f-4b06-95db-252eb581ae04	2	2027	16000	tuition		2026-09-04 17:38:06.073279+00	2026-09-04 17:39:28.012558+00
a290f8ca-de1d-4018-baf8-ccc1db591a34	357f9e5e-181f-4b06-95db-252eb581ae04	3	2027	16000	tuition		2026-09-04 17:38:06.073279+00	2026-09-04 17:39:28.012558+00
b87e6576-5cb4-4674-b31d-871e5c5ad205	357f9e5e-181f-4b06-95db-252eb581ae04	4	2027	16000	tuition		2026-09-04 17:38:06.073279+00	2026-09-04 17:39:28.012558+00
b2652de7-8f9a-460f-ae8e-e5439867176c	357f9e5e-181f-4b06-95db-252eb581ae04	5	2027	16000	tuition		2026-09-04 17:38:06.073279+00	2026-09-04 17:39:28.012558+00
bff1425a-b9db-45cf-b027-a9d60c472515	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	8	2026	20000	tuition		2026-09-04 17:38:08.081138+00	2026-09-04 17:39:30.347448+00
259f9464-c722-4c14-b2a8-124021d68ecf	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	9	2026	20000	tuition		2026-09-04 17:38:08.081138+00	2026-09-04 17:39:30.347448+00
34e25207-666b-40bd-93cf-4b3d0847255a	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	10	2026	20000	tuition		2026-09-04 17:38:08.081138+00	2026-09-04 17:39:30.347448+00
65b343e7-7a1e-4895-8682-43102fe45fd7	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	11	2026	20000	tuition		2026-09-04 17:38:08.081138+00	2026-09-04 17:39:30.347448+00
22b42446-38a1-44bd-9bed-963716cc7ddc	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	0	2027	20000	tuition		2026-09-04 17:38:08.081138+00	2026-09-04 17:39:30.347448+00
3b7e3e30-bfca-40c2-b7d1-59d7ab0ef531	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	1	2027	20000	tuition		2026-09-04 17:38:08.081138+00	2026-09-04 17:39:30.347448+00
8a0ac814-dad2-4edb-a231-68d681af0407	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	2	2027	20000	tuition		2026-09-04 17:38:08.081138+00	2026-09-04 17:39:30.347448+00
622044a3-4eae-4e89-8ab5-a7e89f988016	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	3	2027	20000	tuition		2026-09-04 17:38:08.081138+00	2026-09-04 17:39:30.347448+00
7892b32c-2100-40c3-936c-c382ab5a882a	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	4	2027	20000	tuition		2026-09-04 17:38:08.081138+00	2026-09-04 17:39:30.347448+00
ad2cfac2-23aa-4637-8dbe-7ff03c9113b6	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	5	2027	20000	tuition		2026-09-04 17:38:08.081138+00	2026-09-04 17:39:30.347448+00
84abe795-3c90-49be-9691-71e0a851e0a6	c98275ac-5c79-424b-a79b-d5e1d6eca1e2	8	2026	23000	stationery		2026-09-04 17:38:08.081138+00	2026-09-04 17:39:30.347448+00
761566ea-a158-439c-89d9-28bf88175560	7e511a67-c816-48cd-a50e-c14e4fa8251d	8	2026	20000	tuition		2026-09-04 17:38:09.265005+00	2026-09-04 17:39:33.939901+00
047bb0c9-bd1a-42d3-b4cd-adae3367da26	7e511a67-c816-48cd-a50e-c14e4fa8251d	9	2026	20000	tuition		2026-09-04 17:38:09.265005+00	2026-09-04 17:39:33.939901+00
bab9d0ab-758e-4761-9c67-ca01e19f724d	7e511a67-c816-48cd-a50e-c14e4fa8251d	10	2026	20000	tuition		2026-09-04 17:38:09.265005+00	2026-09-04 17:39:33.939901+00
ab4dbb70-1a5f-4594-bf62-ac3564ca13c4	7e511a67-c816-48cd-a50e-c14e4fa8251d	11	2026	20000	tuition		2026-09-04 17:38:09.265005+00	2026-09-04 17:39:33.939901+00
42295676-885b-4bac-86a9-dc4c150557e9	7e511a67-c816-48cd-a50e-c14e4fa8251d	0	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-09-04 17:39:33.939901+00
13c36a44-5212-40e1-9357-83dcbfa06f23	7e511a67-c816-48cd-a50e-c14e4fa8251d	1	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-09-04 17:39:33.939901+00
2d925dc3-15b6-4b68-b3e9-6949310e80f4	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	10	2026	19500	tuition		2026-09-04 17:38:04.948579+00	2026-09-04 17:39:44.684675+00
39eeff4e-7580-4112-bf7f-d2357e5ea7ba	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	11	2026	19500	tuition		2026-09-04 17:38:04.948579+00	2026-09-04 17:39:44.684675+00
6b736795-9419-40ad-aed0-6521bfe5d868	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	0	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-09-04 17:39:44.684675+00
f48805b2-e515-43a1-9977-b2686ea3ed2c	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	1	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-09-04 17:39:44.684675+00
8fa80527-cf0c-49d1-920f-c5f5d3832513	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	2	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-09-04 17:39:44.684675+00
de3deac6-b69a-45ab-961a-211f04538db1	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	3	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-09-04 17:39:44.684675+00
bfed4abe-75a7-4684-8a91-8659caabd819	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	4	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-09-04 17:39:44.684675+00
11566c8a-edd8-4632-a8c7-e703527cdc01	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	5	2027	19500	tuition		2026-09-04 17:38:04.948579+00	2026-09-04 17:39:44.684675+00
f3bdc02c-590c-426f-a563-1b011b5bd836	e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	8	2026	23000	stationery		2026-09-04 17:38:04.948579+00	2026-09-04 17:39:44.684675+00
c471e6ce-ee1c-486b-a728-b3fb4fba0a47	7e511a67-c816-48cd-a50e-c14e4fa8251d	2	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-09-04 17:39:33.939901+00
8bb975b1-548b-40c6-9f77-4ca6908156aa	7e511a67-c816-48cd-a50e-c14e4fa8251d	3	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-09-04 17:39:33.939901+00
a36e1777-69ee-4d9d-8cbd-66c34a4338b4	7e511a67-c816-48cd-a50e-c14e4fa8251d	4	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-09-04 17:39:33.939901+00
333f3bd6-9798-48b5-a3a2-b0ba8da876c0	7e511a67-c816-48cd-a50e-c14e4fa8251d	5	2027	20000	tuition		2026-09-04 17:38:09.265005+00	2026-09-04 17:39:33.939901+00
9a644000-6a64-46b1-b377-cc8a8c7cf13b	7e511a67-c816-48cd-a50e-c14e4fa8251d	8	2026	23000	stationery		2026-09-04 17:38:09.265005+00	2026-09-04 17:39:33.939901+00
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
fb394e37-ebfb-42da-89c6-205cda56383f	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	8	2026	20000	tuition		2026-09-04 17:38:18.258537+00	2026-09-04 17:39:40.993991+00
3949b818-03af-4b2c-aba6-f4e0461305ee	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	9	2026	20000	tuition		2026-09-04 17:38:18.258537+00	2026-09-04 17:39:40.993991+00
de05d136-edd7-492b-ace5-53dd5ed50e90	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	10	2026	20000	tuition		2026-09-04 17:38:18.258537+00	2026-09-04 17:39:40.993991+00
d9dc3665-933a-4bd4-8867-c4903e2ae38a	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	11	2026	20000	tuition		2026-09-04 17:38:18.258537+00	2026-09-04 17:39:40.993991+00
676fe6d1-104b-4cb4-b7bc-80b9b88793f0	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	0	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-09-04 17:39:40.993991+00
7bbb37b0-f922-408a-b6a8-e622a0214387	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	1	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-09-04 17:39:40.993991+00
b76d838e-ef01-43d4-ba7f-252a2966e1be	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	2	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-09-04 17:39:40.993991+00
30974636-3bb4-449b-80bc-157ee282d875	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	3	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-09-04 17:39:40.993991+00
1643d269-b154-4611-bfc2-e9a7e720dea4	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	4	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-09-04 17:39:40.993991+00
040a7a2c-9ce5-44a1-89fe-f052bda862a1	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	5	2027	20000	tuition		2026-09-04 17:38:18.258537+00	2026-09-04 17:39:40.993991+00
d2340468-504a-4933-a4b9-085b33953716	d94575ea-bb76-4d22-aedd-947b0bdc2ee0	8	2026	23000	stationery		2026-09-04 17:38:18.258537+00	2026-09-04 17:39:40.993991+00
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
98960bc2-0629-4464-90dd-d491a24d7e5c	e85e7f7f-1def-4285-8988-fbf8bf7f5146	8	2026	9790	tuition		2026-09-04 17:38:12.54388+00	2026-09-04 17:39:06.410151+00
878216c7-27bc-4bac-94ff-999f2b937ffa	e85e7f7f-1def-4285-8988-fbf8bf7f5146	9	2026	9790	tuition		2026-09-04 17:38:12.54388+00	2026-09-04 17:39:06.410151+00
410ca731-bc9b-4fa4-87e5-e32d41e53ebd	e85e7f7f-1def-4285-8988-fbf8bf7f5146	10	2026	9790	tuition		2026-09-04 17:38:12.54388+00	2026-09-04 17:39:06.410151+00
ec84a434-c4af-4f46-aa3e-344ecd15a2ef	e85e7f7f-1def-4285-8988-fbf8bf7f5146	11	2026	9790	tuition		2026-09-04 17:38:12.54388+00	2026-09-04 17:39:06.410151+00
e56f4fbf-b09d-4787-a037-40629228f840	e85e7f7f-1def-4285-8988-fbf8bf7f5146	0	2027	9790	tuition		2026-09-04 17:38:12.54388+00	2026-09-04 17:39:06.410151+00
72a6bae6-65eb-4aea-8190-6f070b74737d	e85e7f7f-1def-4285-8988-fbf8bf7f5146	1	2027	9790	tuition		2026-09-04 17:38:12.54388+00	2026-09-04 17:39:06.410151+00
71c4d80d-8541-4c12-8f96-fdcb5b28af4e	e85e7f7f-1def-4285-8988-fbf8bf7f5146	2	2027	9790	tuition		2026-09-04 17:38:12.54388+00	2026-09-04 17:39:06.410151+00
4614351e-3bfa-4e4c-bedc-f11836e187e6	e85e7f7f-1def-4285-8988-fbf8bf7f5146	3	2027	9790	tuition		2026-09-04 17:38:12.54388+00	2026-09-04 17:39:06.410151+00
31679239-4bc1-483f-9e5f-ccc09dc1fc12	e85e7f7f-1def-4285-8988-fbf8bf7f5146	4	2027	9790	tuition		2026-09-04 17:38:12.54388+00	2026-09-04 17:39:06.410151+00
30984f63-3bff-4bd6-83e5-f2e408b04596	e85e7f7f-1def-4285-8988-fbf8bf7f5146	5	2027	9790	tuition		2026-09-04 17:38:12.54388+00	2026-09-04 17:39:06.410151+00
0cafec87-a718-4d99-936a-fd508163c6ef	e85e7f7f-1def-4285-8988-fbf8bf7f5146	8	2026	23000	stationery		2026-09-04 17:38:12.54388+00	2026-09-04 17:39:06.410151+00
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
4e9ab90b-7605-4615-a6cb-460d1c9188d5	7a5e4817-975f-486c-8ef7-682154e664c9	8	2026	19000	tuition		2026-09-04 17:38:10.276847+00	2026-09-04 17:39:35.167632+00
beed6c86-f5e2-4dc7-8784-19e73db13e1c	7a5e4817-975f-486c-8ef7-682154e664c9	9	2026	19000	tuition		2026-09-04 17:38:10.276847+00	2026-09-04 17:39:35.167632+00
dedb9845-7447-43f0-b388-b520ed7b73dd	7a5e4817-975f-486c-8ef7-682154e664c9	10	2026	19000	tuition		2026-09-04 17:38:10.276847+00	2026-09-04 17:39:35.167632+00
10944442-ee84-4e39-a3fd-76aea70d3921	7a5e4817-975f-486c-8ef7-682154e664c9	11	2026	19000	tuition		2026-09-04 17:38:10.276847+00	2026-09-04 17:39:35.167632+00
1c247365-be8f-4907-a41a-e18038031dd2	7a5e4817-975f-486c-8ef7-682154e664c9	0	2027	19000	tuition		2026-09-04 17:38:10.276847+00	2026-09-04 17:39:35.167632+00
3aca1523-e62e-48d5-acf4-910cb0b2f40f	7a5e4817-975f-486c-8ef7-682154e664c9	1	2027	19000	tuition		2026-09-04 17:38:10.276847+00	2026-09-04 17:39:35.167632+00
b52f523b-1427-4cd7-8df9-d3e616ca15cc	7a5e4817-975f-486c-8ef7-682154e664c9	2	2027	19000	tuition		2026-09-04 17:38:10.276847+00	2026-09-04 17:39:35.167632+00
4841ea91-597e-430b-adb8-89f2397f0e2d	7a5e4817-975f-486c-8ef7-682154e664c9	3	2027	19000	tuition		2026-09-04 17:38:10.276847+00	2026-09-04 17:39:35.167632+00
35fa49bb-41c9-4843-9ff3-f1cf8ee7e4f6	7a5e4817-975f-486c-8ef7-682154e664c9	4	2027	19000	tuition		2026-09-04 17:38:10.276847+00	2026-09-04 17:39:35.167632+00
881b621a-c05f-4d2a-a8b0-9ff540c742d8	7a5e4817-975f-486c-8ef7-682154e664c9	5	2027	19000	tuition		2026-09-04 17:38:10.276847+00	2026-09-04 17:39:35.167632+00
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
476b701e-55be-4116-b390-35a162be7c8a	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	8	2026	6888	tuition		2026-09-04 17:38:12.531385+00	2026-09-04 17:39:55.541441+00
6f3ce474-2ceb-4e89-8b04-09dff39775d8	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	9	2026	6888	tuition		2026-09-04 17:38:12.531385+00	2026-09-04 17:39:55.541441+00
ac73ccd4-3eb7-4611-b327-c10088e5eac2	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	10	2026	6888	tuition		2026-09-04 17:38:12.531385+00	2026-09-04 17:39:55.541441+00
aa3b24a3-cd14-43f1-9bda-cfa906b07a08	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	11	2026	6888	tuition		2026-09-04 17:38:12.531385+00	2026-09-04 17:39:55.541441+00
ae834367-c01f-4c91-98ff-47fc560cb245	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	0	2027	6888	tuition		2026-09-04 17:38:12.531385+00	2026-09-04 17:39:55.541441+00
fabd81e9-cfef-431a-bab0-f2d6fe976af0	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	1	2027	6888	tuition		2026-09-04 17:38:12.531385+00	2026-09-04 17:39:55.541441+00
bf59aff5-02c7-4682-a922-1314aea44442	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	2	2027	6888	tuition		2026-09-04 17:38:12.531385+00	2026-09-04 17:39:55.541441+00
5a9e627f-e128-4154-9b09-d1697295d279	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	3	2027	6888	tuition		2026-09-04 17:38:12.531385+00	2026-09-04 17:39:55.541441+00
a73c2f8d-1d51-43b7-bb64-36247795b320	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	4	2027	6888	tuition		2026-09-04 17:38:12.531385+00	2026-09-04 17:39:55.541441+00
e27d6715-5e7a-42db-ae12-91e703750595	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	5	2027	6888	tuition		2026-09-04 17:38:12.531385+00	2026-09-04 17:39:55.541441+00
ec058089-3fe0-4e67-a263-a4c9a5333bde	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	8	2026	16100	stationery		2026-09-04 17:38:12.531385+00	2026-09-04 17:39:55.541441+00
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
8ad631fe-d9d0-446f-ac22-573554f7224e	53436d14-e337-463e-af78-280914b287f5	8	2026	21000	tuition		2026-09-04 17:38:14.878814+00	2026-09-04 17:40:05.316707+00
60178a8f-7faf-426d-a236-136989e39fa0	53436d14-e337-463e-af78-280914b287f5	9	2026	21000	tuition		2026-09-04 17:38:14.878814+00	2026-09-04 17:40:05.316707+00
0008c0da-45f6-48c9-b924-76a8d23c785a	53436d14-e337-463e-af78-280914b287f5	10	2026	21000	tuition		2026-09-04 17:38:14.878814+00	2026-09-04 17:40:05.316707+00
b4558e8f-87e8-44f7-aa88-eed043af3909	53436d14-e337-463e-af78-280914b287f5	11	2026	21000	tuition		2026-09-04 17:38:14.878814+00	2026-09-04 17:40:05.316707+00
9f7f12cd-c550-4c5c-be2b-a9739f576073	53436d14-e337-463e-af78-280914b287f5	0	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-09-04 17:40:05.316707+00
7f651774-83d8-4aa5-89dc-4f81d7c54345	53436d14-e337-463e-af78-280914b287f5	1	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-09-04 17:40:05.316707+00
6b2cda6f-a1c1-4447-ac85-5bc62929cce1	53436d14-e337-463e-af78-280914b287f5	2	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-09-04 17:40:05.316707+00
1769d751-11a5-4a37-a7a5-656032c7a3cc	53436d14-e337-463e-af78-280914b287f5	3	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-09-04 17:40:05.316707+00
7e736cb6-ebe0-44ec-aad7-19b596bb0d2e	53436d14-e337-463e-af78-280914b287f5	4	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-09-04 17:40:05.316707+00
862c0774-feb0-4398-b52f-e4c67d28599c	53436d14-e337-463e-af78-280914b287f5	5	2027	21000	tuition		2026-09-04 17:38:14.878814+00	2026-09-04 17:40:05.316707+00
0fe68e2d-d262-493e-a269-968e0789534d	53436d14-e337-463e-af78-280914b287f5	8	2026	23000	stationery		2026-09-04 17:38:14.878814+00	2026-09-04 17:40:05.316707+00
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
28d85fe7-9adf-4408-aa51-f4a0798e215d	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	8	2026	6888	tuition		2026-09-04 17:38:06.072335+00	2026-09-04 17:39:03.365017+00
16eced84-d9ad-4c58-9896-bf7d3242a0eb	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	9	2026	6888	tuition		2026-09-04 17:38:06.072335+00	2026-09-04 17:39:03.365017+00
a2e77c5a-ed4e-487a-bae0-a2f6cb183f6d	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	10	2026	6888	tuition		2026-09-04 17:38:06.072335+00	2026-09-04 17:39:03.365017+00
b163ce10-e22f-48c0-80e0-2bf87c403cc5	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	11	2026	6888	tuition		2026-09-04 17:38:06.072335+00	2026-09-04 17:39:03.365017+00
f48c22a3-b8a9-48bc-85ac-ea7c4d6ebd0e	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	0	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-09-04 17:39:03.365017+00
ef7d541d-8ec8-4351-98f3-d71b5f39429b	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	1	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-09-04 17:39:03.365017+00
be861667-268c-483a-9a97-9f3b3a907d19	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	2	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-09-04 17:39:03.365017+00
302de1c4-f51b-4551-999c-7a1b55e0c087	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	3	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-09-04 17:39:03.365017+00
0bb65cea-acdc-4971-a56d-83c5c781bb65	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	4	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-09-04 17:39:03.365017+00
631713ee-131f-4d91-9a30-3cbfeecf859a	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	5	2027	6888	tuition		2026-09-04 17:38:06.072335+00	2026-09-04 17:39:03.365017+00
c189540f-1fc0-4f38-bfcf-fa045ee1348c	b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	8	2026	16100	stationery		2026-09-04 17:38:06.072335+00	2026-09-04 17:39:03.365017+00
d390d62c-2d60-4d36-bf88-f7f0bbfafeeb	b03bceea-2579-43a0-9c08-3a92a6a464b4	8	2026	20000	tuition		2026-09-04 17:38:11.323692+00	2026-09-04 17:39:00.661623+00
058b4c06-fff4-4b78-bd42-60e74f144cc9	b03bceea-2579-43a0-9c08-3a92a6a464b4	9	2026	20000	tuition		2026-09-04 17:38:11.323692+00	2026-09-04 17:39:00.661623+00
414060e0-6ec0-42b0-af04-efc45fa78ed8	b03bceea-2579-43a0-9c08-3a92a6a464b4	10	2026	20000	tuition		2026-09-04 17:38:11.323692+00	2026-09-04 17:39:00.661623+00
8c837d78-67e1-4d0e-b98b-271be1de7976	b03bceea-2579-43a0-9c08-3a92a6a464b4	11	2026	20000	tuition		2026-09-04 17:38:11.323692+00	2026-09-04 17:39:00.661623+00
a44ba6fa-8ef8-408c-9224-5f64aab9f81a	b03bceea-2579-43a0-9c08-3a92a6a464b4	0	2027	20000	tuition		2026-09-04 17:38:11.323692+00	2026-09-04 17:39:00.661623+00
6c3486dc-bc6b-4229-ac43-f3074a3df3cf	b03bceea-2579-43a0-9c08-3a92a6a464b4	1	2027	20000	tuition		2026-09-04 17:38:11.323692+00	2026-09-04 17:39:00.661623+00
971c05f6-3040-4d73-ba47-6b5ab1d0eb36	b03bceea-2579-43a0-9c08-3a92a6a464b4	2	2027	20000	tuition		2026-09-04 17:38:11.323692+00	2026-09-04 17:39:00.661623+00
723189bf-863c-403c-ad9b-840ae608aa35	b03bceea-2579-43a0-9c08-3a92a6a464b4	3	2027	20000	tuition		2026-09-04 17:38:11.323692+00	2026-09-04 17:39:00.661623+00
fa6fb362-3d2a-41e5-bda8-faa9da990a34	b03bceea-2579-43a0-9c08-3a92a6a464b4	4	2027	20000	tuition		2026-09-04 17:38:11.323692+00	2026-09-04 17:39:00.661623+00
31b673bd-09a4-4626-916c-519489dc3d2b	b03bceea-2579-43a0-9c08-3a92a6a464b4	5	2027	20000	tuition		2026-09-04 17:38:11.323692+00	2026-09-04 17:39:00.661623+00
171bee9e-9ba6-4f6f-aad7-e6a9f03555b7	b03bceea-2579-43a0-9c08-3a92a6a464b4	8	2026	23000	stationery		2026-09-04 17:38:11.323692+00	2026-09-04 17:39:00.661623+00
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
6e0a500d-ebbd-431b-a9cb-b1f979bb7842	949be70b-9eb9-433f-a57f-5183e064b10b	8	2026	6888	tuition		2026-09-04 17:38:13.656897+00	2026-09-04 17:39:25.737293+00
96db4e56-efef-42aa-b636-d244e86ff93d	949be70b-9eb9-433f-a57f-5183e064b10b	9	2026	6888	tuition		2026-09-04 17:38:13.656897+00	2026-09-04 17:39:25.737293+00
3cd0dd0e-18e9-48a7-aee4-6bff4099fe4f	949be70b-9eb9-433f-a57f-5183e064b10b	10	2026	6888	tuition		2026-09-04 17:38:13.656897+00	2026-09-04 17:39:25.737293+00
320e2f55-3e12-47bf-a5dc-5520dea08667	949be70b-9eb9-433f-a57f-5183e064b10b	11	2026	6888	tuition		2026-09-04 17:38:13.656897+00	2026-09-04 17:39:25.737293+00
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
e8cf884e-4bfc-43b6-9af3-392a7e240845	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	8	2026	21000	tuition		2026-09-04 17:38:19.481498+00	2026-09-04 17:40:02.509561+00
cd6b8233-f018-4e47-b621-3f7d92abca6d	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	9	2026	21000	tuition		2026-09-04 17:38:19.481498+00	2026-09-04 17:40:02.509561+00
9c57684f-fde2-4391-859e-ac6607020c9b	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	10	2026	21000	tuition		2026-09-04 17:38:19.481498+00	2026-09-04 17:40:02.509561+00
6dc7e814-f7a7-4ba2-8f23-9f8816a27fab	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	11	2026	21000	tuition		2026-09-04 17:38:19.481498+00	2026-09-04 17:40:02.509561+00
6bc5f81c-f0ea-4ac4-936e-fd2335d88ccb	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	0	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-09-04 17:40:02.509561+00
e5008d1a-6e72-47e5-b0a8-a7bc2b3bc6a8	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	1	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-09-04 17:40:02.509561+00
1823433f-c448-4fa8-a45e-61f2e6d66e02	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	2	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-09-04 17:40:02.509561+00
db772aef-2f2a-4d9b-96b8-f82c117ffa74	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	3	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-09-04 17:40:02.509561+00
631e1717-6255-43b9-b979-c6526ee0dc0e	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	4	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-09-04 17:40:02.509561+00
3b4080d8-bff6-4b89-b7c3-8f63799eca7b	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	5	2027	21000	tuition		2026-09-04 17:38:19.481498+00	2026-09-04 17:40:02.509561+00
21f918ff-26d3-44c0-b3ec-087bdf210942	96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	8	2026	23000	stationery		2026-09-04 17:38:19.481498+00	2026-09-04 17:40:02.509561+00
052134ab-b26d-4726-8ab1-e30bc06d5458	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	8	2026	6888	tuition		2026-09-04 17:38:15.904561+00	2026-09-04 17:40:12.249881+00
b4a2ccbb-44cf-4271-a086-a1d2faaf2bfd	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	9	2026	6888	tuition		2026-09-04 17:38:15.904561+00	2026-09-04 17:40:12.249881+00
e2e751ef-eb13-4172-9beb-5f2cc868d427	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	10	2026	6888	tuition		2026-09-04 17:38:15.904561+00	2026-09-04 17:40:12.249881+00
ecda8abc-d1cc-4abc-ade2-06ef5c215919	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	11	2026	6888	tuition		2026-09-04 17:38:15.904561+00	2026-09-04 17:40:12.249881+00
f665f479-d044-488f-9e65-861ceeaade2f	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	0	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-09-04 17:40:12.249881+00
15afd867-ff76-49c2-8e16-cb1f2270a8da	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	1	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-09-04 17:40:12.249881+00
21de7bdf-f73d-45ff-ad78-f1bf4bda1890	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	2	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-09-04 17:40:12.249881+00
52b3f62c-6108-47b5-8e40-b0b2cd44c3c1	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	3	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-09-04 17:40:12.249881+00
2ea806d3-d849-4eaa-8d31-942ea58457d3	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	4	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-09-04 17:40:12.249881+00
f84b80b4-f527-4dee-bf2e-c4acc264af5a	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	5	2027	6888	tuition		2026-09-04 17:38:15.904561+00	2026-09-04 17:40:12.249881+00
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
920b123a-ce21-48ba-9301-73b3ff196865	eca14bfd-cfda-455d-9b2d-d663a18bc4ff	8	2026	16100	stationery		2026-09-04 17:38:07.10008+00	2026-09-04 17:39:14.900136+00
dd4b8624-6cf1-41e5-adaa-42a148590edb	892d355c-8e96-48a6-a07b-41ae8d8d8991	4	2027	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
5a2cc847-920b-48ac-9784-e304dac52406	892d355c-8e96-48a6-a07b-41ae8d8d8991	5	2027	6888	tuition		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
7a0c169d-87f1-42e3-a1cc-2470a77424d0	892d355c-8e96-48a6-a07b-41ae8d8d8991	8	2026	16100	stationery		2026-09-04 17:37:50.099475+00	2026-09-04 17:39:16.124305+00
ad3b7765-0546-4aa7-a05a-4e55ac933d16	b0f5b645-a7aa-491f-a5d2-8747f62d16a6	8	2026	16100	stationery		2026-09-04 17:37:26.130311+00	2026-09-04 17:39:17.166072+00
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
c3aa1c47-0313-45b0-8f24-45f75a89aac4	949be70b-9eb9-433f-a57f-5183e064b10b	0	2027	6888	tuition		2026-09-04 17:38:13.656897+00	2026-09-04 17:39:25.737293+00
eba530ac-c7d9-478e-ba85-e9b6f35863a4	949be70b-9eb9-433f-a57f-5183e064b10b	1	2027	6888	tuition		2026-09-04 17:38:13.656897+00	2026-09-04 17:39:25.737293+00
9145f79f-bba8-4816-9d4c-8e522d640337	949be70b-9eb9-433f-a57f-5183e064b10b	2	2027	6888	tuition		2026-09-04 17:38:13.656897+00	2026-09-04 17:39:25.737293+00
17587a5b-83ff-4008-8be6-3675fcdb4167	949be70b-9eb9-433f-a57f-5183e064b10b	3	2027	6888	tuition		2026-09-04 17:38:13.656897+00	2026-09-04 17:39:25.737293+00
1ccc59d2-480f-473a-8d2d-04debb26985b	949be70b-9eb9-433f-a57f-5183e064b10b	4	2027	6888	tuition		2026-09-04 17:38:13.656897+00	2026-09-04 17:39:25.737293+00
b66f02bf-a006-4ca3-bc24-6a6ada65a14b	949be70b-9eb9-433f-a57f-5183e064b10b	5	2027	6888	tuition		2026-09-04 17:38:13.656897+00	2026-09-04 17:39:25.737293+00
b96843f4-0739-4956-9448-4beb0ddb6281	949be70b-9eb9-433f-a57f-5183e064b10b	8	2026	16100	stationery		2026-09-04 17:38:13.656897+00	2026-09-04 17:39:25.737293+00
374cd7f4-cc4f-47f7-9834-fa6252b0bf6c	357f9e5e-181f-4b06-95db-252eb581ae04	8	2026	23000	stationery		2026-09-04 17:38:06.073279+00	2026-09-04 17:39:28.012558+00
17566eb1-7491-490f-af90-214c9afccec6	cbffbb02-9eaa-4147-a228-e48b67c87c3d	8	2026	23000	stationery		2026-09-04 17:37:51.546158+00	2026-09-04 17:39:32.713313+00
ddc8c0e5-7cd5-4a33-afd0-6fd5b1136091	22b5edc3-541d-4dbe-abe9-c1610045307a	8	2026	23000	stationery		2026-09-04 17:37:53.694024+00	2026-09-04 17:39:37.515807+00
adbb20d1-d9cd-481a-97eb-b9faa1292783	a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	8	2026	23000	stationery		2026-09-04 17:38:17.127156+00	2026-09-04 17:39:38.744787+00
5c32a5b2-b86f-43c5-a91a-f96fc378af71	c30dad44-5385-47a0-a91f-c2bbea984257	8	2026	23000	stationery		2026-09-04 17:37:32.585935+00	2026-09-04 17:39:42.084349+00
c4cc5a91-bf5f-4953-b36c-f6586d391061	5adf38c8-7552-4578-b228-7a2e07b03c3e	8	2026	23000	stationery		2026-09-04 17:37:23.67864+00	2026-09-04 17:39:48.672629+00
ba294110-0f66-44c4-88b6-f5c78f30474c	0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	8	2026	23000	stationery		2026-09-04 17:37:48.967842+00	2026-09-04 17:39:54.318245+00
d5bc3556-c8af-4442-bf84-7f77764c616b	abb1a416-0c28-4a8e-a9af-b17c031d3629	8	2026	23000	stationery		2026-09-04 17:37:47.230621+00	2026-09-04 17:39:56.735548+00
bb450393-c686-49dd-b4f7-fcf9c44b7473	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	4	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-09-04 17:39:59.030503+00
79141f07-901c-4fc6-90cb-64234a213b2c	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	5	2027	21000	tuition		2026-09-04 17:37:56.647497+00	2026-09-04 17:39:59.030503+00
c44940b1-e26b-484f-ad45-4c24327999fe	9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	8	2026	23000	stationery		2026-09-04 17:37:56.647497+00	2026-09-04 17:39:59.030503+00
62933fe1-52fc-4f20-96e4-5298bcc0bde7	5b80a4aa-0051-4eb7-810f-90454a0d3f93	8	2026	23000	stationery		2026-09-04 17:37:33.708031+00	2026-09-04 17:40:00.148391+00
6da8dd4a-7db2-4213-a9a0-baad481c6f10	833fd3bc-5969-487b-bab2-1083d85a635e	8	2026	23000	stationery		2026-09-04 17:37:27.359187+00	2026-09-04 17:40:10.080331+00
f7bee750-1092-4e13-9d66-a5f5ab97a36c	ac4eee62-80f4-44eb-be84-5ab0866bb9d9	8	2026	16100	stationery		2026-09-04 17:38:15.904561+00	2026-09-04 17:40:12.249881+00
9a0cfb7d-b968-411a-ab5c-37d84589d837	904e4741-f119-43d7-af69-fb660cbef2da	4	2027	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
94314f13-ed62-4e2a-ab60-380fe0f56edc	904e4741-f119-43d7-af69-fb660cbef2da	5	2027	19000	tuition		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
ea6024e7-63a3-4fcf-8438-4c38d5f23341	904e4741-f119-43d7-af69-fb660cbef2da	8	2026	23000	stationery		2026-09-04 17:37:57.879919+00	2026-09-04 17:40:13.354636+00
e6848835-1aba-45a0-a82e-aa51af979af2	c737ac9f-9b0e-4d94-9120-cd782dbe6840	8	2026	16100	stationery		2026-09-04 17:40:18.787149+00	2026-09-04 17:40:18.787149+00
64692ae8-15da-4515-94a5-6d224bdc987d	546dcb16-c912-4af7-8a16-1538e66f5ec4	8	2026	16100	stationery		2026-09-04 17:38:01.268611+00	2026-09-04 17:40:23.856472+00
003065a1-3673-4d50-9f22-a2e00ffb755b	0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	8	2026	16100	stationery		2026-09-04 17:37:30.121358+00	2026-09-04 17:40:26.464687+00
eb8938b4-5f05-4353-93eb-158a81e5a54f	eedb292f-fafc-443d-9206-ba5ff1fb9600	8	2026	16100	stationery		2026-09-04 17:37:39.44046+00	2026-09-04 17:40:27.502473+00
91eb7c4f-54a1-4df7-b675-5df9b0be6df9	87c4c0c7-c177-4185-853d-c50eb808b8a2	8	2026	23000	stationery		2026-09-04 17:37:31.363455+00	2026-09-04 17:40:34.039803+00
\.


--
-- Data for Name: payment_lines; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payment_lines (id, payment_id, installment_id, amount) FROM stdin;
ab8d9eb1-9d78-48b8-8a30-de46f311eb63	286ffecc-caa1-4fdd-8a10-b96a8f9aeea6	b5aaf0d8-f6b4-4138-adfe-1b6ac0724014	20000
519c1970-a0f1-41c7-8d82-c43cac131ff5	8c719c79-6e5c-4cef-9b7a-645308678eb0	476b701e-55be-4116-b390-35a162be7c8a	6888
\.


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payments (id, student_id, receipt_no, amount, method, note, paid_on, voided_at, voided_by, void_reason, created_at, created_by) FROM stdin;
286ffecc-caa1-4fdd-8a10-b96a8f9aeea6	e46c5b83-eb14-4515-91c0-5d18e054a0b3	MKB-2026-0001	20000	Kredi kartı		2026-09-04	\N	\N	\N	2026-09-04 17:03:23.884236+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
8c719c79-6e5c-4cef-9b7a-645308678eb0	3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	MKB-2026-0002	6888	Nakit		2026-09-04	\N	\N	\N	2026-09-04 17:41:55.318557+00	cb8e9b95-817c-4697-bd25-3cbedcf6bfe1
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
2026	2	2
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
6634b65e-1e0e-4dfb-a5a2-bf872e04619b	Enes Tekeli	Ferhan	05326203982	İbrahim	05324173982	20000	250000	9	2026-09-04 15:54:30.784+00	2026-09-04 15:53:13.608159+00	2026-09-04 15:54:31.858329+00	\N	\N	2	0
e46c5b83-eb14-4515-91c0-5d18e054a0b3	Enes	ferhan	05324173982	İbrahim	05324179666	20000	25000	9	2026-09-04 17:30:45.078+00	2026-09-04 16:57:37.908934+00	2026-09-04 17:30:46.171416+00	\N	\N	2	0
88d33a87-485c-4478-8baf-36d36cd2eba5	AHMET TUNA ALKAN					97900	23000	8	2026-09-04 17:43:39.738+00	2026-09-04 17:37:48.970755+00	2026-09-04 17:43:40.772065+00	\N	\N	2	0
b5aab5f6-a7d3-48cf-9dc5-aeeb9e7d2e48	AHMET HİLMİ AKÇA					68880	16100	8	\N	2026-09-04 17:38:05.660287+00	2026-09-04 17:39:02.494975+00	\N	\N	2	0
94e211f8-a3de-4212-9a5b-28c49efa70ee	ALİ ASLAN ÇELİK					210000	23000	8	2026-09-04 17:43:47.788+00	2026-09-04 17:37:57.466199+00	2026-09-04 17:43:48.826753+00	\N	\N	2	0
9c7bd627-1ea8-4f5c-84dd-b4727cc6542a	MEHMET ALİ USLUER					68880	16100	8	\N	2026-09-04 17:37:59.732719+00	2026-09-04 17:40:06.101182+00	\N	\N	2	0
4b0ae07c-fbb0-4c2f-8935-e5b470625aa7	ALİ ASLAN ÇELİK					210000	23000	8	\N	2026-09-04 17:37:34.427894+00	2026-09-04 17:39:07.132911+00	\N	\N	2	0
4d796185-e24d-49df-8542-ae0dd4b5be3d	ALİ BARAN ÇUBUKÇU					230000	23000	8	2026-09-04 17:43:54.695+00	2026-09-04 17:38:08.846641+00	2026-09-04 17:43:55.677995+00	\N	\N	2	0
3145e5b1-e8aa-4a90-8c50-0497d77c5240	ALİ BARAN ÇUBUKÇU					230000	23000	8	\N	2026-09-04 17:37:45.184214+00	2026-09-04 17:39:09.359702+00	\N	\N	2	0
66d0aa41-9500-417d-a687-112f28724706	ALİ HAMZA GÜNEY					210000	23000	8	\N	2026-09-04 17:37:22.144267+00	2026-09-04 17:39:11.715712+00	\N	\N	2	0
077249db-e348-4116-98b2-95f106ca5714	ALİ HAMZA GÜNEY					210000	23000	8	\N	2026-09-04 17:37:46.303561+00	2026-09-04 17:39:12.844502+00	\N	\N	2	0
eca14bfd-cfda-455d-9b2d-d663a18bc4ff	ALİHAN KARADAYI					68880	16100	8	\N	2026-09-04 17:38:06.794449+00	2026-09-04 17:39:14.471854+00	\N	\N	2	0
892d355c-8e96-48a6-a07b-41ae8d8d8991	AMİNE ZEHRA ATMACA					68880	16100	8	\N	2026-09-04 17:37:49.790796+00	2026-09-04 17:39:15.726249+00	\N	\N	2	0
b0f5b645-a7aa-491f-a5d2-8747f62d16a6	AMİNE ZEHRA ATMACA					68880	16100	8	\N	2026-09-04 17:37:25.718852+00	2026-09-04 17:39:16.825972+00	\N	\N	2	0
f353d66c-ff94-4c4a-a24b-d2dd50eeb165	TUNAHAN ÜNAL					68880	16100	8	2026-09-04 17:41:09.62+00	2026-09-04 17:38:02.084787+00	2026-09-04 17:41:10.608244+00	\N	\N	2	0
64f005d1-2733-493e-ac45-096a92e4ce99	ARYA YILDIZ					210000	23000	8	\N	2026-09-04 17:37:44.170742+00	2026-09-04 17:39:19.191215+00	\N	\N	2	0
9e6c7b72-866a-4112-aa81-d46c33c924af	AYLA UYUMAZ					220000	23000	8	\N	2026-09-04 17:38:07.909117+00	2026-09-04 17:39:20.221689+00	\N	\N	2	0
6de624ee-13ce-4017-9974-d10eeddbe0c9	AYŞE FERİDE ÇİMENDAĞ					158000	23000	8	\N	2026-09-04 17:37:45.186539+00	2026-09-04 17:39:22.985109+00	\N	\N	2	0
39abbb00-9c1f-47f2-acfd-b503ad5485e0	AYŞE FERİHA İNCE					68880	16100	8	\N	2026-09-04 17:37:50.094567+00	2026-09-04 17:39:24.098394+00	\N	\N	2	0
139186b1-c3cf-447e-bd3f-da13bb385d24	AYŞE MİHRA GENÇ					160000	23000	8	\N	2026-09-04 17:37:42.520562+00	2026-09-04 17:39:26.503688+00	\N	\N	2	0
357f9e5e-181f-4b06-95db-252eb581ae04	AYŞE MİHRA GENÇ					160000	23000	8	\N	2026-09-04 17:38:05.68241+00	2026-09-04 17:39:27.607974+00	\N	\N	2	0
d11e2247-fdc4-493c-910f-b526aeaf09b5	AYŞE REYHAN GENÇ					200000	23000	8	\N	2026-09-04 17:37:44.162209+00	2026-09-04 17:39:28.712526+00	\N	\N	2	0
c98275ac-5c79-424b-a79b-d5e1d6eca1e2	AYŞE REYHAN GENÇ					200000	23000	8	\N	2026-09-04 17:38:07.233933+00	2026-09-04 17:39:29.936581+00	\N	\N	2	0
cbffbb02-9eaa-4147-a228-e48b67c87c3d	AYŞE SARE BUĞUR					97900	23000	8	\N	2026-09-04 17:37:51.121603+00	2026-09-04 17:39:32.399021+00	\N	\N	2	0
7e511a67-c816-48cd-a50e-c14e4fa8251d	BEREN SADEK					200000	23000	8	\N	2026-09-04 17:38:08.947964+00	2026-09-04 17:39:33.534284+00	\N	\N	2	0
7a5e4817-975f-486c-8ef7-682154e664c9	BERİL SARE ŞİMŞEK					190000	23000	8	\N	2026-09-04 17:38:09.906553+00	2026-09-04 17:39:34.747941+00	\N	\N	2	0
22b5edc3-541d-4dbe-abe9-c1610045307a	DEFNE MELEK KOCA					200000	23000	8	\N	2026-09-04 17:37:53.376078+00	2026-09-04 17:39:37.105852+00	\N	\N	2	0
b5968ce5-f397-4d8b-b17b-74cdee83d837	DİLA DEĞİŞİCİ					200000	23000	8	\N	2026-09-04 17:37:54.398068+00	2026-09-04 17:39:39.463089+00	\N	\N	2	0
c30dad44-5385-47a0-a91f-c2bbea984257	DURMUŞ ASAF GÖKTÜRK					225000	23000	8	\N	2026-09-04 17:37:32.180405+00	2026-09-04 17:39:41.706863+00	\N	\N	2	0
ddab46bf-4161-466a-9798-bf18ba05eabb	DURMUŞ ASAF GÖKTÜRK					225000	23000	8	\N	2026-09-04 17:37:55.195149+00	2026-09-04 17:39:42.738928+00	\N	\N	2	0
e8ed4e76-d11d-48ed-b23d-69fa4e1f1031	EDİZ GÜNDÜZ					195000	23000	8	\N	2026-09-04 17:38:04.534199+00	2026-09-04 17:39:44.401093+00	\N	\N	2	0
7fdf808b-82aa-4449-97de-bb0a35ea4bfe	ELİF BÜŞRA DURAK					200000	23000	8	\N	2026-09-04 17:37:58.589711+00	2026-09-04 17:39:45.60245+00	\N	\N	2	0
51d06f92-b878-41b8-91fb-6e645c42aae9	ELİF BÜŞRA DURAK					200000	23000	8	\N	2026-09-04 17:37:35.465931+00	2026-09-04 17:39:47.354726+00	\N	\N	2	0
5adf38c8-7552-4578-b228-7a2e07b03c3e	FARUK TUNA KAVAK					104800	23000	8	\N	2026-09-04 17:37:23.260741+00	2026-09-04 17:39:48.364023+00	\N	\N	2	0
003a81d5-bd31-4912-9da9-ab566a1e9719	FARUK TUNA KAVAK					104800	23000	8	\N	2026-09-04 17:37:47.436212+00	2026-09-04 17:39:49.492265+00	\N	\N	2	0
6f17f66d-e63e-48d8-97ef-5ff88fa376f5	FATMA EFNAN KİZİROĞLU					225000	23000	8	\N	2026-09-04 17:37:41.383562+00	2026-09-04 17:39:50.617269+00	\N	\N	2	0
7e35cbb5-286d-474d-b178-c5dcb0aaa690	FATMA EFNAN KİZİROĞLU					225000	23000	8	\N	2026-09-04 17:38:04.532039+00	2026-09-04 17:39:51.649847+00	\N	\N	2	0
ab10bbdd-890e-44c0-abfe-86f9534c46bf	FEYZA BERA EFE					165000	23000	8	\N	2026-09-04 17:37:24.486769+00	2026-09-04 17:39:52.77697+00	\N	\N	2	0
0feb7ce3-e4fb-4918-aa82-adb3bef35ce3	FEYZA BERA EFE					165000	23000	8	\N	2026-09-04 17:37:48.56268+00	2026-09-04 17:39:53.901883+00	\N	\N	2	0
abb1a416-0c28-4a8e-a9af-b17c031d3629	İLKE LİYA ADIGÜZEL					210000	23000	8	\N	2026-09-04 17:37:46.874948+00	2026-09-04 17:39:56.246377+00	\N	\N	2	0
c5386f4e-6c75-482e-9a05-9499092c0731	İLKE LİYA ADIGÜZEL					210000	23000	8	\N	2026-09-04 17:38:09.892425+00	2026-09-04 17:39:57.483341+00	\N	\N	2	0
9fa7e1aa-4f68-4f9e-9ab2-63e00ba5cf67	İPEK ÖZYÜREK					210000	23000	8	\N	2026-09-04 17:37:56.239932+00	2026-09-04 17:39:58.7174+00	\N	\N	2	0
5b80a4aa-0051-4eb7-810f-90454a0d3f93	İPEK ÖZYÜREK					210000	23000	8	\N	2026-09-04 17:37:33.301468+00	2026-09-04 17:39:59.743972+00	\N	\N	2	0
f9757803-cf60-4b40-9251-eae885b4c80f	KARAN ALİ BARUT					200000	23000	8	\N	2026-09-04 17:38:03.313026+00	2026-09-04 17:40:00.984739+00	\N	\N	2	0
11464874-f02c-49e7-83a1-d32b9d1d6c48	KEREM ÇETİNHAN					210000	23000	8	\N	2026-09-04 17:37:55.989897+00	2026-09-04 17:40:03.266951+00	\N	\N	2	0
9baa20c6-4f65-49d3-9e46-8f19d6334329	ADEN KORK					188640	23000	8	\N	2026-09-04 17:37:43.104755+00	2026-09-04 17:40:05.515332+00	\N	\N	2	0
fda0d310-9183-4c6c-904d-ff5bba6793fc	MEHMET ALİ USLUER					68880	16100	8	\N	2026-09-04 17:37:36.678767+00	2026-09-04 17:40:07.317547+00	\N	\N	2	0
c68b7ea1-24d2-430a-8f12-f5fce33a36fc	MEHMET SELİM ÖZDEMİR					210000	23000	8	\N	2026-09-04 17:37:50.806446+00	2026-09-04 17:40:08.541867+00	\N	\N	2	0
833fd3bc-5969-487b-bab2-1083d85a635e	MEHMET SELİM ÖZDEMİR					210000	23000	8	\N	2026-09-04 17:37:26.949546+00	2026-09-04 17:40:09.67135+00	\N	\N	2	0
904e4741-f119-43d7-af69-fb660cbef2da	ÖMER SEFA ŞENGÜL					190000	23000	8	\N	2026-09-04 17:37:57.502136+00	2026-09-04 17:40:12.957051+00	\N	\N	2	0
b3f1dc6f-f85a-45d8-bd2b-8750276118e0	ÖMER YILDIZ					68880	16100	8	\N	2026-09-04 17:37:51.844207+00	2026-09-04 17:40:15.202767+00	\N	\N	2	0
c7d9ce0b-2f29-4985-a597-ee8f7708c5ad	ÖMER YILDIZ					68880	16100	8	\N	2026-09-04 17:37:28.179396+00	2026-09-04 17:40:16.223379+00	\N	\N	2	0
922db9a0-e7c9-45c9-99c9-d8d260b35463	SARE KARAKAŞ					68880	16100	8	\N	2026-09-04 17:37:58.598616+00	2026-09-04 17:40:19.517782+00	\N	\N	2	0
bb4f55f0-80eb-4155-8e9e-9c8e3378cbe3	SELİM TALHA ÖZMEN					210000	23000	8	\N	2026-09-04 17:37:59.73002+00	2026-09-04 17:40:20.733553+00	\N	\N	2	0
49ff4553-e25d-415d-8dd9-4543f8fba045	AHMET EYMEN ARSLAN					200000	23000	8	2026-09-04 17:43:24.781+00	2026-09-04 17:37:47.946129+00	2026-09-04 17:43:25.748485+00	\N	\N	2	0
546dcb16-c912-4af7-8a16-1538e66f5ec4	SÜLEYMAN FEHMİ BALCI					68880	16100	8	\N	2026-09-04 17:38:00.957182+00	2026-09-04 17:40:23.528404+00	\N	\N	2	0
0497efd0-0b65-43dd-b1f4-68adc74f0e0b	SÜLEYMAN FEHMİ BALCI					68880	16100	8	2026-09-04 17:41:23.037+00	2026-09-04 17:37:37.805542+00	2026-09-04 17:41:24.015756+00	\N	\N	2	0
0dbc0f2c-37eb-4116-8d4e-ea165bc337dd	TALHA ENES YILMAZ					68880	16100	8	\N	2026-09-04 17:37:29.736721+00	2026-09-04 17:40:26.049391+00	\N	\N	2	0
eedb292f-fafc-443d-9206-ba5ff1fb9600	TUNAHAN ÜNAL					68880	16100	8	\N	2026-09-04 17:37:39.034825+00	2026-09-04 17:40:27.178466+00	\N	\N	2	0
3e07bf2e-3802-4f8a-83ce-bc022c18da32	URAS HAMZA YILDIZ					210000	23000	8	\N	2026-09-04 17:38:00.950463+00	2026-09-04 17:40:29.349919+00	\N	\N	2	0
8603d6ee-0683-47bf-8d9f-227c38914369	ZEYNEP AKÇA ŞİMŞEK					210000	23000	8	2026-09-04 17:40:22.873+00	2026-09-04 17:37:54.085887+00	2026-09-04 17:40:32.731162+00	\N	\N	2	0
60614cac-4e0e-4901-9b0c-fc9669fc1367	YAHYA BURAK ALÇİÇEK					210000	23000	8	\N	2026-09-04 17:38:03.310762+00	2026-09-04 17:40:31.699584+00	\N	\N	2	0
d8ae4d82-c71a-4ec1-bdb2-82239ba3ce22	YAHYA BURAK ALÇİÇEK					210000	23000	8	2026-09-04 17:40:31.023+00	2026-09-04 17:37:40.17716+00	2026-09-04 17:40:31.988897+00	\N	\N	2	0
87c4c0c7-c177-4185-853d-c50eb808b8a2	ZEYNEP AKÇA ŞİMŞEK					210000	23000	8	\N	2026-09-04 17:37:30.946345+00	2026-09-04 17:40:33.731967+00	\N	\N	2	0
888bafa8-04ef-4fe1-bd35-1641e3617464	ZEYNEP YILMAZ					210000	23000	8	\N	2026-09-04 17:38:02.076872+00	2026-09-04 17:40:34.868428+00	\N	\N	2	0
ba4c3a61-63b7-4ce3-8569-347cf7bf3f47	ARYA YILDIZ					210000	23000	8	2026-09-04 17:40:56.664+00	2026-09-04 17:37:19.794907+00	2026-09-04 17:40:57.63948+00	\N	\N	2	0
acffe226-c8c6-4479-8995-805625673b97	DEFNE CİHAN					180000	23000	8	\N	2026-09-04 17:38:10.995771+00	2026-09-04 17:39:35.875239+00	\N	\N	2	0
8be32c92-92cd-487e-9075-e7190b0c15ef	OSMAN FEZA KAYA					210000	23000	8	\N	2026-09-04 17:38:13.267578+00	2026-09-04 17:40:17.454965+00	\N	\N	2	0
949be70b-9eb9-433f-a57f-5183e064b10b	AYŞE FERİHA İNCE					68880	16100	8	\N	2026-09-04 17:38:13.263751+00	2026-09-04 17:39:25.328096+00	\N	\N	2	0
a40fb66b-a8a3-49e9-a760-7cc73bf6dcc9	DEFNE MELEK KOCA					200000	23000	8	\N	2026-09-04 17:38:16.737422+00	2026-09-04 17:39:38.337032+00	\N	\N	2	0
b03bceea-2579-43a0-9c08-3a92a6a464b4	AHMET EYMEN ARSLAN					200000	23000	8	\N	2026-09-04 17:38:10.996364+00	2026-09-04 17:40:07.856168+00	\N	\N	2	0
ac4eee62-80f4-44eb-be84-5ab0866bb9d9	MERYEM BEDİA TUNCER					68880	16100	8	\N	2026-09-04 17:38:15.589046+00	2026-09-04 17:40:11.936005+00	\N	\N	2	0
c737ac9f-9b0e-4d94-9120-cd782dbe6840	SARE KARAKAŞ					68880	16100	8	\N	2026-09-04 17:38:21.330451+00	2026-09-04 17:40:18.478236+00	\N	\N	2	0
d94575ea-bb76-4d22-aedd-947b0bdc2ee0	DİLA DEĞİŞİCİ					200000	23000	8	\N	2026-09-04 17:38:17.845859+00	2026-09-04 17:39:40.595256+00	\N	\N	2	0
3dd8b9e3-2ece-49f6-b479-6e57d05d45cc	GÜLDEHAN KUL					68880	16100	8	\N	2026-09-04 17:38:12.11763+00	2026-09-04 17:39:55.21707+00	\N	\N	2	0
53436d14-e337-463e-af78-280914b287f5	MAYSA SÖNMEZ					210000	23000	8	\N	2026-09-04 17:38:14.463741+00	2026-09-04 17:40:04.8997+00	\N	\N	2	0
3b7b7040-8851-4651-9b39-bb41f8af71de	ÖMER SEFA ŞENGÜL					190000	23000	8	\N	2026-09-04 17:38:20.196726+00	2026-09-04 17:40:14.078533+00	\N	\N	2	0
e85e7f7f-1def-4285-8988-fbf8bf7f5146	AHMET TUNA ALKAN					97900	23000	8	\N	2026-09-04 17:38:12.129348+00	2026-09-04 17:39:05.570998+00	\N	\N	2	0
de9602d9-e0b5-4b3f-a7aa-90cfefa5eb4f	AYŞE FERİDE ÇİMENDAĞ					158000	23000	8	\N	2026-09-04 17:37:21.01022+00	2026-09-04 17:39:21.761879+00	\N	\N	2	0
4ff328f0-d7c0-4e05-86a4-e693291f4441	AYŞE SARE BUĞUR					97900	23000	8	\N	2026-09-04 17:38:14.468095+00	2026-09-04 17:39:31.172906+00	\N	\N	2	0
1a349b89-d1d3-49e5-9abe-4df1bb4e84a6	aaaaa					120000	0	9	2026-09-04 17:39:37.812+00	2026-09-04 17:39:09.468453+00	2026-09-04 17:39:38.771565+00	\N	\N	2	0
4e6e62aa-2a80-404e-b569-03a44e186fea	aaaaa					120000	0	9	2026-09-04 17:39:44.371+00	2026-09-04 17:39:11.396729+00	2026-09-04 17:39:45.329504+00	\N	\N	2	0
96e8ef9f-2d53-43d6-8c4c-1f7e3d028eb0	KEREM ÇETİNHAN					210000	23000	8	\N	2026-09-04 17:38:19.076214+00	2026-09-04 17:40:02.124644+00	\N	\N	2	0
44bc66ea-43a9-4d4b-8384-109afdd6bc77	MERYEM BEDİA TUNCER					68880	16100	8	\N	2026-09-04 17:37:52.240349+00	2026-09-04 17:40:10.79674+00	\N	\N	2	0
9c434588-21de-41af-9407-9f4633482805	TALHA ENES YILMAZ					68880	16100	8	2026-09-04 17:41:16.604+00	2026-09-04 17:37:52.960786+00	2026-09-04 17:41:17.576185+00	\N	\N	2	0
8cf4a0a4-035c-4431-815d-0d361ac3cd92	ADEN KORK					188640	23000	8	2026-09-04 17:43:08.194+00	2026-09-04 17:37:18.537945+00	2026-09-04 17:43:09.429635+00	\N	\N	2	0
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
-- Name: FUNCTION can_use(); Type: ACL; Schema: public; Owner: -
--

REVOKE ALL ON FUNCTION public.can_use() FROM PUBLIC;
GRANT ALL ON FUNCTION public.can_use() TO authenticated;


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

\unrestrict pMe2wYdNer3X6190g0tPmZdBw1dDGeUrz7D3P9yejy9Nmz6RzFhggRCTv8MA9wF

