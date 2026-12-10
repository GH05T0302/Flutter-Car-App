-- The Log: fill-ups, EV charges and bills. A repeating bill is one row with a rule;
-- the app counts its occurrences. Quantities are litres or kWh, odometer is km.
create table public.log_entries (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  vehicle_id   uuid not null references public.vehicles(id) on delete cascade,
  kind         text not null check (kind in ('fuel', 'charge', 'bill')),
  date         timestamptz not null default now(),
  amount       numeric(10,2) not null check (amount >= 0),
  quantity     numeric(8,2) check (quantity >= 0),
  odometer     int check (odometer >= 0),
  full_tank    boolean not null default false,
  category     text,
  note         text,
  receipt_path text,
  repeat_every text check (repeat_every in ('month', 'year')),
  repeat_until date
);

create index on public.log_entries (user_id, date desc);
create index on public.log_entries (vehicle_id);

alter table public.log_entries enable row level security;
create policy "own rows" on public.log_entries for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

alter publication supabase_realtime add table public.log_entries;

-- What a completed service cost (optional).
alter table public.service_logs add column cost numeric(10,2) check (cost >= 0);

-- Receipt photos: private bucket, files at {user_id}/{entry_id}.jpg, each user only their own folder.
-- Photos are shrunk to 1600px JPEGs on the phone; the limits stop anything else being stored.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('receipts', 'receipts', false, 5242880, array['image/jpeg']);

create policy "read own receipts" on storage.objects for select to authenticated
  using (bucket_id = 'receipts' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "add own receipts" on storage.objects for insert to authenticated
  with check (bucket_id = 'receipts' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "delete own receipts" on storage.objects for delete to authenticated
  using (bucket_id = 'receipts' and (storage.foldername(name))[1] = (select auth.uid())::text);
-- Replacing a receipt uploads to the same path (upsert), which needs update too.
create policy "replace own receipts" on storage.objects for update to authenticated
  using (bucket_id = 'receipts' and (storage.foldername(name))[1] = (select auth.uid())::text);
