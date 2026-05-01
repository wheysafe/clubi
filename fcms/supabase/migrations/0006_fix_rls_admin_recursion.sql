-- Fix infinite recursion in user_roles RLS policy.
-- The original admin policy queried user_roles from within a user_roles policy,
-- causing Postgres to loop. A security definer function bypasses RLS when called,
-- breaking the recursion cleanly.

create or replace function public.is_admin()
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = 'admin'
  );
$$;

-- user_roles
drop policy "Admins have full access to user_roles" on public.user_roles;
create policy "Admins have full access to user_roles"
  on public.user_roles for all
  using ( public.is_admin() );

-- prospects
drop policy "Admins have full access to prospects" on public.prospects;
create policy "Admins have full access to prospects"
  on public.prospects for all
  using ( public.is_admin() );

-- trials
drop policy "Admins have full access to trials" on public.trials;
create policy "Admins have full access to trials"
  on public.trials for all
  using ( public.is_admin() );

-- members
drop policy "Admins have full access to members" on public.members;
create policy "Admins have full access to members"
  on public.members for all
  using ( public.is_admin() );

-- registrations
drop policy "Admins have full access to registrations" on public.registrations;
create policy "Admins have full access to registrations"
  on public.registrations for all
  using ( public.is_admin() );

-- documents
drop policy "Admins have full access to documents" on public.documents;
create policy "Admins have full access to documents"
  on public.documents for all
  using ( public.is_admin() );
