begin;
set local lock_timeout = '10s';

-- 1. Oyun grubu ogrencileri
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

-- Yeni kayitta school_id bos gelirse kullanicinin aktif okulunu ata
create or replace function public.set_playgroup_student_school()
returns trigger language plpgsql security definer set search_path = public as $$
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

drop trigger if exists trg_playgroup_student_school on public.playgroup_students;
create trigger trg_playgroup_student_school
  before insert on public.playgroup_students
  for each row execute function public.set_playgroup_student_school();

-- 2. Oyun grubu haftalik katilim ve odeme kayitlari
create table if not exists public.playgroup_weeks (
  id          uuid primary key default gen_random_uuid(),
  school_id   smallint not null references public.schools(id),
  student_id  uuid not null references public.playgroup_students(id) on delete cascade,
  week_key    date not null, -- Haftanin pazartesi gunu (YYYY-MM-DD)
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

create or replace function public.set_playgroup_week_school()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.school_id is null then
    select school_id into new.school_id
    from public.playgroup_students where id = new.student_id;
  end if;
  if new.school_id is null then
    select school_id into new.school_id
    from public.profiles where id = auth.uid();
  end if;
  return new;
end $$;

drop trigger if exists trg_playgroup_week_school on public.playgroup_weeks;
create trigger trg_playgroup_week_school
  before insert on public.playgroup_weeks
  for each row execute function public.set_playgroup_week_school();

-- 3. RLS politikalari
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

-- 4. Canli senkronizasyon tetikleyicileri (app_private.bump_revision mevcutsa)
do $$
declare t text;
begin
  if exists (select 1 from pg_proc where proname = 'bump_revision') then
    foreach t in array array['playgroup_students', 'playgroup_weeks'] loop
      execute format('drop trigger if exists trg_sync_revision on public.%I', t);
      execute format(
        'create trigger trg_sync_revision after insert or update or delete on public.%I for each statement execute function app_private.bump_revision()',
        t
      );
    end loop;
  end if;
end $$;

notify pgrst, 'reload schema';
commit;
