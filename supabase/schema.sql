-- Run in the Supabase SQL editor. Authentication/RLS keeps each owner's data private.
create table if not exists public.devices (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id) on delete cascade not null,
  name text not null default 'PetMate feeder',
  device_key text unique not null,
  status text not null default 'offline' check (status in ('online', 'offline')),
  last_seen timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.sensor_readings (
  id bigint generated always as identity primary key,
  device_id uuid references public.devices(id) on delete cascade not null,
  water_level numeric,
  food_level numeric,
  recorded_at timestamptz not null default now()
);

create table if not exists public.feeding_events (
  id bigint generated always as identity primary key,
  device_id uuid references public.devices(id) on delete cascade not null,
  amount_grams numeric,
  status text not null default 'served',
  served_at timestamptz not null default now()
);

create table if not exists public.push_tokens (
  user_id uuid references auth.users(id) on delete cascade not null,
  token text primary key,
  updated_at timestamptz not null default now()
);

alter table public.devices enable row level security;
alter table public.sensor_readings enable row level security;
alter table public.feeding_events enable row level security;
alter table public.push_tokens enable row level security;

create policy "Owners manage their devices" on public.devices for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "Owners read sensor readings" on public.sensor_readings for select using (device_id in (select id from public.devices where owner_id = auth.uid()));
create policy "Owners read feeding events" on public.feeding_events for select using (device_id in (select id from public.devices where owner_id = auth.uid()));
create policy "Users manage their own push tokens" on public.push_tokens for all using (user_id = auth.uid()) with check (user_id = auth.uid());
