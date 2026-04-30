-- User roles: maps auth users to application roles.
-- All RLS admin policies across the schema depend on this table.
-- Roles: "admin" | "coach" | "member"

create table public.user_roles (
  id         uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  user_id    uuid not null references auth.users(id) on delete cascade,
  role       text not null check (role in ('admin', 'coach', 'member')),

  -- A user can only hold each role once
  unique(user_id, role)
);

-- RLS -------------------------------------------------------------------------
alter table public.user_roles enable row level security;

-- Admins can manage all roles
create policy "Admins have full access to user_roles"
  on public.user_roles for all
  using (
    exists (
      select 1 from public.user_roles
      where user_id = auth.uid() and role = 'admin'
    )
  );

-- Any authenticated user can read their own roles
-- (needed so the app can check permissions client-side)
create policy "Users can read their own roles"
  on public.user_roles for select
  using (user_id = auth.uid());
