-- RLS ve yetki testleri. Tek savunma hatti bu oldugu icin en onemli dosya.
\set ON_ERROR_STOP on
\set QUIET on
set client_min_messages = notice;

do $sec$
declare
  admin_id    uuid := '11111111-1111-1111-1111-111111111111';
  personel_id uuid := '22222222-2222-2222-2222-222222222222';
  stu_id      uuid;
  ins_id      uuid;
  n           integer;
  blocked     boolean;
  msg         text;
begin
  select id into stu_id from public.students limit 1;
  select id into ins_id from public.installments where student_id = stu_id and type = 'tuition'
   order by month_index desc limit 1;

  ------------------------------------------------------------------ 1. anon
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('role', 'anon', true);
  blocked := false;
  begin
    execute 'select count(*) from public.students' into n;
  exception when insufficient_privilege then blocked := true;
  end;
  perform set_config('role', 'postgres', true);
  if not blocked then raise exception 'FAIL: anon ogrenci tablosunu okuyabiliyor'; end if;
  raise notice 'PASS  anon rolu ogrencileri okuyamiyor (yetki yok)';

  perform set_config('role', 'anon', true);
  blocked := false;
  begin
    execute 'select count(*) from public.payments' into n;
  exception when insufficient_privilege then blocked := true;
  end;
  perform set_config('role', 'postgres', true);
  if not blocked then raise exception 'FAIL: anon odemeleri okuyabiliyor'; end if;
  raise notice 'PASS  anon rolu odemeleri okuyamiyor';

  ---------------------------------------------------------------- 2. personel
  perform set_config('request.jwt.claim.sub', personel_id::text, true);
  perform set_config('role', 'authenticated', true);

  execute 'select count(*) from public.students' into n;
  if n < 1 then raise exception 'FAIL: personel ogrenci listesini goremiyor'; end if;
  raise notice 'PASS  personel ogrenci listesini goruyor';

  execute 'select count(*) from public.payments' into n;
  if n < 1 then raise exception 'FAIL: personel odemeleri goremiyor'; end if;
  raise notice 'PASS  personel odemeleri goruyor';

  blocked := false;
  begin
    execute 'insert into public.students (name, total_fee) values (''Kacak Kayit'', 1)';
  exception when others then blocked := true;
  end;
  if not blocked then raise exception 'FAIL: personel ogrenci ekleyebiliyor'; end if;
  raise notice 'PASS  personel ogrenci EKLEYEMIYOR';

  blocked := false;
  begin
    execute format('update public.students set total_fee = 1 where id = %L', stu_id);
    get diagnostics n = row_count;
    if n = 0 then blocked := true; end if;   -- RLS sessizce 0 satir gunceller
  exception when others then blocked := true;
  end;
  if not blocked then raise exception 'FAIL: personel ogrenci duzenleyebiliyor'; end if;
  raise notice 'PASS  personel ogrenci DUZENLEYEMIYOR';

  blocked := false;
  begin
    execute 'insert into public.payments (student_id, receipt_no, amount, method) '
         || format('values (%L, ''SAHTE-1'', 1, ''Nakit'')', stu_id);
  exception when others then blocked := true;
  end;
  if not blocked then raise exception 'FAIL: payments tablosuna dogrudan yazilabiliyor'; end if;
  raise notice 'PASS  payments tablosuna DOGRUDAN yazilamiyor (sadece record_payment)';

  -- personel odeme ALABILMELI (record_payment uzerinden)
  execute format(
    'select 1 from public.record_payment(%L, ''Nakit'', ''personel tahsilati'', %L::jsonb)',
    stu_id,
    jsonb_build_array(jsonb_build_object('installment_id', ins_id, 'amount', 500))::text
  ) into n;
  raise notice 'PASS  personel record_payment ile odeme ALABILIYOR';

  blocked := false;
  begin
    execute format('select public.void_payment(%L, ''deneme'')',
                   (select id from public.payments where voided_at is null limit 1));
  exception when insufficient_privilege then blocked := true;
  end;
  if not blocked then raise exception 'FAIL: personel odeme iptal edebiliyor'; end if;
  raise notice 'PASS  personel odeme IPTAL EDEMIYOR (admin yetkisi)';

  perform set_config('role', 'postgres', true);

  ------------------------------------------------------------------ 3. admin
  perform set_config('request.jwt.claim.sub', admin_id::text, true);
  perform set_config('role', 'authenticated', true);
  execute 'insert into public.students (name, total_fee) values (''Admin Kaydi'', 1000)';
  raise notice 'PASS  admin ogrenci ekleyebiliyor';
  perform set_config('role', 'postgres', true);

  ------------------------------------------------------- 4. kill switch kapali
  update public.app_control set db_enabled = false where id = 1;

  perform set_config('request.jwt.claim.sub', admin_id::text, true);
  perform set_config('role', 'authenticated', true);

  execute 'select count(*) from public.students' into n;
  if n <> 0 then raise exception 'FAIL: sistem kapaliyken ogrenci okunabiliyor (% satir)', n; end if;
  raise notice 'PASS  kill switch kapaliyken admin bile ogrenci okuyamiyor';

  execute 'select count(*) from public.payments' into n;
  if n <> 0 then raise exception 'FAIL: sistem kapaliyken odeme okunabiliyor'; end if;
  raise notice 'PASS  kill switch kapaliyken odeme okunamiyor';

  blocked := false;
  begin
    execute format(
      'select 1 from public.record_payment(%L, ''Nakit'', '''', %L::jsonb)',
      stu_id, jsonb_build_array(jsonb_build_object('installment_id', ins_id, 'amount', 100))::text
    );
  exception when insufficient_privilege then blocked := true;
  end;
  if not blocked then raise exception 'FAIL: sistem kapaliyken odeme alinabiliyor'; end if;
  raise notice 'PASS  kill switch kapaliyken odeme ALINAMIYOR';

  -- EN KRITIK: kapaliyken bile app_control okunabilmeli. Yoksa uygulama
  -- "sistem kapatildi" ile "baglanti yok" durumlarini ayirt edemez.
  execute 'select count(*) from public.app_control' into n;
  if n <> 1 then raise exception 'FAIL: kapaliyken app_control okunamiyor - uygulama sebebi soyleyemez'; end if;
  raise notice 'PASS  kapaliyken app_control OKUNABILIYOR (sebep mesaji gosterilebilir)';

  perform set_config('role', 'postgres', true);
  update public.app_control set db_enabled = true where id = 1;

  ------------------------------------------------- 5. pasif kullanici kapatma
  update public.profiles set active = false where id = personel_id;
  perform set_config('request.jwt.claim.sub', personel_id::text, true);
  perform set_config('role', 'authenticated', true);

  execute 'select count(*) from public.students' into n;
  if n <> 0 then raise exception 'FAIL: pasif kullanici veri okuyabiliyor'; end if;
  raise notice 'PASS  pasif kullanici (active=false) veri okuyamiyor';

  perform set_config('role', 'postgres', true);

  -- diger kullanici etkilenmemeli
  perform set_config('request.jwt.claim.sub', admin_id::text, true);
  perform set_config('role', 'authenticated', true);
  execute 'select count(*) from public.students' into n;
  if n = 0 then raise exception 'FAIL: bir kullanici pasife alininca digerleri de kapandi'; end if;
  raise notice 'PASS  bir kullanicinin pasife alinmasi digerlerini etkilemiyor';

  perform set_config('role', 'postgres', true);
  update public.profiles set active = true where id = personel_id;

  ------------------------------------------------------- 6. profil gizliligi
  perform set_config('request.jwt.claim.sub', personel_id::text, true);
  perform set_config('role', 'authenticated', true);
  execute 'select count(*) from public.profiles' into n;
  if n <> 1 then raise exception 'FAIL: personel butun profilleri goruyor (% satir)', n; end if;
  raise notice 'PASS  personel yalnizca kendi profilini goruyor';
  perform set_config('role', 'postgres', true);

  raise notice '--- guvenlik testleri tamam ---';
end $sec$;
