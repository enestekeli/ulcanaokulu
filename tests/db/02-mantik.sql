-- Sema davranis testleri. Ilk hatada durur (ON_ERROR_STOP).
\set ON_ERROR_STOP on
\set QUIET on
set client_min_messages = notice;

do $test$
declare
  admin_id    uuid := '11111111-1111-1111-1111-111111111111';
  personel_id uuid := '22222222-2222-2222-2222-222222222222';
  stu_id   uuid;
  ins1_id  uuid;
  ins2_id  uuid;
  ins3_id  uuid;
  kirt_id  uuid;
  pay_id   uuid;
  rno      text;
  rno2     text;
  n        integer;
  v        integer;
  ok       boolean;
  y        text := extract(year from current_date)::text;

  procedure_failed boolean;
begin
  ------------------------------------------------------------------ 1. profil
  insert into auth.users (id, email, raw_user_meta_data) values
    (admin_id,    'admin@test.local',    '{"full_name":"Yonetici"}'::jsonb),
    (personel_id, 'personel@test.local', '{"full_name":"Ofis"}'::jsonb);

  select count(*) into n from public.profiles;
  if n <> 2 then raise exception 'FAIL: auth.users insert -> profiles otomatik olusmadi (%)', n; end if;
  raise notice 'PASS  kullanici acilinca profil kendiliginden olusuyor';

  select count(*) into n from public.profiles where role = 'personel';
  if n <> 2 then raise exception 'FAIL: varsayilan rol personel degil'; end if;
  raise notice 'PASS  varsayilan rol personel (admin elle veriliyor)';

  update public.profiles set role = 'admin' where id = admin_id;

  ------------------------------------------------------- 2. makbuz numarasi
  select public.next_receipt_number() into rno;
  select public.next_receipt_number() into rno2;
  if rno <> 'MKB-' || y || '-0001' then raise exception 'FAIL: ilk makbuz no yanlis: %', rno; end if;
  if rno2 <> 'MKB-' || y || '-0002' then raise exception 'FAIL: ikinci makbuz no yanlis: %', rno2; end if;
  raise notice 'PASS  makbuz numarasi atomik artiyor (%, %)', rno, rno2;

  -- gecmis yil sayaci bu yili kaydirmiyor
  insert into public.receipt_counters (year, last_no) values (2020, 742);
  select public.next_receipt_number() into rno;
  if rno <> 'MKB-' || y || '-0003' then raise exception 'FAIL: gecmis yil sayaci karisti: %', rno; end if;
  raise notice 'PASS  yil sayaclari birbirini etkilemiyor';

  delete from public.receipt_counters;  -- testin geri kalani 0001'den bassin

  ------------------------------------------------------------- 3. ogrenci
  insert into public.students (name, total_fee, stationery_fee, start_month, created_by)
  values ('Deniz Arslan', 90000, 5000, 8, admin_id)
  returning id into stu_id;

  insert into public.installments (student_id, month_index, due_year, amount, type)
  values (stu_id, 8, 2026, 30000, 'tuition') returning id into ins1_id;
  insert into public.installments (student_id, month_index, due_year, amount, type)
  values (stu_id, 9, 2026, 30000, 'tuition') returning id into ins2_id;
  insert into public.installments (student_id, month_index, due_year, amount, type)
  values (stu_id, 10, 2026, 30000, 'tuition') returning id into ins3_id;
  insert into public.installments (student_id, month_index, due_year, amount, type)
  values (stu_id, 8, 2026, 5000, 'stationery') returning id into kirt_id;

  select sum(remaining) into v from public.installment_state where student_id = stu_id;
  if v <> 95000 then raise exception 'FAIL: baslangic kalan 95000 olmali, % geldi', v; end if;
  raise notice 'PASS  installment_state kalan tutari dogru turetiyor (kirtasiye dahil)';

  --------------------------------------------------- 4. odeme (record_payment)
  perform set_config('request.jwt.claim.sub', admin_id::text, true);

  select r.payment_id, r.receipt_no into pay_id, rno
  from public.record_payment(
    stu_id, 'Nakit', 'ilk taksit',
    jsonb_build_array(jsonb_build_object('installment_id', ins1_id, 'amount', 30000))
  ) r;

  if rno <> 'MKB-' || y || '-0001' then raise exception 'FAIL: odeme makbuz no: %', rno; end if;

  select paid_amount into v from public.installment_state where id = ins1_id;
  if v <> 30000 then raise exception 'FAIL: odenen tutar turetilmedi (%)', v; end if;

  select remaining into v from public.installment_state where id = ins1_id;
  if v <> 0 then raise exception 'FAIL: kalan sifirlanmadi (%)', v; end if;
  raise notice 'PASS  record_payment odemeyi yaziyor, odenen/kalan turetiliyor';

  select created_by into ok from (select created_by = admin_id as created_by from public.payments where id = pay_id) s;
  if not ok then raise exception 'FAIL: odemeyi alan kullanici kaydedilmedi'; end if;
  raise notice 'PASS  odemeyi alan kullanici (created_by) kaydediliyor';

  ------------------------------------------- 5. toplu odeme + kismi dagitim
  select r.receipt_no into rno from public.record_payment(
    stu_id, 'Havale/EFT', 'toplu',
    jsonb_build_array(
      jsonb_build_object('installment_id', ins2_id, 'amount', 30000),
      jsonb_build_object('installment_id', ins3_id, 'amount', 10000)
    )
  ) r;

  select amount into v from public.payments where receipt_no = rno;
  if v <> 40000 then raise exception 'FAIL: toplu odeme tutari (%)', v; end if;

  select remaining into v from public.installment_state where id = ins3_id;
  if v <> 20000 then raise exception 'FAIL: kismi odeme sonrasi kalan (%)', v; end if;
  raise notice 'PASS  tek makbuz birden fazla taksite dagiliyor, kismi odeme dogru';

  ------------------------------------------------------- 6. fazla odeme reddi
  procedure_failed := false;
  begin
    perform public.record_payment(
      stu_id, 'Nakit', 'fazla',
      jsonb_build_array(jsonb_build_object('installment_id', ins3_id, 'amount', 999999))
    );
  exception when sqlstate '40001' then
    procedure_failed := true;
  end;
  if not procedure_failed then raise exception 'FAIL: taksit bakiyesini asan odeme kabul edildi'; end if;
  raise notice 'PASS  taksit bakiyesini asan odeme 40001 ile reddediliyor';

  -- reddedilen odeme makbuz numarasi tuketmemis olmali (islem geri alindi)
  select count(*) into n from public.payments where student_id = stu_id;
  if n <> 2 then raise exception 'FAIL: reddedilen odeme yazilmis (% kayit)', n; end if;
  raise notice 'PASS  reddedilen odeme hicbir iz birakmiyor (atomik)';

  ------------------------------------------------- 7. yeniden dagitim korumasi
  procedure_failed := false;
  begin
    perform public.record_payment(
      stu_id, 'Nakit', 'bozuk dagitim',
      jsonb_build_array(jsonb_build_object('installment_id', ins3_id, 'amount', 1000)),
      -- ins1'e 30000 odendi; tutarini 5000'e cekmeye calisiyoruz
      jsonb_build_array(jsonb_build_object('installment_id', ins1_id, 'amount', 5000))
    );
  exception when others then
    procedure_failed := true;
  end;
  if not procedure_failed then raise exception 'FAIL: odenen tutarin altina dusuren dagitim kabul edildi'; end if;

  select amount into v from public.installments where id = ins1_id;
  if v <> 30000 then raise exception 'FAIL: reddedilen dagitim yine de yazilmis (%)', v; end if;
  raise notice 'PASS  taksit tutari odenen tutarin altina dusurulemiyor, degisiklik geri aliniyor';

  ------------------------------------------------------------ 8. odeme iptali
  select id into pay_id from public.payments where student_id = stu_id order by created_at limit 1;
  perform public.void_payment(pay_id, 'yanlis giris');

  select paid_amount into v from public.installment_state where id = ins1_id;
  if v <> 0 then raise exception 'FAIL: iptal sonrasi odenen dusmedi (%)', v; end if;

  select count(*) into n from public.payments where id = pay_id;
  if n <> 1 then raise exception 'FAIL: iptal edilen odeme silinmis'; end if;
  raise notice 'PASS  iptal odemeyi silmiyor, odenen tutar kendiliginden dusuyor';

  ------------------------- 9. tek taksite fazla odeme + yeniden dagitim
  -- Uygulamanin gercek davranisi: 90000'lik plan 3x30000. Ilk aya 50000
  -- yazilinca o ay 50000'e buyur, kalan 40000 sonraki iki aya bolunur.
  declare
    s2   uuid;
    a_id uuid; b_id uuid; c_id uuid;
    toplam integer;
  begin
    insert into public.students (name, total_fee, start_month, created_by)
    values ('Fazla Odeme', 90000, 8, admin_id) returning id into s2;
    insert into public.installments (student_id, month_index, due_year, amount)
    values (s2, 8, 2026, 30000) returning id into a_id;
    insert into public.installments (student_id, month_index, due_year, amount)
    values (s2, 9, 2026, 30000) returning id into b_id;
    insert into public.installments (student_id, month_index, due_year, amount)
    values (s2, 10, 2026, 30000) returning id into c_id;

    perform public.record_payment(
      s2, 'Nakit', 'fazla odeme',
      jsonb_build_array(jsonb_build_object('installment_id', a_id, 'amount', 50000)),
      jsonb_build_array(
        jsonb_build_object('installment_id', a_id, 'amount', 50000),
        jsonb_build_object('installment_id', b_id, 'amount', 20000),
        jsonb_build_object('installment_id', c_id, 'amount', 20000)
      )
    );

    select amount into toplam from public.installments where id = a_id;
    if toplam <> 50000 then raise exception 'FAIL: odenen ay buyumedi (%)', toplam; end if;

    select sum(amount) into toplam from public.installments where student_id = s2;
    if toplam <> 90000 then raise exception 'FAIL: plan toplami korunmadi (%)', toplam; end if;

    select remaining into toplam from public.installment_state where id = a_id;
    if toplam <> 0 then raise exception 'FAIL: odenen ayin kalani sifir olmali (%)', toplam; end if;

    raise notice 'PASS  tek taksite fazla odeme kabul ediliyor, kalan aylar yeniden bolunuyor';
  end;

  raise notice '--- mantik testleri tamam ---';
end $test$;
