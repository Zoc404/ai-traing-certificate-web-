-- 1) Run this whole file once in Supabase → SQL Editor

create table public.certificates (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  course text,
  issued_on date default current_date,
  cert_id text unique default ('TRJ-' || upper(substr(md5(random()::text), 1, 8))),
  created_at timestamptz default now()
);
alter table public.certificates enable row level security;

create table public.admins (
  user_id uuid primary key references auth.users on delete cascade
);
alter table public.admins enable row level security;  -- no policies: nobody can change it from the website

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from admins where user_id = auth.uid());
$$;

-- Students: read only their own certificates (matched by login email)
create policy "student reads own" on public.certificates
  for select to authenticated
  using (lower(email) = lower(auth.jwt() ->> 'email'));

-- Admin: full access
create policy "admin full access" on public.certificates
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- 2) Sign up on your certificates page with YOUR email, confirm it, then run:
-- insert into public.admins select id from auth.users where email = 'your@email.com';
