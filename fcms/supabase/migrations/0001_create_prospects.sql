-- Prospects: everyone who submits an EOI form.
-- They flow through the pipeline via the `status` column before becoming members.

create table public.prospects (
  id              uuid primary key default gen_random_uuid(),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),

  -- Personal details (from EOI form)
  first_name      text not null,
  last_name       text not null,
  email           text not null,
  phone           text,
  date_of_birth   date not null,

  -- Football details
  position        text not null,
  team_applied    text not null,  -- "senior_mens" | "u23s" | "u20s" | "womens"
  previous_clubs  text,
  statement       text,           -- personal statement from form

  -- Pipeline status
  status          text not null default 'new',
  -- values: new | under_review | invited_to_trial | trial_scheduled
  --         | trial_complete | offered | registered | declined | archived

  -- Admin fields
  admin_notes     text,
  reviewed_by     uuid references auth.users(id),
  reviewed_at     timestamptz
);

-- Keep updated_at current automatically
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger prospects_updated_at
  before update on public.prospects
  for each row execute procedure public.set_updated_at();

-- RLS -------------------------------------------------------------------------
alter table public.prospects enable row level security;

-- Admins can do everything
create policy "Admins have full access to prospects"
  on public.prospects for all
  using (
    exists (
      select 1 from public.user_roles
      where user_id = auth.uid() and role = 'admin'
    )
  );

-- A prospect can view their own row (matched by email via a helper or after
-- they create an account — no insert/update rights at this layer)
create policy "Prospects can view their own record"
  on public.prospects for select
  using (email = (select email from auth.users where id = auth.uid()));
