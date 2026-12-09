-- Car maintenance app schema. Every row is owned by a user and protected by RLS.

create table public.profiles (
  user_id     uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  age         text,
  gender      text,
  nationality text
);

create table public.vehicles (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  make       text not null,
  model      text not null,
  year       int  not null,
  mileage    int  not null,
  created_at timestamptz not null default now()
);

create table public.tasks (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  vehicle_id   uuid not null references public.vehicles(id) on delete cascade,
  vehicle_name text not null,
  task         text not null,
  mileage      int  not null,
  due_date     timestamptz not null,
  is_completed boolean not null default false
);

create table public.service_logs (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null default auth.uid() references auth.users(id) on delete cascade,
  vehicle_id     uuid not null references public.vehicles(id) on delete cascade,
  vehicle_name   text not null,
  task           text not null,
  mileage        int  not null,
  due_date       timestamptz not null,
  completed_date timestamptz not null default now()
);

create index on public.vehicles (user_id);
create index on public.tasks (user_id, due_date);
create index on public.tasks (vehicle_id);
create index on public.service_logs (user_id, completed_date desc);
create index on public.service_logs (vehicle_id);

-- Row-level security: users only ever see and change their own rows.
alter table public.profiles     enable row level security;
alter table public.vehicles     enable row level security;
alter table public.tasks        enable row level security;
alter table public.service_logs enable row level security;

create policy "own rows" on public.profiles     for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "own rows" on public.vehicles     for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "own rows" on public.tasks        for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "own rows" on public.service_logs for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

-- Atomically move a task into the service log (runs as the caller, so RLS applies).
create function public.complete_task(p_task_id uuid) returns void
language sql security invoker set search_path = public as $$
  with done as (
    delete from tasks where id = p_task_id
    returning user_id, vehicle_id, vehicle_name, task, mileage, due_date
  )
  insert into service_logs (user_id, vehicle_id, vehicle_name, task, mileage, due_date)
  select * from done;
$$;

-- Live updates for the app's streams.
alter publication supabase_realtime add table public.vehicles, public.tasks, public.service_logs;
