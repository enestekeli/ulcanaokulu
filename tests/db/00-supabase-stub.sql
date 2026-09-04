-- Supabase'in sagladigi parcalarin yerel taklidi. Sema dosyasina dokunmuyoruz.
create role anon nologin;
create role authenticated nologin;
create schema if not exists auth;

create table auth.users (
  id                 uuid primary key default gen_random_uuid(),
  email              text unique,
  raw_user_meta_data jsonb not null default '{}'::jsonb
);

-- Supabase'de JWT'den gelir; testte oturum degiskeninden okuyoruz.
create or replace function auth.uid() returns uuid language sql stable as $fn$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$fn$;

grant usage on schema auth to anon, authenticated;
grant select on auth.users to authenticated;
