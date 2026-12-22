-- Separate admins: each admin manages one edition only.
-- Darsi (GCC) admin: hello@unityfacilities.qa   Paadam (Sri Lanka) admin: hello@viibe.store
-- Safe to run more than once.

alter table public.admins add column if not exists edition text not null default 'gcc';
alter table public.admins drop constraint if exists admins_edition_check;
alter table public.admins add constraint admins_edition_check check (edition in ('gcc', 'lk'));

create or replace function public.is_admin_of(ed text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.admins where user_id = auth.uid() and edition = coalesce(ed, 'gcc')) $$;
create or replace function public.edition_of_user(uid text) returns text
language sql stable security definer set search_path = public as $$
  select coalesce((select edition from public.profiles where id::text = uid), 'gcc') $$;
create or replace function public.edition_of_country(c text) returns text language sql immutable as $$
  select case when c = 'Sri Lanka' then 'lk' else 'gcc' end $$;
create or replace function public.edition_of_school(sid text) returns text
language sql stable security definer set search_path = public as $$
  select public.edition_of_country((select country from public.schools where id::text = sid)) $$;

-- tables
drop policy if exists "admins read self" on public.admins;
create policy "admins read self" on public.admins for select using (user_id = auth.uid() or public.is_admin_of(edition));
drop policy if exists "schools admin update" on public.schools;
create policy "schools admin update" on public.schools for update to authenticated using (public.is_admin_of(public.edition_of_country(country)));
drop policy if exists "profile own read" on public.profiles;
create policy "profile own read" on public.profiles for select using (id = auth.uid() or public.is_admin_of(edition));
drop policy if exists "subs own read" on public.subscriptions;
create policy "subs own read" on public.subscriptions for select using (user_id = auth.uid() or public.is_admin_of(edition));
drop policy if exists "usage own read" on public.usage;
create policy "usage own read" on public.usage for select using (user_id = auth.uid() or public.is_admin_of(public.edition_of_user(user_id::text)));
drop policy if exists "feedback admin read" on public.feedback;
create policy "feedback admin read" on public.feedback for select using (public.is_admin_of(edition) or user_id = auth.uid());
drop policy if exists "settings admin write" on public.settings;
create policy "settings admin write" on public.settings for all
  using (public.is_admin_of(case when key like '%\_lk' then 'lk' else 'gcc' end))
  with check (public.is_admin_of(case when key like '%\_lk' then 'lk' else 'gcc' end));

-- actions
create or replace function public.activate_subscription(sub uuid) returns public.subscriptions
language plpgsql security definer set search_path = public as $$
declare s public.subscriptions; base timestamptz;
begin
  select * into s from public.subscriptions where id = sub for update;
  if s.id is null then raise exception 'Subscription not found'; end if;
  if not public.is_admin_of(s.edition) then raise exception 'Only this site''s admin can activate subscriptions'; end if;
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
  if not public.is_admin_of((select edition from public.subscriptions where id = sub)) then raise exception 'Only this site''s admin can reject subscriptions'; end if;
  update public.subscriptions set status = 'rejected', note = why, decided_by = auth.uid(), decided_at = now() where id = sub;
end $$;
create or replace function public.set_school_template(school uuid, path text) returns void
language plpgsql security definer set search_path = public as $$
declare cur text; adm boolean := public.is_admin_of(public.edition_of_school(school::text));
begin
  if not (adm or exists(select 1 from public.profiles where id = auth.uid() and school_id = school)) then
    raise exception 'You can only add the template for your own school';
  end if;
  select template_path into cur from public.schools where id = school;
  if cur is not null and not adm then
    raise exception 'Your school already has a template. Contact support to change it.';
  end if;
  update public.schools set template_path = path where id = school;
end $$;

-- files
drop policy if exists "templates read" on storage.objects;
create policy "templates read" on storage.objects for select to authenticated using (
  bucket_id = 'templates' and (public.is_admin_of(public.edition_of_school((storage.foldername(name))[1])) or (storage.foldername(name))[1] in
    (select school_id::text from public.profiles where id = auth.uid())));
drop policy if exists "templates write" on storage.objects;
create policy "templates write" on storage.objects for insert to authenticated with check (
  bucket_id = 'templates' and (public.is_admin_of(public.edition_of_school((storage.foldername(name))[1])) or (storage.foldername(name))[1] in
    (select school_id::text from public.profiles where id = auth.uid())));
drop policy if exists "templates replace" on storage.objects;
create policy "templates replace" on storage.objects for update to authenticated using (
  bucket_id = 'templates' and public.is_admin_of(public.edition_of_school((storage.foldername(name))[1])));
drop policy if exists "slips read" on storage.objects;
create policy "slips read" on storage.objects for select to authenticated using (
  bucket_id = 'slips' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin_of(public.edition_of_user((storage.foldername(name))[1]))));

grant execute on all functions in schema public to authenticated, service_role;

select a.edition, u.email from public.admins a join auth.users u on u.id = a.user_id;
