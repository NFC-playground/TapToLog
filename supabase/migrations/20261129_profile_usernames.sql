-- Usernames for profiles (issue #27).
-- username is nullable: existing users have none until they set one in Edit Profile.
-- Safe to re-run.

alter table public.profiles add column if not exists username text;

-- Format: 3-20 characters; letters, numbers, underscores.
alter table public.profiles drop constraint if exists profiles_username_format;
alter table public.profiles add constraint profiles_username_format
  check (username is null or username ~ '^[A-Za-z0-9_]{3,20}$');

-- Unique regardless of capitalization ("Elissa" and "elissa" collide).
create unique index if not exists profiles_username_lower_key
  on public.profiles (lower(username));

-- Sign-up runs before there is a session (and RLS only lets users read their own
-- profile), so availability is checked through this function. It returns only a boolean.
create or replace function public.is_username_available(candidate text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select not exists (
    select 1 from public.profiles where lower(username) = lower(candidate)
  );
$$;

revoke execute on function public.is_username_available(text) from public;
grant execute on function public.is_username_available(text) to anon, authenticated;

-- The Data API had custom permissions on these tables; make sure the new column is covered.
grant select (username), insert (username), update (username)
  on public.profiles to authenticated;
