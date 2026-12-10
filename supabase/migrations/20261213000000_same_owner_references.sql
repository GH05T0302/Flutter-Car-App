-- Rows may only point at the same user's cars and bills. Foreign keys skip row-level
-- security, so before this a user could attach jobs, history, costs or renewals to
-- someone else's car (and lose them when that car was deleted). Including user_id in
-- each key makes Postgres check the owner too. Tested by supabase/tests/rls_test.sql.
-- Fails, changing nothing, if any existing row already points across users.
alter table public.vehicles add constraint vehicles_id_user_id_key unique (id, user_id);
alter table public.log_entries add constraint log_entries_id_user_id_key unique (id, user_id);

alter table public.tasks
  drop constraint tasks_vehicle_id_fkey,
  add constraint tasks_vehicle_owner_fkey foreign key (vehicle_id, user_id)
    references public.vehicles (id, user_id) on delete cascade;

alter table public.service_logs
  drop constraint service_logs_vehicle_id_fkey,
  add constraint service_logs_vehicle_owner_fkey foreign key (vehicle_id, user_id)
    references public.vehicles (id, user_id) on delete cascade;

alter table public.log_entries
  drop constraint log_entries_vehicle_id_fkey,
  add constraint log_entries_vehicle_owner_fkey foreign key (vehicle_id, user_id)
    references public.vehicles (id, user_id) on delete cascade;

-- A personal renewal has no car: a null vehicle_id skips the check, as before.
alter table public.renewals
  drop constraint renewals_vehicle_id_fkey,
  add constraint renewals_vehicle_owner_fkey foreign key (vehicle_id, user_id)
    references public.vehicles (id, user_id) on delete cascade;

-- Deleting the bill clears only bill_id (needs Postgres 15+), never the owner.
alter table public.renewals
  drop constraint renewals_bill_id_fkey,
  add constraint renewals_bill_owner_fkey foreign key (bill_id, user_id)
    references public.log_entries (id, user_id) on delete set null (bill_id);
