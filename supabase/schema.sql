-- LIVRE: armazenamento individual e protegido por usuário
create table if not exists public.livre_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{"profile":null,"logs":[]}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.livre_data enable row level security;

drop policy if exists "Users can read their own LIVRE data" on public.livre_data;
create policy "Users can read their own LIVRE data"
  on public.livre_data for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can insert their own LIVRE data" on public.livre_data;
create policy "Users can insert their own LIVRE data"
  on public.livre_data for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update their own LIVRE data" on public.livre_data;
create policy "Users can update their own LIVRE data"
  on public.livre_data for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select, insert, update on public.livre_data to authenticated;
revoke all on public.livre_data from anon;
