begin;
set local lock_timeout = '10s';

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

notify pgrst, 'reload schema';
commit;
