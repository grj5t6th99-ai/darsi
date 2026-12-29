-- One account and one free lesson pack per mobile number, on each site (Darsi and Paadam separately).
-- Safe to run more than once.

-- 1. A standard form of each number, so "+974 5555 1234", "00974 55551234" and "5555 1234" match.
create or replace function public.phone_key(p text, c text) returns text
language plpgsql immutable as $$
declare d text := regexp_replace(coalesce(p, ''), '\D', '', 'g'); cc text; n int;
begin
  if d = '' then return null; end if;
  if left(d, 2) = '00' then d := substr(d, 3); end if;
  select x.cc, x.n into cc, n from (values
    ('Qatar', '974', 8), ('United Arab Emirates', '971', 9), ('Saudi Arabia', '966', 9), ('Kuwait', '965', 8),
    ('Bahrain', '973', 8), ('Oman', '968', 8), ('Sri Lanka', '94', 9)) as x(name, cc, n)
  where x.name = c;
  if cc is null then return d; end if;
  if left(d, length(cc)) = cc and length(d) = length(cc) + n then return d; end if;
  if left(d, 1) = '0' then d := substr(d, 2); end if;
  if length(d) = n then return cc || d; end if;
  return d;
end $$;

alter table public.profiles add column if not exists phone_key text;

create or replace function public.profiles_phone_key() returns trigger language plpgsql as $$
begin
  new.phone_key := public.phone_key(new.phone, new.country);
  return new;
end $$;
drop trigger if exists profiles_phone_key on public.profiles;
create trigger profiles_phone_key before insert or update on public.profiles
  for each row execute function public.profiles_phone_key();

update public.profiles set phone_key = public.phone_key(phone, country);

-- 2. No two accounts on the same site with the same number (skipped, with a notice, if some already share one).
do $$
begin
  if exists (select 1 from public.profiles where phone_key is not null group by edition, phone_key having count(*) > 1) then
    raise notice 'Some accounts already share a mobile number; see the list below. The rule was not added yet.';
  else
    create unique index if not exists profiles_phone_unique on public.profiles (edition, phone_key) where phone_key is not null;
  end if;
end $$;

-- 3. Which number has had its free pack. Kept even if the number is later changed or the account deleted.
create table if not exists public.free_trials (
  edition text not null,
  phone_key text not null,
  user_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (edition, phone_key)
);
alter table public.free_trials enable row level security;
revoke all on public.free_trials from anon, authenticated;
grant all on public.free_trials to service_role;
drop policy if exists "free trials admin read" on public.free_trials;
create policy "free trials admin read" on public.free_trials for select to authenticated using (public.is_admin_of(edition));
grant select on public.free_trials to authenticated;

-- numbers that already used their free pack
insert into public.free_trials (edition, phone_key, user_id)
select distinct on (p.edition, p.phone_key) p.edition, p.phone_key, p.id
from public.profiles p
where p.phone_key is not null and exists (select 1 from public.usage u where u.user_id = p.id and not u.paid)
order by p.edition, p.phone_key, p.created_at
on conflict do nothing;

-- Result: any accounts that share a number (empty means all good)
select edition, phone_key, string_agg(email, ', ') as accounts
from public.profiles where phone_key is not null
group by edition, phone_key having count(*) > 1;
