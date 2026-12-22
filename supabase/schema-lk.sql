-- Paadam (Sri Lanka edition of Darsi): database setup. Same as schema.sql, with LKR plan prices and Sri Lankan payment methods.
-- Darsi: database schema for Supabase (run once in the SQL editor)
-- Teachers, schools, subscriptions (manual bank / Fawran payment), saved lessons, usage and admin tools.

create extension if not exists pgcrypto;

-- ---------- admins ----------
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);
alter table public.admins enable row level security;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.admins where user_id = auth.uid());
$$;

drop policy if exists "admins read self" on public.admins;
create policy "admins read self" on public.admins for select using (user_id = auth.uid() or public.is_admin());

-- ---------- schools ----------
create table if not exists public.schools (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  country text not null,
  template_path text,            -- storage path in bucket "templates" (e.g. <school id>/template.docx)
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  unique (country, name)
);
alter table public.schools enable row level security;
drop policy if exists "schools read" on public.schools;
create policy "schools read" on public.schools for select to authenticated using (true);
drop policy if exists "schools add" on public.schools;
create policy "schools add" on public.schools for insert to authenticated with check (created_by = auth.uid() and template_path is null);
drop policy if exists "schools admin update" on public.schools;
create policy "schools admin update" on public.schools for update to authenticated using (public.is_admin());

-- ---------- profiles ----------
create sequence if not exists public.ref_seq start 1001;
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  full_name text,
  phone text,
  country text,
  school_id uuid references public.schools(id) on delete set null,
  data jsonb not null default '{}'::jsonb,   -- subjects, textbooks, grades, defaults
  ref_code text unique not null default ('DARSI-' || nextval('public.ref_seq')::text),
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
drop policy if exists "profile own read" on public.profiles;
create policy "profile own read" on public.profiles for select using (id = auth.uid() or public.is_admin());
drop policy if exists "profile own update" on public.profiles;
create policy "profile own update" on public.profiles for update using (id = auth.uid());
-- ref_code and id cannot be changed by teachers
create or replace function public.profiles_guard() returns trigger language plpgsql as $$
begin
  if not public.is_admin() then
    new.ref_code := old.ref_code; new.id := old.id; new.created_at := old.created_at;
  end if;
  return new;
end $$;
drop trigger if exists profiles_guard on public.profiles;
create trigger profiles_guard before update on public.profiles for each row execute function public.profiles_guard();

-- new sign-up => profile row
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email, full_name)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'full_name', ''))
  on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

-- ---------- subscriptions ----------
create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  months int not null check (months in (3, 6, 12)),
  amount_qar int not null,
  method text check (method in ('bank', 'qr')),
  status text not null default 'pending' check (status in ('pending', 'active', 'rejected')),
  slip_path text,                -- storage path in bucket "slips"
  note text,
  requested_at timestamptz not null default now(),
  starts_at timestamptz,
  ends_at timestamptz,
  decided_by uuid references auth.users(id),
  decided_at timestamptz
);
alter table public.subscriptions enable row level security;
drop policy if exists "subs own read" on public.subscriptions;
create policy "subs own read" on public.subscriptions for select using (user_id = auth.uid() or public.is_admin());
drop policy if exists "subs own request" on public.subscriptions;
create policy "subs own request" on public.subscriptions for insert to authenticated
  with check (user_id = auth.uid() and status = 'pending' and starts_at is null and ends_at is null and decided_by is null
              and amount_qar = case months when 3 then 1000 when 6 then 1500 when 12 then 2000 end);
drop policy if exists "subs own slip" on public.subscriptions;
create policy "subs own slip" on public.subscriptions for update using (user_id = auth.uid() and status = 'pending')
  with check (user_id = auth.uid() and status = 'pending' and starts_at is null and ends_at is null
              and amount_qar = case months when 3 then 1000 when 6 then 1500 when 12 then 2000 end);

-- admin activates: starts now, or when the current subscription ends
create or replace function public.activate_subscription(sub uuid) returns public.subscriptions
language plpgsql security definer set search_path = public as $$
declare s public.subscriptions; base timestamptz;
begin
  if not public.is_admin() then raise exception 'Only admins can activate subscriptions'; end if;
  select * into s from public.subscriptions where id = sub for update;
  if s.id is null then raise exception 'Subscription not found'; end if;
  select greatest(now(), coalesce(max(ends_at), now())) into base
    from public.subscriptions where user_id = s.user_id and status = 'active';
  update public.subscriptions
     set status = 'active', starts_at = base, ends_at = base + make_interval(months => s.months),
         decided_by = auth.uid(), decided_at = now()
   where id = sub returning * into s;
  return s;
end $$;

create or replace function public.reject_subscription(sub uuid, why text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'Only admins can reject subscriptions'; end if;
  update public.subscriptions set status = 'rejected', note = why, decided_by = auth.uid(), decided_at = now() where id = sub;
end $$;

-- teachers may add their school's template once; only admins can replace an existing one
create or replace function public.set_school_template(school uuid, path text) returns void
language plpgsql security definer set search_path = public as $$
declare cur text;
begin
  if not (public.is_admin() or exists(select 1 from public.profiles where id = auth.uid() and school_id = school)) then
    raise exception 'You can only add the template for your own school';
  end if;
  select template_path into cur from public.schools where id = school;
  if cur is not null and not public.is_admin() then
    raise exception 'Your school already has a template. Contact Darsi support to change it.';
  end if;
  update public.schools set template_path = path where id = school;
end $$;

-- ---------- saved lessons ----------
create table if not exists public.lessons (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  title text, subject text, grade text, icon text, parts int, renamed boolean default false,
  pack jsonb not null default '{}'::jsonb,
  settings jsonb not null default '{}'::jsonb,
  saved_at timestamptz not null default now()
);
alter table public.lessons enable row level security;
drop policy if exists "lessons own" on public.lessons;
create policy "lessons own" on public.lessons for all using (user_id = auth.uid()) with check (user_id = auth.uid());

-- ---------- usage (written only by the server function) ----------
create table if not exists public.usage (
  id bigserial primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  pack_id text,
  part text,
  paid boolean not null default false,
  tokens_in int, tokens_out int,
  created_at timestamptz not null default now()
);
create index if not exists usage_user_time on public.usage (user_id, created_at);
alter table public.usage enable row level security;
drop policy if exists "usage own read" on public.usage;
create policy "usage own read" on public.usage for select using (user_id = auth.uid() or public.is_admin());

-- ---------- feedback ----------
create table if not exists public.feedback (
  id bigserial primary key,
  user_id uuid references auth.users(id) on delete set null default auth.uid(),
  lesson_id text, part text, rating int check (rating between 1 and 5), comment text,
  created_at timestamptz not null default now()
);
alter table public.feedback enable row level security;
drop policy if exists "feedback add" on public.feedback;
create policy "feedback add" on public.feedback for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "feedback admin read" on public.feedback;
create policy "feedback admin read" on public.feedback for select using (public.is_admin() or user_id = auth.uid());

-- ---------- settings (payment details shown to teachers) ----------
create table if not exists public.settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb
);
alter table public.settings enable row level security;
drop policy if exists "settings read" on public.settings;
create policy "settings read" on public.settings for select to authenticated using (true);
drop policy if exists "settings admin write" on public.settings;
create policy "settings admin write" on public.settings for all using (public.is_admin()) with check (public.is_admin());
insert into public.settings (key, value) values ('payment', jsonb_build_object(
  'company', 'viibe.store', 'account_name', '', 'bank', '', 'branch', '', 'account_no', '', 'qr', '',
  'email', 'hello@viibe.store'))
  on conflict (key) do nothing;

-- ---------- admin overview ----------
create or replace view public.admin_teachers with (security_invoker = true) as
select p.id, p.email, p.full_name, p.phone, p.country, s.name as school, p.ref_code, p.created_at,
  (select max(ends_at) from public.subscriptions x where x.user_id = p.id and x.status = 'active') as active_until,
  (select count(*) from public.usage u where u.user_id = p.id and u.created_at > now() - interval '30 days') as calls_30d
from public.profiles p left join public.schools s on s.id = p.school_id;

-- ---------- storage buckets ----------
insert into storage.buckets (id, name, public) values ('templates', 'templates', false) on conflict (id) do nothing;
insert into storage.buckets (id, name, public) values ('slips', 'slips', false) on conflict (id) do nothing;

-- templates/<school id>/template.docx : teachers of that school read; teachers of that school or admins upload
drop policy if exists "templates read" on storage.objects;
create policy "templates read" on storage.objects for select to authenticated using (
  bucket_id = 'templates' and (public.is_admin() or (storage.foldername(name))[1] in
    (select school_id::text from public.profiles where id = auth.uid())));
drop policy if exists "templates write" on storage.objects;
create policy "templates write" on storage.objects for insert to authenticated with check (
  bucket_id = 'templates' and (public.is_admin() or (storage.foldername(name))[1] in
    (select school_id::text from public.profiles where id = auth.uid())));
drop policy if exists "templates replace" on storage.objects;
create policy "templates replace" on storage.objects for update to authenticated using (
  bucket_id = 'templates' and public.is_admin());

-- slips/<user id>/<file> : the teacher uploads and reads their own; admins read all
drop policy if exists "slips own write" on storage.objects;
create policy "slips own write" on storage.objects for insert to authenticated with check (
  bucket_id = 'slips' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "slips read" on storage.objects;
create policy "slips read" on storage.objects for select to authenticated using (
  bucket_id = 'slips' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()));

-- ---------- starting data ----------
-- Sri Lanka edition: schools are added by teachers when they set up their profile

-- ---------- table access for signed-in users (row security still applies) ----------
grant usage on schema public to authenticated, service_role;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant all on all tables in schema public to service_role;
grant usage, select on all sequences in schema public to authenticated, service_role;
grant execute on all functions in schema public to authenticated, service_role;
revoke all on all tables in schema public from anon;
