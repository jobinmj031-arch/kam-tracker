-- ============================================================
-- KAM Activity Tracker - Supabase Database Schema
-- Run this in your Supabase SQL Editor
-- ============================================================

-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- ============================================================
-- CLIENTS TABLE
-- ============================================================
create table if not exists public.clients (
  id uuid default uuid_generate_v4() primary key,
  name text not null,
  project_name text default '',
  industry text default '',
  region text default '',
  timezone text default 'UTC',
  start_date date,
  account_owner text default '',
  status text default 'Active' check (status in ('Active', 'On Hold', 'Closed')),
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- ============================================================
-- TASKS TABLE
-- ============================================================
create table if not exists public.tasks (
  id uuid default uuid_generate_v4() primary key,
  date date not null default current_date,
  client_id uuid references public.clients(id) on delete cascade,
  project text default '',
  title text not null,
  detailed_update text default '',
  category text default 'Client Request' check (category in (
    'Tech Issue', 'Client Request', 'Feature Development',
    'Meeting', 'Release', 'Risk / Security', 'Documentation'
  )),
  priority text default 'Medium' check (priority in ('High', 'Medium', 'Low')),
  owner text default '',
  status text default 'Pending' check (status in (
    'Pending', 'In Progress', 'Waiting Client',
    'Waiting Internal Team', 'Completed', 'Delayed'
  )),
  expected_completion_date date,
  follow_up_date date,
  jira_ticket_number text,
  tags text[] default '{}',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- ============================================================
-- AUTO-UPDATE updated_at TRIGGER
-- ============================================================
create or replace function public.handle_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists clients_updated_at on public.clients;
create trigger clients_updated_at
  before update on public.clients
  for each row execute function public.handle_updated_at();

drop trigger if exists tasks_updated_at on public.tasks;
create trigger tasks_updated_at
  before update on public.tasks
  for each row execute function public.handle_updated_at();

-- ============================================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================================
-- Enable RLS (keeps data secure)
alter table public.clients enable row level security;
alter table public.tasks enable row level security;

-- Allow all access for now (single-user app / team use)
-- Replace with user-specific policies when auth is implemented
create policy "Allow all clients access" on public.clients
  for all using (true) with check (true);

create policy "Allow all tasks access" on public.tasks
  for all using (true) with check (true);

-- ============================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================
create index if not exists tasks_client_id_idx on public.tasks(client_id);
create index if not exists tasks_date_idx on public.tasks(date);
create index if not exists tasks_status_idx on public.tasks(status);
create index if not exists tasks_follow_up_date_idx on public.tasks(follow_up_date);
create index if not exists tasks_created_at_idx on public.tasks(created_at);

-- ============================================================
-- VERIFICATION QUERIES
-- ============================================================
-- Run these to confirm tables were created:
-- select * from public.clients limit 5;
-- select * from public.tasks limit 5;
