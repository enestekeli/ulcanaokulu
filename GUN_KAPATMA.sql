-- CANLI_IYILESTIRME.sql sonrasinda uygulanir. Mevcut gunler acik kalir.
begin;
set local lock_timeout = '10s';

create table if not exists public.day_closures (
  school_id smallint not null references public.schools(id),
  day date not null,
  closed boolean not null default false,
  version bigint not null default 1,
  closed_at timestamptz,
  closed_by uuid references auth.users(id),
  closed_by_name text,
  reopened_at timestamptz,
  reopened_by uuid references auth.users(id),
  primary key(school_id,day)
);
alter table public.day_closures enable row level security;
revoke all on public.day_closures from public, anon, authenticated;
grant select on public.day_closures to authenticated;
drop policy if exists day_closures_read on public.day_closures;
create policy day_closures_read on public.day_closures for select to authenticated
using ((select public.can_use()) and school_id=(select public.current_school_id()));
drop trigger if exists trg_sync_revision on public.day_closures;
create trigger trg_sync_revision after insert or update or delete on public.day_closures
for each statement execute function app_private.bump_revision();

-- Ayni okul/gun icin kapanis ve odeme TEK kilidi kullanir.
-- RPC girisinde, ogrenci ve sync_revision kilitlerinden once alinmalidir.
create or replace function app_private.lock_payment_day(p_school smallint,p_day date)
returns void language plpgsql set search_path = '' as $$
begin
  if p_school is null or p_day is null then raise exception 'Gecersiz odeme gunu'; end if;
  perform pg_catalog.pg_advisory_xact_lock(634000 + p_school::integer, p_day - date '2000-01-01');
end $$;

create or replace function app_private.assert_payment_day_open(p_school smallint,p_day date)
returns void language plpgsql security definer set search_path = '' as $$
begin
  perform app_private.lock_payment_day(p_school,p_day);
  if exists(select 1 from public.day_closures where school_id=p_school and day=p_day and closed) then
    raise exception 'Gun kapali. Once yonetici gunu yeniden acmali.' using errcode='PDC01';
  end if;
end $$;

create or replace function public.set_day_closed(p_day date,p_closed boolean,p_expected_version bigint default 0)
returns jsonb language plpgsql security definer set search_path = '' as $$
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

-- Tablo tetikleyicileri gelecekte eklenen bir RPC'nin kilidi atlamasini da engeller.
create or replace function app_private.guard_payment_day()
returns trigger language plpgsql security definer set search_path = '' as $$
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
drop trigger if exists trg_guard_payment_day on public.payments;
create trigger trg_guard_payment_day before insert or update or delete on public.payments
for each row execute function app_private.guard_payment_day();

create or replace function app_private.guard_payment_line_day()
returns trigger language plpgsql security definer set search_path = '' as $$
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
drop trigger if exists trg_guard_payment_line_day on public.payment_lines;
create trigger trg_guard_payment_line_day before insert or update or delete on public.payment_lines
for each row execute function app_private.guard_payment_line_day();

create or replace function public.record_payment_once(p_request_id uuid,p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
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

create or replace function public.void_payment(p_payment_id uuid,p_reason text)
returns void language plpgsql security definer set search_path = '' as $$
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

create or replace function public.sync_state(p_revision text default null,p_data boolean default true)
returns jsonb language plpgsql stable security invoker set search_path = '' as $$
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

revoke all on function public.set_day_closed(date,boolean,bigint) from public,anon;
grant execute on function public.set_day_closed(date,boolean,bigint) to authenticated;
revoke all on all functions in schema app_private from public,anon,authenticated;
do $$
begin
  if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='day_closures') then
    alter publication supabase_realtime add table public.day_closures;
  end if;
end $$;
-- Surumu arttir: acik istemciler yeni alanlari tek seferde alsin.
update app_private.sync_revision set version=version+1 where id=1;
notify pgrst,'reload schema';
commit;
