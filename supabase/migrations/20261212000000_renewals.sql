-- Renewals: anything with an expiry date (MOT, insurance, road tax, licence...).
-- vehicle_id null = a personal renewal. every_months null = doesn't repeat.
-- bill_id is the repeating Log bill this renewal keeps priced, if any.
create table public.renewals (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null default auth.uid() references auth.users(id) on delete cascade,
  vehicle_id    uuid references public.vehicles(id) on delete cascade,
  title         text not null check (length(trim(title)) > 0),
  due_date      date not null,
  every_months  int check (every_months > 0),
  document_path text,
  bill_id       uuid references public.log_entries(id) on delete set null,
  note          text,
  created_at    timestamptz not null default now()
);

create index on public.renewals (user_id, due_date);

alter table public.renewals enable row level security;
create policy "own rows" on public.renewals for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

alter publication supabase_realtime add table public.renewals;

-- Certificate photos: private bucket, files at {user_id}/{renewal_id}.jpg, own folder only.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('documents', 'documents', false, 5242880, array['image/jpeg']);

create policy "read own documents" on storage.objects for select to authenticated
  using (bucket_id = 'documents' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "add own documents" on storage.objects for insert to authenticated
  with check (bucket_id = 'documents' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "delete own documents" on storage.objects for delete to authenticated
  using (bucket_id = 'documents' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "replace own documents" on storage.objects for update to authenticated
  using (bucket_id = 'documents' and (storage.foldername(name))[1] = (select auth.uid())::text);
