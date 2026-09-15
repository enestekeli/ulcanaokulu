begin;

create or replace function public.save_student_graph(p_student jsonb, p_installments jsonb, p_expected_version bigint default null)
returns void language plpgsql security definer set search_path = '' as $$
declare
  s public.students;
  v_id uuid := (p_student->>'id')::uuid;
  v_existing public.students;
  v_school smallint := public.current_school_id();
begin
  if auth.uid() is null or not public.can_use() or v_school is null then
    raise exception 'Yetkisiz' using errcode='42501';
  end if;

  select * into s from jsonb_populate_record(null::public.students,p_student);
  if jsonb_typeof(p_installments) <> 'array' or jsonb_array_length(p_installments) not between 1 and 13 then
    raise exception 'Gecersiz taksit plani';
  end if;

  if exists(select 1 from public.students where id=v_id and school_id<>v_school) then
    raise exception 'Yetkisiz' using errcode='42501';
  end if;

  select * into v_existing from public.students where id=v_id and school_id=v_school for update;
  if found then
    if v_existing.archived_at is not null or p_expected_version is distinct from v_existing.version then
      raise exception 'Kayit baska bilgisayarda degisti. Kapatip yeniden acin.' using errcode='40001';
    end if;
    update public.students
       set name=s.name,
           mother_name=s.mother_name,
           mother_phone=s.mother_phone,
           father_name=s.father_name,
           father_phone=s.father_phone,
           total_fee=s.total_fee,
           stationery_fee=s.stationery_fee,
           start_month=s.start_month,
           version=version+1,
           updated_by=auth.uid()
     where id=v_id and school_id=v_school;
  else
    if p_expected_version is not null then raise exception 'Kayit bulunamadi'; end if;
    insert into public.students (id,name,mother_name,mother_phone,father_name,father_phone,total_fee,stationery_fee,start_month,school_id,created_by)
    values(v_id,s.name,s.mother_name,s.mother_phone,s.father_name,s.father_phone,s.total_fee,s.stationery_fee,s.start_month,v_school,auth.uid());
  end if;

  if exists(select 1 from jsonb_to_recordset(p_installments) as x(id uuid,student_id uuid)
    left join public.installments i on i.id=x.id
    where x.student_id is distinct from v_id or (i.id is not null and i.student_id<>v_id)) then
    raise exception 'Taksit baska ogrenciye ait' using errcode='42501';
  end if;

  insert into public.installments(id,student_id,month_index,due_year,amount,type)
  select id,student_id,month_index,due_year,amount,type from jsonb_to_recordset(p_installments)
    as x(id uuid,student_id uuid,month_index smallint,due_year smallint,amount integer,type text)
  on conflict (id) do update set month_index=excluded.month_index,due_year=excluded.due_year,amount=excluded.amount,type=excluded.type;

  delete from public.installments where student_id=v_id
    and id not in (select (x->>'id')::uuid from jsonb_array_elements(p_installments) x);

  perform public.validate_student_plan(v_id);
end $$;

create or replace function public.archive_student(p_student_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_school smallint := public.current_school_id();
begin
  if auth.uid() is null or not public.can_use() or v_school is null then
    raise exception 'Yetkisiz' using errcode='42501';
  end if;

  update public.students
     set archived_at = coalesce(archived_at, now()),
         updated_by = auth.uid(),
         version = version + 1
   where id = p_student_id
     and school_id = v_school
     and archived_at is null;

  if not found then
    raise exception 'Ogrenci bulunamadi veya zaten arsivlenmis' using errcode='42501';
  end if;
end $$;

create or replace function public.import_students(p_request_id uuid, p_students jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_request app_private.requests;
  n integer;
  v_school smallint := public.current_school_id();
begin
  if auth.uid() is null or not public.can_use() or v_school is null then
    raise exception 'Yetkisiz' using errcode='42501';
  end if;

  if jsonb_typeof(p_students) <> 'array' or jsonb_array_length(p_students) not between 1 and 2000 then
    raise exception 'Tek dosyada 1-2000 ogrenci olmali';
  end if;

  if exists(select 1 from jsonb_array_elements(p_students) g where
    jsonb_typeof(g->'student') is distinct from 'object' or
    jsonb_typeof(g->'installments') is distinct from 'array') then
    raise exception 'Gecersiz Excel verisi';
  end if;

  insert into app_private.requests(id,user_id,kind,payload)
    values(p_request_id,auth.uid(),'import',p_students)
  on conflict do nothing;

  select * into v_request from app_private.requests where id=p_request_id for update;
  if v_request.user_id<>auth.uid() or v_request.kind<>'import' or v_request.payload<>p_students then
    raise exception 'Islem anahtari uyusmuyor' using errcode='42501';
  end if;

  if v_request.result is not null then
    return v_request.result;
  end if;

  insert into public.students(id,name,mother_name,mother_phone,father_name,father_phone,total_fee,stationery_fee,start_month,school_id,created_by)
  select (s->>'id')::uuid,
         s->>'name',
         coalesce(s->>'mother_name',''),
         coalesce(s->>'mother_phone',''),
         coalesce(s->>'father_name',''),
         coalesce(s->>'father_phone',''),
         (s->>'total_fee')::integer,
         (s->>'stationery_fee')::integer,
         (s->>'start_month')::smallint,
         v_school,
         auth.uid()
    from jsonb_array_elements(p_students) g
    cross join lateral (select g->'student' as s) q;

  insert into public.installments(id,student_id,month_index,due_year,amount,type)
  select (i->>'id')::uuid,
         (g->'student'->>'id')::uuid,
         (i->>'month_index')::smallint,
         (i->>'due_year')::smallint,
         (i->>'amount')::integer,
         i->>'type'
    from jsonb_array_elements(p_students) g
    cross join lateral jsonb_array_elements(g->'installments') i;

  if exists(select 1 from jsonb_array_elements(p_students) g
    where jsonb_array_length(g->'installments') not between 1 and 13
      or (select coalesce(sum((i->>'amount')::integer) filter(where i->>'type'='tuition'),0) from jsonb_array_elements(g->'installments') i) <> (g->'student'->>'total_fee')::integer
      or (select coalesce(sum((i->>'amount')::integer) filter(where i->>'type'='stationery'),0) from jsonb_array_elements(g->'installments') i) <> (g->'student'->>'stationery_fee')::integer) then
    raise exception 'Excel taksit toplamlari gecersiz' using errcode='23514';
  end if;

  n := jsonb_array_length(p_students);
  update app_private.requests set result=jsonb_build_object('count',n) where id=p_request_id;
  return jsonb_build_object('count',n);
end $$;

revoke all on function public.save_student_graph(jsonb,jsonb,bigint) from public, anon;
revoke all on function public.archive_student(uuid) from public, anon;
revoke all on function public.import_students(uuid,jsonb) from public, anon;
grant execute on function public.save_student_graph(jsonb,jsonb,bigint), public.archive_student(uuid), public.import_students(uuid,jsonb) to authenticated;

commit;
