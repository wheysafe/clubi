-- Documents: metadata for files stored in Supabase Storage.
-- The actual bytes live in a Storage bucket; storage_path is the key to retrieve them.

create table public.documents (
  id              uuid primary key default gen_random_uuid(),
  created_at      timestamptz not null default now(),
  member_id       uuid not null references public.members(id),
  uploaded_by     uuid references auth.users(id),

  doc_type        text not null,
  -- values: "photo_id" | "ffa_form" | "code_of_conduct" | "wwc"

  storage_path    text not null,  -- path within the Supabase Storage bucket
  file_name       text not null,
  file_size       integer,        -- bytes

  verified        boolean not null default false,
  verified_by     uuid references auth.users(id),
  verified_at     timestamptz
);

-- RLS -------------------------------------------------------------------------
alter table public.documents enable row level security;

-- Admins can read/write all documents
create policy "Admins have full access to documents"
  on public.documents for all
  using (
    exists (
      select 1 from public.user_roles
      where user_id = auth.uid() and role = 'admin'
    )
  );

-- Members can view documents attached to their own member record
create policy "Members can view their own documents"
  on public.documents for select
  using (
    exists (
      select 1 from public.members m
      where m.id = member_id
        and m.user_id = auth.uid()
    )
  );

-- Members can upload documents for themselves
create policy "Members can upload their own documents"
  on public.documents for insert
  with check (
    exists (
      select 1 from public.members m
      where m.id = member_id
        and m.user_id = auth.uid()
    )
  );
