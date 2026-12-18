begin;
set local lock_timeout = '10s';

-- 0. updated_at fonksiyonu yoksa olustur (trigger hatasini onler)
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- 1. Okul bazli sayac / abonelik tanimlari (bir okulda birden fazla olabilir)
create table if not exists public.utility_meters (
  id             uuid primary key default gen_random_uuid(),
  school_id      smallint not null references public.schools(id) on delete cascade,
  utility_type   text not null check (utility_type in ('electricity', 'water', 'gas')),
  label          text not null check (length(btrim(label)) > 0),
  subscriber_no  text not null default '',
  unit           text not null check (unit in ('kWh', 'm3')),
  active         boolean not null default true,
  created_by     uuid default auth.uid() references auth.users(id),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

alter table public.utility_meters
  alter column created_by set default auth.uid();

create index if not exists idx_utility_meters_school on public.utility_meters(school_id, utility_type);

-- 2. Donemlik fatura kayitlari
create table if not exists public.utility_bills (
  id             uuid primary key default gen_random_uuid(),
  school_id      smallint not null references public.schools(id) on delete cascade,
  meter_id       uuid not null references public.utility_meters(id) on delete cascade,
  utility_type   text not null check (utility_type in ('electricity', 'water', 'gas')),
  bill_year      smallint not null check (bill_year between 2020 and 2100),
  bill_month     smallint not null check (bill_month between 1 and 12),
  season         text not null check (season in ('winter', 'summer', 'shoulder')),
  consumption    numeric(12, 2) not null check (consumption >= 0),
  amount         numeric(12, 2) not null check (amount >= 0),
  unit_price     numeric(12, 4) generated always as (
                   case when consumption > 0 then round(amount / consumption, 4) else 0 end
                 ) stored,
  due_date       date,
  paid_at        date,
  note           text not null default '',
  created_by     uuid default auth.uid() references auth.users(id),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (meter_id, bill_year, bill_month)
);

alter table public.utility_bills
  alter column created_by set default auth.uid();

create index if not exists idx_utility_bills_lookup
  on public.utility_bills(school_id, utility_type, bill_year, bill_month);

-- Fatura kaydindaki okul ve turu sayacla eslestir
create or replace function public.sync_utility_bill_meter_meta()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_meter public.utility_meters;
begin
  select * into v_meter
    from public.utility_meters
   where id = new.meter_id;

  if not found then
    raise exception 'Sayac bulunamadi: %', new.meter_id using errcode = '23503';
  end if;

  new.school_id := v_meter.school_id;
  new.utility_type := v_meter.utility_type;
  return new;
end;
$$;

drop trigger if exists trg_utility_bills_meter_meta on public.utility_bills;
create trigger trg_utility_bills_meter_meta
  before insert or update on public.utility_bills
  for each row execute function public.sync_utility_bill_meter_meta();

-- updated_at tetikleyicileri
drop trigger if exists trg_utility_meters_touch on public.utility_meters;
create trigger trg_utility_meters_touch before update on public.utility_meters
  for each row execute function public.touch_updated_at();

drop trigger if exists trg_utility_bills_touch on public.utility_bills;
create trigger trg_utility_bills_touch before update on public.utility_bills
  for each row execute function public.touch_updated_at();

-- 3. RLS: SADECE ADMIN erisebilir
alter table public.utility_meters enable row level security;
alter table public.utility_bills enable row level security;

drop policy if exists utility_meters_admin_all on public.utility_meters;
create policy utility_meters_admin_all on public.utility_meters
  for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists utility_bills_admin_all on public.utility_bills;
create policy utility_bills_admin_all on public.utility_bills
  for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

grant select, insert, update, delete on public.utility_meters, public.utility_bills to authenticated;

notify pgrst, 'reload schema';
commit;
