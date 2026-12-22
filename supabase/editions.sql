-- Darsi (GCC) and Paadam (Sri Lanka) share one database. Each teacher belongs to one edition.
-- Safe to run more than once.

alter table public.profiles add column if not exists edition text not null default 'gcc';
alter table public.profiles drop constraint if exists profiles_edition_check;
alter table public.profiles add constraint profiles_edition_check check (edition in ('gcc', 'lk'));
alter table public.subscriptions add column if not exists edition text not null default 'gcc';
alter table public.feedback add column if not exists edition text not null default 'gcc';
alter table public.subscriptions drop constraint if exists subscriptions_method_check;
alter table public.subscriptions add constraint subscriptions_method_check check (method in ('fawran', 'bank', 'qr'));

-- prices per edition: GCC in QAR, Sri Lanka in LKR (totals per plan)
create or replace function public.plan_price(ed text, m int) returns int language sql immutable as $$
  select case when ed = 'lk' then case m when 3 then 1000 when 6 then 1500 when 12 then 2000 end
              else case m when 3 then 225 when 6 then 420 when 12 then 780 end end $$;
create or replace function public.my_edition() returns text language sql stable security definer set search_path = public as $$
  select coalesce((select edition from public.profiles where id = auth.uid()), 'gcc') $$;

-- teachers cannot change their own edition or reference code
create or replace function public.profiles_guard() returns trigger language plpgsql as $$
begin
  if not public.is_admin() then
    new.ref_code := old.ref_code; new.id := old.id; new.created_at := old.created_at; new.edition := old.edition;
  end if;
  return new;
end $$;

-- sign-up: edition comes from the site the teacher signed up on; Paadam teachers get PAADAM- references
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
declare ed text := case when new.raw_user_meta_data->>'edition' = 'lk' then 'lk' else 'gcc' end;
begin
  insert into public.profiles (id, email, full_name, edition, ref_code)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'full_name', ''), ed,
          (case when ed = 'lk' then 'PAADAM-' else 'DARSI-' end) || nextval('public.ref_seq')::text)
  on conflict (id) do nothing;
  return new;
end $$;

-- payment requests and feedback take the edition of the teacher
create or replace function public.row_edition() returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.edition := coalesce((select edition from public.profiles where id = new.user_id), 'gcc');
  return new;
end $$;
drop trigger if exists subs_edition on public.subscriptions;
create trigger subs_edition before insert on public.subscriptions for each row execute function public.row_edition();
drop trigger if exists feedback_edition on public.feedback;
create trigger feedback_edition before insert on public.feedback for each row execute function public.row_edition();

-- the price a teacher asks to pay must match their edition's price
drop policy if exists "subs own request" on public.subscriptions;
create policy "subs own request" on public.subscriptions for insert to authenticated
  with check (user_id = auth.uid() and status = 'pending' and starts_at is null and ends_at is null and decided_by is null
              and amount_qar = public.plan_price(public.my_edition(), months));
drop policy if exists "subs own slip" on public.subscriptions;
create policy "subs own slip" on public.subscriptions for update using (user_id = auth.uid() and status = 'pending')
  with check (user_id = auth.uid() and status = 'pending' and starts_at is null and ends_at is null
              and amount_qar = public.plan_price(public.my_edition(), months));

-- Paadam payment details (Admin > Payment details on the Paadam site)
insert into public.settings (key, value) values ('payment_lk', jsonb_build_object(
  'company', 'viibe.store', 'account_name', '', 'bank', '', 'branch', '', 'account_no', '', 'qr', '', 'email', 'hello@viibe.store'))
on conflict (key) do nothing;

-- admin overview now shows each teacher's edition
create or replace view public.admin_teachers with (security_invoker = true) as
select p.id, p.email, p.full_name, p.phone, p.country, s.name as school, p.ref_code, p.created_at,
  (select max(ends_at) from public.subscriptions x where x.user_id = p.id and x.status = 'active') as active_until,
  (select count(*) from public.usage u where u.user_id = p.id and u.created_at > now() - interval '30 days') as calls_30d,
  p.edition
from public.profiles p left join public.schools s on s.id = p.school_id;

grant select, insert, update, delete on all tables in schema public to authenticated;
grant all on all tables in schema public to service_role;
grant execute on all functions in schema public to authenticated, service_role;
revoke all on all tables in schema public from anon;

select edition, count(*) from public.profiles group by edition;
