-- Registrations: one row per member per season.
-- Tracks team allocation, fees, and the compliance document checklist.

create table public.registrations (
  id              uuid primary key default gen_random_uuid(),
  created_at      timestamptz not null default now(),
  member_id       uuid not null references public.members(id),
  season          text not null,  -- e.g. "2025"

  team            text not null,  -- "senior_mens" | "u23s" | "u20s" | "womens"
  squad           text,           -- sub-squad label if needed
  jersey_number   integer,
  position        text,

  -- Fees
  fee_amount      numeric(8,2) not null,
  fee_paid        boolean not null default false,
  fee_paid_at     timestamptz,

  -- Compliance checklist — flipped to true once admin verifies each document
  doc_id_verified       boolean not null default false,
  doc_ffa_submitted     boolean not null default false,
  doc_code_of_conduct   boolean not null default false,
  doc_wwc_verified      boolean not null default false,  -- required for U18

  allocated_at    timestamptz,
  allocated_by    uuid references auth.users(id),

  -- Prevent double-registering a member in the same season
  unique(member_id, season)
);

-- RLS -------------------------------------------------------------------------
alter table public.registrations enable row level security;

-- Admins can read/write all registrations
create policy "Admins have full access to registrations"
  on public.registrations for all
  using (
    exists (
      select 1 from public.user_roles
      where user_id = auth.uid() and role = 'admin'
    )
  );

-- Members can view their own registrations
create policy "Members can view their own registrations"
  on public.registrations for select
  using (
    exists (
      select 1 from public.members m
      where m.id = member_id
        and m.user_id = auth.uid()
    )
  );
