begin;
set local lock_timeout = '10s';

drop policy if exists vendor_debts_select on public.vendor_debts;
drop policy if exists vendor_debts_write on public.vendor_debts;
drop index if exists public.idx_vendor_debts_school;
drop table if exists public.vendor_debts cascade;

notify pgrst, 'reload schema';
commit;
