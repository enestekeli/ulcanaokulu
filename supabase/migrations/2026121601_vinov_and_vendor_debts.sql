begin;
set local lock_timeout = '10s';

-- 1. Vinovlu ogrenci kolonu
alter table public.students
  add column if not exists is_vinov boolean not null default false;

-- 2. Sirketlere olan cari borclar tablosu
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
    public.can_use() and school_id = public.current_school_id()
  )
  with check (
    public.can_use() and school_id = public.current_school_id()
  );

grant select, insert, update, delete on public.vendor_debts to authenticated;

notify pgrst, 'reload schema';
commit;
