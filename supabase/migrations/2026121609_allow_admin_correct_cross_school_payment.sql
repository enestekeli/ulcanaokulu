begin;
set local lock_timeout = '10s';

-- 1. Admin tum okullarin ogrenci/taksit/odeme kayitlarini okuyup yazabilsin
drop policy if exists students_read on public.students;
create policy students_read on public.students for select to authenticated
using ((select public.can_use()) and ((select public.is_admin()) or school_id = (select public.current_school_id())));

drop policy if exists students_admin_write on public.students;
create policy students_admin_write on public.students for all to authenticated
using ((select public.is_admin()) or ((select public.can_use()) and school_id = (select public.current_school_id())))
with check ((select public.is_admin()) or ((select public.can_use()) and school_id = (select public.current_school_id())));

drop policy if exists installments_read on public.installments;
create policy installments_read on public.installments for select to authenticated
using (
  (select public.can_use()) and (
    (select public.is_admin()) or exists (
      select 1 from public.students s
      where s.id = installments.student_id
        and s.school_id = (select public.current_school_id())
    )
  )
);

drop policy if exists installments_admin_write on public.installments;
create policy installments_admin_write on public.installments for all to authenticated
using (
  (select public.is_admin()) or exists (
    select 1 from public.students s
    where s.id = installments.student_id
      and s.school_id = (select public.current_school_id())
  )
)
with check (
  (select public.is_admin()) or exists (
    select 1 from public.students s
    where s.id = installments.student_id
      and s.school_id = (select public.current_school_id())
  )
);

drop policy if exists payments_read on public.payments;
create policy payments_read on public.payments for select to authenticated
using (
  (select public.can_use()) and (
    (select public.is_admin()) or exists (
      select 1 from public.students s
      where s.id = payments.student_id
        and s.school_id = (select public.current_school_id())
    )
  )
);

drop policy if exists payment_lines_read on public.payment_lines;
create policy payment_lines_read on public.payment_lines for select to authenticated
using (
  (select public.can_use()) and (
    (select public.is_admin()) or exists (
      select 1
      from public.payments p
      join public.students s on s.id = p.student_id
      where p.id = payment_lines.payment_id
        and s.school_id = (select public.current_school_id())
    )
  )
);

-- 2. validate_student_plan: admin icin tum okullarda calissin
create or replace function public.validate_student_plan(p_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  s public.students;
  t bigint;
  k bigint;
begin
  if not public.can_use() then
    raise exception 'Yetkisiz' using errcode = '42501';
  end if;

  select * into s
    from public.students
   where id = p_id
     and (public.is_admin() or school_id = public.current_school_id());

  if not found then
    raise exception 'Ogrenci bulunamadi' using errcode = '42501';
  end if;

  select coalesce(sum(amount) filter (where type = 'tuition'), 0),
         coalesce(sum(amount) filter (where type = 'stationery'), 0)
    into t, k
    from public.installments
   where student_id = p_id;

  if t <> s.total_fee or k <> s.stationery_fee then
    raise exception 'Taksit toplami egitim/kirtasiye ucretiyle uyusmuyor' using errcode = '23514';
  end if;

  if exists (select 1 from public.installment_state where student_id = p_id and paid_amount > amount) then
    raise exception 'Taksit tutari odenmis tutardan dusuk olamaz' using errcode = '23514';
  end if;
end $$;

-- 3. void_payment: admin tum okullardaki odemeleri iptal edebilsin
create or replace function public.void_payment(p_payment_id uuid, p_reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_student uuid;
begin
  if auth.uid() is null or not public.is_admin() then
    raise exception 'Yetkisiz' using errcode = '42501';
  end if;

  select s.id into v_student
    from public.students s
    join public.payments p on p.student_id = s.id
   where p.id = p_payment_id
     and (public.is_admin() or s.school_id = public.current_school_id())
   for update of s;

  if v_student is null then
    raise exception 'Odeme bulunamadi' using errcode = '42501';
  end if;

  update public.payments
     set voided_at = now(),
         voided_by = auth.uid(),
         void_reason = coalesce(p_reason, '')
   where id = p_payment_id
     and voided_at is null;

  if not found then
    raise exception 'Odeme zaten iptal edilmis';
  end if;
end $$;

-- 4. correct_payment: admin tum okullardaki makbuzlari duzenleyebilsin
create or replace function public.correct_payment(
  p_payment_id uuid,
  p_expected_version bigint,
  p_payload jsonb
)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_student  uuid;
  v_school   smallint;
  v_day      date;
  v_version  bigint;
  v_result   jsonb;
begin
  if auth.uid() is null or not public.is_admin() then
    raise exception 'Yetkisiz' using errcode = '42501';
  end if;

  select s.id, s.school_id, p.paid_on
    into v_student, v_school, v_day
    from public.students s
    join public.payments p on p.student_id = s.id
   where p.id = p_payment_id
     and p.voided_at is null
     and s.archived_at is null
     and (public.is_admin() or s.school_id = public.current_school_id());

  if v_student is null then
    raise exception 'Tahsilat bulunamadi veya iptal edilmis';
  end if;

  perform app_private.assert_payment_day_open(v_school, v_day);

  select version into v_version
    from public.students
   where id = v_student
     for update;

  if p_expected_version is null or v_version <> p_expected_version then
    raise exception 'Kayit baska bilgisayarda degisti. Listeyi yenileyin.' using errcode = '40001';
  end if;

  if (p_payload->>'p_student_id')::uuid is distinct from v_student then
    raise exception 'Ogrenci degistirilemez';
  end if;

  perform public.void_payment(p_payment_id, 'Tahsilat duzeltildi; yeni makbuz olusturuldu');

  select jsonb_build_object('payment_id', p.payment_id, 'receipt_no', p.receipt_no)
    into v_result
    from public.record_payment(
      v_student,
      p_payload->>'p_method',
      coalesce(p_payload->>'p_note', ''),
      p_payload->'p_lines',
      coalesce(p_payload->'p_rebalance', '[]'::jsonb),
      v_day
    ) p;

  perform public.validate_student_plan(v_student);
  return v_result;
end $$;

revoke all on function public.correct_payment(uuid, bigint, jsonb) from public, anon;
grant execute on function public.correct_payment(uuid, bigint, jsonb) to authenticated;
grant execute on function public.void_payment(uuid, text) to authenticated;
grant execute on function public.validate_student_plan(uuid) to authenticated;

notify pgrst, 'reload schema';
commit;
