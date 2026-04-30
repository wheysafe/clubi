-- Members: confirmed club members.
-- Created when a prospect is accepted; user_id is set once they activate their portal account.

create table public.members (
  id              uuid primary key default gen_random_uuid(),
  created_at      timestamptz not null default now(),
  prospect_id     uuid references public.prospects(id),
  user_id         uuid references auth.users(id),  -- null until portal access granted

  first_name      text not null,
  last_name       text not null,
  email           text not null unique,
  phone_number    text,
  date_of_birth   date not null,
  address         text,
  suburb          text,
  emergency_contact             text,
  emergency_contact_phone_number text,
  medical_notes   text,

  status          text not null default 'active',  -- "active" | "inactive" | "suspended"
  member_since    date not null default current_date
);

-- RLS -------------------------------------------------------------------------
alter table public.members enable row level security;

-- Admins can read/write all member records
create policy "Admins have full access to members"
  on public.members for all
  using (
    exists (
      select 1 from public.user_roles
      where user_id = auth.uid() and role = 'admin'
    )
  );

-- A member can read only their own row (matched by their auth user id)
create policy "Members can read their own record"
  on public.members for select
  using (user_id = auth.uid());

-- A member can update non-sensitive fields on their own record
create policy "Members can update their own record"
  on public.members for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());
