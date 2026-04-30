-- Trials: one row per trial session for a prospect.
-- A prospect can have multiple trials (e.g. rescheduled or second look).

create table public.trials (
  id              uuid primary key default gen_random_uuid(),
  created_at      timestamptz not null default now(),
  prospect_id     uuid not null references public.prospects(id),

  -- Session details
  trial_date      date not null,
  trial_time      time not null,
  location        text not null default 'Kevin Bartlett Reserve',
  coach_id        uuid references auth.users(id),

  -- Assessment (1–5 scores enforced by DB check constraints)
  score_technical integer check (score_technical between 1 and 5),
  score_physical  integer check (score_physical between 1 and 5),
  score_tactical  integer check (score_tactical between 1 and 5),
  coach_notes     text,

  -- Outcome
  outcome         text,  -- "accepted" | "not_accepted" | "pending"
  outcome_notes   text
);

-- RLS -------------------------------------------------------------------------
alter table public.trials enable row level security;

-- Admins and coaches (via admin role) can read/write all trials
create policy "Admins have full access to trials"
  on public.trials for all
  using (
    exists (
      select 1 from public.user_roles
      where user_id = auth.uid() and role = 'admin'
    )
  );

-- A prospect can view their own trial records
create policy "Prospects can view their own trials"
  on public.trials for select
  using (
    exists (
      select 1 from public.prospects p
      where p.id = prospect_id
        and p.email = (select email from auth.users where id = auth.uid())
    )
  );
