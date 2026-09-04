--
-- PostgreSQL database dump
--

\restrict L8aazx2kHkDfhlyVPxto4ROWF4tNdE0TDMnQ6r8T0ivELgkhnSYT9y3IcdquKMZ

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
DROP POLICY IF EXISTS profiles_admin_write ON public.profiles;
DROP POLICY IF EXISTS profiles_admin_read ON public.profiles;
DROP POLICY IF EXISTS payments_read ON public.payments;
DROP POLICY IF EXISTS payment_lines_read ON public.payment_lines;
DROP POLICY IF EXISTS installments_read ON public.installments;
DROP POLICY IF EXISTS installments_admin_write ON public.installments;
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
ALTER TABLE IF EXISTS ONLY public.app_control DROP CONSTRAINT IF EXISTS app_control_updated_by_fkey;
DROP TRIGGER IF EXISTS trg_students_touch ON public.students;
DROP TRIGGER IF EXISTS trg_student_school ON public.students;
DROP TRIGGER IF EXISTS trg_profiles_touch ON public.profiles;
DROP TRIGGER IF EXISTS trg_installments_touch ON public.installments;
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
ALTER TABLE IF EXISTS ONLY public.app_control DROP CONSTRAINT IF EXISTS app_control_pkey;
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
DROP TABLE IF EXISTS public.app_control;
DROP FUNCTION IF EXISTS public.void_payment(p_payment_id uuid, p_reason text);
DROP FUNCTION IF EXISTS public.touch_updated_at();
DROP FUNCTION IF EXISTS public.set_student_school();
DROP FUNCTION IF EXISTS public.rls_auto_enable();
DROP FUNCTION IF EXISTS public.record_payment(p_student_id uuid, p_method text, p_note text, p_lines jsonb, p_rebalance jsonb, p_paid_on date);
DROP FUNCTION IF EXISTS public.next_receipt_number();
DROP FUNCTION IF EXISTS public.is_admin();
DROP FUNCTION IF EXISTS public.handle_new_user();
DROP FUNCTION IF EXISTS public.current_school_id();
DROP FUNCTION IF EXISTS public.current_role_name();
DROP FUNCTION IF EXISTS public.can_use();
DROP FUNCTION IF EXISTS public.app_enabled();
DROP SCHEMA IF EXISTS public;
--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';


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
    SET search_path TO 'public'
    AS $$
begin
  insert into public.profiles (id, full_name, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.email),
    coalesce(new.raw_user_meta_data ->> 'role', 'personel')
  )
  on conflict (id) do nothing;
  return new;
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
    SET search_path TO 'public'
    AS $$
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
-- Name: void_payment(uuid, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.void_payment(p_payment_id uuid, p_reason text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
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
end $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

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
-- Data for Name: app_control; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.app_control (id, db_enabled, message, updated_at, updated_by) FROM stdin;
1	t		2026-09-04 14:47:33.955503+00	\N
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
\.


--
-- Data for Name: payment_lines; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payment_lines (id, payment_id, installment_id, amount) FROM stdin;
\.


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payments (id, student_id, receipt_no, amount, method, note, paid_on, voided_at, voided_by, void_reason, created_at, created_by) FROM stdin;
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

COPY public.students (id, name, mother_name, mother_phone, father_name, father_phone, total_fee, stationery_fee, start_month, archived_at, created_at, updated_at, created_by, updated_by, school_id) FROM stdin;
6634b65e-1e0e-4dfb-a5a2-bf872e04619b	Enes Tekeli	Ferhan	05326203982	İbrahim	05324173982	20000	250000	9	2026-09-04 15:54:30.784+00	2026-09-04 15:53:13.608159+00	2026-09-04 15:54:31.858329+00	\N	\N	2
\.


--
-- Name: schools_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.schools_id_seq', 1, false);


--
-- Name: app_control app_control_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_control
    ADD CONSTRAINT app_control_pkey PRIMARY KEY (id);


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
-- Name: students trg_students_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_students_touch BEFORE UPDATE ON public.students FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: app_control app_control_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_control
    ADD CONSTRAINT app_control_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id);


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
-- Name: app_control; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.app_control ENABLE ROW LEVEL SECURITY;

--
-- Name: app_control app_control_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY app_control_admin_write ON public.app_control FOR UPDATE TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());


--
-- Name: app_control app_control_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY app_control_read ON public.app_control FOR SELECT TO authenticated USING (true);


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

CREATE POLICY profiles_admin_read ON public.profiles FOR SELECT TO authenticated USING (public.is_admin());


--
-- Name: profiles profiles_admin_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY profiles_admin_write ON public.profiles TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());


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

CREATE POLICY students_admin_write ON public.students TO authenticated USING ((public.is_admin() AND (school_id = public.current_school_id()))) WITH CHECK ((public.is_admin() AND (school_id = public.current_school_id())));


--
-- Name: students students_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY students_read ON public.students FOR SELECT TO authenticated USING ((public.can_use() AND (school_id = public.current_school_id())));


--
-- PostgreSQL database dump complete
--

\unrestrict L8aazx2kHkDfhlyVPxto4ROWF4tNdE0TDMnQ6r8T0ivELgkhnSYT9y3IcdquKMZ

