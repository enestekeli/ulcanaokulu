begin;
set local lock_timeout = '10s';

drop policy if exists students_read on public.students;
create policy students_read on public.students
  for select to authenticated
  using (
    public.can_use() and (
      public.is_admin() or school_id = public.current_school_id()
    )
  );

drop policy if exists installments_read on public.installments;
create policy installments_read on public.installments
  for select to authenticated
  using (
    public.can_use() and (
      public.is_admin() or exists (
        select 1 from public.students s
        where s.id = installments.student_id
          and s.school_id = public.current_school_id()
      )
    )
  );

drop policy if exists payments_read on public.payments;
create policy payments_read on public.payments
  for select to authenticated
  using (
    public.can_use() and (
      public.is_admin() or exists (
        select 1 from public.students s
        where s.id = payments.student_id
          and s.school_id = public.current_school_id()
      )
    )
  );

drop policy if exists payment_lines_read on public.payment_lines;
create policy payment_lines_read on public.payment_lines
  for select to authenticated
  using (
    public.can_use() and (
      public.is_admin() or exists (
        select 1
        from public.payments p
        join public.students s on s.id = p.student_id
        where p.id = payment_lines.payment_id
          and s.school_id = public.current_school_id()
      )
    )
  );

notify pgrst, 'reload schema';
commit;
