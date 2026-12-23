begin;

create or replace function public.save_student_graph(
  p_student jsonb,
  p_installments jsonb,
  p_expected_version bigint default null
)
returns void language plpgsql security invoker set search_path = '' as $$
declare
  s          public.students;
  v_id       uuid := (p_student->>'id')::uuid;
  v_existing public.students;
  v_is_admin boolean := public.is_admin();
  v_my_school smallint := public.current_school_id();
  v_vinov    boolean := coalesce(
    (p_student->>'is_vinov')::boolean,
    (p_student->>'isVinov')::boolean,
    (p_student->>'vinov')::boolean,
    false
  );
  v_school   smallint := coalesce(
    nullif(p_student->>'school_id', '')::smallint,
    nullif(p_student->>'schoolId', '')::smallint,
    v_my_school
  );
begin
  if auth.uid() is null or not public.can_use() then
    raise exception 'Bu islem icin yetkiniz yok' using errcode = '42501';
  end if;

  if not v_is_admin then
    if v_my_school is null then
      raise exception 'Okul tanimli degil' using errcode = '42501';
    end if;
    v_school := v_my_school;
  end if;

  select * into s from jsonb_populate_record(null::public.students, p_student);

  if jsonb_typeof(p_installments) <> 'array' or jsonb_array_length(p_installments) not between 1 and 13 then
    raise exception 'Gecersiz taksit plani';
  end if;

  select * into v_existing from public.students where id = v_id for update;

  if found then
    if not v_is_admin and v_existing.school_id is distinct from v_my_school then
      raise exception 'Baska okulun ogrencisi duzenlenemez' using errcode = '42501';
    end if;
    if v_existing.archived_at is not null or p_expected_version is distinct from v_existing.version then
      raise exception 'Kayit baska bilgisayarda degisti. Kapatip yeniden acin.' using errcode = '40001';
    end if;
    update public.students
       set name = s.name,
           mother_name = s.mother_name,
           mother_phone = s.mother_phone,
           father_name = s.father_name,
           father_phone = s.father_phone,
           total_fee = s.total_fee,
           stationery_fee = s.stationery_fee,
           start_month = s.start_month,
           is_vinov = v_vinov,
           school_id = case when v_is_admin then coalesce(v_school, v_existing.school_id) else v_existing.school_id end,
           version = version + 1,
           updated_by = auth.uid()
     where id = v_id;
  else
    if p_expected_version is not null then
      raise exception 'Kayit bulunamadi';
    end if;
    insert into public.students (
      id, name, mother_name, mother_phone, father_name, father_phone,
      total_fee, stationery_fee, start_month, is_vinov, school_id, created_by
    )
    values (
      v_id, s.name, s.mother_name, s.mother_phone, s.father_name, s.father_phone,
      s.total_fee, s.stationery_fee, s.start_month, v_vinov, v_school, auth.uid()
    );
  end if;

  if exists (
    select 1
      from jsonb_to_recordset(p_installments) as x(id uuid, student_id uuid)
      left join public.installments i on i.id = x.id
     where x.student_id is distinct from v_id
        or (i.id is not null and i.student_id <> v_id)
  ) then
    raise exception 'Taksit baska ogrenciye ait' using errcode = '42501';
  end if;

  insert into public.installments (id, student_id, month_index, due_year, amount, type)
  select id, student_id, month_index, due_year, amount, type
    from jsonb_to_recordset(p_installments)
      as x(id uuid, student_id uuid, month_index smallint, due_year smallint, amount integer, type text)
  on conflict (id) do update
     set month_index = excluded.month_index,
         due_year = excluded.due_year,
         amount = excluded.amount,
         type = excluded.type;

  delete from public.installments
   where student_id = v_id
     and id not in (select (x->>'id')::uuid from jsonb_array_elements(p_installments) x);

  perform public.validate_student_plan(v_id);
end $$;

notify pgrst, 'reload schema';
commit;
