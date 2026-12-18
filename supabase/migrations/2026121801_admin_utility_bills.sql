begin;
set local lock_timeout = '10s';

-- 1. Okul bazli sayac / abonelik tanimlari (bir okulda birden fazla olabilir)
create table if not exists public.utility_meters (
  id             uuid primary key default gen_random_uuid(),
  school_id      smallint not null references public.schools(id) on delete cascade,
  utility_type   text not null check (utility_type in ('electricity', 'water', 'gas')),
  label          text not null check (length(btrim(label)) > 0),
  subscriber_no  text not null default '',
  unit           text not null check (unit in ('kWh', 'm3')),
  active         boolean not null default true,
  created_by     uuid references auth.users(id),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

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
  created_by     uuid references auth.users(id),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (meter_id, bill_year, bill_month)
);

create index if not exists idx_utility_bills_lookup
  on public.utility_bills(school_id, utility_type, bill_year, bill_month);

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
