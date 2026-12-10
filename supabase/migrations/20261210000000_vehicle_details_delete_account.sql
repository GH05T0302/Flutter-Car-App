-- Optional car details. All nullable, so existing rows and older app builds keep working.
-- The "own rows" RLS policy and the realtime publication already cover new columns.
alter table public.vehicles
  add column vin      text,
  add column trim     text,
  add column engine   text,
  add column fuel     text,
  add column gearbox  text,
  add column plate    text,
  add column colour   text,
  add column nickname text;

-- Lets a signed-in user delete their own account. Foreign keys cascade from
-- auth.users to profiles, vehicles, tasks and service_logs.
create function public.delete_user() returns void
language sql security definer set search_path = '' as $$
  delete from auth.users where id = (select auth.uid());
$$;

revoke execute on function public.delete_user() from public, anon;
grant execute on function public.delete_user() to authenticated;
