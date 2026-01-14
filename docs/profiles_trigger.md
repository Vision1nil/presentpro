# Profiles Table + Admin Role (Supabase)

This sets up a `public.profiles` table and a trigger that auto-creates a row on every new user signup.

## Option A: Supabase CLI (recommended)

1) Create a migration:
- `supabase migration new create_profiles`

2) Paste the SQL below into the generated migration file.

3) Apply:
- `supabase db push`

## Option B: Dashboard SQL Editor

Paste the SQL below into `SQL Editor` and run it.

## SQL (table + trigger + RLS)

```sql
-- 1) Table
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'user',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Optional: keep updated_at fresh on updates
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

-- 2) Trigger to create profile row after signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, role)
  values (new.id, new.email, 'user')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- 3) RLS
alter table public.profiles enable row level security;

drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own"
on public.profiles
for select
to authenticated
using (id = auth.uid());

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own"
on public.profiles
for update
to authenticated
using (id = auth.uid())
with check (id = auth.uid());
```

## Admin setup (manual, as requested)

After you create your user account:

1) Supabase Dashboard → Table Editor → `profiles`
2) Find the row for `email = harshit.agrawal2009@outlook.com`
3) Set `role` to `admin`

